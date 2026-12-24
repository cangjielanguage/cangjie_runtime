/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package std.collection.concurrent

import std.sync.*
import std.collection.ArrayList

/**
 * ENTRY<E> Type defines the result of getting an element at the head of the block:
 * - BlockDone: all of the element in the block have been consumed
 * - NoEntry: there is no element in the block
 * - ELEM(E): gets the element at the head of the block successfully
 */
enum ENTRY<E> {
    | BlockDone
    | NoEntry
    | ELEM(E)
}

/**
 * PushRes Type defines the result of pushing an element into buffer[index]:
 * - BlockDone: buffer is full
 * - CONFLICT: another thread sends the element into buffer[index]
 * - SUCCEED: sends element at the buffer[index] successfully
 */
enum PushRes {
    | BlockDone
    | CONFLICT
    | SUCCEED
}

const BUF_SIZE_BITS = 7 // shift for the size of Block.
const BUF_SIZE: Int64 = 1 << BUF_SIZE_BITS // the initial size of the buffer in the block.
const PENDING_WORD_BITS: Int64 = 64 // cjlint-ignore !G.VAR.02 bit width of the pending word

/**
 * Block is responsible for storing elements and contains operations such as access to elements.
 */
class Block<E> {
    let version: UInt64 // identifier of the Block

    let isExtended = AtomicBool(false) // mark whether the Block should be extended
    let next = AtomicOptionReference<Block<E>>(None)
    private let allocated = AtomicInt64(0) // index of the entry for sending next element.
    let committed = AtomicInt64(0) // justifies whether there is unfinished senders.
    let reserved = AtomicInt64(0) // index of the entry for getting next element.
    let buffer = unsafe { Array<E>(BUF_SIZE, repeat: zeroValue<E>()) } // buffer for saving the elements
    private let activeReaders = AtomicInt64(0)
    private let pendingLow = AtomicUInt64(0)
    private let pendingHigh = AtomicUInt64(0)
    private var viewSource: ?Block<E> = None
    private var viewOwner: ?ConcurrentLinkedQueueIterator<E> = None
    private var viewSlot: Int64 = -1

    init(version: UInt64) {
        this.version = version
    }

    // Frozen next() reads buffer directly. Give each iterator a private view
    // refreshed through getAllocated(), copying only the slot being read.
    init(source: Block<E>) {
        this.version = source.version
        this.committed.store(source.committed.load())
        this.reserved.store(source.reserved.load())
        this.viewSource = Some(source)
    }

    func bindOwner(owner: ConcurrentLinkedQueueIterator<E>): Unit {
        viewOwner = Some(owner)
    }

    func sourceBlock(): Block<E> {
        match (viewSource) {
            case Some(source) => source
            case None => this
        }
    }

    func clearViewSlot(): Unit {
        if (viewSlot >= 0) {
            buffer[viewSlot] = unsafe { zeroValue<E>() }
            viewSlot = -1
        }
    }

    func detachView(): Unit {
        clearViewSlot()
        viewOwner = None
        viewSource = None
    }

    func retarget(source: Block<E>): Unit {
        clearViewSlot()
        committed.store(source.committed.load())
        reserved.store(source.reserved.load())
        viewSource = Some(source)
    }

    // A reservation prevents new readers from copying its slot. A reader
    // that saw the slot before reservation keeps its payload alive until
    // the copy completes; pop defers clearing rather than waiting for it.
    func readSlot(index: Int64): (Option<E>, Int64) {
        activeReaders.fetchAdd(1)
        try {
            let currentReserved = reserved.load()
            if (index < currentReserved) {
                return (None<E>, currentReserved)
            }
            return (Some(buffer[index]), currentReserved)
        } finally {
            releaseReader()
        }
    }

    func releaseReader(): Unit {
        if (activeReaders.fetchSub(1) == 1) {
            clearPending(pendingLow, 0)
            clearPending(pendingHigh, PENDING_WORD_BITS)
        }
    }

    private func takeSlot(index: Int64): E {
        let elem = buffer[index]
        if (activeReaders.load() == 0) {
            buffer[index] = unsafe { zeroValue<E>() }
        } else if (index < PENDING_WORD_BITS) {
            pendingLow.fetchOr(UInt64(1) << index)
            clearPending(pendingLow, 0)
        } else {
            pendingHigh.fetchOr(UInt64(1) << (index - PENDING_WORD_BITS))
            clearPending(pendingHigh, PENDING_WORD_BITS)
        }
        return elem
    }

    private func clearPending(word: AtomicUInt64, start: Int64): Unit {
        // Snapshot the deferred slots BEFORE checking for quiescence. Slots
        // added after this check may still be held by a newly started reader.
        let pending = word.load()
        if (pending == 0 || activeReaders.load() != 0) {
            return
        }
        var owned = word.fetchAnd(UInt64.Max ^ pending) & pending
        var index = start // cjlint-ignore !G.VAR.02 walks the pending bits
        while (owned != 0) {
            if ((owned & 1) != 0) {
                buffer[index] = unsafe { zeroValue<E>() }
            }
            owned >>= 1
            index++
        }
    }

    /**
     * Sends the @p element into the buffer.
     *
     * @param element: the element to put into the buffer
     *
     * @return:
     * - true: sends @p element into the buffer successfully
     * - false: fails to send into the buffer
     */
    func push(element: E): Bool {
        // buffer full
        if (allocated.load() >= BUF_SIZE) {
            return false
        }

        let index = allocated.fetchAdd(1)

        // buffer full
        if (index >= BUF_SIZE) {
            return false
        }

        buffer[index] = element
        committed.fetchAdd(1)

        return true
    }

    /**
     * Sends the @p element at the buffer[@p index].
     *
     * @param element: the element to put into the buffer
     * @param index: the index of the buffer to store @p element
     *
     * @return:
     * - SUCCEED: sends @p element at the buffer[@p index] successfully
     * - BlockDone: buffer full
     * - CONFLICT: another thread sends the element into buffer[@p index]
     */
    func pushAt(element: E, index: Int64): PushRes {
        // buffer full
        if (index >= BUF_SIZE) {
            return BlockDone
        }

        // Exists another thread sends the element at buffer[@p index]
        if (!allocated.compareAndSwap(index, index + 1)) {
            return CONFLICT
        }

        buffer[index] = element
        committed.fetchAdd(1)

        return SUCCEED
    }

    /**
     * Gets and removes the element at the head of the buffer.
     *
     * @return:
     * - NoEntry: if there is no element in the buffer
     * - BlockDone: if all of the entries in the buffer have been consumed
     * - ELEM(e): if gets the element e at the head of the buffer successfully
     */
    func pop(): ENTRY<E> {
        while (true) {
            let index = reserved.load()

            // all of the entries in the buffer have been consumed.
            if (index >= BUF_SIZE) {
                return BlockDone
            }

            let currentCommitted = committed.load()
            if (currentCommitted != BUF_SIZE) {
                // Retry: existing unfinished senders in this block.
                if (currentCommitted != allocated.load()) {
                    continue
                }
            }

            // there is no element in the buffer
            if (index == currentCommitted) {
                return NoEntry
            }

            // get and remove the element of buffer[index]
            if (reserved.compareAndSwap(index, index + 1)) {
                return ELEM(takeSlot(index))
            }
        }

        return BlockDone
    }

    /**
     * Gets the element at the head of the buffer.
     *
     * @return
     * - NoEntry: if there is no element in the buffer
     * - BlockDone: if all of the entries in the buffer have been consumed
     * - ELEM(e): if gets the element e at the head of the buffer successfully
     */
    func front(): ENTRY<E> {
        while (true) {
            let index = reserved.load()

            // all of the entries in the buffer have been consumed.
            if (index >= BUF_SIZE) {
                return BlockDone
            }

            let currentCommitted = committed.load()
            if (currentCommitted != BUF_SIZE) {
                // Retry: existing unfinished senders in this block.
                if (currentCommitted != allocated.load()) {
                    continue
                }
            }

            // there is no element in the buffer.
            if (index == currentCommitted) {
                return NoEntry
            }

            let (elem, currentReserved) = readSlot(index) // cjlint-ignore !G.VAR.02 both checked after read
            if (let Some(e) <- elem) {
                if (currentReserved == index) {
                    return ELEM(e)
                }
            }
        }

        return BlockDone
    }

    func getAllocated(): (UInt64, Int64) {
        if (let Some(source) <- viewSource) {
            clearViewSlot()
            let currentCommitted = source.committed.load()
            let currentAllocated = source.allocated.load()
            let currentReserved = source.reserved.load()
            committed.store(currentCommitted)
            reserved.store(currentReserved)
            let settled = currentCommitted == BUF_SIZE || currentCommitted == currentAllocated
            if (let Some(owner) <- viewOwner) {
                let index = owner.curIndex
                if (index >= 0 && index < BUF_SIZE && index < currentCommitted &&
                    index >= currentReserved && settled) {
                    let (maybeElement, _) = source.readSlot(index)
                    let latestReserved = source.reserved.load()
                    if (let Some(element) <- maybeElement) {
                        if (index >= latestReserved) {
                            buffer[index] = element
                            viewSlot = index
                        }
                    }
                    // Re-read after the copy: a pop() between readSlot()'s
                    // return and this point must advance reserved so the
                    // frozen next() skips this slot instead of returning it.
                    let finalReserved = source.reserved.load()
                    reserved.store(finalReserved)
                    if (finalReserved > index) {
                        clearViewSlot()
                    }
                }
            }
            return (source.version, currentAllocated)
        }
        return (version, allocated.load())
    }

    func getReserved(): (UInt64, Int64) {
        if (let Some(source) <- viewSource) {
            return (source.version, source.reserved.load())
        }
        return (version, reserved.load())
    }
}

@Deprecated[message: "Use ConcurrentLinkedQueue instead."]
public type NonBlockingQueue<E> = ConcurrentLinkedQueue<E>

/**
 * NonBlockingQueue is an unbounded nonblocking concurrent queue.
 *
 * The iterator is weakly consistent: it never returns a never-enqueued element, and it
 * guarantees that every element that was committed (and not yet consumed) at
 * the time the iterator is created is observed exactly once. If a concurrent
 * producer is between allocated and committed updates inside a block, the
 * iterator spin-waits for the in-flight sender (mirroring pop()/front());
 * the wait is bounded under the default scheduler (schmon preemption) but is
 * theoretically unbounded if a sender stalls inside its push window, so a
 * full iteration may block for that long. No element that is still unconsumed
 * is skipped: this includes elements already committed before creation and
 * elements committed by a producer during the iteration (each observed exactly
 * once). Elements consumed concurrently by remove() while the iteration is
 * in progress may be skipped. Consequently, toArray() reflects a weakly
 * consistent snapshot and may spin as well.
 */
public class ConcurrentLinkedQueue<E> <: Collection<E> {
    private let front: AtomicReference<Block<E>>
    private let rear: AtomicReference<Block<E>>

    /**
     * The default method to initialize the concurrent queue.
     */
    public init() {
        let block = Block<E>(0)
        front = AtomicReference<Block<E>>(block)
        rear = AtomicReference<Block<E>>(block)
    }

    /**
     * Initialize the queue by putting all the element in @p elements into the queue.
     */
    @Deprecated[message: "Use the other version of `init` instead."]
    public init(elements: Collection<E>) {
        this()
        for (element in elements) {
            enqueue(element)
        }
    }

    /**
     * Returns the number of elements in the NonBlockingQueue.
     *
     * It ensures to return the accurate number of elements in the NonBlockingQueue in sequential.
     * Note that getting 'size' prop is not atomic!
     * So, if elements are added or removed during execution of getting 'size',
     * the 'size' may be inaccurate.
     */
    public prop size: Int64 {
        get() {
            let headBlock = front.load()
            let tailBlock = rear.load()
            let (headBlockVersion, headBlockReserved) = headBlock.getReserved()
            let (tailBlockVersion, tailBlockAllocated) = tailBlock.getAllocated()
            let currentBlockSize = tailBlockAllocated - headBlockReserved
            let completedBlockSize = Int64(tailBlockVersion - headBlockVersion) << BUF_SIZE_BITS
            return currentBlockSize + completedBlockSize
        }
    }

    /**
     * Sends the element @p element to the tail of the queue.
     *
     * @param element: the element to send into the queue.
     *
     * @return:
     * - true: if @p element is successfully pushed at the tail of the queue.
     *
     * Note that the NonBlockingQueue 'enqueue' will never return 'false'.
     */
    @Deprecated[message: "Use member function `func addIfAbsent(key: K, value: V): ?V` instead."]
    public func enqueue(element: E): Bool {
        add(element)
    }

    public func add(element: E): Bool {
        while (true) {
            let tailBlock = rear.load()
            if (tailBlock.push(element)) {
                return true
            }
            newBlock(tailBlock, rear)
        }
        return false
    }

    /**
     * Gets and removes the head of the queue.
     *
     * @return:
     * - Some(v): if gets and removes the element at the head of the queue successfully.
     * - None: if the queue is empty.
     */
    @Deprecated[message: "Use member function `public func remove(): Option<E>` instead."]
    public func dequeue(): Option<E> {
        remove()
    }

    public func remove(): Option<E> {
        while (true) {
            let headBlock = front.load()
            match (headBlock.pop()) {
                case BlockDone =>
                    if (!nextBlock(headBlock, front, rear)) {
                        return None
                    }
                case NoEntry => break
                case ELEM(e) => return Some(e)
            }
        }
        return None
    }

    /**
     * Gets the head of the queue, but does not remove it.
     *
     * @return:
     * - Some(v): if gets the element at the head of the queue successfully.
     * - None: the queue is empty, and fails to get the head of the queue.
     *
     * Note: calling 'head()' can still get the head of the queue.
     */
    @Deprecated[message: "Use member function `public func peek(): Option<E>` instead."]
    public func head(): Option<E> {
        peek()
    }

    public func peek(): Option<E> {
        while (true) {
            let headBlock = front.load()
            let entry = headBlock.front()
            match (entry) {
                case ELEM(e) => return Some(e)
                case NoEntry => break
                case BlockDone =>
                    if (!nextBlock(headBlock, front, rear)) {
                        break
                    }
            }
        }
        return None<E>
    }

    public func isEmpty(): Bool {
        peek().isNone()
    }

    public func toArray(): Array<E> {
        // Weakly consistent snapshot: iterates via the ConcurrentLinkedQueue
        // iterator (see the class doc for the concurrent semantics), so it may
        // briefly spin-wait for in-flight senders and skips elements consumed
        // concurrently during the copy.
        let estimatedSize = size
        let arr = if (estimatedSize > 0) {
            ArrayList<E>(estimatedSize)
        } else {
            ArrayList<E>()
        }
        for (e in this) {
            arr.add(e)
        }
        return arr.toArray()
    }

    @Frozen
    public func iterator(): Iterator<E> {
        // Weakly consistent iterator: never silently truncates. Every element
        // committed (and not yet consumed) before creation is observed exactly
        // once; elements concurrently removed during iteration may be skipped;
        // the iterator briefly spin-waits on in-flight senders (see class doc).
        ConcurrentLinkedQueueIterator<E>(this, front.load())
    }
}

/**
 * Allocates a new block and sets 'tail' pointing to the new one.
 */
func newBlock<E>(tailBlock: Block<E>, tail: AtomicReference<Block<E>>): Unit {
    if (!tailBlock.isExtended.compareAndSwap(false, true)) {
        // Lost the extension race: spin until the winner links `next`. If the winner OOM'd
        // and reset isExtended, take over the extension ourselves rather than spin forever
        // on an unwritten `next` (which would deadlock while holding putMonitor). A
        // successful re-claim falls through to the allocation below.
        while (true) {
            if (let Some(_) <- tailBlock.next.load()) {
                return
            }
            if (tailBlock.isExtended.compareAndSwap(false, true)) {
                break
            }
        }
    }

    // Won the extension race: allocate and link the new block. If allocation fails
    // (OutOfMemoryError <: Error), reset isExtended so a later thread can retry the extension
    // instead of every producer spinning forever on an unwritten `next` (which would deadlock
    // the queue). The reservation counter putQsize is rolled back separately in tryAddCore.
    try {
        let newBlock = Block<E>(tailBlock.version + 1)
        tailBlock.next.store(newBlock)
        tail.store(newBlock)
    } catch (e: Error) {
        tailBlock.isExtended.store(false)
        throw e
    }
}

/**
 * Sets 'head' to point to the next block.
 */
func nextBlock<E>(headBlock: Block<E>, head: AtomicReference<Block<E>>, tail: AtomicReference<Block<E>>): Bool {
    if (!refEq(head.load(), headBlock)) {
        return true
    }

    if (let Some(next) <- headBlock.next.load()) {
        // Waits for ongoing allocation.
        while (refEq(headBlock, tail.load())) {}
        head.compareAndSwap(headBlock, next)
        return true
    }

    return false
}

class ConcurrentLinkedQueueIterator<E> <: Iterator<E> {
    let queue: ConcurrentLinkedQueue<E>
    var curBlock: Block<E>
    var curIndex: Int64
    var hasNext: Bool = true

    init(queue: ConcurrentLinkedQueue<E>, front: Block<E>) {
        this.queue = queue
        this.curBlock = front
        this.curIndex = 0
        let view = Block<E>(front)
        this.curBlock = view
        view.bindOwner(this)
        this.curIndex = view.reserved.load()
    }

    @Frozen
    public func next(): ?E {
        while (hasNext) {
            let curCommitted = curBlock.committed.load()
            if (curIndex >= BUF_SIZE) {
                if (!getNextBlock()) {
                    hasNext = false
                    break
                }
                continue
            }
            if (curIndex >= curCommitted) {
                // Mirrors pop()/front(): the single curCommitted snapshot is
                // reused for both the "no more committed elements" check and
                // the unfinished-sender check, so a producer's
                // committed.fetchAdd racing between two separate loads cannot
                // make the iterator terminate on a block whose slot curIndex
                // has just become committed. While committed != allocated
                // this block still has unfinished senders; retrying (instead
                // of terminating) removes the premature termination that
                // silently omitted elements already committed in later
                // blocks. The precise guarantee: every element that was
                // committed (and not yet consumed) before the iterator's
                // creation is observed exactly once; elements concurrently
                // consumed by remove() during iteration are skipped
                // (curIndex = reserved below), which is standard
                // weak-consistency behavior.
                let (_, curAllocated) = curBlock.getAllocated()
                if (curCommitted != curAllocated) {
                    continue
                }
                hasNext = false
                break
            }
            // Mirror pop()/front()'s read invariant: committed is a counter,
            // not a prefix watermark, so concurrent senders may commit out of
            // order (a higher-index sender increments committed before a
            // lower-index sender has executed buffer[index] = element).
            // Reading buffer[curIndex] while any in-flight sender exists could
            // therefore observe the unwritten slot's zeroValue (a phantom
            // element never enqueued). Wait until committed == allocated so
            // every committed slot is fully written before trusting the read.
            // Full-block short circuit: when committed == BUF_SIZE every slot
            // is written, even if allocated overshoots (push fails at
            // index >= BUF_SIZE after incrementing allocated without commit),
            // so retrying would spin forever on an over-allocated full block.
            // pop()/front() apply the same committed == BUF_SIZE bypass.
            // Note: this deliberately compares the STALE loop-top curCommitted
            // against a freshly read allocated (not a single snapshot). By
            // monotonicity stale_committed <= committed <= allocated =
            // curAllocatedRead, so equality forces all three equal: no
            // in-flight sender, buffer[curIndex] fully written. Keep this
            // two-load shape; do NOT replace the guard with 'curIndex <
            // committed implies written' (false under out-of-order commits).
            let (_, curAllocatedRead) = curBlock.getAllocated()
            if (curCommitted != BUF_SIZE && curCommitted != curAllocatedRead) {
                continue
            }
            // Read-order fix: re-check reserved AFTER the view refresh and
            // BEFORE reading the view slot. When a pop consumed the slot
            // during the copy, getAllocated() clears the view slot and
            // stores the latest reserved, so a value past curIndex here
            // means the slot was consumed and its view copy cleared - skip
            // it. A pop after this load only clears the SOURCE slot, never
            // this view slot, so the read below observes a valid copy.
            let reserved = curBlock.reserved.load()
            if (curIndex < reserved) {
                curIndex = reserved
                continue
            }
            let curElement = curBlock.buffer[curIndex]
            curIndex++
            return curElement
        }
        return None
    }

    func getNextBlock(): Bool {
        let source = curBlock.sourceBlock()
        match (source.next.load()) {
            case None =>
                curBlock.detachView()
                false
            case Some(block) =>
                curBlock.retarget(block)
                curIndex = block.reserved.load()
                true
        }
    }
}

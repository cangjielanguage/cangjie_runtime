/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package std.sync

import std.time.MonoTime

const MAX_TIMEOUT_NS: Int64 = 0x7FFF_FFFF_FFFF_FFFF
let MAX_TIMEOUT_DURATION: Duration = Duration.nanosecond * MAX_TIMEOUT_NS

class NotifyOnce {
    let m = Mutex()
    let condition: Condition
    var notified: Bool = false
    // Set under m before unlinking a waiter whose timeout expires.
    var abandoned: Bool = false

    init() {
        synchronized(m) {
            condition = m.condition()
        }
    }

    func notify(): Bool {
        synchronized(m) {
            if (!notified && !abandoned) {
                notified = true
                condition.notify()
                return true
            }
            return false
        }
    }

    func wait(timeout!: Duration = Duration.Max): Bool {
        if (timeout >= MAX_TIMEOUT_DURATION) {
            waitWithoutTimeout()
        } else {
            waitWithTimeout(timeout)
        }
        return notified
    }

    private func waitWithoutTimeout(): Unit {
        synchronized(m) {
            // In case of spurious-wakeup, we should put `wait` inside a while loop.
            while (!notified) {
                condition.wait()
            }
        }
    }

    private func waitWithTimeout(timeout: Duration): Unit {
        if (timeout <= Duration.Zero) {
            synchronized(m) {
                if (!notified) {
                    abandoned = true
                }
            }
            return
        }

        // Measure the total wait from one monotonic start time.
        let startTime = MonoTime.now() // cjlint-ignore !G.VAR.02 opens the timeout budget
        synchronized(m) {
            while (!notified) {
                let restOfTimeout = timeout - (MonoTime.now() - startTime) // cjlint-ignore !G.VAR.02 per iteration
                if (restOfTimeout <= Duration.Zero) {
                    abandoned = true
                    break
                }
                condition.wait(timeout: restOfTimeout)
            }
        }
    }
}

// Linked-list node
class SyncNode {
    let n = NotifyOnce()
    var next: ?SyncNode = None
    var prev: ?SyncNode = None
    var linked: Bool = false
}

// SyncList is used to achieve "unpark-all" behaviour
class SyncList {
    private var head: ?SyncNode = None
    private let m = Mutex()

    private func addWaiter(node: SyncNode) {
        node.next = head
        node.prev = None
        if (let Some(current) <- head) {
            current.prev = Some(node)
        }
        head = node
        node.linked = true
    }

    // Caller holds m; the node may already have been removed by a notifier.
    private func removeWaiter(node: SyncNode) {
        if (!node.linked) {
            return
        }
        if (let Some(previous) <- node.prev) {
            previous.next = node.next
        } else {
            head = node.next
        }
        if (let Some(next) <- node.next) {
            next.prev = node.prev
        }
        node.prev = None
        node.next = None
        node.linked = false
    }

    func waitIf(pred: () -> Bool, timeout!: Duration = Duration.Max): Unit {
        if (!pred()) {
            return
        }
        let node = SyncNode()
        synchronized(m) {
            if (!pred()) {
                return
            }
            addWaiter(node)
        }
        if (!node.n.wait(timeout: timeout)) {
            synchronized(m) {
                removeWaiter(node)
            }
        }
    }

    func waitInLock(unlock: () -> Unit, timeout!: Duration = Duration.Max): Bool {
        let node = SyncNode()
        synchronized(m) {
            addWaiter(node)
        }
        unlock()
        let notified = node.n.wait(timeout: timeout)
        if (!notified) {
            synchronized(m) {
                removeWaiter(node)
            }
        }
        return notified
    }

    // Release one sema and remove it from the head of queue
    func notifyOne(): Bool {
        synchronized(m) {
            while (let Some(current) <- head) {
                removeWaiter(current)
                // A timeout can win after unlinking, so continue to the next waiter.
                if (current.n.notify()) {
                    return true
                }
            }
            return false
        }
    }

    // Notify all node in linked-list which head is the first node.
    // After this method, head node would be None
    func notifyAll(): Bool {
        synchronized(m) {
            var notifiedAny = false
            while (let Some(current) <- head) {
                removeWaiter(current)
                if (current.n.notify()) {
                    notifiedAny = true
                }
            }
            return notifiedAny
        }
    }
}

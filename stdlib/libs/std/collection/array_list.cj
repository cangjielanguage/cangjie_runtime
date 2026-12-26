/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/**
 * @file
 *
 * This file defines ArrayList and related classes.
 */
package std.collection

import std.math.*

// These helpers are for the new `@local!` overloads. Keep the existing plain `@Frozen` checks
// inline so published frozen callers do not gain new helper dependencies.
@When[local_mode_api == "on"]
@Frozen
func checkIndexInRange(index: Int64, size: Int64): Unit {
    if (index >= size || index < 0) {
        throw IndexOutOfBoundsException("Invalid index '${index}': size is '${size}'.")
    }
}

@When[local_mode_api == "on"]
@Frozen
func checkIndexInInsertRange(index: Int64, size: Int64): Unit {
    if (index > size || index < 0) {
        throw IndexOutOfBoundsException("Invalid index '${index}': expected 0 to '${size}'.")
    }
}

// Range validation for slicing is one contract, so the plain, `@local!` and `@local?` rangeSlice
// bodies share this definition and keep only their own array slicing and list construction.
// The three steps are separate so each reads as one rule: the start bound, the end bound, and the
// ordering between them.
/**
 * Validates a slice range.
 *
 * @throws IllegalArgumentException if the range step is not 1.
 * @throws IndexOutOfBoundsException if a bound is outside the list or start exceeds end.
 */
@Frozen
private func validatedListSliceBounds(range: Range<Int64>, size: Int64): (Int64, Int64) {
    if (range.step != 1) {
        throw IllegalArgumentException("Invalid step '${range.step}': step must be 1.")
    }
    let start = validatedSliceStart(range, size)
    let end = validatedSliceEnd(range, size)
    if (start > end) {
        throw IndexOutOfBoundsException("Range start '${start}' is greater than end '${end}'.")
    }
    return (start, end)
}

/**
 * Resolves the lower slice bound.
 *
 * @throws IndexOutOfBoundsException if the start is outside [0, size].
 */
@Frozen
private func validatedSliceStart(range: Range<Int64>, size: Int64): Int64 {
    let start = if (range.hasStart) {
        range.start
    } else {
        0
    }
    if (start > size) {
        throw IndexOutOfBoundsException("Range start '${start}' is greater than size '${size}'.")
    }
    if (range.start < 0) {
        throw IndexOutOfBoundsException("Range start '${start}' is less than 0.")
    }
    return start
}

/**
 * Resolves the upper slice bound to an exclusive end.
 *
 * @throws IndexOutOfBoundsException if an end exceeds the list size.
 */
@Frozen
private func validatedSliceEnd(range: Range<Int64>, size: Int64): Int64 {
    if (!range.hasEnd) {
        return size
    }
    if (range.isClosed) {
        if (range.end >= size) {
            throw IndexOutOfBoundsException(
                "Closed range end '${range.end}' is greater than or equal to size '${size}'.")
        }
        return range.end + 1
    }
    if (range.end > size) {
        throw IndexOutOfBoundsException(
            "Open range end '${range.end}' is greater than size '${size}'.")
    }
    return range.end
}

/**
 * ArrayList-based Iterator.
 *
 * @since 0.18.2
 */
class ArrayListIterator<T> <: Iterator<T> {
    private var myPosition: Int64 = 0
    private let myData: ArrayList<T>
    private let initVersion: Int64

    /**
     * Initializing ArrayListIterator.
     *
     * @param data - data of ArrayList<T>.
     * @param version - version of Int64.
     *
     * @since 0.18.2
     */
    @Frozen
    init(data: ArrayList<T>) {
        myData = data
        initVersion = data.myVersion
    }
    @Frozen
    @When[local_mode_api == "on"]
    exclave init(this @local!, data: ArrayList<T> @local!) {
        myData = data
        initVersion = data.myVersion
    }
    @Frozen
    @When[local_mode_api == "on"]
    exclave init(this @local?, data: ArrayList<T> @local?) {
        myData = data
        initVersion = data.myVersion
    }

    /**
     * Returns the next element in the iteration.
     *
     * @return Option<T>.
     *
     * @throws ConcurrentModificationException if initVersion is not equal to myData.myVersion.
     *
     * @since 0.18.2
     */
    @Frozen
    @OverflowWrapping
    public func next(): Option<T> {
        if (myData.myVersion != initVersion) {
            throw ConcurrentModificationException()
        }

        if (this.myPosition < myData.size) {
            var v: Option<T> = Some(unsafe { myData.myData.getUnchecked(myPosition) })
            this.myPosition++
            return v
        } else {
            return None
        }
    }
    @When[local_mode_api == "on"]
    @Frozen
    @OverflowWrapping
    public exclave func next(this @local!): ?T @local! {
        if (myData.myVersion != initVersion) {
            throw ConcurrentModificationException()
        }

        if (this.myPosition < myData.size) {
            let v: Option<T> @local! = Option<T>.Some(unsafe { myData.myData.getUnchecked(myPosition) })
            this.myPosition++
            return v
        } else {
            return Option<T>.None
        }
    }
    @When[local_mode_api == "on"]
    @Frozen
    @OverflowWrapping
    public exclave func next(this @local?): ?T @local? {
        if (myData.myVersion != initVersion) {
            throw ConcurrentModificationException()
        }

        if (this.myPosition < myData.size) {
            let v: Option<T> @local? = Option<T>.Some(myData.myData[myPosition])
            this.myPosition++
            return v
        } else {
            return Option<T>.None
        }
    }
}

/**
 * Resizable-array implementation of the Collection.
 * Implements all Collection operations, and permits all elements, including null.
 * In addition to implementing the Collection interface, this class provides methods to manipulate the size of the array that is used to store the ArrayList.
 *
 * @since 0.18.2
 */
public class ArrayList<T> <: List<T> {
    /* Defines the ArrayList myData type as Array. */
    var myData: Array<T>

    /* Defines the ArrayList size. */
    var mySize: Int64

    /* Defines the ArrayList version. */
    protected var myVersion: Int64 = 0

    /* Defines the ArrayList default capacity */
    private static const DEFAULT_CAPACITY: Int64 = 16

    /* Defines the capacity of the ArrayList. */
    @Frozen
    public prop capacity: Int64 {
        get() {
            this.myData.size
        }
    }
    @When[local_mode_api == "on"]
    public prop capacity: Int64 @local? {
        get() {
            this.myData.size
        }
    }

    /**
     * Initializes an empty ArrayList with the default capacity.
     *
     * @since 0.18.2
     */
    @Frozen
    public init() {
        myData = Array<T>(DEFAULT_CAPACITY, repeat: unsafe { zeroValue<T>() })
        mySize = 0
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave init(this @local!) {
        myData = Array<T>(DEFAULT_CAPACITY, repeat: unsafe { zeroValue2<T>() })
        mySize = 0
    }

    /**
     * Initializes an empty ArrayList with the specified initial capacity.
     *
     * @param capacity incoming initialized capacity.
     * @throws IllegalArgumentException if the capacity is less than 0.
     * @since 0.18.2
     */
    @Frozen
    public init(capacity: Int64) {
        mySize = 0
        let cap: Int64 = if (capacity >= 0) {
            capacity
        } else {
            throw IllegalArgumentException("Invalid capacity '${capacity}': expected a non-negative value.")
        }
        myData = Array<T>(cap, repeat: unsafe { zeroValue<T>() })
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave init(this @local!, capacity: Int64) {
        mySize = 0
        let cap: Int64 = if (capacity >= 0) {
            capacity
        } else {
            throw IllegalArgumentException("Invalid capacity '${capacity}': expected a non-negative value.")
        }
        myData = Array<T>(cap, repeat: unsafe { zeroValue2<T>() })
    }

    /**
     * Initializes an ArrayList with the specified initial size and specified initial function.
     *
     * @param size incoming initialize size.
     * @param initElement incoming initialize initElement.
     *
     * @throws IllegalArgumentException if size is negative.
     *
     * @since 0.18.2
     */
    @Frozen
    public init(size: Int64, initElement: (Int64) -> T) {
        if (size < 0) {
            throw IllegalArgumentException("Invalid size '${size}': expected a non-negative value.")
        }
        myData = Array<T>(size, initElement)
        mySize = size
    }

    @Frozen
    @When[local_mode_api == "on"]
    public exclave init(this @local!, size: Int64, initElement: ((Int64) -> T @local!) @local?) {
        if (size < 0) {
            throw IllegalArgumentException("Invalid size '${size}': expected a non-negative value.")
        }
        myData = Array<T>(size, initElement)
        mySize = size
    }

    // Note: a lambda in `@local?` mode cannot capture `@local!` variables; the closure can only
    // reference plain/@local? captures or pure computation.
    @Frozen
    @When[local_mode_api == "on"]
    public exclave init(this @local?, size: Int64, initElement: ((Int64) -> T @local?) @local?) {
        if (size < 0) {
            throw IllegalArgumentException("Invalid size '${size}': expected a non-negative value.")
        }
        let arr: Array<T> @local? = Array<T>(size, initElement) @local?
        myData = arr
        mySize = size
    }

    @Frozen
    private init(elements: Array<T>) {
        myData = elements.clone()
        mySize = elements.size
    }

    // Adopt freshly allocated result storage so logical size can differ from capacity.
    @Frozen
    private init(data: Array<T>, size: Int64) {
        myData = data
        mySize = size
    }

    /**
     * Initializes an ArrayList with the iterable of elements initial function.
     *
     * @param  elements transfer the element type collection.
     *
     * @since 0.18.2
     */
    @Frozen
    public init(elements: Collection<T>) {
        match (elements) {
            case arr: Array<T> => myData = arr.clone()
            case _ => myData = elements.toArray()
        }
        mySize = myData.size
    }
    @When[local_mode_api == "on"]
    @Frozen
    private exclave init(this @local!, elements: Array<T> @local!) {
        myData = elements.clone()
        mySize = elements.size
    }
    // Installs a buffer that the caller has just allocated and owns exclusively, skipping the extra
    // copy the constructor above performs for isolation. Callers must pass a buffer with no other
    // reachable alias; `clone` and the internal pipeline operations satisfy this because they build
    // the buffer on the spot.
    @Frozen
    @When[local_mode_api == "on"]
    private exclave init(this @local!, data: Array<T> @local!, size: Int64) {
        myData = data
        mySize = size
    }

    // Same contract as the `@local!` adopting constructor above, for the shared view.
    @Frozen
    @When[local_mode_api == "on"]
    internal exclave init(this @local?, data: Array<T> @local?, size: Int64) {
        myData = data
        mySize = size
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave init(this @local?, elements: Array<T> @local?) {
        myData = elements.clone()
        mySize = elements.size
    }
    // Array/ArrayList inputs are copied from their backing arrays; other collections
    // use toArray() before their elements are copied into list storage.
    @Frozen
    @When[local_mode_api == "on"]
    public exclave init(this @local!, elements: Collection<T> @local!) {
        match (elements) {
            case arr: Array<T> =>
                myData = arr.clone()
                mySize = arr.size
            case list: ArrayList<T> =>
                myData = list.myData.clone()
                mySize = list.mySize
            case _ =>
                let src: Array<T> @local! = elements.toArray()
                let buf: Array<T> @local! = Array<T>(src.size, repeat: unsafe { zeroValue2<T>() }) @local!
                var i: Int64 = 0
                while (i < src.size) {
                    buf[i] = src[i]
                    i++
                }
                myData = buf
                mySize = src.size
        }
    }
    // A `Collection` that does not implement `toArray(this @local?)` falls to the interface default
    // body, which throws `UnimplementedException`.
    @Frozen
    @When[local_mode_api == "on"]
    public exclave init(this @local?, elements: Collection<T> @local?) {
        match (elements) {
            case arr: Array<T> =>
                myData = arr.clone()
                mySize = arr.size
            case list: ArrayList<T> =>
                myData = list.myData.clone()
                mySize = list.mySize
            case _ =>
                let src: Array<T> @local? = elements.toArray()
                myData = src
                mySize = src.size
        }
    }

    /**
     * Statically generate an ArrayList with the specified Array.
     *
     * @param elements input element type array.
     *
     */
    @Frozen
    public static func of(elements: Array<T>): ArrayList<T> {
        return ArrayList(elements)
    }

    /**
     * Returns the raw data of the ArrayList.
     *
     * @since 0.23.3
     *
     */
    @Frozen
    public unsafe func getRawArray(): Array<T> {
        return this.myData
    }

    /**
     * Returns the element in this ArrayList as an Array.
     *
     * @throws IndexOutOfBoundsException if "mySize" is out of bound.
     */
    @Frozen
    public func toArray(): Array<T> {
        if (mySize == 0) {
            return Array<T>()
        }

        let newArr: Array<T> = Array<T>(mySize, repeat: unsafe { zeroValue<T>() })
        this.myData.copyTo(newArr, 0, 0, mySize)
        return newArr
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func toArray(this @local!): Array<T> @local! {
        if (mySize == 0) {
            return Array<T>()
        }

        let newArr: Array<T> @local! = Array<T>(mySize, repeat: unsafe { zeroValue2<T>() })
        this.myData.copyTo(newArr, 0, 0, mySize)
        newArr
    }

    @Frozen
    @When[local_mode_api == "on"]
    public exclave func toArray(this @local?): Array<T> @local? {
        this.myData.slice(0, mySize).clone()
    }

    /**
     * Gets the element at the specified location in this ArrayList.
     *
     * @param index indicates the index of the get interface.
     * @return the T type of value.
     *
     * @since 0.18.2
     */
    @Frozen
    public func get(index: Int64): ?T {
        if (index >= mySize || index < 0) {
            return Option<T>.None
        }
        return myData.get(index)
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func get(this @local!, index: Int64): ?T @local! {
        if (index >= mySize || index < 0) {
            return Option<T>.None
        }
        return myData.get(index)
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func get(this @local?, index: Int64): ?T @local? {
        if (index >= mySize || index < 0) {
            return Option<T>.None
        }
        myData.get(index)
    }

    @Frozen
    public prop first: ?T {
        get() {
            get(0)
        }
    }

    @Frozen
    public prop last: ?T {
        get() {
            get(mySize - 1)
        }
    }

    @When[local_mode_api == "on"]
    public prop first: ?T @local! {
        get() {
            exclave { get(0) }
        }
    }

    @When[local_mode_api == "on"]
    public prop first: ?T @local? {
        get() {
            exclave { get(0) }
        }
    }

    @When[local_mode_api == "on"]
    public prop last: ?T @local! {
        get() {
            exclave { get(mySize - 1) }
        }
    }

    @When[local_mode_api == "on"]
    public prop last: ?T @local? {
        get() {
            exclave { get(mySize - 1) }
        }
    }

    /**
     * Appends the specified element to the next index of the element at the end of the ArrayList
     *
     * @param element the type of the inserted element is T.
     *
     */
    @Frozen
    public func add(element: T): Unit {
        if (mySize == myData.size) {
            grow(mySize + 1)
        }
        myData[mySize] = element
        mySize++
        myVersion++
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func add(this @local!, element: T @local!): Unit {
        if (mySize == myData.size) {
            grow(mySize + 1)
        }
        myData[mySize] = element
        mySize++
        myVersion++
    }

    /**
     * Adds all elements in the specified collection after the end element of this ArrayList.
     *
     * @param elements import elements of the collection type and insert them one by one.
     * @throws ConcurrentModificationException if there are some system errors.
     */
    @Frozen
    public func add(all!: Collection<T>): Unit {
        let cSize: Int64 = all.size
        if (cSize <= 0) {
            return
        }

        if (mySize + cSize > myData.size) {
            grow(mySize + cSize)
        }

        match (all) {
            case arr: Array<T> => arr.copyTo(myData, 0, mySize, cSize)
            case arr: ArrayList<T> => arr.myData.copyTo(myData, 0, mySize, cSize)
            case _ =>
                let arr = all.toArray()
                arr.copyTo(myData, 0, mySize, cSize)
        }
        mySize = mySize + cSize
        myVersion++
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func add(this @local!, all!: Collection<T> @local!): Unit {
        match (all) {
            case arr: Array<T> =>
                let cSize: Int64 = arr.size
                if (cSize > 0) {
                    if (mySize + cSize > myData.size) {
                        grow(mySize + cSize)
                    }
                    arr.copyTo(myData, 0, mySize, cSize)
                    mySize = mySize + cSize
                    myVersion++
                }
            case arr: ArrayList<T> =>
                let cSize: Int64 = arr.size
                if (cSize > 0) {
                    if (mySize + cSize > myData.size) {
                        grow(mySize + cSize)
                    }
                    arr.myData.copyTo(myData, 0, mySize, cSize)
                    mySize = mySize + cSize
                    myVersion++
                }
            case _ =>
                let source: Array<T> @local! = all.toArray()
                this.add(all: source)
        }
    }

    /**
     * Inserts the specified element at the specified position in this ArrayList.
     *
     * @param index the index of the element to insert.
     * @param element the element to insert is of type T.
     * @throws IndexOutOfBoundsException if index is out of range.
     * @since 0.18.2
     */
    @Frozen
    @OverflowWrapping
    public func add(element: T, at!: Int64): Unit {
        checkRangeInsert(at)
        if (mySize == myData.size) {
            var newCapacity: Int64 = max(mySize + (mySize >> 1), mySize + 1)
            let newArr: Array<T> = Array<T>(newCapacity, repeat: unsafe { zeroValue<T>() })
            myData.copyTo(newArr, 0, 0, at)
            myData.copyTo(newArr, at, at + 1, mySize - at)
            myData = newArr
        } else {
            myData.copyTo(myData, at, at + 1, mySize - at)
        }

        myData[at] = element
        mySize++
        myVersion++
    }
    @Frozen
    @OverflowWrapping
    @When[local_mode_api == "on"]
    public exclave func add(this @local!, element: T @local!, at!: Int64): Unit {
        checkRangeInsert(at)
        if (mySize == myData.size) {
            var newCapacity: Int64 = max(mySize + (mySize >> 1), mySize + 1)
            let newArr: Array<T> @local! = Array<T>(newCapacity, repeat: unsafe { zeroValue2<T>() })
            myData.copyTo(newArr, 0, 0, at)
            myData.copyTo(newArr, at, at + 1, mySize - at)
            myData = newArr
        } else {
            myData.copyTo(myData, at, at + 1, mySize - at)
        }

        myData[at] = element
        mySize++
        myVersion++
    }

    /**
     * Inserts all of the elements in the specified Collection into this ArrayList, starting at the specified position.
     *
     * @param index the index of the element to insert.
     * @param elements the collection type element to insert.
     * @throws IndexOutOfBoundsException if index is out of bounds.
     * @since 0.18.2
     */
    @Frozen
    @OverflowWrapping
    public func add(all!: Collection<T>, at!: Int64): Unit {
        checkRangeInsert(at)
        // Capture storage before a self insertion can replace myData.
        let (cSize, source) = match (all) {
            case arr: Array<T> => (arr.size, arr)
            case arr: ArrayList<T> => (arr.size, arr.myData)
            case _ =>
                let taken = all.toArray()
                (taken.size, taken)
        }
        if (cSize <= 0) {
            return
        }

        if (mySize + cSize > myData.size) {
            var newCapacity: Int64 = max(mySize + (mySize >> 1), mySize + cSize)
            let newArray: Array<T> = Array<T>(newCapacity, repeat: unsafe { zeroValue<T>() })
            myData.copyTo(newArray, 0, 0, at)
            myData.copyTo(newArray, at, at + cSize, mySize - at)
            myData = newArray
        } else {
            myData.copyTo(myData, at, at + cSize, mySize - at)
        }

        source.copyTo(myData, 0, at, cSize)
        mySize = mySize + cSize
        myVersion++
    }

    @Frozen
    @OverflowWrapping
    @When[local_mode_api == "on"]
    public exclave func add(this @local!, all!: Collection<T> @local!, at!: Int64): Unit {
        checkRangeInsert(at)
        // Capture storage before a self insertion can replace myData.
        let (cSize, source) = match (all) {
            case arr: Array<T> => (arr.size, arr)
            case arr: ArrayList<T> => (arr.size, arr.myData)
            case _ =>
                let taken: Array<T> @local! = all.toArray()
                (taken.size, taken)
        }
        if (cSize <= 0) {
            return
        }

        if (mySize + cSize > myData.size) {
            var newCapacity: Int64 = max(mySize + (mySize >> 1), mySize + cSize)
            let newArray: Array<T> @local! = Array<T>(newCapacity, repeat: unsafe { zeroValue2<T>() })
            myData.copyTo(newArray, 0, 0, at)
            myData.copyTo(newArray, at, at + cSize, mySize - at)
            myData = newArray
        } else {
            myData.copyTo(myData, at, at + cSize, mySize - at)
        }

        source.copyTo(myData, 0, at, cSize)
        mySize = mySize + cSize
        myVersion++
    }

    /**
     * Removes an element at the specified location from this ArrayList.
     *
     * @param index remove an Index of an Element.
     * @throws IndexOutOfBoundsException if index is out of range.
     * @since 0.18.2
     */
    @Frozen
    public func remove(at!: Int64): T {
        checkRange(at)
        let len: Int64 = mySize - at - 1
        let removed = myData[at]
        myData.copyTo(myData, at + 1, at, len)
        myData[mySize - 1] = unsafe { zeroValue<T>() }
        mySize--
        myVersion++
        return removed
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func remove(this @local!, at!: Int64): T @local! {
        checkRange(at)
        let len: Int64 = mySize - at - 1
        let removed = myData[at]
        myData.copyTo(myData, at + 1, at, len)
        myData[mySize - 1] = unsafe { zeroValue2<T>() }
        mySize--
        myVersion++
        removed
    }

    /**
     * Removes multiple elements at the specified location from this ArrayList.
     *
     * @param range indexs of element to remove
     *
     * @throws IllegalArgumentException if range.step is not equal to 1.
     * @throws IndexOutOfBoundsException if range.start or range.end is less than zero, or range.end is greater than mySize.
     *
     * @since 0.31.3
     */
    @Frozen
    public func remove(range: Range<Int64>): Unit {
        if (range.step != 1) {
            throw IllegalArgumentException("Invalid step value '${range.step}': step must be 1.")
        }

        var start: Int64 = range.start
        var end: Int64 = range.end
        if (range.isClosed) {
            end = end + 1
        }

        // If end is omitted, end = size of this ArrayList.
        if (!range.hasEnd) {
            end = this.mySize
        }
        // If start is omitted, start = 0.
        if (!range.hasStart) {
            start = 0
        }
        // If start >= end, do nothing.
        if (start >= end) {
            return
        }
        if (start < 0 || end < 0 || end > this.mySize) {
            throw IndexOutOfBoundsException("Invalid range: start '${start}', end '${end}', size '${this.size}'.")
        }

        let moveLen = this.mySize - end
        let removeLen = end - start
        this.myData.copyTo(this.myData, end, start, moveLen)
        for (i in 0..removeLen) {
            this.myData[mySize - i - 1] = unsafe { zeroValue<T>() }
        }
        mySize = mySize - removeLen
        myVersion++
    }

    @Frozen
    @When[local_mode_api == "on"]
    public exclave func remove(this @local!, range: Range<Int64>): Unit {
        if (range.step != 1) {
            throw IllegalArgumentException("the value of the step should be r'1'")
        }

        var start: Int64 = range.start
        var end: Int64 = range.end
        if (range.isClosed) {
            end = end + 1
        }

        // If end is omitted, end = size of this ArrayList.
        if (!range.hasEnd) {
            end = this.mySize
        }
        // If start is omitted, start = 0.
        if (!range.hasStart) {
            start = 0
        }
        // If start >= end, do nothing.
        if (start >= end) {
            return
        }
        if (start < 0 || end < 0 || end > this.mySize) {
            throw IndexOutOfBoundsException(
                "The size of ArrayList is ${this.size}, but the start is ${start} and the end is ${end}.")
        }

        let moveLen = this.mySize - end
        let removeLen = end - start
        this.myData.copyTo(this.myData, end, start, moveLen)
        for (i in 0..removeLen) {
            this.myData[mySize - i - 1] = unsafe { zeroValue2<T>() }
        }
        mySize = mySize - removeLen
        myVersion++
    }

    /**
     * Removes all of the elements of this ArrayList that satisfy the given predicate.
     *
     * @param predicate transfer the condition for determining the deletion.
     *
     * @since 0.18.2
     */
    @Frozen
    public func removeIf(predicate: (T) -> Bool): Unit {
        var i: Int64 = 0
        let lockVersion = myVersion
        for (j in 0..mySize) {
            var item = myData[j]
            let needDelete = predicate(item)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }

            if (!needDelete) {
                if (i != j) {
                    myData[i] = item
                }
                i++
            }
        }

        if (i < mySize) {
            for (j in i..mySize) {
                myData[j] = unsafe { zeroValue<T>() }
            }
        }
        mySize = i
        myVersion++
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func removeIf(this @local!, predicate: ((T @local!) -> Bool) @local?): Unit {
        var i: Int64 = 0
        let lockVersion = myVersion
        for (j in 0..mySize) {
            let itemLocal = myData[j]
            let needDelete = predicate(itemLocal)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }

            if (!needDelete) {
                if (i != j) {
                    myData[i] = itemLocal
                }
                i++
            }
        }

        if (i < mySize) {
            for (j in i..mySize) {
                myData[j] = unsafe { zeroValue2<T>() }
            }
        }
        mySize = i
        myVersion++
    }

    /**
     * Removes all of the elements from this ArrayList.
     *
     * @since 0.18.2
     *
     */
    @Frozen
    public func clear(): Unit {
        if (mySize > 0) {
            let zero: T = unsafe { zeroValue<T>() }
            /* Back-to-front traversal can reduce boundary checks and improve performance */
            for (i in mySize - 1..=0 : -1) {
                myData[i] = zero
            }
            mySize = 0
        }
        myVersion++
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func clear(this @local!): Unit {
        if (mySize > 0) {
            let zero: T @local! = unsafe { zeroValue2<T>() }
            /* Back-to-front traversal can reduce boundary checks and improve performance */
            for (i in mySize - 1..=0 : -1) {
                myData[i] = zero
            }
            mySize = 0
        }
        myVersion++
    }

    /**
     * Extracts elements at the specified interval into a new local ArrayList.
     * This overload accepts a local receiver; step(count) retains its ordinary receiver and return type.
     *
     * @param count the selected interval.
     * @return a new local ArrayList containing the selected elements.
     * @throws IllegalArgumentException if count is not positive.
     */
    @When[local_mode_api == "on"]
    public exclave func step(this @local!, count: Int64): ArrayList<T> @local! {
        if (count <= 0) {
            throw IllegalArgumentException("Step count must be greater than 0!")
        }

        if (mySize <= 0) {
            return ArrayList<T>()
        }

        let newSize: Int64 = (mySize - 1) / count + 1
        var newData: Array<T> @local! = Array<T>(newSize, repeat: unsafe { zeroValue2<T>() })
        let oldLastIndex: Int64 = (newSize - 1) * count
        var j: Int64 = newSize - 1
        for (i in oldLastIndex..=0 : -count) {
            newData[j] = myData[i]
            j--
        }
        ArrayList<T>(newData, newSize)
    }

    /**
     * @description Extracts elements from the ArrayList at the specified interval and returns a new ArrayList.
     *
     * @param count the selected interval.
     * @returns a new ArrayList containing all elements extracted from the source ArrayList at intervals.
     * @throws IllegalArgumentException, if count < 0.
     */
    @When[env != "ohos"]
    public func step(count: Int64): ArrayList<T> {
        if (count <= 0) {
            throw IllegalArgumentException("Invalid step count '${count}': expected a positive value.")
        }

        if (mySize <= 0) {
            return ArrayList<T>()
        }

        let newSize: Int64 = (mySize + count - 1) / count
        var newData: Array<T> = Array<T>(newSize, repeat: unsafe { zeroValue<T>() })
        let oldLastIndex: Int64 = (newSize - 1) * count
        var j: Int64 = newSize - 1
        for (i in oldLastIndex..=0 : -count) {
            newData[j] = myData[i]
            j--
        }
        return ArrayList<T>(newData)
    }

    /**
     * @description Extracts a specific number of elements from the array and returns a new array.
     * 
     * @param the number of elements to take.
     * @returns a new ArrayList with the specified number of elements taken.
     * @throws IllegalArgumentException, if count < 0.
     */
    @When[env != "ohos"]
    public func take(count: Int64): ArrayList<T> {
        if (count == 0) {
            return ArrayList<T>()
        }

        if (count < 0) {
            throw IllegalArgumentException("Invalid take count '${count}': expected a non-negative value.")
        }
        let newSize = min(count, mySize)

        var newData: Array<T> = Array<T>(newSize, repeat: unsafe { zeroValue<T>() })
        myData.copyTo(newData, 0, 0, newSize)
        return ArrayList<T>(newData)
    }
    @When[local_mode_api == "on"]
    public exclave func take(this @local!, count: Int64): ArrayList<T> @local! {
        if (count == 0) {
            return ArrayList<T>()
        }

        if (count < 0) {
            throw IllegalArgumentException("take count must be greater than 0!")
        }
        let newSize = min(count, mySize)

        var newData: Array<T> @local! = Array<T>(newSize, repeat: unsafe { zeroValue2<T>() })
        myData.copyTo(newData, 0, 0, newSize)
        ArrayList<T>(newData, newSize)
    }

    /**
     * @description Skips a specific number of elements and returns a new ArrayList.
     * 
     * @param count the number of elements to skip.
     * @returns a new ArrayList with the specified number of elements skipped.
     * @throws IllegalArgumentException, if count < 0.
     */
    @When[env != "ohos"]
    public func skip(count: Int64): ArrayList<T> {
        if (count < 0) {
            throw IllegalArgumentException("Invalid skip count '${count}': expected a non-negative value.")
        }
        if (count == 0) {
            var newData: Array<T> = myData.clone()
            return ArrayList<T>(newData)
        }
        if (mySize - count <= 0) {
            return ArrayList<T>()
        }

        var newData: Array<T> = Array<T>(mySize - count, repeat: unsafe { zeroValue<T>() })
        myData.copyTo(newData, count, 0, mySize - count)
        return ArrayList<T>(newData)
    }
    @When[local_mode_api == "on"]
    public exclave func skip(this @local!, count: Int64): ArrayList<T> @local! {
        if (count < 0) {
            throw IllegalArgumentException("skip count must be greater than 0!")
        }
        if (count == 0) {
            var newData: Array<T> @local! = myData.clone(0..mySize)
            return ArrayList<T>(newData, mySize)
        }
        if (mySize - count <= 0) {
            return ArrayList<T>()
        }

        var newData: Array<T> @local! = Array<T>(mySize - count, repeat: unsafe { zeroValue2<T>() })
        myData.copyTo(newData, count, 0, mySize - count)
        ArrayList<T>(newData, mySize - count)
    }

    /**
     * @description Returns a new ArrayList<T> containing elements that satisfy the filtering condition.
     * 
     * @param predicate the given condition.
     * @returns a new collection containing elements that satisfy the filtering condition.
     */
    @When[env != "ohos"]
    public func filter(predicate: (T) -> Bool): ArrayList<T> {
        if (mySize == 0) {
            return ArrayList<T>()
        }
        var newData: Array<T> = Array<T>(mySize, repeat: unsafe { zeroValue<T>() })
        var j = 0;
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let item = myData[i]
            let keep = predicate(item)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }
            if (keep) {
                newData[j] = item
                j++
            }
        }
        return ArrayList<T>(newData.slice(0, j))
    }
    @When[local_mode_api == "on"]
    public exclave func filter(this @local!, predicate: ((T @local?) -> Bool) @local?): ArrayList<T> @local! {
        if (mySize == 0) {
            return ArrayList<T>()
        }
        var newData: Array<T> @local! = Array<T>(mySize, repeat: unsafe { zeroValue2<T>() })
        var j = 0;
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let item = myData[i]
            let keep = predicate(item)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }
            if (keep) {
                newData[j] = item
                j++
            }
        }
        ArrayList<T>(newData.slice(0, j))
    }

    /**
     * @description Performs mapping on this ArrayList and returns a new ArrayList.
     * 
     * @param transform the given mapping function.
     * @returns a new ArrayList.
     * @throws ConcurrentModificationException if the transform makes a structural modification to this ArrayList during the iteration.
     */
    @When[env != "ohos"]
    public func map<R>(transform: (T) -> R): ArrayList<R> {
        if (mySize == 0) {
            return ArrayList<R>()
        }
        var newData: Array<R> = Array<R>(mySize, repeat: unsafe { zeroValue<R>() })
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in mySize - 1..=0 : -1) {
            let item = myData[i]
            let mapped = transform(item)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The transform cannot contain a modify operation.")
            }
            newData[i] = mapped
        }
        return ArrayList<R>(newData)
    }
    @When[local_mode_api == "on"]
    public exclave func map<R>(this @local!, transform: ((T @local!) -> R @local!) @local?): ArrayList<R> @local! {
        if (mySize == 0) {
            return ArrayList<R>()
        }

        // Snapshot the length: `transform` can reach this list through an element and grow it, and
        // the adopting constructor trusts the size it is handed. Passing a post-callback `mySize`
        // would build a list whose size exceeds its buffer. The myVersion guard below makes any
        // such reach-through (grow or shrink) throw instead.
        let srcSize: Int64 = mySize
        var newData: Array<R> @local! = Array<R>(srcSize, repeat: unsafe { zeroValue2<R>() })
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in srcSize - 1..=0 : -1) {
            newData[i] = transform(myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The transform cannot contain a modify operation.")
            }
        }
        ArrayList<R>(newData, srcSize)
    }

    /**
     * @description Performs filtering and mapping operations simultaneously, returning a new ArrayList.
     * 
     * @param transform the given mapping function.
     * @returns a new ArrayList after filtering and mapping.
     * @throws ConcurrentModificationException if the transform makes a structural modification to this ArrayList during the iteration.
     */
    @When[env != "ohos"]
    public func flatMap<R>(transform: (T) -> ArrayList<R>): ArrayList<R> {
        var newList: ArrayList<R> = ArrayList<R>()
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let tempData = transform(myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The transform cannot contain a modify operation.")
            }
            newList.add(all: tempData)
        }
        return newList
    }
    @When[local_mode_api == "on"]
    public exclave func flatMap<R>(this @local!, transform: ((T @local!) -> ArrayList<R> @local!) @local?): ArrayList<R> @local! {
        // Amortised linear: grow the buffer geometrically and only copy the
        // newly appended run. The previous version allocated `Array<R>(oldLen + sz)`
        // and re-copied every element already produced on each iteration, which is
        // O(n^2) element copies plus O(n) whole-buffer allocations; at n=8000 it
        // aborted with IndexOutOfBoundsException ("SrcStart is greater than or equal
        // to the size of this array") at roughly 53 MB peak RSS.
        var newData: Array<R> @local! = Array<R>(0, repeat: unsafe { zeroValue2<R>() })
        var used: Int64 = 0
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            var tempData = transform(myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The transform cannot contain a modify operation.")
            }
            let sz: Int64 = tempData.size
            if (sz <= 0) {
                continue
            }
            let need: Int64 = used + sz
            if (need > newData.size) {
                // Geometric growth, always enough for this append; start from sz
                // when the buffer is still empty.
                var cap: Int64 = if (newData.size == 0) { sz } else { newData.size }
                while (cap < need) {
                    cap = cap + (cap >> 1) + 1
                }
                let grown: Array<R> @local! = Array<R>(cap, repeat: unsafe { zeroValue2<R>() })
                if (used > 0) {
                    newData.copyTo(grown, 0, 0, used)
                }
                newData = grown
            }
            // Copy only this append; the prefix already written stays in place.
            tempData.myData.copyTo(newData, 0, used, sz)
            used = need
        }
        if (used == 0) {
            return ArrayList<R>() @local!
        }
        // Trim back to the logical length so the caller never observes the spare
        // capacity left over from geometric growth. When the buffer already fits
        // exactly it is adopted as-is instead of being copied once more.
        if (used == newData.size) {
            return ArrayList<R>(newData, used)
        }
        let exact: Array<R> @local! = Array<R>(used, repeat: unsafe { zeroValue2<R>() })
        newData.copyTo(exact, 0, 0, used)
        ArrayList<R>(exact, used)
    }

    /**
     * @description Applies a transformation closure (transform) to each element in the ArrayList, where the closure returns a new ArrayList
                    then "flattens" and concatenates all returned ArrayList into a single result ArrayList.
     * 
     * @param transform the given mapping function.
     * @returns the new ArrayList after being "mapped" and "flattened".
     * @throws ConcurrentModificationException if the transform makes a structural modification to this ArrayList during the iteration.
     */
    @When[env != "ohos"]
    public func filterMap<R>(transform: (T) -> ?R): ArrayList<R> {
        if (mySize == 0) {
            return ArrayList<R>()
        }
        var newData: Array<R> = Array<R>(mySize, repeat: unsafe { zeroValue<R>() })
        var j = 0;
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let item = myData[i]
            let mapped = transform(item)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The transform cannot contain a modify operation.")
            }
            match (mapped) {
                case Some(v) =>
                    newData[j] = v
                    j++
                case None => ()
            }
        }
        return ArrayList<R>(newData.slice(0, j))
    }
    @When[local_mode_api == "on"]
    public exclave func filterMap<R>(this @local!, transform: ((T @local!) -> Option<R> @local!) @local?): ArrayList<R> @local! {
        if (mySize == 0) {
            return ArrayList<R>()
        }
        var newData: Array<R> @local! = Array<R>(mySize, repeat: unsafe { zeroValue2<R>() })
        var j = 0;
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let mapped = transform(myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The transform cannot contain a modify operation.")
            }
            match (mapped) {
                case Some(v) =>
                    newData[j] = v
                    j++
                case None => ()
            }
        }
        ArrayList<R>(newData.slice(0, j))
    }

    /**
     * @description Returns a new ArrayList with the given new element inserted between every two elements.
     * 
     * @param separator the given element.
     * @returns a new ArrayList.
     * @throws ConcurrentModificationException if the action makes a structural modification to this ArrayList during the iteration.
     */
    @When[env != "ohos"]
    public func intersperse(separator: T): ArrayList<T> {
        if (mySize < 2) {
            var newData: Array<T> = myData.clone()
            return ArrayList<T>(newData)
        }
        let newSize: Int64 = 2 * mySize - 1
        var newData: Array<T> = Array<T>(newSize, repeat: unsafe { zeroValue<T>() })
        for (i in 0..mySize - 1) {
            newData[2 * i] = myData[i]
            newData[2 * i + 1] = separator
        }
        newData[newSize - 1] = myData[mySize - 1]
        return ArrayList<T>(newData)
    }
    @When[local_mode_api == "on"]
    public exclave func intersperse(this @local!, separator: T @local!): ArrayList<T> @local! {
        if (mySize < 2) {
            var newData: Array<T> @local! = myData.clone(0..mySize)
            return ArrayList<T>(newData, mySize)
        }
        let newSize: Int64 = 2 * mySize - 1
        var newData: Array<T> @local! = Array<T>(newSize, repeat: unsafe { zeroValue2<T>() })
        for (i in 0..mySize - 1) {
            newData[2 * i] = myData[i]
            newData[2 * i + 1] = separator
        }
        newData[newSize - 1] = myData[mySize - 1]
        ArrayList<T>(newData, newSize)
    }

    /**
     * @description Iterates over all elements and performs the given operation.
     * 
     * @param action the given operation function.
     */
    @When[env != "ohos"]
    public func forEach(action: (T) -> Unit): Unit {
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            action(myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The action cannot contain a modify operation.")
            }
        }
    }
    /**
     * @description Determine whether all elements in the ArrayList satisfy the condition.
     * 
     * @param predicate the given condition.
     * @returns true if all elements in the ArrayList satisfy the condition, otherwise returns false.
     */
    @When[env != "ohos"]
    public func all(predicate: (T) -> Bool): Bool {
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let item = myData[i]
            let ok = predicate(item)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }
            if (!ok) {
                return false
            }
        }
        return true
    }
    @When[local_mode_api == "on"]
    public func all(this @local?, predicate: ((T @local?) -> Bool) @local?): Bool {
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let ok = predicate(myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }
            if (!ok) {
                return false
            }
        }
        true
    }

    /**
     * @description Determine whether there is any element in the ArrayList that satisfies the condition.
     * 
     * @param predicate the given condition.
     * @returns Whether there is any element that satisfies the condition.
     */
    @When[env != "ohos"]
    public func any(predicate: (T) -> Bool): Bool {
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let item = myData[i]
            let hit = predicate(item)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }
            if (hit) {
                return true
            }
        }
        return false
    }
    @When[local_mode_api == "on"]
    public func any(this @local?, predicate: ((T @local?) -> Bool) @local?): Bool {
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let hit = predicate(myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }
            if (hit) {
                return true
            }
        }
        false
    }

    /**
     * @description Determine whether all elements in the ArrayList do not satisfy the condition.
     * 
     * @param predicate the given condition.
     * @returns Whether all elements in the current ArrayList do not satisfy the condition.
     */
    @When[env != "ohos"]
    public func none(predicate: (T) -> Bool): Bool {
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let item = myData[i]
            let hit = predicate(item)
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }
            if (hit) {
                return false
            }
        }
        return true
    }
    @When[local_mode_api == "on"]
    public func none(this @local?, predicate: ((T @local?) -> Bool) @local?): Bool {
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            let hit = predicate(myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The predicate cannot contain a modify operation.")
            }
            if (hit) {
                return false
            }
        }
        true
    }

    /**
     * @description Computes from left to right using the specified initial value.
     * 
     * @param initial the given initial value of type R.
     * @param operation the given computation function.
     * @returns the final computed value.
     * @throws ConcurrentModificationException if the operation makes a structural modification to this ArrayList during the iteration.
     */
    @When[env != "ohos"]
    public func fold<R>(initial: R, operation: (R, T) -> R): R {
        var result: R = initial
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            result = operation(result, myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The operation cannot contain a modify operation.")
            }
        }
        return result
    }
    @When[local_mode_api == "on"]
    public exclave func fold<R>(this @local!, initial: R @local!, operation: ((R @local!, T @local!) -> R @local!) @local?): R @local! {
        var result: R @local! = initial
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 0..mySize) {
            result = operation(result, myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The operation cannot contain a modify operation.")
            }
        }
        result
    }

    /**
     * @description Compute from left to right using the first element as the initial value.
     * 
     * @param operation the given computation function.
     * @returns the final computed value.
     * @throws ConcurrentModificationException if the operation makes a structural modification to this ArrayList during the iteration.
     */
    @When[env != "ohos"]
    public func reduce(operation: (T, T) -> T): Option<T> {
        if (mySize == 0) {
            return None<T>
        }
        var result: T = myData[0]
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 1..mySize) {
            result = operation(result, myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The operation cannot contain a modify operation.")
            }
        }
        return result
    }
    @When[local_mode_api == "on"]
    public exclave func reduce(this @local!, operation: ((T @local!, T @local!) -> T @local!) @local?): Option<T> @local! {
        if (mySize == 0) {
            return None<T>
        }
        var result: T @local! = myData[0]
        let lockVersion = myVersion // Snapshot of myVersion: must be taken before the loop so each callback is checked against the version at iteration start; declaring it inside the loop would defeat the fail-fast guard.
        for (i in 1..mySize) {
            result = operation(result, myData[i])
            if (myVersion != lockVersion) {
                throw ConcurrentModificationException("The operation cannot contain a modify operation.")
            }
        }
        Some<T>(result)
    }

    /**
     * Reserves capacity for at least additional more elements to be inserted in this ArrayList.
     *
     * @param additional ensure that there is sufficient capacity. additional indicates the quantity to be added.
     *
     * @since 0.18.2
     */
    @Frozen
    public func reserve(additional: Int64): Unit {
        if (myData.size - mySize >= additional) {
            return
        }

        grow(mySize + additional)
        myVersion++
    }

    /**
     * Incoming Sort by Condition.
     *
     * @param comparator transfer the condition to be judged.
     * @param stable Whether to use stable sorting.
     *
     * @since 0.27.3
     */
    @Frozen
    @Deprecated[message: "Use global function `public func sort<T>(data: ArrayList<T>, by!: (T, T) -> Ordering, stable!: Bool = false, descending!: Bool = false): Unit` in std.sort instead."]
    public func sortBy(stable!: Bool, comparator!: (T, T) -> Ordering): Unit {
        let snapshot = this.toArray()
        let lockVersion = myVersion
        if (stable) {
            stableSort(snapshot, comparator)
        } else {
            unstableSort(snapshot, comparator)
        }
        if (myVersion != lockVersion) {
            throw ConcurrentModificationException("The comparator cannot contain a modify operation.")
        }
        snapshot.copyTo(this.myData, 0, 0, snapshot.size)
        myVersion++
    }

    /**
     * Incoming Sort by Condition.
     *
     * @param comparator transfer the condition to be judged.
     *
     * @since 0.27.3
     */
    @Frozen
    @Deprecated[message: "Use global function `public func sort<T>(data: ArrayList<T>, by!: (T, T) -> Ordering, stable!: Bool = false, descending!: Bool = false): Unit` in std.sort instead."]
    public func sortBy(comparator!: (T, T) -> Ordering): Unit {
        let snapshot = this.toArray()
        let lockVersion = myVersion
        unstableSort(snapshot, comparator)
        if (myVersion != lockVersion) {
            throw ConcurrentModificationException("The comparator cannot contain a modify operation.")
        }
        snapshot.copyTo(this.myData, 0, 0, snapshot.size)
        myVersion++
    }

    /**
     * Reverses the order of the elements in this ArrayList.
     *
     * @since 0.18.2
     *
     */
    @Frozen
    public func reverse(): Unit {
        var i: Int64 = 0
        var j: Int64 = mySize - 1
        while (i < j) {
            let tempJ: T = myData[j]
            myData[j] = myData[i]
            myData[i] = tempJ
            i++
            j--
        }
        myVersion++
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func reverse(this @local!): Unit {
        var i: Int64 = 0
        var j: Int64 = mySize - 1
        while (i < j) {
            let tempJ: T @local! = myData[j]
            myData[j] = myData[i]
            myData[i] = tempJ
            i++
            j--
        }
        myVersion++
    }

    /**
     * Operator overload slice.
     *
     * @param range transfer the range for the slice.
     *
     * @throws IllegalArgumentException if the step of range is not 1.
     * @throws IndexOutOfBoundsException if range is invalid.
     * @since 0.18.2
     *
     */
    @Frozen
    public operator func [](range: Range<Int64>): ArrayList<T> {
        return this.slice(range)
    }

    /**
     * The input parameter range is used as the index and the ArrayList corresponding to the index is returned.
     *
     * @param range transfer the range for the slice.
     *
     * @throws IllegalArgumentException if the step of range is not 1.
     * @throws IndexOutOfBoundsException if range is invalid.
     * @since 0.18.2
     */
    @Frozen
    public func slice(range: Range<Int64>): ArrayList<T> {
        return ArrayList<T>(rangeSlice(this.myData, range, this.size))
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func slice(this @local!, range: Range<Int64>): ArrayList<T> @local! {
        ArrayList<T>(rangeSlice(this.myData, range, this.size))
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func slice(this @local?, range: Range<Int64>): ArrayList<T> @local? {
        ArrayList<T>(rangeSlice(this.myData, range, this.size))
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave operator func [](this @local!, range: Range<Int64>): ArrayList<T> @local! {
        ArrayList<T>(rangeSlice(this.myData, range, this.size))
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave operator func [](this @local?, range: Range<Int64>): ArrayList<T> @local? {
        this.slice(range)
    }

    /**
     * @throws IllegalArgumentException if the step of range is not 1.
     * @throws IndexOutOfBoundsException if range is invalid.
     */
    @Frozen
    private func rangeSlice(arr: Array<T>, range: Range<Int64>, size: Int64): Array<T> {
        if (range.step != 1) {
            throw IllegalArgumentException("Invalid step '${range.step}': step must be 1.")
        }

        let start = if (range.hasStart) {
            range.start
        } else {
            0
        }

        if (start > size) {
            throw IndexOutOfBoundsException("Range start '${start}' is greater than size '${size}'.")
        } else if (range.start < 0) {
            throw IndexOutOfBoundsException("Range start '${start}' is less than 0.")
        }

        let end: Int64

        if (range.hasEnd) {
            if (range.isClosed) {
                if (range.end >= size) {
                    throw IndexOutOfBoundsException("Closed range end '${range.end}' is greater than or equal to size '${size}'.")
                }
                end = range.end + 1
            } else {
                if (range.end > size) {
                    throw IndexOutOfBoundsException("Open range end '${range.end}' is greater than size '${size}'.")
                }
                end = range.end
            }
        } else {
            end = size
        }

        if (start > end) {
            throw IndexOutOfBoundsException("Range start '${start}' is greater than end '${end}'.")
        }

        return arr[start..end]
    }

@When[local_mode_api == "on"]
    @Frozen
    private exclave func rangeSlice(this @local!, arr: Array<T> @local!, range: Range<Int64>, size: Int64): Array<T> @local! {
        let (start, end) = validatedListSliceBounds(range, size)
        arr[start..end]
    }

@When[local_mode_api == "on"]
    @Frozen
    private exclave func rangeSlice(this @local?, arr: Array<T> @local?, range: Range<Int64>, size: Int64): Array<T> @local? {
        let (start, end) = validatedListSliceBounds(range, size)
        arr[start..end]
    }

    /**
     * Clone a new ArrayList.
     *
     * @return new ArrayList
     *
     * @since 0.18.2
     */
    @Frozen
    public func clone(): ArrayList<T> {
        return ArrayList<T>(this)
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func clone(this @local!): ArrayList<T> @local! {
        // `myData.clone()` already produced a buffer exclusive to this call, so install it directly.
        // Passing it to the `Array` constructor would copy it a second time, doubling the peak
        // footprint of the clone (measured: 55020 KiB vs 39392 KiB for 2000000 Int64 elements).
        let newData: Array<T> @local! = myData.clone()
        ArrayList<T>(newData, mySize)
    }

    /**
     * Operator overload get.
     * An exception is reported when no index exists.
     *
     * @param index indicates the index of the get interface.
     * @return the T type of value.
     * @throws IndexOutOfBoundsException if index is out of range.
     * @since 0.18.2
     */
    @Frozen
    public operator func [](index: Int64): T {
        checkRange(index)
        return this.myData[index]
    }
    @Frozen
    @OverflowWrapping
    @When[local_mode_api == "on"]
    public exclave operator func [](this @local!, index: Int64): T @local! {
        checkRange(index)
        return this.myData[index]
    }
    @Frozen
    @OverflowWrapping
    @When[local_mode_api == "on"]
    public exclave operator func [](this @local?, index: Int64): T @local? {
        checkRange(index)
        myData[index]
    }

    /**
     * Operator overload set.
     * An exception is reported when no index exists.
     *
     * @param index Index value to be set.
     * @param value the T type of element.
     *
     * @since 0.18.2
     */
    @Frozen
    public operator func [](index: Int64, value!: T): Unit {
        if (index >= mySize || index < 0) {
            throw IndexOutOfBoundsException(
                "Invalid index '${index}': expected 0 to '${mySize}'.")
        }
        unsafe { myData.setUnchecked(index, value) }
    }
    @Frozen
    @OverflowWrapping
    @When[local_mode_api == "on"]
    public exclave operator func [](this @local!, index: Int64, value!: T @local!): Unit {
        if (index >= mySize || index < 0) {
            throw IndexOutOfBoundsException(
                "Invalid index '${index}': expected 0 to '${mySize}'.")
        }
        unsafe { myData.setUnchecked(index, value) }
    }

    /**
     * Returns an iterator over the elements in this ArrayList in proper Collection.
     *
     * @return Iterator<T>.
     *
     * @since 0.18.2
     */
    @Frozen
    public func iterator(): Iterator<T> {
        return ArrayListIterator<T>(this)
    }
    @Frozen
    @When[local_mode_api == "on"]
    public exclave func iterator(this @local!): Iterator<T> @local! {
        ArrayListIterator<T>(this) @local!
    }

    @Frozen
    @When[local_mode_api == "on"]
    public exclave func iterator(this @local?): Iterator<T> @local? {
        ArrayListIterator<T>(this) @local?
    }

    /**
     * Check whether the size is empty. If yes, true is returned. Otherwise, false is returned.
     *
     * @return If this size is empty, true is returned. Otherwise, false is returned.
     *
     * @since 0.18.2
     */
    @Frozen
    public func isEmpty(): Bool {
        return mySize == 0
    }
    @Frozen
    @When[local_mode_api == "on"]
    public func isEmpty(this @local?): Bool {
        return mySize == 0
    }

    /**
     * Returns the number of elements in this ArrayList.
     *
     * @return the size.
     *
     * @since 0.18.2
     */
    @Frozen
    public prop size: Int64 {
        get() {
            return mySize
        }
    }
    @When[local_mode_api == "on"]
    public prop size: Int64 @local? {
        get() {
            return mySize
        }
    }

    /*
     * Check whether the size range is as expected.
     *
     * @param index pass in the index to be checked.
     *
     * @throws IndexOutOfBoundsException if index is less than zero or index is greater than or equal to Array size.
     *
     * @since 0.18.2
     */
    @Frozen
    private func checkRange(index: Int64): Unit {
        if (index >= mySize || index < 0) {
            throw IndexOutOfBoundsException("Invalid index '${index}': size is '${mySize}'.")
        }
    }

    @Frozen
@When[local_mode_api == "on"]
    private func checkRange(this @local!, index: Int64): Unit {
        checkIndexInRange(index, mySize)
    }

    @Frozen
@When[local_mode_api == "on"]
    private func checkRange(this @local?, index: Int64): Unit {
        if (index >= mySize || index < 0) {
            throw IndexOutOfBoundsException("Invalid index '${index}': size is '${mySize}'.")
        }
    }

    /*
     * Check whether the size range is as expected.
     *
     * @param index pass in the index to be checked.
     *
     * @throws IndexOutOfBoundsException if index is less than zero or index is greater than Array size.
     *
     * @since 0.18.2
     */
    @Frozen
    private func checkRangeInsert(index: Int64): Unit {
        if (index > mySize || index < 0) {
            throw IndexOutOfBoundsException("Invalid index '${index}': expected 0 to '${mySize}'.")
        }
    }

    @Frozen
@When[local_mode_api == "on"]
    private func checkRangeInsert(this @local!, index: Int64): Unit {
        checkIndexInInsertRange(index, mySize)
    }

    @Frozen
@When[local_mode_api == "on"]
    private func checkRangeInsert(this @local?, index: Int64): Unit {
        if (index > mySize || index < 0) {
            throw IndexOutOfBoundsException("Invalid index '${index}': expected 0 to '${mySize}'.")
        }
    }

    /*
     * grow capacity.
     *
     * @param minCapacity - minCapacity of Int64.
     *
     * @since 0.18.2
     */
    @Frozen
    private func grow(minCapacity: Int64, startIndex!: Int64 = 0): Unit {
        let oldCapacity: Int64 = myData.size
        var newCapacity: Int64 = oldCapacity + (oldCapacity >> 1)
        if (newCapacity < minCapacity) {
            newCapacity = minCapacity
        }
        let newArr: Array<T> = Array<T>(newCapacity, repeat: unsafe { zeroValue<T>() })
        myData.copyTo(newArr, 0, startIndex, mySize)
        myData = newArr
    }
    @When[local_mode_api == "on"]
    @Frozen
    private exclave func grow(this @local!, minCapacity: Int64, startIndex!: Int64 = 0): Unit {
        let oldCapacity: Int64 = myData.size
        var newCapacity: Int64 = oldCapacity + (oldCapacity >> 1)
        if (newCapacity < minCapacity) {
            newCapacity = minCapacity
        }
        let newArr: Array<T> @local! = Array<T>(newCapacity, repeat: unsafe { zeroValue2<T>() })
        myData.copyTo(newArr, 0, startIndex, mySize)
        myData = newArr
    }

    protected func updateVersion(): Unit {
        myVersion++
    }

    @When[local_mode_api == "on"]
    protected func updateVersion(this @local!): Unit {
        myVersion++
    }
}

/**
 * The `ArrayList` conforms `Equatable` interface where `T` is `Equatable`
 *
 * @since 0.18.2
 */
extend<T> ArrayList<T> <: Equatable<ArrayList<T>> where T <: Equatable<T> {
    /** overloaded determination == method. */
    @Frozen
    public operator func ==(other: ArrayList<T>): Bool {
        if (this.size != other.size) {
            return false
        }
        /* Back-to-front traversal can reduce boundary checks and improve performance */
        for (i in this.size - 1..=0 : -1) {
            if (unsafe { this.myData.getUnchecked(i) != other.myData.getUnchecked(i) }) {
                return false
            }
        }
        return true
    }

    /** overloaded determination != method. */
    @Frozen
    public operator func !=(other: ArrayList<T>): Bool {
        return !(this == other)
    }

    @Frozen
    @When[local_mode_api == "on"]
    public operator func ==(this @local?, other: ArrayList<T> @local?): Bool {
        if (this.size != other.size) {
            return false
        }
        var i: Int64 = 0
        while (i < this.size) {
            if (unsafe { this.myData.getUnchecked(i) != other.myData.getUnchecked(i) }) {
                return false
            }
            i++
        }
        return true
    }

    @Frozen
    @When[local_mode_api == "on"]
    public operator func !=(this @local?, other: ArrayList<T> @local?): Bool {
        !(this == other)
    }

    @Frozen
    public func contains(element: T): Bool {
        if (this.size == 0) {
            return false
        }

        for (i in this) {
            if (i == element) {
                return true
            }
        }

        return false
    }
}

extend<T> ArrayList<T> where T <: Comparable<T> {
    /**
     * Sort data in ascending order.
     *
     * @param stable Whether to use stable sorting
     *
     * @since 0.27.3
     */
    @Frozen
    @Deprecated[message: "Use global function `public func sort<T>(data: ArrayList<T>, stable!: Bool = false, descending!: Bool = false): Unit where T <: Comparable<T>` in std.sort instead."]
    public func sort(stable!: Bool): Unit {
        this.sortBy(stable: stable) {lhs: T, rhs: T => lhs.compare(rhs)}
    }

    @Frozen
    @Deprecated[message: "Use global function `public func sort<T>(data: ArrayList<T>, stable!: Bool = false, descending!: Bool = false): Unit where T <: Comparable<T>` in std.sort instead."]
    public func sort(): Unit {
        this.sortBy() {lhs: T, rhs: T => lhs.compare(rhs)}
    }

    /**
     * Sort data in descending order.
     *
     * @param stable Whether to use stable sorting
     *
     * @since 0.27.3
     */
    @Frozen
    @Deprecated[message: "Use global function `public func sort<T>(data: ArrayList<T>, stable!: Bool = false, descending!: Bool = false): Unit where T <: Comparable<T>` in std.sort instead."]
    public func sortDescending(stable!: Bool): Unit {
        this.sortBy(stable: stable) {lhs: T, rhs: T => rhs.compare(lhs)}
    }

    @Frozen
    @Deprecated[message: "Use global function `public func sort<T>(data: ArrayList<T>, stable!: Bool = false, descending!: Bool = false): Unit where T <: Comparable<T>` in std.sort instead."]
    public func sortDescending(): Unit {
        this.sortBy() {lhs: T, rhs: T => rhs.compare(lhs)}
    }
}

extend<T> ArrayList<T> <: ToString where T <: ToString {
    @Frozen
    public func toString(): String {
        return collectionToString<ArrayList<T>, T>(this)
    }
}

extend<T> ArrayList<T> {
    /**
     * @description Merges two ArrayList into a new ArrayList (the length depends on the shorter ArrayList).
     * 
     * @param other one of the ArrayList to be merged.
     * @returns a new ArrayList.
     */
    @When[env != "ohos"]
    public func zip<R>(other: ArrayList<R>): ArrayList<(T, R)> {
        let newSize: Int64 = min(mySize, other.size)
        if (newSize == 0) {
            return ArrayList<(T, R)>()
        }
        var newData: Array<(T, R)> = Array<(T, R)>(newSize, repeat: unsafe { zeroValue<(T, R)>() })
        for (i in newSize - 1..=0 : -1) {
            newData[i] = (myData[i], other[i])
        }
        return ArrayList<(T, R)>(newData)
    }
    @When[local_mode_api == "on"]
    public exclave func zip<R>(this @local!, other: ArrayList<R> @local!): ArrayList<(T, R)> @local! {
        let newSize: Int64 = min(mySize, other.size)
        if (newSize == 0) {
            return ArrayList<(T, R)>()
        }
        let newData: Array<(T, R)> @local! = Array<(T, R)>(newSize, repeat: unsafe { zeroValue2<(T, R)>() })
        for (i in newSize - 1..=0 : -1) {
            newData[i] = (myData[i], other[i])
        }
        let result: ArrayList<(T, R)> @local! = ArrayList<(T, R)>() @local!
        result.myData = newData
        result.mySize = newSize
        result
    }

    /**
     * @description Used to obtain an ArrayList with indices.
     * 
     * @returns a new ArrayList with indices.
     */
    @When[env != "ohos"]
    public func enumerate(): ArrayList<(Int64, T)> {
        if (mySize == 0) {
            return ArrayList<(Int64, T)>()
        }
        var newData: Array<(Int64, T)> = Array<(Int64, T)>(mySize, repeat: unsafe { zeroValue<(Int64, T)>() })
        for (i in mySize - 1..=0 : -1) {
            newData[i] = (i, myData[i])
        }
        return ArrayList<(Int64, T)>(newData)
    }
    @When[local_mode_api == "on"]
    public exclave func enumerate(this @local!): ArrayList<(Int64, T)> @local! {
        if (mySize == 0) {
            return ArrayList<(Int64, T)>()
        }
        let newData: Array<(Int64, T)> @local! = Array<(Int64, T)>(mySize, repeat: unsafe { zeroValue2<(Int64, T)>() })
        for (i in mySize - 1..=0 : -1) {
            newData[i] = (i, myData[i])
        }
        let result: ArrayList<(Int64, T)> @local! = ArrayList<(Int64, T)>() @local!
        result.myData = newData
        result.mySize = mySize
        result
    }
}

@Frozen
func collectionToString<C, T>(col: C): String where C <: Collection<T>, T <: ToString {
    if (col.size == 0) {
        return "[]"
    }

    let sb = StringBuilder("[")
    let it = col.iterator()
    var tmp: T = it.next().getOrThrow()
    while (let Some(next) <- it.next()) {
        sb.append(tmp)
        unsafe { sb.appendFromUtf8Unchecked(", ".toArray()) }
        tmp = next
    }
    sb.append(tmp)
    sb.append(r']')
    return sb.toString()
}

@Frozen
func max(a: Int64, b: Int64): Int64 {
    return if (a >= b) {
        a
    } else {
        b
    }
}

// Keep this helper in sync with std.sort/stable_sort.cj (std.sort imports std.collection, so
// the package-level duplicate cannot be shared without a dependency cycle).
// Comparator-based sorts receive arbitrary user comparators. A degenerate
// comparator (for example Float.compare, which reports EQ for NaN against
// everything) cannot position NaN, but the sorting loop must still terminate
// without losing elements. When the comparator cannot order NaN, move NaN to
// the end for ascending comparators or to the head for descending comparators,
// then sort only the non-NaN part with the caller's comparator. The direction
// is inferred from how the comparator orders two distinct non-NaN Float values.
// This keeps descending Float NaN placement without changing @Frozen wrappers.
func collectFloatNaNInfo<T>(data: Array<T>): (Array<Bool>, Int64, Int64) {
    if (let Some(d) <- (data as Array<Float16>)) {
        return collectFloat16NaNInfo(d)
    }
    if (let Some(d) <- (data as Array<Float32>)) {
        return collectFloat32NaNInfo(d)
    }
    if (let Some(d) <- (data as Array<Float64>)) {
        return collectFloat64NaNInfo(d)
    }
    return (Array<Bool>(), -1, -1)
}

func collectFloat16NaNInfo(data: Array<Float16>): (Array<Bool>, Int64, Int64) {
    var hasNaN = false
    for (i in 0..data.size) {
        if (data[i].isNaN()) {
            hasNaN = true
            break
        }
    }
    if (!hasNaN) {
        return (Array<Bool>(), -1, -1)
    }
    let masks = Array<Bool>(data.size, repeat: false)
    var firstNonNaN = -1 // cjlint-ignore !G.VAR.02 anchor for the first distinct non-NaN pair
    var smallIdx = -1
    var largeIdx = -1
    for (i in 0..data.size) {
        masks[i] = data[i].isNaN()
        if (!masks[i]) {
            if (firstNonNaN < 0) {
                firstNonNaN = i
            } else if (smallIdx < 0 && largeIdx < 0) {
                if (data[firstNonNaN] < data[i]) {
                    smallIdx = firstNonNaN
                    largeIdx = i
                } else if (data[i] < data[firstNonNaN]) {
                    smallIdx = i
                    largeIdx = firstNonNaN
                }
            }
        }
    }
    return (masks, smallIdx, largeIdx)
}

func collectFloat32NaNInfo(data: Array<Float32>): (Array<Bool>, Int64, Int64) {
    var hasNaN = false
    for (i in 0..data.size) {
        if (data[i].isNaN()) {
            hasNaN = true
            break
        }
    }
    if (!hasNaN) {
        return (Array<Bool>(), -1, -1)
    }
    let masks = Array<Bool>(data.size, repeat: false)
    var firstNonNaN = -1 // cjlint-ignore !G.VAR.02 anchor for the first distinct non-NaN pair
    var smallIdx = -1
    var largeIdx = -1
    for (i in 0..data.size) {
        masks[i] = data[i].isNaN()
        if (!masks[i]) {
            if (firstNonNaN < 0) {
                firstNonNaN = i
            } else if (smallIdx < 0 && largeIdx < 0) {
                if (data[firstNonNaN] < data[i]) {
                    smallIdx = firstNonNaN
                    largeIdx = i
                } else if (data[i] < data[firstNonNaN]) {
                    smallIdx = i
                    largeIdx = firstNonNaN
                }
            }
        }
    }
    return (masks, smallIdx, largeIdx)
}

func collectFloat64NaNInfo(data: Array<Float64>): (Array<Bool>, Int64, Int64) {
    var hasNaN = false
    for (i in 0..data.size) {
        if (data[i].isNaN()) {
            hasNaN = true
            break
        }
    }
    if (!hasNaN) {
        return (Array<Bool>(), -1, -1)
    }
    let masks = Array<Bool>(data.size, repeat: false)
    var firstNonNaN = -1 // cjlint-ignore !G.VAR.02 anchor for the first distinct non-NaN pair
    var smallIdx = -1
    var largeIdx = -1
    for (i in 0..data.size) {
        masks[i] = data[i].isNaN()
        if (!masks[i]) {
            if (firstNonNaN < 0) {
                firstNonNaN = i
            } else if (smallIdx < 0 && largeIdx < 0) {
                if (data[firstNonNaN] < data[i]) {
                    smallIdx = firstNonNaN
                    largeIdx = i
                } else if (data[i] < data[firstNonNaN]) {
                    smallIdx = i
                    largeIdx = firstNonNaN
                }
            }
        }
    }
    return (masks, smallIdx, largeIdx)
}

// Infer the comparator direction for degenerate Float comparators even when
// the input has only one non-NaN element or all non-NaN elements are equal.
// A probe pair is needed because Float.compare-style comparators report EQ for
// NaN against everything and cannot expose their direction on equal values.
// Returns None when even the probe yields EQ (for example an all-EQ comparator),
// in which case the normal stable/unstable sort path must run unchanged.
func floatComparatorIsDescending<T>(data: Array<T>, comparator: (T, T) -> Ordering, smallIdx: Int64, largeIdx: Int64): Option<Bool> {
    if (smallIdx >= 0 && largeIdx >= 0) {
        match (comparator(data[smallIdx], data[largeIdx])) {
            case GT => return Some(true)
            case LT => return Some(false)
            case _ => ()
        }
    }
    if (let Some(_) <- (data as Array<Float16>)) {
        let probe: Array<Float16> = [Float16.fromBits(0x3c00), Float16.fromBits(0x4000)]
        if (let Some(pt) <- (probe as Array<T>)) {
            return match (comparator(pt[0], pt[1])) {
                case GT => Some(true)
                case LT => Some(false)
                case _ => None
            }
        }
    }
    if (let Some(_) <- (data as Array<Float32>)) {
        let probe: Array<Float32> = [Float32.fromBits(0x3f800000), Float32.fromBits(0x40000000)]
        if (let Some(pt) <- (probe as Array<T>)) {
            return match (comparator(pt[0], pt[1])) {
                case GT => Some(true)
                case LT => Some(false)
                case _ => None
            }
        }
    }
    if (let Some(_) <- (data as Array<Float64>)) {
        let probe: Array<Float64> = [Float64.fromBits(0x3ff0000000000000), Float64.fromBits(0x4000000000000000)]
        if (let Some(pt) <- (probe as Array<T>)) {
            return match (comparator(pt[0], pt[1])) {
                case GT => Some(true)
                case LT => Some(false)
                case _ => None
            }
        }
    }
    return None
}

func comparatorCanOrderNaN<T>(data: Array<T>, comparator: (T, T) -> Ordering, firstNan: Int64): Bool {
    for (i in 0..data.size) {
        if (firstNan != i) {
            if (comparator(data[firstNan], data[i]) != Ordering.EQ ||
                comparator(data[i], data[firstNan]) != Ordering.EQ) {
                return true
            }
        }
    }
    return false
}

func partitionFloatNaNStable<T>(data: Array<T>, masks: Array<Bool>, nanCount: Int64, nanAtHead: Bool): Unit {
    let tmp = Array<T>(data.size, repeat: data[0])
    var nanPos = if (nanAtHead) { 0 } else { data.size - nanCount } // cjlint-ignore !G.VAR.02 loop-carried write position
    var nonNanPos = if (nanAtHead) { nanCount } else { 0 } // cjlint-ignore !G.VAR.02 loop-carried write position
    for (i in 0..data.size) {
        if (masks[i]) {
            tmp[nanPos] = data[i]
            nanPos++
        } else {
            tmp[nonNanPos] = data[i]
            nonNanPos++
        }
    }
    for (i in 0..data.size) {
        data[i] = tmp[i]
    }
}

func partitionFloatNaNUnstable<T>(data: Array<T>, masks: Array<Bool>, nanAtHead: Bool): Unit {
    var left = 0 // cjlint-ignore !G.VAR.02 two-pointer partition state
    var right = data.size - 1 // cjlint-ignore !G.VAR.02 two-pointer partition state
    while (left < right) {
        if (masks[left] == nanAtHead) {
            left++
        } else if (masks[right] != nanAtHead) {
            right--
        } else {
            let tmp = data[left]
            data[left] = data[right]
            data[right] = tmp
            left++
            right--
        }
    }
}

func sortFloatNonNaNPart<T>(data: Array<T>, nanCount: Int64, nanAtHead: Bool,
    comparator: (T, T) -> Ordering, stable: Bool): Unit {
    if (stable) {
        if (nanAtHead) {
            stableSort(data[nanCount..data.size], comparator)
        } else {
            stableSort(data[0..data.size - nanCount], comparator)
        }
    } else {
        if (nanAtHead) {
            unstableSort(data[nanCount..data.size], comparator)
        } else {
            unstableSort(data[0..data.size - nanCount], comparator)
        }
    }
}

func trySortFloatDegenerateComparator<T>(data: Array<T>, comparator: (T, T) -> Ordering, stable!: Bool): Bool {
    let (masks, smallIdx, largeIdx) = collectFloatNaNInfo(data)
    if (masks.size == 0) {
        return false
    }
    var nanCount = 0
    var firstNan = 0
    for (i in 0..masks.size) {
        if (masks[i]) {
            if (nanCount == 0) {
                firstNan = i
            }
            nanCount++
        }
    }
    if (comparatorCanOrderNaN(data, comparator, firstNan)) {
        return false
    }
    if (nanCount == data.size) {
        return true
    }
    let direction = floatComparatorIsDescending(data, comparator, smallIdx, largeIdx)
    if (let Some(nanAtHead) <- direction) {
        if (stable) {
            partitionFloatNaNStable(data, masks, nanCount, nanAtHead)
        } else {
            partitionFloatNaNUnstable(data, masks, nanAtHead)
        }
        sortFloatNonNaNPart(data, nanCount, nanAtHead, comparator, stable)
        return true
    }
    return false
}

func stableSort<T>(data: Array<T>, compare: (T, T) -> Ordering): Unit {
    if (data.size < 2) {
        return
    }
    if (trySortFloatDegenerateComparator<T>(data, compare, stable: true)) {
        return
    }
    data.timSort(compare)
}
// Temporary code, deleted when @Deprecated ends
extend<T> Array<T> {
    // the value range of the parameter: 0 <= begin < end <= array.size - 1
    @OverflowWrapping
    private func shortSort(start: Int64, finish: Int64, compare: (T, T) -> Ordering): Unit {
        let span = this.size
        if (span <= 8) {
            if (span <= 1) {
                return
            } else if (span == 2) {
                this.compareSwap2(start, finish, compare)
            } else if (span == 3) {
                this.compareSwap3(start, start + 1, finish, compare)
            } else {
                insertionSort(start, finish, compare)
            }
        } else {
            var scratch = TempArray(span, this[start])
            let runLength = getSequenceLength(start, finish, scratch, compare)
            if (runLength == span) {
                return
            }
            binaryInsertionSort(start, finish, compare, runLength)
        }
    }

    @OverflowWrapping
    private func maybeMerge(
        runStarts: Array<Int64>,
        runLengths: Array<Int64>,
        runTop: Int64,
        scratch: TempArray<T>,
        compare: (T, T) -> Ordering
    ): Int64 {
        var index: Int64 = runTop
        while (index > 0) {
            var runLength: Int64 = index - 1
            let currentStart = runStarts[runLength]
            let nextStart = runStarts[runLength + 1]
            let currentLength = runLengths[runLength]
            let nextLength = runLengths[runLength + 1]
            if (runLength == 0) {
                if (currentLength <= nextLength) {
                    this.merge(currentStart, currentLength, nextStart, nextLength, scratch, compare)
                    runLengths[runLength] = currentLength + nextLength
                    index--
                }
                break
            }

            let selected = runStarts[runLength - 1]
            let leftBound = runLengths[runLength - 1]
            var shouldMerge = leftBound <= currentLength + nextLength
            if (!shouldMerge && runLength > 1) {
                shouldMerge = runLengths[runLength - 2] <= runLengths[runLength - 1] + currentLength
            }
            if (shouldMerge) {
                if (leftBound < nextLength) {
                    this.merge(selected, leftBound, currentStart, currentLength, scratch, compare)
                    runLengths[runLength - 1] = leftBound + currentLength
                    runStarts[runLength] = nextStart
                    runLengths[runLength] = nextLength
                    index--
                } else {
                    this.merge(currentStart, currentLength, nextStart, nextLength, scratch, compare)
                    runLengths[runLength] = currentLength + nextLength
                    index--
                }
            } else if (currentLength <= nextLength) {
                this.merge(currentStart, currentLength, nextStart, nextLength, scratch, compare)
                runLengths[runLength] = currentLength + nextLength
                index--
            } else {
                break
            }
        }
        return index
    }

    @OverflowWrapping
    private func mergeAll(
        runStarts: Array<Int64>,
        runLengths: Array<Int64>,
        runTop: Int64,
        scratch: TempArray<T>,
        compare: (T, T) -> Ordering
    ): Unit {
        var index: Int64 = runTop
        while (index > 0) {
            var runLength: Int64 = index - 1
            let currentStart = runStarts[runLength]
            let nextStart = runStarts[runLength + 1]
            let currentLength = runLengths[runLength]
            let nextLength = runLengths[runLength + 1]
            if (runLength == 0) {
                this.merge(currentStart, currentLength, nextStart, nextLength, scratch, compare)
                break
            }

            let selected = runStarts[runLength - 1]
            let leftBound = runLengths[runLength - 1]
            if (leftBound < nextLength) {
                this.merge(selected, leftBound, currentStart, currentLength, scratch, compare)
                runLengths[runLength - 1] = leftBound + currentLength
                runStarts[runLength] = nextStart
                runLengths[runLength] = nextLength
                index--
            } else {
                this.merge(currentStart, currentLength, nextStart, nextLength, scratch, compare)
                runLengths[runLength] = currentLength + nextLength
                index--
            }
        }
    }

    @OverflowWrapping
    private func merge(
        start1: Int64,
        len1: Int64,
        start2: Int64,
        len2: Int64,
        scratch: TempArray<T>,
        compare: (T, T) -> Ordering
    ): Unit {
        var s1 = start1
        var l1 = len1
        var s2 = start2
        var l2 = len2
        var lt = this.queryLT(this[s1 + l1 - 1], s2, l2, compare, true)
        l2 = lt - s2
        if (l2 == 0) {
            return
        }

        var gt = this.queryGT(this[s2], s1, l1, compare, false)
        l1 = l1 - (gt - s1)
        s1 = gt
        if (l1 == 0) {
            return
        }

        if (l1 == 1) {
            let t0 = this[s1]
            this.copyTo(this, s2, s2 - 1, l2)
            this[s1 + l2] = t0
        } else if (l2 == 1) {
            let t0 = this[s2]
            this.copyTo(this, s1, s1 + 1, l1)
            this[s1] = t0
        } else if (l1 <= l2) {
            mergeFromLeft(s1, l1, s2, l2, scratch, compare)
        } else {
            mergeFromRight(s1, l1, s2, l2, scratch, compare)
        }
    }

    @OverflowWrapping
    private func mergeFromLeft(
        start1: Int64,
        len1: Int64,
        start2: Int64,
        len2: Int64,
        scratch: TempArray<T>,
        compare: (T, T) -> Ordering
    ) {
        let buffer = scratch.getArray(len1)
        this.copyTo(buffer, start1, 0, len1)
        var ti = start1
        var s1 = 0
        var l1 = len1
        var s2 = start2
        var l2 = len2
        this[ti] = this[s2]
        ti++
        s2++
        l2--
        var c1 = 0
        var c2 = 0
        var shouldStopPartition = false
        while (true) {
            c1 = 0
            c2 = 0
            shouldStopPartition = false
            var savedFirst = buffer[s1]
            var savedSecond = this[s2]
            while (true) {
                match (compare(savedFirst, savedSecond)) {
                    case GT =>
                        this[ti] = savedSecond
                        ti++
                        s2++
                        l2--
                        c2++
                        c1 = 0
                        if (l2 == 0) {
                            shouldStopPartition = true
                            break
                        }
                        if (c2 > 4) {
                            break
                        }

                        savedSecond = this[s2]
                    case _ =>
                        this[ti] = savedFirst
                        ti++
                        s1++
                        l1--
                        c1++
                        c2 = 0
                        if (l1 == 1) {
                            shouldStopPartition = true
                            break
                        }
                        if (c1 > 4) {
                            break
                        }

                        savedFirst = buffer[s1]
                }
            }
            if (shouldStopPartition) {
                break
            }
            shouldStopPartition = false
            while (true) {
                var candidate = this[s2]
                c1 = buffer.queryGT(candidate, s1, l1, compare, false) - s1
                match (c1) {
                    case 0 => this[ti] = candidate
                    case 1 =>
                        this[ti] = buffer[s1]
                        this[ti + 1] = candidate
                    case 2 =>
                        this[ti] = buffer[s1]
                        this[ti + 1] = buffer[s1 + 1]
                        this[ti + 2] = candidate
                    case _ =>
                        buffer.copyTo(this, s1, ti, c1)
                        this[ti + c1] = candidate
                }
                ti = ti + c1 + 1
                s1 += c1
                l1 -= c1
                s2++
                l2--
                if (l1 == 0) {
                    // The left run is exhausted (this may happen when the comparator
                    // degenerates, e.g. sorting Float arrays containing NaN). The
                    // remaining right-run elements already sit at their final
                    // positions (ti == s2), so just stop here.
                    shouldStopPartition = true
                    break
                }
                if (l1 == 1 || l2 == 0) {
                    shouldStopPartition = true
                    break
                }
                candidate = buffer[s1]
                c2 = this.queryLT(candidate, s2, l2, compare, false) - s2
                match (c2) {
                    case 0 => this[ti] = candidate
                    case 1 =>
                        this[ti] = this[s2]
                        this[ti + 1] = candidate
                    case 2 =>
                        this[ti] = this[s2]
                        this[ti + 1] = this[s2 + 1]
                        this[ti + 2] = candidate
                    case _ =>
                        this.copyTo(this, s2, ti, c2)
                        this[ti + c2] = candidate
                }
                ti = ti + c2 + 1
                s2 += c2
                l2 -= c2
                s1++
                l1--
                if (l2 == 0 || l1 == 1) {
                    shouldStopPartition = true
                    break
                }
                if (c1 < 4 || c2 < 4) {
                    break
                }
            }
            if (shouldStopPartition) {
                break
            }
        }
        if (l2 == 0) {
            buffer.copyTo(this, s1, ti, l1)
        }
        if (l1 == 1) {
            this.copyTo(this, s2, ti, l2)
            this[ti + l2] = buffer[s1]
        }
    }

    @OverflowWrapping
    private func mergeFromRight(
        start1: Int64,
        len1: Int64,
        start2: Int64,
        len2: Int64,
        scratch: TempArray<T>,
        compare: (T, T) -> Ordering
    ) {
        let buffer = scratch.getArray(len2)
        this.copyTo(buffer, start2, 0, len2)
        var ti = start2 + len2 - 1
        var s1 = start1 + len1 - 1
        var l1 = len1
        var s2 = len2 - 1
        var l2 = len2
        this[ti] = this[s1]
        ti--
        s1--
        l1--
        var c1 = 0
        var c2 = 0
        var shouldStopPartition = false
        while (true) {
            c1 = 0
            c2 = 0
            shouldStopPartition = false
            var savedFirst = this[s1]
            var savedSecond = buffer[s2]
            while (true) {
                match (compare(savedFirst, savedSecond)) {
                    case GT =>
                        this[ti] = savedFirst
                        ti--
                        s1--
                        l1--
                        c1++
                        c2 = 0
                        if (l1 == 0) {
                            shouldStopPartition = true
                            break
                        }
                        if (c1 > 4) {
                            break
                        }

                        savedFirst = this[s1]
                    case _ =>
                        this[ti] = savedSecond
                        ti--
                        s2--
                        l2--
                        c2++
                        c1 = 0
                        if (l2 == 1) {
                            shouldStopPartition = true
                            break
                        }
                        if (c2 > 4) {
                            break
                        }
                        savedSecond = buffer[s2]
                }
            }
            if (shouldStopPartition) {
                break
            }
            shouldStopPartition = false
            while (true) {
                var candidate = this[s1]
                let lt = buffer.queryLT(candidate, 0, l2, compare, true)
                c2 = l2 - lt
                match (c2) {
                    case 0 => this[ti] = candidate
                    case 1 =>
                        this[ti] = buffer[s2]
                        this[ti - 1] = candidate
                    case 2 =>
                        this[ti] = buffer[s2]
                        this[ti - 1] = buffer[s2 - 1]
                        this[ti - 2] = candidate
                    case _ =>
                        buffer.copyTo(this, lt, ti - c2 + 1, c2)
                        this[ti - c2] = candidate
                }
                ti = ti - c2 - 1
                s2 -= c2
                l2 -= c2
                s1--
                l1--
                if (l2 == 0) {
                    // The right run is exhausted (this may happen when the comparator
                    // degenerates, e.g. sorting Float arrays containing NaN). The
                    // remaining left-run elements already sit at their final
                    // positions, so just stop here.
                    shouldStopPartition = true
                    break
                }
                if (l2 == 1 || l1 == 0) {
                    shouldStopPartition = true
                    break
                }
                candidate = buffer[s2]
                let gt = this.queryGT(candidate, start1, l1, compare, true)
                c1 = s1 - gt + 1
                match (c1) {
                    case 0 => this[ti] = candidate
                    case 1 =>
                        this[ti] = this[s1]
                        this[ti - 1] = candidate
                    case 2 =>
                        this[ti] = this[s1]
                        this[ti - 1] = this[s1 - 1]
                        this[ti - 2] = candidate
                    case _ =>
                        this.copyTo(this, gt, ti - c1 + 1, c1)
                        this[ti - c1] = candidate
                }
                ti = ti - c1 - 1
                s1 -= c1
                l1 -= c1
                s2--
                l2--
                if (l1 == 0 || l2 == 1) {
                    shouldStopPartition = true
                    break
                }
                if (c1 < 4 || c2 < 4) {
                    break
                }
            }
            if (shouldStopPartition) {
                break
            }
        }
        if (l1 == 0) {
            buffer.copyTo(this, 0, ti - l2 + 1, l2)
        }
        if (l2 == 1) {
            this.copyTo(this, start1, start1 + 1, l1)
            this[start1] = buffer[s2]
        }
    }

    @OverflowWrapping
    func timSort(compare: (T, T) -> Ordering): Unit {
        if (this.size <= 64) {
            shortSort(0, this.size - 1, compare)
            return
        }

        // init temp data
        let mrl = this.getMinRunLength()
        var scratch = TempArray(this.size, this[0])
        // Run stack capacity: maybeMerge maintains the invariant that each run
        // is strictly longer than the two runs above it combined (lengths
        // decrease Fibonacci-style from bottom to top), so a stack that never
        // triggers a merge is at most ~1.44 * log2(size) deep (1.44 is
        // 1/log2(golden ratio)). The 1.5 factor is deliberate headroom over
        // 1.44 and the +8 covers constant terms for small sizes, so the
        // formula is a strict upper bound on the stack depth; do not tighten
        // it into a lower-bound estimate.
        let stackLen = Int64(log2(Float64(this.size)) * 3.0 / 2.0) + 8
        let runStarts = Array<Int64>(stackLen, repeat: 0)
        let runLengths = Array<Int64>(stackLen, repeat: 0)
        var runTop = -1

        var start: Int64 = 0
        while (start < this.size) {
            let length = this.size - start
            var seqLen = length
            if (length > 1) {
                seqLen = getSequenceLength(start, this.size - 1, scratch, compare)
                if (seqLen < mrl) {
                    if (length < mrl) {
                        binaryInsertionSort(start, start + length - 1, compare, seqLen)
                        seqLen = length
                    } else {
                        binaryInsertionSort(start, start + mrl - 1, compare, seqLen)
                        seqLen = mrl
                    }
                }
            }
            runTop++
            runStarts[runTop] = start
            runLengths[runTop] = seqLen
            start = start + seqLen
            runTop = this.maybeMerge(runStarts, runLengths, runTop, scratch, compare)
        }
        this.mergeAll(runStarts, runLengths, runTop, scratch, compare)
    }
}
// Temporary code, deleted when @Deprecated ends
class TempArray<T> {
    private var data: Array<T>
    private let zero: T
    private let max: Int64

    init(runLength: Int64, z: T) {
        this.data = Array<T>()
        this.max = runLength >> 1
        this.zero = z
    }

    @OverflowWrapping
    func getArray(runLength: Int64): Array<T> {
        if (data.size >= runLength) {
            return this.data
        }
        var expandedSize = data.size * 2
        if (expandedSize < runLength) {
            expandedSize = runLength
        }
        if (expandedSize > this.max) {
            expandedSize = this.max
        }
        this.data = Array<T>(expandedSize, repeat: this.zero)
        return this.data
    }
}

func unstableSort<T>(data: Array<T>, compare: (T, T) -> Ordering): Unit {
    if (data.size < 2) {
        return
    }
    if (trySortFloatDegenerateComparator<T>(data, compare, stable: false)) {
        return
    }
    data.introSort(0, data.size - 1, data.depth(), compare)
}

extend<T> Array<T> {
    // the value range of the parameter: 0 <= begin < end <= array.size - 1
    // end - begin >= 1
    @OverflowWrapping
    private func getPartition(start: Int64, finish: Int64, compare: (T, T) -> Ordering): (Int64, Int64) {
        let span: Int64 = finish - start + 1
        let middle: Int64 = (span >> 1) + start
        if (span >= 64) {
            let quarter: Int64 = span >> 2
            this.compareSwap3(start, start + quarter, middle, compare)
            this.compareSwap3(middle, middle + quarter, finish, compare)
        }
        this.compareSwap3(start, middle, finish, compare)
        let pivotValue: T = this[middle]

        let scratch = this[finish]
        this[finish] = pivotValue
        this[middle] = scratch
        var pivotEqualCount = 0
        var left = start
        var right = finish - 1

        var firstEqual: Int64 = left
        while (left < right) {
            let leftValue = this[left]
            match (compare(leftValue, pivotValue)) {
                case LT => left++
                case EQ =>
                    pivotEqualCount++
                    firstEqual = left
                    left++
                    break
                case GT =>
                    var shouldStopPartition = false
                    while (left < right) {
                        let rightValue = this[right]
                        match (compare(pivotValue, rightValue)) {
                            case LT => right--
                            case EQ =>
                                pivotEqualCount++
                                this[left] = rightValue
                                this[right] = leftValue
                                right--
                                firstEqual = left
                                left++
                                shouldStopPartition = true
                                break
                            case GT =>
                                this[left] = rightValue
                                this[right] = leftValue
                                left++
                                right--
                                break
                        }
                    }
                    if (shouldStopPartition) {
                        break
                    }
            }
        }

        while (left < right) {
            var leftValue: T = pivotValue
            while (left < right) {
                leftValue = this[left]
                match (compare(leftValue, pivotValue)) {
                    case LT => left++
                    case EQ =>
                        pivotEqualCount++
                        left++
                    case GT => break
                }
            }
            var rightValue: T = pivotValue
            while (left < right) {
                rightValue = this[right]
                match (compare(pivotValue, rightValue)) {
                    case LT => right--
                    case EQ =>
                        pivotEqualCount++
                        break
                    case GT => break
                }
            }
            if (left >= right) {
                break
            }
            this[left] = rightValue
            this[right] = leftValue
            left++
            right--
        }

        match (compare(this[left], pivotValue)) {
            case GT => ()
            case _ => left++
        }
        this.swap(left, finish)
        if (left - firstEqual >= pivotEqualCount * pivotEqualCount) {
            return (left - 1, left + 1)
        } else {
            let upper = left
            left = firstEqual
            right = upper - 1
            while (left < right) {
                var rightValue: T = pivotValue
                while (left < right) {
                    rightValue = this[right]
                    match (compare(pivotValue, rightValue)) {
                        case EQ => right--
                        case _ => break
                    }
                }
                var leftValue: T = pivotValue
                while (left < right) {
                    leftValue = this[left]
                    match (compare(leftValue, pivotValue)) {
                        case EQ => break
                        case _ => left++
                    }
                }
                if (left >= right) {
                    break
                }
                this[left] = rightValue
                this[right] = leftValue
                left++
                right--
            }
            match (compare(this[left], pivotValue)) {
                case EQ => left--
                case _ => ()
            }
            return (left, upper + 1)
        }
    }

    // the value range of the parameter: 0 <= begin < end <= array.size - 1
    @OverflowWrapping
    func introSort(start: Int64, finish: Int64, depth: Int64, compare: (T, T) -> Ordering): Unit {
        var left: Int64 = start
        var right: Int64 = finish
        var remainingDepth: Int64 = depth
        while (left < right) {
            let span = right - left + 1
            if (span <= 16) {
                if (span == 1) {
                    return
                } else if (span == 2) {
                    this.compareSwap2(left, right, compare)
                } else if (span == 3) {
                    this.compareSwap3(left, left + 1, right, compare)
                } else {
                    this.insertionSort(left, right, compare)
                }
                return
            }
            if (remainingDepth == 0) {
                this.heapSort(left, right, compare)
                return
            }
            remainingDepth--
            let (lower, upper) = this.getPartition(left, right, compare)

            // Let the smaller side do recursion
            // Let the bigger side do loop
            if (lower - left < right - upper) {
                this.introSort(left, lower, remainingDepth, compare)
                left = upper
            } else {
                this.introSort(upper, right, remainingDepth, compare)
                right = lower
            }
        }
    }
}

// Temporary code, deleted when @Deprecated ends
extend<T> Array<T> {
    func compareSwap2(i1: Int64, i2: Int64, compare: (T, T) -> Ordering) {
        let leftItem: T = this[i1]
        let left: T = this[i2]
        match (compare(leftItem, left)) {
            case GT =>
                this[i1] = left
                this[i2] = leftItem
            case _ => ()
        }
    }

    func compareSwap3(i1: Int64, i2: Int64, i3: Int64, compare: (T, T) -> Ordering) {
        var leftItem: T = this[i1]
        var left: T = this[i2]
        var rightItem: T = this[i3]
        if (compare(leftItem, left) == GT) {
            var scratch = leftItem
            leftItem = left
            left = scratch
        }

        if (compare(rightItem, leftItem) == LT) {
            this[i1] = rightItem
            this[i2] = leftItem
            this[i3] = left
        } else if (compare(rightItem, left) == LT) {
            this[i1] = leftItem
            this[i2] = rightItem
            this[i3] = left
        } else {
            this[i1] = leftItem
            this[i2] = left
            this[i3] = rightItem
        }
    }

    @OverflowWrapping
    func getMinRunLength() {
        var runLength = this.size
        var rightBound: Int64 = 0
        while (runLength >= 64) {
            rightBound = rightBound | (runLength & 1)
            runLength = runLength >> 1
        }
        return runLength + rightBound
    }

    @OverflowWrapping
    func depth(): Int64 {
        var x: Int64 = this.size
        var res: Int64 = 0
        while (x >= 1) {
            res++
            x >>= 1
        }
        return res * 2
    }

    // the value range of the parameter: 0 <= begin < end <= array.size - 1
    @OverflowWrapping
    func insertionSort(start: Int64, finish: Int64, compare: (T, T) -> Ordering): Unit {
        var idx: Int64 = start + 1
        while (idx <= finish) {
            var candidate = this[idx]
            var scan = idx - 1
            while (scan >= start) {
                var scratch = this[scan]
                match (compare(scratch, candidate)) {
                    case GT => this[scan + 1] = scratch
                    case _ => break
                }
                scan--
            }
            this[scan + 1] = candidate
            idx++
        }
    }

    // the value range of the parameter: 0 <= begin < end <= array.size - 1
    // end - begin >= 1
    @OverflowWrapping
    func getSequenceLength(start: Int64, finish: Int64, scratch: TempArray<T>, compare: (T, T) -> Ordering): Int64 {
        var left: Int64 = start
        var equalCount: Int64 = 1
        var ascending: Bool = true

        match (compare(this[left], this[left + 1])) {
            case LT => ascending = true
            case GT => ascending = false
            case EQ =>
                equalCount++
                left++
                while (left + 1 <= finish) {
                    match (compare(this[left], this[left + 1])) {
                        case LT =>
                            ascending = true
                            break
                        case GT =>
                            ascending = false
                            break
                        case EQ =>
                            equalCount++
                            left++
                    }
                }
        }
        if (left >= finish) {
            return equalCount
        } else if (finish - left == 1) {
            if (ascending) {
                return equalCount + 1
            } else {
                let rightValue = this[finish]
                this.copyTo(this, start, start + 1, equalCount)
                this[start] = rightValue
                return equalCount + 1
            }
        }
        left++
        var runLength: Int64 = 1
        if (ascending) {
            while (left + 1 <= finish) {
                match (compare(this[left], this[left + 1])) {
                    case GT => break
                    case _ =>
                        runLength++
                        left++
                }
            }
            return equalCount + runLength
        } else {
            while (left + 1 <= finish) {
                match (compare(this[left], this[left + 1])) {
                    case GT =>
                        runLength++
                        left++
                    case _ => break
                }
            }

            if (equalCount == 1) {
                var idx = start
                var scan = start + runLength // start + equalCount + runLength - 1
                while (idx < scan) {
                    this.swap(idx, scan)
                    idx++
                    scan--
                }
                return equalCount + runLength
            } else {
                var idx = start + equalCount
                var scan = idx + runLength - 1
                while (idx < scan) {
                    this.swap(idx, scan)
                    idx++
                    scan--
                }
            }

            if (equalCount == 2) {
                let savedFirst = this[start]
                let savedSecond = this[start + 1]
                if (runLength == 1) {
                    this[start] = this[start + 2]
                    this[start + 1] = savedFirst
                    this[start + 2] = savedSecond
                } else if (runLength == 2) {
                    this[start] = this[start + 2]
                    this[start + 1] = this[start + 3]
                    this[start + 2] = savedFirst
                    this[start + 3] = savedSecond
                } else {
                    this.copyTo(this, start + 2, start, runLength)
                    this[start + equalCount + runLength - 2] = savedFirst
                    this[start + equalCount + runLength - 1] = savedSecond
                }
            } else {
                if (runLength == 1) {
                    let t = this[start + equalCount]
                    this.copyTo(this, start, start + 1, equalCount)
                    this[start] = t
                } else if (runLength == 2) {
                    let savedFirst = this[start + equalCount]
                    let savedSecond = this[start + equalCount + 1]
                    this.copyTo(this, start, start + 2, equalCount)
                    this[start] = savedFirst
                    this[start + 1] = savedSecond
                } else {
                    if (runLength < equalCount) {
                        let buffer = scratch.getArray(runLength)
                        this.copyTo(buffer, start + equalCount, 0, runLength)
                        this.copyTo(this, start, start + runLength, equalCount)
                        buffer.copyTo(this, 0, start, runLength)
                    } else {
                        let buffer = scratch.getArray(equalCount)
                        this.copyTo(buffer, start, 0, equalCount)
                        this.copyTo(this, start + equalCount, start, runLength)
                        buffer.copyTo(this, 0, start + runLength, equalCount)
                    }
                }
            }
            return equalCount + runLength
        }
    }

    // the original relative positions of equal elements are not guaranteed.
    // the value range of the parameter: 0 <= begin < end <= array.size - 1
    @OverflowWrapping
    func binaryInsertionSort(start: Int64, finish: Int64, compare: (T, T) -> Ordering, runLength: Int64) {
        var idx = start + runLength
        while (idx <= finish) {
            let candidate = this[idx]
            let leftBound = this.binaryQueryGT(candidate, start, idx - start, compare)
            let moveCount = idx - leftBound
            if (moveCount == 0) {
                idx++
                continue
            }
            match (moveCount) {
                case 1 => this[idx] = this[idx - 1]
                case 2 =>
                    this[idx] = this[idx - 1]
                    this[idx - 1] = this[idx - 2]
                case _ => this.copyTo(this, leftBound, leftBound + 1, moveCount)
            }
            this[leftBound] = candidate
            idx++
        }
    }

    // the value range of the parameter: 0 <= begin < end <= array.size - 1
    @OverflowWrapping
    func heapify(start: Int64, finish: Int64, root: Int64, compare: (T, T) -> Ordering): Unit {
        var parentIndex: Int64 = root
        var childIndex = (parentIndex << 1) + 1 // parentIndex * 2 + 1
        while (start + childIndex <= finish) {
            let selected = if (start + childIndex + 1 <= finish) {
                let s1 = this[start + childIndex]
                let s2 = this[start + childIndex + 1]
                match (compare(s1, s2)) {
                    case LT =>
                        childIndex++
                        s2
                    case _ => s1
                }
            } else {
                this[start + childIndex]
            }
            let parent = this[start + parentIndex]
            match (compare(parent, selected)) {
                case LT =>
                    this[start + parentIndex] = selected
                    this[start + childIndex] = parent
                case _ => return
            }
            parentIndex = childIndex
            childIndex = (parentIndex << 1) + 1
        }
    }

    // the value range of the parameter: 0 <= begin < end <= array.size - 1
    @OverflowWrapping
    func heapSort(start: Int64, finish: Int64, compare: (T, T) -> Ordering): Unit {
        let span = finish - start + 1
        var idx = (span >> 1) - 1

        while (idx >= 0) {
            this.heapify(start, finish, idx, compare)
            idx--
        }
        idx = finish
        while (idx > start) {
            this.swap(start, idx)

            this.heapify(start, idx - 1, 0, compare)
            idx--
        }
    }

    // The queried position is just greater than and equal the previous value.
    @OverflowWrapping
    func binaryQueryGT(candidate: T, start: Int64, span: Int64, compare: (T, T) -> Ordering): Int64 {
        var leftBound = start
        var rightBound = start + span
        while (leftBound < rightBound) {
            let middleIndex = leftBound + ((rightBound - leftBound) >> 1)
            match (compare(candidate, this[middleIndex])) {
                case LT => rightBound = middleIndex
                case _ => leftBound = middleIndex + 1
            }
        }
        return leftBound
    }

    // The queried position is just less than and equal the next value.
    @OverflowWrapping
    func binaryQueryLT(candidate: T, start: Int64, span: Int64, compare: (T, T) -> Ordering): Int64 {
        var leftBound = start
        var rightBound = start + span
        while (leftBound < rightBound) {
            let middleIndex = leftBound + ((rightBound - leftBound) >> 1)
            match (compare(candidate, this[middleIndex])) {
                case GT => leftBound = middleIndex + 1
                case _ => rightBound = middleIndex
            }
        }
        return leftBound
    }

    // The queried position is just greater than and equal the previous value.
    @OverflowWrapping
    func queryGT(candidate: T, start: Int64, span: Int64, compare: (T, T) -> Ordering, rightBound: Bool) {
        var gallopLimit = span
        if (rightBound) {
            let finish = start + span - 1
            if (span > 64) {
                let gallopProbe = Int64(sqrt(Float64(span)))
                match (compare(candidate, this[finish - gallopProbe])) {
                    case LT => return this.binaryQueryGT(candidate, start, span - gallopProbe, compare)
                    case _ => gallopLimit = gallopProbe
                }
            }
            var offset = 1
            var previousOffset = 0
            while (offset < gallopLimit) {
                let t = this[finish - offset]
                match (compare(candidate, t)) {
                    case LT =>
                        previousOffset = offset
                        offset = (offset << 1) + 1
                    case _ => break
                }
            }
            if (offset > gallopLimit) {
                offset = gallopLimit
            }
            return this.binaryQueryGT(candidate, start + span - offset, offset - previousOffset, compare)
        } else {
            if (span > 64) {
                let gallopProbe = Int64(sqrt(Float64(span)))
                match (compare(candidate, this[start + gallopProbe])) {
                    case LT => gallopLimit = gallopProbe
                    case _ => return this.binaryQueryGT(candidate, start + gallopProbe, span - gallopProbe, compare)
                }
            }
            var offset = 1
            var previousOffset = 0
            while (offset < gallopLimit) {
                let t = this[start + offset]
                match (compare(candidate, t)) {
                    case LT => break
                    case _ =>
                        previousOffset = offset
                        offset = (offset << 1) + 1
                }
            }
            if (offset > gallopLimit) {
                offset = gallopLimit
            }
            return this.binaryQueryGT(candidate, start + previousOffset, offset - previousOffset, compare)
        }
    }

    // The queried position is just less than and equal the next value.
    @OverflowWrapping
    func queryLT(candidate: T, start: Int64, span: Int64, compare: (T, T) -> Ordering, rightBound: Bool) {
        var gallopLimit = span
        if (rightBound) {
            let finish = start + span - 1
            if (span > 64) {
                let gallopProbe = Int64(sqrt(Float64(span)))
                match (compare(candidate, this[finish - gallopProbe])) {
                    case GT => gallopLimit = gallopProbe
                    case _ => return this.binaryQueryLT(candidate, start, span - gallopProbe, compare)
                }
            }
            var offset = 1
            var previousOffset = 0
            while (offset < gallopLimit) {
                let t = this[finish - offset]
                match (compare(candidate, t)) {
                    case GT => break
                    case _ =>
                        previousOffset = offset
                        offset = (offset << 1) + 1
                }
            }
            if (offset > gallopLimit) {
                offset = gallopLimit
            }
            return this.binaryQueryLT(candidate, start + span - offset, offset - previousOffset, compare)
        } else {
            if (span > 64) {
                let gallopProbe = Int64(sqrt(Float64(span)))
                match (compare(candidate, this[start + gallopProbe])) {
                    case GT => return this.binaryQueryLT(candidate, start + gallopProbe, span - gallopProbe, compare)
                    case _ => gallopLimit = gallopProbe
                }
            }
            var offset = 1
            var previousOffset = 0
            while (offset < gallopLimit) {
                let t = this[start + offset]
                match (compare(candidate, t)) {
                    case GT =>
                        previousOffset = offset
                        offset = (offset << 1) + 1
                    case _ => break
                }
            }
            if (offset > gallopLimit) {
                offset = gallopLimit
            }
            return this.binaryQueryLT(candidate, start + previousOffset, offset - previousOffset, compare)
        }
    }
}

@When[local_mode_api == "on"]
extend<T> ArrayList<T> {
    @Frozen
    public exclave func clone(this @local?): ArrayList<T> @local? {
        // `myData.clone()` already produced a buffer exclusive to this call; install it directly so
        // the `Array` constructor does not copy it a second time.
        let newData: Array<T> @local? = myData.clone()
        ArrayList<T>(newData, mySize) @local?
    }
}

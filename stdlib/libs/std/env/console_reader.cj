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
 * This is a class for consoleReader.
 */

package std.env

import std.io.InputStream
import std.sync.*

const defaultCapacity: Int64 = 32

/**
 * This class Provides the ability to read data from console
 */
public class ConsoleReader <: InputStream {
    private static let mutex: Mutex = Mutex()
    private var buffer: Array<Byte> = Array<Byte>(defaultCapacity, repeat: 0) /* stdin read buffer */
    private var endIndex: Int64 = 0
    private var startIndex: Int64 = 0
    init() {}

    /**
     * Read one char
     * @throws IllegalMemoryException if there are some system errors.
     */
    @OverflowWrapping
    public func read(): ?Rune {
        synchronized(mutex) {
            if (endIndex == startIndex && !readFromConsole()) {
                return None
            }

            let (rune, size): (Rune, Int64) = Rune.fromUtf8(buffer, startIndex)
            startIndex += size
            return rune
        }
    }

    /** Read one line */
    public func readln(): ?String {
        if (let Some(line) <- readUntil(r'\n')) {
            return withoutLineEnding(line)
        }

        return None
    }

    /*
     * Strips a trailing "\r\n" or "\n" without rejecting a leading continuation byte,
     * which String slicing rejects even though invalid bytes pass through unchanged.
     */
    private func withoutLineEnding(line: String): String {
        // not including CR character
        let endingSize = if (line.endsWith("\r\n")) {
            2
        } else if (line.endsWith('\n')) {
            1
        } else {
            0
        }
        if (endingSize == 0) {
            return line
        }
        if (line.size == endingSize) {
            return String.empty
        }
        // 0b10 means the first byte is not a code point boundary.
        if ((line[0] >> 6) != 0b10) {
            return line[..line.size - endingSize]
        }
        return unsafe {
            let bytes = line.rawData()
            String.fromUtf8Unchecked(bytes[..bytes.size - endingSize])
        }
    }

    /** Read all line */
    public func readToEnd(): ?String {
        return readUntil({_ => false})
    }

    /**
     * Reads until some contents is encountered, or the end of the stream is reached.
     * ch is included in the result
     */
    public func readUntil(ch: Rune): ?String {
        return readUntil({it => it == ch})
    }

    /**
     * Reads until predicate is encountered, or the end of the stream is reached.
     * ch is included in the result
     */
    public func readUntil(predicate: (Rune) -> Bool): ?String {
        let result: StringBuilder = StringBuilder()
        synchronized(mutex) {
            while (true) {
                if (startIndex >= endIndex && !readFromConsole()) {
                    break
                }

                if (let Some(byteOffset) <- findFirstOf(predicate)) {
                    unsafe { result.appendFromUtf8Unchecked(buffer[startIndex..byteOffset]) }
                    startIndex = byteOffset
                    break
                }

                unsafe { result.appendFromUtf8Unchecked(buffer[startIndex..endIndex]) }
                startIndex = this.endIndex
            }
        }

        return if (result.size == 0) {
            None
        } else {
            result.toString()
        }
    }

    /*
     * write Array<Byte> from stdIn to arr and return the length
     */
    public func read(arr: Array<Byte>): Int64 {
        let arraySize = arr.size
        synchronized(mutex) {
            while (arraySize > endIndex - startIndex) {
                if (!readFromConsole()) {
                    buffer.copyTo(arr, startIndex, 0, endIndex - startIndex)
                    let ret = endIndex - startIndex
                    startIndex = 0
                    endIndex = 0
                    return ret
                }
            }
            buffer.copyTo(arr, startIndex, 0, arraySize)
            startIndex += arraySize
        }
        return arraySize
    }

    private func readFromConsole(): Bool {
        let line: CPointer<StructureString> = unsafe { CJ_CONSOLE_Readline() }
        if (line.isNull()) {
            unsafe { CJ_CONSOLE_ClearstdInerr() }
            return false
        }

        unsafe {
            let ss = line.read()
            try {
                this.append(ss)
            } finally {
                LibC.free(ss.buffer)
                LibC.free(line)
            }
        }

        return true
    }

    /*
     * Returns the length of the valid UTF-8 sequence at `byteOffset`, or `None` if
     * `buffer[byteOffset..buffer.size]` does not start with one. The checks are the acceptance
     * rules of Rune.fromUtf8 restated without throwing.
     */
    private func isValidUtf8SequenceAt(byteOffset: Int64): ?Int64 {
        let lead = buffer[byteOffset]
        if (lead < 0x80) {
            return Some(1) // 0x00..0x7f: ASCII, the only single-byte form
        }
        // 0x80..0xbf is a stray continuation byte, 0xc0..0xc1 an overlong lead and 0xf5..0xff a
        // code point above U+10FFFF; none of them can start a valid sequence.
        if (lead < 0xc2 || lead > 0xf4) {
            return None
        }
        // 0xc2..0xdf encodes U+0080..U+07FF in two bytes, 0xe0..0xef three, 0xf0..0xf4 four.
        let length: Int64 = if (lead < 0xe0) {
            2
        } else if (lead < 0xf0) {
            3
        } else {
            4
        }
        // The second byte is a continuation 0x80..0xbf, narrowed where the lead byte would
        // otherwise allow an overlong form (0xe0, 0xf0), a surrogate (0xed) or a code point
        // above U+10FFFF (0xf4).
        let secondLow: Byte = if (lead == 0xe0) {
            0xa0
        } else if (lead == 0xf0) {
            0x90
        } else {
            0x80
        }
        let secondHigh: Byte = if (lead == 0xed) {
            0x9f
        } else if (lead == 0xf4) {
            0x8f
        } else {
            0xbf
        }
        // Bound by buffer.size, not endIndex: a sequence that started before endIndex may be
        // completed by stale bytes in the buffer, and that previously successful result must
        // stay unchanged.
        if (byteOffset + length > buffer.size || buffer[byteOffset + 1] < secondLow ||
            buffer[byteOffset + 1] > secondHigh) {
            return None
        }
        for (i in byteOffset + 2..byteOffset + length) {
            if (buffer[i] < 0x80 || buffer[i] > 0xbf) { // 0x80..0xbf: continuation byte
                return None
            }
        }
        return Some(length)
    }

    /*
     * Decodes the rune starting at `byteOffset`, or returns `None` if the bytes there are
     * not valid UTF-8. The scan must never throw: readln/readToEnd/readUntil document that
     * they return a String even for non-UTF-8 input, equivalent to String.fromUtf8Unchecked.
     */
    private func tryDecodeRune(byteOffset: Int64): ?(Rune, Int64) {
        if (let Some(_) <- isValidUtf8SequenceAt(byteOffset)) {
            return Some(Rune.fromUtf8(buffer, byteOffset)) // cannot throw: the bytes are valid
        }
        return None
    }

    /*
     * @returns utf8 position
     */
    private func findFirstOf(predicate: (Rune) -> Bool): ?Int64 {
        var byteOffset = startIndex
        while (byteOffset < endIndex) {
            match (tryDecodeRune(byteOffset)) {
                case Some((char, len)) =>
                    byteOffset += len
                    if (predicate(char)) {
                        return byteOffset
                    }
                case None =>
                    // an undecodable byte is one byte; the scan must never throw
                    byteOffset += 1
            }
        }
        return None
    }

    @OverflowWrapping
    unsafe func append(str: StructureString): Unit {
        let itemLen = Int64(str.length)
        this.reserve(itemLen)

        if (itemLen < 32) {
            for (i in 0..itemLen) {
                this.buffer[i + endIndex] = str.buffer.read(i)
            }
            this.endIndex += itemLen
            return
        }

        let data: CPointerHandle<UInt8> = acquireArrayRawData(this.buffer)
        let rc = memcpy_s(data.pointer + endIndex, UIntNative(buffer.size - endIndex), str.buffer,
            UIntNative(itemLen))
        releaseArrayRawData(data)
        if (rc != 0) {
            // never reaches here
            throw IllegalMemoryException("Failed to copy memory in console reader: error code '${rc}'.")
        }
        this.endIndex += itemLen
    }

    @OverflowThrowing
    private func reserve(addition: Int64): Unit {
        // |---------|------|---------|
        // 0       start   end     size-1
        let rightRemain = this.buffer.size - this.endIndex

        // if have enough space, do nothing
        if (rightRemain >= addition) {
            return
        }

        // if move data to head can make space, move data to head
        if (this.startIndex >= addition - rightRemain) {
            this.buffer.copyTo(this.buffer, startIndex, 0, this.endIndex - startIndex)
            this.endIndex -= startIndex
            this.startIndex = 0
            return
        }

        this.grow(this.buffer.size + addition)
    }

    @OverflowWrapping
    private func grow(minCapacity: Int64): Unit {
        let oldCapacity = this.buffer.size
        var newCapacity = oldCapacity + (oldCapacity >> 1)
        if (newCapacity < minCapacity) {
            newCapacity = minCapacity
        }

        var itemData = Array<UInt8>(newCapacity, repeat: 0)
        this.buffer.copyTo(itemData, this.startIndex, 0, this.endIndex - this.startIndex)
        this.buffer = itemData
        this.endIndex = this.endIndex - this.startIndex
        this.startIndex = 0
    }
}

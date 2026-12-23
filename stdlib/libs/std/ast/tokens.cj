/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package std.ast

import std.collection.ArrayList
import flatbuffers.*

public class TokensIterator <: Iterator<Token> {
    /* Fields */
    private var position: Int64 = -1
    private let data: Tokens

    /* Constructors */

    public init(tokens: Tokens) {
        data = tokens
    }

    /* Methods */

    /** Returns the current Option<Token>. */
    public func peek(): Option<Token> {
        if (position >= data.size || position < 0) {
            return None<Token>
        }
        return Some(data[position])
    }

    /** Returns true if current token is the kind, otherwise false. */
    public func seeing(kind: TokenKind): Bool {
        return match (this.peek()) {
            case Some(obj) => obj.kind == kind
            case None => false
        }
    }

    /** Returns next Option<Token>. */
    public func next(): Option<Token> {
        // This is not quite right. Why do we need to add a Token(END) in the end?
        if (position < data.size) {
            position = position + 1
        }
        return peek()
    }
}

// This function is used in macro desugar and we don't want this function be public,
// the implicit used functions must be toplevel so we encapsulate refreshPosition().
func refreshTokensPosition(tks: Tokens) {
    return tks.refreshPosition()
}

// used for quote desugar
func transformTokens<T>(input: T, tks: Tokens): Tokens {
    match (input) {
        case _: Tokens => Tokens().concat(tks)
        case _ => tks
    }
}

public open class Tokens <: ToString & Iterable<Token> & ToBytes {
    /* Invariant: `tokens` is immutable; after construction, we never alter its elements */

    /* Fields */
    protected var tokens: ArrayList<Token> = ArrayList<Token>(0)

    func refreshPosition() {
        var newTokens: ArrayList<Token> = ArrayList<Token>(0)
        for (tk in tokens) {
            newTokens.add(refreshPos(tk, tk.pos.fileID, tk.pos.line, tk.pos.column))
        }
        tokens = newTokens
        return this
    }

    /* Constructors */

    /** Create an empty tokens. */
    public init() {
    }

    /** Create a new tokens from tokens' bytes. */
    init(buf: Array<UInt8>) {
        if (buf.size == 0) {
            return
        }
        var off: Int64 = 0
        let sizeOfTokens: UInt32 = getUInt32(buf[off..off + 4])
        off = off + 4
        for (_ in 0..Int64(sizeOfTokens)) {
            let tokenId: UInt16 = getUInt16(buf[off..off + 2])
            off = off + 2
            let strLen = getUInt32(buf[off..off + 4])
            off = off + 4
            let value: String = getString(buf, off, strLen)
            off = off + value.size
            let fileID: UInt32 = getUInt32(buf[off..off + 4])
            off = off + 4
            let line: Int32 = getInt32(buf[off..off + 4])
            off = off + 4
            let column: Int32 = getInt32(buf[off..off + 4])
            off = off + 4
            var tokenKind = getTokenKind(tokenId)
            let isSingle: UInt16 = getUInt16(buf[off..off + 2])
            if (tokenKind == STRING_LITERAL && isSingle == 1) {
                tokenKind = SINGLE_QUOTED_STRING_LITERAL
            }
            off = off + 2
            var token: Token = Token(tokenKind, value, fileID, line, column)
            if (isSingle == 1) {
                token.isSingleQuote = true
            }
            if (tokenKind == TokenKind.MULTILINE_RAW_STRING) {
                token.delimiterNum = getUInt16(buf[off..off + 2])
                off = off + 2
            }
            tokens.add(token)
        }
    }

    /** Create a new tokens from token array. */
    public init(tokArray: Array<Token>) {
        tokens.add(all: tokArray)
    }

    /** Create a new tokens from token array. */
    public init(tokArrayList: ArrayList<Token>) {
        // We need to copy the elements over in order to guarantee the invariant
        // that `tokens` is immutable.
        tokens.add(all: tokArrayList)
    }

    /* Methods */

    /** Returns the size of tokens. */
    public open prop size: Int64 {
        get() {
            return tokens.size
        }
    }

    /** Returns the token from the index, if the index is out of bound or its element is null then throws IndexOutOfBoundsException. */
    public open func get(index: Int64): Token {
        if (index < 0 || index >= tokens.size) {
            throw IndexOutOfBoundsException("Index '${index}' is out of bounds: tokens size is '${tokens.size}'.")
        }
        return tokens[index]
    }

    /** Returns an iterator over the tokens. */
    public func iterator(): TokensIterator {
        return TokensIterator(this)
    }

    /** Returns the concatenation of this Tokens and the argument. */
    public func concat(tokens: Tokens): Tokens {
        return ConcatTokens(this, tokens)
    }

    /* Operator functions */

    /** Returns the token at the specified index. */
    public operator func [](index: Int64): Token {
        return this.get(index)
    }

    public open operator func [](range: Range<Int64>): Tokens {
        return Tokens(tokens[range])
    }

    /** Returns a tokens which is the result of concatenating `ts1` and `ts2`. */
    public operator func +(r: Tokens): Tokens {
        return this.concat(r)
    }

    /** Returns a tokens which is the result of concatenating `ts1` and `t2`. */
    public operator func +(r: Token): Tokens {
        var rts: Tokens = Tokens(Array<Token>(1, repeat: r))
        return this.concat(rts)
    }

    /** Returns current tokens which is the result of concatenating this and `tks`. */
    public open func append(tokens: Tokens): Tokens {
        if (!(tokens is ConcatTokens)) {
            this.tokens.add(all: tokens.tokens)
            return this
        }
        for (tk in tokens) {
            this.tokens.add(tk)
        }
        return this
    }

    /** Returns current tokens which is the result of concatenating this and `tk`. */
    public open func append(token: Token): Tokens {
        tokens.add(token)
        return this
    }

    public func append(node: Node): Tokens {
        this.append(node.toTokens())
        return this
    }

    public func remove(index: Int64): Tokens {
        /** The field `tokens` of ConcatTokens is always empty. */
        if (this is ConcatTokens) {
            return this[..index] + this[(index + 1)..]
        }
        tokens.remove(at: index)
        return this
    }

    /** Print the information of this tokens. */
    public func dump(): Unit {
        for (tk in this) {
            tk.dump()
        }
    }

    /**
     * Convert Tokens to source text.
     *
     * String-family token bodies are confined at this rendering boundary: a
     * body that cannot re-lex to the same token inside its quotes (a value
     * carrying a bare quote mark, a raw line break, an unescaped triple-quote
     * run (including a trailing quote run joining the appended closing
     * quotes), an unterminated `${`, or a raw-string value whose
     * closing-delimiter sequence appears in the value — none of which real
     * lexing can produce) is escaped here, and MULTILINE_RAW_STRING rendering
     * picks a delimiter long enough that no quote-mark + '#' run inside the
     * value can close the literal. Tokens
     * produced by real lexing render byte for byte as before. This keeps
     * regenerated fragments free of content injection; code that compares the
     * rendered text of such hand-constructed values verbatim needs to adapt.
     *
     * @throws IllegalMemoryException when the native byte buffer or the
     * space-flag buffer cannot be allocated.
     */
    public func toString(): String {
        // This API is just for pretty printing. Do not use this for production code.
        // For example, prviously if we have a MULTILINE_RAW_STRING Token:  #"hello\123"#
        // When we toSting that Token, we get: "hello\123", which is wrong, and will cause
        // a internal compiler error when lexing. I have fixed that in tokenToString function,
        // but still, be careful when you use this API.
        if (size == 0) {
            return ""
        } else if (size == 1) {
            return tokenToString(this[0])
        }
        // Snapshot the tokens first: `Tokens` is mutable through `append`/`remove`,
        // and every bound below must stay consistent with the snapshot, otherwise
        // a concurrent resize would cause native out-of-bounds access (TOCTOU
        // between snapshot and use). If a concurrent `remove` happens during the
        // copy itself, `this[i]` throws and no native buffer below is ever reached.
        return renderSnapshot(Array<Token>(size, {i => this[i]}))
    }

    /**
     * Render an immutable token snapshot with the space flags computed by
     * CJ_CheckAddSpace. The snapshot array fixes every bound, so concurrent
     * mutation of the source Tokens can no longer desynchronize the native
     * buffers. Both native buffers are bound as try-with-resources and
     * released on every exit path, matching the pattern in diag_report.cj.
     *
     * @throws IllegalMemoryException when the native byte buffer or the
     * space-flag buffer cannot be allocated.
     */
    private func renderSnapshot(snapshot: Array<Token>): String {
        var rendered: String = ""
        unsafe {
            try (tokBytes = unsafePointerCastFromUint8Array(Tokens(snapshot).toBytes()).asResource(),
                spaceFlag = LibC.malloc<Bool>(count: snapshot.size).asResource()) {
                if (spaceFlag.value.isNull()) {
                    throw IllegalMemoryException("Failed to allocate memory in 'Tokens.toString()'.")
                }
                CJ_CheckAddSpace(tokBytes.value, spaceFlag.value)
                var toStr: String = ""
                var indent = 0 // cjlint-ignore !G.VAR.02 indent is the loop-carried brace-nesting depth; it must survive across iterations and cannot be declared inside the for body
                for (loop in 0..snapshot.size) {
                    if (snapshot[loop].kind == TokenKind.RCURL && indent > 0) {
                        indent = indent - 1
                    }
                    // add indentation string
                    if (loop != 0 && snapshot[loop - 1].kind == TokenKind.NL) {
                        toStr = toStr + "    " * indent
                    }
                    if (snapshot[loop].kind == TokenKind.LCURL) {
                        indent = indent + 1
                    }
                    toStr = toStr + tokenToString(snapshot[loop])
                    // add space
                    if (spaceFlag.value.read(loop)) {
                        toStr = toStr + " "
                    }
                }
                rendered = toStr
            }
        }
        return rendered
    }

    public func toBytes(): Array<UInt8> {
        let numberOfTokens: Int64 = this.size
        if (numberOfTokens == 0) {
            return Array<UInt8>(0, {_ => 0})
        }

        let size = getSize()
        let arr = Array<UInt8>(size, repeat: 0)
        var start = 0

        start = castUInt32ToBytes(arr, start, UInt32(numberOfTokens))

        for (i in 0..numberOfTokens) {
            start = this[i].toBytes(arr, start)
        }

        return arr
    }

    func toBytes(startFrom: Int64): Array<UInt8> {
        let numberOfTokens: Int64 = this.size - startFrom
        if (numberOfTokens <= 0) {
            return Array<UInt8>(0, {_ => 0})
        }

        let size = getSize(startFrom: startFrom)
        let arr = Array<UInt8>(size, repeat: 0)
        var start = 0

        start = castUInt32ToBytes(arr, start, UInt32(numberOfTokens))

        for (i in startFrom..this.size) {
            start = this[i].toBytes(arr, start)
        }

        return arr
    }

    func getSize(startFrom!: Int64 = 0) {
        let numberOfTokens: Int64 = this.size
        var size = 0;
        for (i in startFrom..numberOfTokens) {
            size += this[i].getSize()
        }
        let size_numberOfTokens = 4
        return size + size_numberOfTokens
    }
}

// Renders a single-line string-family token body between quote marks. Bodies
// that cannot break out of the literal on re-lex — the case for every token
// produced by real lexing — are rendered verbatim; interpolation holes are
// mirrored exactly like the real lexer when `aware` is set, so real
// interpolated tokens keep rendering byte for byte. Otherwise the minimal set
// of breakout runes is escaped (backslash, quote, CR/LF), while escape
// sequences the real lexer accepts are kept verbatim so they still re-lex to
// the same content; such values cannot come from a legal token stream, so
// rendering them never breaks out of the literal.
func appendBodyEscape(runes: Array<Rune>, start: Int64, out: StringBuilder): Int64 {
    if (start + 1 < runes.size && isLegalEscapeStart(runes[start + 1])) {
        if (runes[start + 1] == r'u') {
            let end = skipUnicodeEscape(runes, start + 2)
            if (end > 0) {
                for (k in start..end) {
                    out.append(runes[k])
                }
                return end
            }
        } else {
            out.append(runes[start])
            out.append(runes[start + 1])
            return start + 2
        }
    }
    // A lone trailing backslash would escape the closing quote, and an
    // unrecognized escape would fail to re-lex; two backslashes re-lex to
    // the same single backslash.
    out.append(r'\\')
    out.append(r'\\')
    return start + 1
}

func appendQuoteRun(runes: Array<Rune>, start: Int64, out: StringBuilder): Int64 {
    var runEnd = start + 1
    while (runEnd < runes.size && runes[runEnd] == runes[start]) {
        runEnd += 1
    }
    // A run touching the body end joins the appended closing triple, so every
    // quote of a trailing run must be escaped; interior runs only need every
    // second quote escaped to break triples up.
    for (j in start..runEnd) {
        if (runEnd == runes.size || (j - start) % 2 == 1) {
            out.append(r'\\')
        }
        out.append(runes[j])
    }
    return runEnd
}

func safeQuotedBody(v: String, quoteMark: Rune, aware: Bool): String {
    if (checkStringBody(v, quoteMark, aware)) {
        return v
    }
    let runes: Array<Rune> = v.toRuneArray()
    let out = StringBuilder()
    var i = 0
    while (i < runes.size) {
        let c = runes[i]
        if (c == r'\\') {
            // Well-formed escape sequences are kept verbatim; only
            // unrecognized escapes and a trailing lone backslash are doubled.
            i = appendBodyEscape(runes, i, out)
        } else if (c == quoteMark) {
            out.append(r'\\')
            out.append(c)
            i += 1
        } else if (c == r'\n' || c == r'\r') {
            // A raw line break corrupts a single-line literal; the escape
            // sequences re-lex to the same characters.
            out.append(r'\\')
            out.append(if (c == r'\n') { r'n' } else { r'r' })
            i += 1
        } else if (aware && c == r'$') {
            // An unpaired `${` in a fallback body would open an interpolation
            // hole the re-lexer cannot close; `\$` is a legal escape
            // (Lexer.cpp ProcessEscape) and never starts a hole.
            out.append(r'\\')
            out.append(c)
            i += 1
        } else {
            out.append(c)
            i += 1
        }
    }
    return out.toString()
}

// Renders a multiline string token body inside triple quotes. Bodies without
// an unescaped run of three quote marks and without a trailing lone backslash
// — the case for every token produced by real lexing — are rendered verbatim;
// interpolation holes are mirrored like the real lexer when `aware` is set.
// Otherwise every second quote mark of each unescaped run is escaped so no
// terminator sequence can form, and the trailing backslash is doubled.
func safeMultilineBody(v: String, quoteMark: Rune, aware: Bool): String {
    if (checkMultilineStringBody(v, quoteMark, aware)) {
        return v
    }
    let runes: Array<Rune> = v.toRuneArray()
    let out = StringBuilder()
    var i = 0
    while (i < runes.size) {
        let c = runes[i]
        if (c == r'\\') {
            // Well-formed escape sequences are kept verbatim; only
            // unrecognized escapes and a trailing lone backslash are doubled.
            i = appendBodyEscape(runes, i, out)
        } else if (aware && c == r'$') {
            // An unpaired `${` in a fallback body would open an interpolation
            // hole the re-lexer cannot close; `\$` is a legal escape
            // (Lexer.cpp ProcessEscape) and never starts a hole.
            out.append(r'\\')
            out.append(c)
            i += 1
        } else if (c == quoteMark) {
            i = appendQuoteRun(runes, i, out)
        } else {
            out.append(c)
            i += 1
        }
    }
    return out.toString()
}

func tokenToString(tk: Token): String {
    var ret: String = " "
    let quoteMark: String = if (tk.isSingleQuote) {
        "\'"
    } else {
        "\""
    }
    let quoteRune: Rune = if (tk.isSingleQuote) {
        r'\''
    } else {
        r'"'
    }
    if (tk.kind == TokenKind.MULTILINE_RAW_STRING) {
        // The value is rendered verbatim between quote marks followed by
        // delimiterNum '#' characters. Pick a delimiter count no
        // quoteMark + '#' run inside the value can terminate, so a forged or
        // stale value (including delimiterNum zero) cannot break out of the
        // literal when re-lexed. Values produced by real lexing already
        // satisfy this invariant and keep rendering with their own
        // delimiterNum, byte for byte as before. A trailing backslash keeps
        // the historical shielded rendering: the shielded text cannot re-lex
        // (the `#\` prefix is not a valid raw-string opening), so it fails
        // closed and never injects; preserving it keeps every legal token's
        // rendering byte for byte as before.
        let need = maxRawStringRun(tk.value, quoteRune) + 1
        var cnt: Int64 = if (Int64(tk.delimiterNum) > need) { Int64(tk.delimiterNum) } else { need }
        var delimiter: String = ""
        while (cnt > 0) {
            delimiter += "#"
            cnt--
        }
        if (tk.value.endsWith("\\")) {
            ret = delimiter + "\\" + quoteMark + tk.value + "\\" + quoteMark + delimiter
        } else {
            ret = delimiter + quoteMark + tk.value + quoteMark + delimiter
        }
    } else if (tk.kind == TokenKind.MULTILINE_STRING) {
        // Interpolation-hole mirroring only for the real-lexer configuration
        // (double-quote style); flipped multiline tokens take the
        // conservative path.
        ret = quoteMark + quoteMark + quoteMark + "\n" +
            safeMultilineBody(tk.value, quoteRune, !tk.isSingleQuote) +
            quoteMark + quoteMark + quoteMark
    } else if (tk.kind == TokenKind.STRING_LITERAL || tk.kind == TokenKind.SINGLE_QUOTED_STRING_LITERAL) {
        // Both single-line string kinds mirror interpolation holes for both
        // quote styles (the lexer scans `${` for every non-J quote), so
        // real-lexed bodies — including single-quoted strings that reached
        // this kind through byte-stream deserialization — keep rendering
        // byte for byte; only bodies the mirror cannot consume with certainty
        // take the escaping fallback.
        ret = quoteMark + safeQuotedBody(tk.value, quoteRune, true) + quoteMark
    } else if (tk.kind == TokenKind.JSTRING_LITERAL) {
        // Values ending with a backslash keep the historical shielded
        // rendering (including its `J\` / `\"` shields) only when the body is
        // escape-consistent — every quote and newline escaped, every
        // backslash part of an escape the real lexer accepts, as in `J"a\\"`
        // whose raw text ends with the second backslash of an escape pair —
        // so real-lexer bodies keep rendering byte for byte. A body carrying
        // a bare quote or newline can never come from real lexing, and the
        // verbatim historical path would let it terminate the literal early,
        // so it takes the safe rendering instead. J-strings never
        // interpolate, so no hole mirroring.
        if (tk.value.endsWith("\\") && checkStringBody(tk.value, quoteRune, false)) {
            ret = "J\\" + quoteMark + tk.value + "\\" + quoteMark
        } else {
            ret = "J" + quoteMark + safeQuotedBody(tk.value, quoteRune, false) + quoteMark
        }
    } else if (tk.kind == TokenKind.RUNE_LITERAL) {
        ret = "r" + quoteMark + safeQuotedBody(tk.value, quoteRune, false) + quoteMark
    } else {
        ret = tk.value
    }
    return ret
}

class ConcatTokens <: Tokens {
    /* Invariant: by construction, the `tokens` field inherited from Tokens is always empty. */
    /* Invariant: `cachedSize` is the `leftChild.size + rightChild.size` */

    /* Fields */
    private let leftChild: Tokens
    private var rightChild: Tokens
    private var cachedSize: Int64

    /* Constructors */

    /** Create a concatenation between a left Tokens subtree and a right Tokens subtree. */
    init(lc: Tokens, rc: Tokens) {
        // In the long run, we can do more here to balance the resulting tree. See AVL trees
        // and red-black trees. This makes a difference, because successive concatenation
        // tends to create left-leaning trees: (((ts1 + ts2) + ts3) + ts4) + ...

        leftChild = lc
        rightChild = rc
        cachedSize = leftChild.size + rightChild.size
    }

    /* Methods */

    /** Returns the size of tokens. */
    public override prop size: Int64 {
        get() {
            return cachedSize
        }
    }

    /** Returns the token from the index, if the index is out of bound or its element is null then throws IndexOutOfBoundsException. */
    public override func get(index: Int64): Token {
        if (index < 0 || index >= size) {
            throw IndexOutOfBoundsException("Index '${index}' is out of bounds: size is '${size}'.")
        }
        let leftChildSize = leftChild.size
        if (index < leftChildSize) {
            return leftChild[index]
        } else {
            return rightChild[index - leftChildSize]
        }
    }

    /**
     * @throws IllegalArgumentException if the `step` of `range` is not equal to 1.
     * @throws IndexOutOfBoundsException if the `range` is invalid.
     */
    public operator func [](range: Range<Int64>): Tokens {
        if (range.step != 1) {
            throw IllegalArgumentException("Illegal step '${range.step}': step must be 1.")
        }

        let start = if (range.hasStart) {
            range.start
        } else {
            0
        }

        let end = if (range.hasEnd) {
            if (range.isClosed) {
                range.end + 1
            } else {
                range.end
            }
        } else {
            size
        }

        if (start < 0 || end < start || end > size) {
            throw IndexOutOfBoundsException(
                "The length of the array is '${size}', but the actual range is [${start}, ${end}).")
        }

        let leftChildSize = leftChild.size

        if (end <= leftChildSize) {
            return leftChild[start..end]
        } else if (start >= leftChildSize) {
            return rightChild[(start - leftChildSize)..(end - leftChildSize)]
        } else {
            return leftChild[start..leftChildSize] + rightChild[0..(end - leftChildSize)]
        }
    }

    /** Returns current ConcatTokens which is the result of concatenating leftChild + rightChild + tks. */
    public override func append(tks: Tokens): Tokens {
        rightChild = rightChild + tks
        cachedSize += tks.size
        return this
    }

    /** Returns current ConcatTokens which is the result of concatenating leftChild + rightChild + tk. */
    public override func append(tk: Token): Tokens {
        rightChild = rightChild + tk
        cachedSize += 1
        return this
    }
}

/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package std.ast

import std.collection.ArrayList

const NUM_SPACES: UInt16 = 2

func isValidPosition(pos: ASTFormat_Position): Bool {
    if (pos.line == 0 && pos.column == 0) {
        return false
    }
    return true
}

func isValidPosition(tk: Token): Bool {
    if (tk.pos.line == 0 && tk.pos.column == 0) {
        return false
    }
    return true
}

func isValidToken(tk: Token): Bool {
    return tk.kind != TokenKind.ILLEGAL
}

func getNodeBeginPos(nodeBase: Option<ASTFormat_NodeBase>): ASTFormat_Position {
    return match (nodeBase) {
        case Some(v) => v.GetBegin()
        case None => throw ParseASTException("'Node' has no begin position.")
    }
}

func getOperaterKindOrIdentTokens(opKind: Int32, pos: ASTFormat_Position, ident: Tokens): Tokens {
    let identifierTokens: Tokens = match (getTokenKind(UInt16(opKind))) {
        case NOT => Tokens().append(Token(TokenKind.NOT).addPosition(pos))
        case ADD => Tokens().append(Token(TokenKind.ADD).addPosition(pos))
        case SUB => Tokens().append(Token(TokenKind.SUB).addPosition(pos))
        case EXP => Tokens().append(Token(TokenKind.EXP).addPosition(pos))
        case MUL => Tokens().append(Token(TokenKind.MUL).addPosition(pos))
        case DIV => Tokens().append(Token(TokenKind.DIV).addPosition(pos))
        case MOD => Tokens().append(Token(TokenKind.MOD).addPosition(pos))
        case LT => Tokens().append(Token(TokenKind.LT).addPosition(pos))
        case LE => Tokens().append(Token(TokenKind.LE).addPosition(pos))
        case GT => Tokens().append(Token(TokenKind.GT).addPosition(pos))
        case BITAND => Tokens().append(Token(TokenKind.BITAND).addPosition(pos))
        case BITOR => Tokens().append(Token(TokenKind.BITOR).addPosition(pos))
        case BITXOR => Tokens().append(Token(TokenKind.BITXOR).addPosition(pos))
        case LSHIFT => Tokens().append(Token(TokenKind.LSHIFT).addPosition(pos))
        case EQUAL => Tokens().append(Token(TokenKind.EQUAL).addPosition(pos))
        case NOTEQ => Tokens().append(Token(TokenKind.NOTEQ).addPosition(pos))
        case RSHIFT => Tokens().append(Token(TokenKind.RSHIFT).addPosition(pos))
        case GE => Tokens().append(Token(TokenKind.GE).addPosition(pos))
        case LSQUARE => Token(TokenKind.LSQUARE).addPosition(pos) + Token(TokenKind.RSQUARE).addPosition(pos.fileId,
            pos.line, pos.column + 1)
        case LPAREN => Token(TokenKind.LPAREN).addPosition(pos) + Token(TokenKind.RPAREN).addPosition(pos.fileId,
            pos.line, pos.column + 1)
        case _ => ident
    }
    return identifierTokens
}

func getIndent(indent: UInt16): String {
    return String(Array<Rune>(Int64(indent * NUM_SPACES), repeat: r' '))
}

func getTokenIndent(name: String, tk: Token, indent: UInt16, noNameIndent!: Bool = false, index!: Option<Int64> = None): String {
    var ret: String = ""
    if (!isValidToken(tk) || (tk.value.isEmpty() && tk.pos.fileID != 1)) {
        return ret
    }
    var nameIndent = indent
    if (noNameIndent) {
        nameIndent = 0
    }
    match (index) {
        case Some(v) => ret += getIndent(nameIndent) + "${name}: ${v}, Token {\n"
        case None => ret += getIndent(nameIndent) + "${name}: Token {\n"
    }
    var value = tk.value
    if (value == "\n") {
        value = "\\n"
    }
    ret += getIndent(indent + 1) + "value: \"${value}\"\n"
    ret += getIndent(indent + 1) + "kind: ${tk.kind.toString()}\n"
    if (!isValidPosition(tk) || tk.pos.fileID != 1) {
        ret += getIndent(indent) + "}\n"
        return ret
    }
    ret += getIndent(indent + 1) + "pos: ${tk.pos.line}: ${tk.pos.column}\n"
    ret += getIndent(indent) + "}\n"
    return ret
}

func dumpNodes<N>(name: String, contents: ArrayList<N>, indent: UInt16): String where N <: Node {
    var ret = ""
    for (i in 0..contents.size) {
        ret += getIndent(indent) + "${name}: ${i}, "
        ret += contents[i].dump(indent)
    }
    return ret
}

/**
 * Return true if two tokens are considered equal somehow(exclude NL, END and position info).
 */
public func compareTokens(tokens1: Tokens, tokens2: Tokens): Bool {
    /** Delete newline token first. */
    func rmNewlineEnd(input: Tokens): Tokens {
        var tokenArr: Tokens = Tokens()
        var iterator = input.iterator()
        while (true) {
            match (iterator.next()) {
                case None => break
                case Some(obj) where obj.kind != TokenKind.NL && obj.kind != TokenKind.END => tokenArr.append(obj);
                case _ => ()
            }
        }
        return tokenArr
    }
    var tokens1_: Tokens = rmNewlineEnd(tokens1)
    var tokens2_: Tokens = rmNewlineEnd(tokens2)

    /* Compare tokens. */
    var size1: Int64 = tokens1_.size
    var size2: Int64 = tokens2_.size
    if (size1 != size2) {
        return false
    }
    for (i in 0..size1) {
        var token1 = tokens1_[i]
        var token2 = tokens2_[i]
        /* Skip the check for position. */
        if (token1.kind != token2.kind || token1.value != token2.value) {
            return false
        }
    }
    return true
}

// ---- render-time verbatim checks (mirror of the real lexer) ----
//
// These helpers decide whether a string-family token body can be rendered
// verbatim between quote marks and still re-lex to exactly the same token.
// They mirror the real lexer (Lexer.cpp):
//  - ScanStringOrJString / ScanMultiLineString: outside an interpolation
//    hole, an unescaped quoteMark terminates the literal, a raw line break is
//    illegal in single-line literals, escape pairs (backslash + rune) are
//    consumed, and a trailing lone backslash would escape the closing quote;
//  - ScanInterpolationStringLiteralHoleBalancedText: inside a `${...}` hole
//    the backslash is a PLAIN character, nested strings / block comments /
//    brace nesting are consumed whole, and only a depth-0 `}` closes the
//    hole.
//
// Every construct the hole scanner can encounter is mirrored (nested
// single-line strings, nested triple-quoted strings, line and block comments,
// brace nesting, escape pairs), except `##` raw strings inside a hole, which
// the real lexer always rejects (the hole scanner's raw-string branch fails
// on every path) and which therefore always take the escaping fallback; the
// only other "not verbatim" outcome left is a construct that cannot terminate
// within the value (EOF), which the real lexer also rejects. The fallback can
// only over-escape (safe direction), never under-escape.
//
// Interpolation awareness must only be enabled for configurations the real
// lexer scans with interpolation support: STRING_LITERAL and
// SINGLE_QUOTED_STRING_LITERAL (any quote style, ScanStringOrJString processes
// `${` for every quote when the literal is not a J-string; the single-quote
// deserialization mapping preserves the same value space and quote semantics)
// and MULTILINE_STRING with the default double-quote style
// (ScanMultiLineString). JSTRING_LITERAL never interpolates (`${` is plain
// text when isJString), rune literals have no interpolation at all, and
// flipped multiline tokens are not real-lexer products.

// Skip to the matching close of an interpolation hole whose `${` has just
// been consumed (index points at the first hole rune). Returns the index just
// past the closing `}`, or -1 when the hole cannot be consumed with
// certainty (conservative: the caller must not render verbatim).
func skipNestedHoleString(runes: Array<Rune>, open: Int64, mark: Rune): Int64 {
    if (open + 2 < runes.size && runes[open + 1] == mark && runes[open + 2] == mark) {
        return skipNestedMultilineString(runes, open, mark)
    }
    return skipNestedQuotedString(runes, open, mark)
}

func skipHoleBlockComment(runes: Array<Rune>, open: Int64): Int64 {
    var j = open + 2
    while (j + 1 < runes.size && !(runes[j] == r'*' && runes[j + 1] == r'/')) {
        j += 1
    }
    if (j + 1 >= runes.size) {
        return -1
    }
    return j + 2
}

func skipHoleLineComment(runes: Array<Rune>, open: Int64): Int64 {
    var j = open + 2
    while (j < runes.size && runes[j] != r'\n') {
        j += 1
    }
    return j
}

func skipInterpolationHole(runes: Array<Rune>, start: Int64, allowNewline: Bool): Int64 {
    var i = start
    var depth: Int64 = 1 // cjlint-ignore !G.VAR.02 brace depth is loop-carried like the real lexer's hole scan
    while (depth > 0 && i < runes.size) {
        let c = runes[i]
        if (c == r'"' || c == r'\'') {
            let end = skipNestedHoleString(runes, i, c)
            if (end < 0) {
                return -1
            }
            i = end
        } else if (c == r'#' && i + 1 < runes.size && runes[i + 1] == r'#') {
            // Raw strings inside a hole are never a real-lexer product.
            return -1
        } else if (c == r'/' && i + 1 < runes.size && runes[i + 1] == r'*') {
            let end = skipHoleBlockComment(runes, i)
            if (end < 0) {
                return -1
            }
            i = end
        } else if (c == r'/' && i + 1 < runes.size && runes[i + 1] == r'/') {
            if (!allowNewline) {
                return -1
            }
            i = skipHoleLineComment(runes, i)
        } else if (c == r'{') {
            depth += 1
            i += 1
        } else if (c == r'}') {
            depth -= 1
            i += 1
        } else if ((c == r'\n' || c == r'\r') && !allowNewline) {
            return -1
        } else {
            i += 1
        }
    }
    return if (depth == 0) { i } else { -1 }
}

// Consume a nested single-line quoted string starting at `open` (runes[open]
// is the opening quote). Mirrors ScanStringOrJString: escape pairs are
// consumed, a raw quote closes, raw line breaks are illegal in single-line
// nested strings regardless of the outer literal (ScanStringOrJString has no
// newline allowance), and `${` opens a nested hole. Returns the index just
// past the closing quote, or -1 when consumption is not certain.
func skipNestedQuotedString(runes: Array<Rune>, open: Int64, mark: Rune): Int64 {
    var i = open + 1
    while (i < runes.size) {
        let c = runes[i]
        if (c == r'\\') {
            if (i + 1 >= runes.size) {
                return -1
            }
            i += 2
        } else if (c == mark) {
            return i + 1
        } else if (c == r'\n' || c == r'\r') {
            return -1
        } else if (c == r'$' && i + 1 < runes.size && runes[i + 1] == r'{') {
            let end = skipInterpolationHole(runes, i + 2, false)
            if (end < 0) {
                return -1
            }
            i = end
        } else {
            i += 1
        }
    }
    return -1
}

// Consume a nested triple-quoted string starting at `open` (runes[open] is
// the first of the three quotes). Mirrors ScanMultiLineString: escape pairs
// are consumed, an unescaped run of exactly three closing quotes terminates,
// raw line breaks are always legal, and `${` opens an interpolation hole
// (line breaks allowed inside multiline interpolation). Returns the index
// just past the closing triple, or -1 on EOF / uncertain consumption.
func skipNestedMultilineString(runes: Array<Rune>, open: Int64, mark: Rune): Int64 {
    var i = open + 3
    while (i < runes.size) {
        let c = runes[i]
        if (c == r'\\') {
            if (i + 1 >= runes.size) {
                return -1
            }
            i += 2
        } else if (c == mark && i + 2 < runes.size && runes[i + 1] == mark && runes[i + 2] == mark) {
            return i + 3
        } else if (c == r'$' && i + 1 < runes.size && runes[i + 1] == r'{') {
            let end = skipInterpolationHole(runes, i + 2, true)
            if (end < 0) {
                return -1
            }
            i = end
        } else {
            i += 1
        }
    }
    return -1
}

// Escape sequences the real lexer accepts inside string bodies (Lexer.cpp
// IsLegalEscape / ProcessEscape / ProcessUnicodeEscape): a single escape char
// from `t b r n f v 0 ' " \ $`, or the `\u{…}` form (1..8 hex digits).
func isLegalEscapeStart(c: Rune): Bool {
    return c == r't' || c == r'b' || c == r'r' || c == r'n' || c == r'f' ||
        c == r'v' || c == r'0' || c == r'\'' || c == r'"' || c == r'\\' ||
        c == r'$' || c == r'u'
}

func isHexRune(c: Rune): Bool {
    return (c >= r'0' && c <= r'9') || (c >= r'a' && c <= r'f') || (c >= r'A' && c <= r'F')
}

// Mirrors Lexer.cpp ProcessUnicodeEscape: `{`, 1..8 hex digits, `}`. `start`
// points at the rune right after the `u`. Returns the index just past the
// closing `}`, or -1 when the form is not well-formed.
func skipUnicodeEscape(runes: Array<Rune>, start: Int64): Int64 {
    if (start >= runes.size || runes[start] != r'{') {
        return -1
    }
    var i = start + 1
    var hexNum = 0
    while (i < runes.size && hexNum < 8 && isHexRune(runes[i])) {
        i += 1
        hexNum += 1
    }
    if (hexNum == 0 || i >= runes.size || runes[i] != r'}') {
        return -1
    }
    return i + 1
}

/**
 * Check whether a quoted string token body can be rendered verbatim between
 * quote marks without breaking out of the literal when the token stream is
 * re-lexed: a raw quote character or newline terminates or corrupts the
 * literal, a trailing lone backslash would escape the closing quote, and a
 * backslash opening an escape sequence the real lexer does not accept (e.g.
 * `\q`, or a malformed `\u`) would make the re-lexed token differ or fail.
 * When `aware` is set, an unescaped `${` opens an interpolation hole that is
 * mirrored exactly like the real lexer: quotes, nested strings, comments and
 * braces inside the hole never terminate the outer literal. Bodies the
 * mirror cannot consume with certainty are reported as not verbatim so the
 * renderer falls back to escaping.
 */
func checkStringBody(v: String, quoteMark: Rune, aware: Bool): Bool {
    // Lookahead scan over the rune array keeps all loop-local state inside
    // the loop: an escaped rune (backslash + any rune) can neither terminate
    // the literal nor start interpolation, so the quote/newline checks below
    // only see unescaped runes.
    let runes: Array<Rune> = v.toRuneArray()
    var i = 0
    while (i < runes.size) {
        let c = runes[i]
        if (c == r'\\') {
            if (i + 1 >= runes.size) {
                // A trailing lone backslash would escape the closing quote
                // and can never lex legally.
                return false
            }
            // A backslash followed by a raw newline cannot be re-lexed inside
            // a single-line string literal and would corrupt the token stream.
            if (runes[i + 1] == r'\n' || runes[i + 1] == r'\r') {
                return false
            }
            // An escape sequence the real lexer rejects would make the
            // verbatim rendering differ from the stored token (or fail to
            // re-lex at all), so it cannot render verbatim.
            if (!isLegalEscapeStart(runes[i + 1])) {
                return false
            }
            if (runes[i + 1] == r'u') {
                let end = skipUnicodeEscape(runes, i + 2)
                if (end < 0) {
                    return false
                }
                i = end
            } else {
                i += 2
            }
        } else if (c == quoteMark || c == r'\n' || c == r'\r') {
            // A raw quote or newline terminates or corrupts the literal.
            return false
        } else if (aware && c == r'$' && i + 1 < runes.size && runes[i + 1] == r'{') {
            let end = skipInterpolationHole(runes, i + 2, false)
            if (end < 0) {
                return false
            }
            i = end
        } else {
            i += 1
        }
    }
    return true
}

/**
 * Check whether a multiline string token body can be rendered verbatim inside
 * triple quotes without breaking out of the literal when re-lexed: three
 * consecutive unescaped quote marks terminate the literal, and a trailing
 * lone backslash would escape the closing quotes. Raw newlines are fine (it
 * is a multiline literal) and escape sequences are skipped, matching what the
 * lexer stores. When `aware` is set, `${...}` holes are mirrored like the
 * real lexer (see checkStringBody).
 */
func safeMultilineTrailingQuotes(runes: Array<Rune>, quoteMark: Rune): Bool {
    var tailQuotes = 0
    var j = runes.size - 1
    while (j >= 0 && runes[j] == quoteMark) {
        tailQuotes += 1
        j -= 1
    }
    if (tailQuotes == 0) {
        return true
    }
    var backslashes = 0
    while (j >= 0 && runes[j] == r'\\') {
        backslashes += 1
        j -= 1
    }
    return tailQuotes == 1 && backslashes % 2 == 1
}

func checkMultilineBodyRunes(runes: Array<Rune>, quoteMark: Rune, aware: Bool): Bool {
    var i = 0
    while (i < runes.size) {
        let c = runes[i]
        if (c == r'\\') {
            if (i + 1 >= runes.size || !isLegalEscapeStart(runes[i + 1])) {
                return false
            }
            if (runes[i + 1] == r'u') {
                let end = skipUnicodeEscape(runes, i + 2)
                if (end < 0) {
                    return false
                }
                i = end
            } else {
                i += 2
            }
        } else if (c == quoteMark) {
            var runEnd = i + 1
            while (runEnd < runes.size && runes[runEnd] == quoteMark) {
                runEnd += 1
            }
            if (runEnd - i >= 3) {
                return false
            }
            i = runEnd
        } else if (aware && c == r'$' && i + 1 < runes.size && runes[i + 1] == r'{') {
            let end = skipInterpolationHole(runes, i + 2, true)
            if (end < 0) {
                return false
            }
            i = end
        } else {
            i += 1
        }
    }
    return true
}

func checkMultilineStringBody(v: String, quoteMark: Rune, aware: Bool): Bool {
    let runes: Array<Rune> = v.toRuneArray()
    if (!safeMultilineTrailingQuotes(runes, quoteMark)) {
        return false
    }
    return checkMultilineBodyRunes(runes, quoteMark, aware)
}

/**
 * Return the maximum number of consecutive '#' runes that immediately follow
 * `quoteMark` anywhere in `v`. Rendering a raw string token with more '#'
 * delimiters than this guarantees that no closing-delimiter sequence can form
 * inside the body when the token stream is re-lexed.
 */
func maxRawStringRun(v: String, quoteMark: Rune): Int64 {
    // Checking each occurrence of quoteMark independently keeps all loop-local
    // state inside the loop.
    let runes: Array<Rune> = v.toRuneArray()
    var maxRun: Int64 = 0
    for (i in 0..runes.size) {
        if (runes[i] != quoteMark) {
            continue
        }
        var run: Int64 = 0
        while (i + 1 + run < runes.size && runes[i + 1 + run] == r'#') {
            run += 1
        }
        if (run > maxRun) {
            maxRun = run
        }
    }
    return maxRun
}

func checkKindValue(k: TokenKind, v: String): Bool {
    let kv: String = getTokenLiteral(k)
    if (kv == "" || k == TokenKind.UNIT_LITERAL) {
        // String-family token bodies (STRING_LITERAL, JSTRING_LITERAL,
        // MULTILINE_STRING, MULTILINE_RAW_STRING, RUNE_LITERAL) are rendered
        // verbatim between quote marks (see tokenToString). They are NOT
        // validated here: the public API legitimately allows constructing a
        // token first and filling in delimiterNum/isSingleQuote afterwards,
        // and the breakout hazard is closed at render time by tokenToString,
        // which picks a safe rendering for any body it cannot render
        // verbatim. Rejecting values at construction would break those
        // previously successful two-step constructions.
        return true
    }
    if (k == TokenKind.NL && (v == "\n" || v == "\r\n")) {
        return true
    }
    return kv == v
}

func getImportSpecTokens(imports: ArrayList<ImportList>): Tokens {
    var r: Tokens = Tokens()
    for (i in 0..imports.size) {
        r.append(imports[i].toTokens())
    }
    return r
}

func dumpCommonContent(currentIndent: UInt16, upperBound: Token, superTypes: ArrayList<TypeNode>,
    constraint: ArrayList<GenericConstraint>, body: Body) {
    var ret: String = ""
    if (isValidToken(upperBound)) {
        ret += getTokenIndent("-upperBound", upperBound, currentIndent)
    }

    for (i in 0..superTypes.size) {
        ret += getIndent(currentIndent) + "-superTypes: ${i}, "
        ret += superTypes[i].dump(currentIndent)
    }
    for (i in 0..constraint.size) {
        ret += getIndent(currentIndent) + "-genericConstraint: ${i}, "
        ret += constraint[i].dump(currentIndent)
    }
    ret += getIndent(currentIndent) + "-body: "
    ret += body.dump(currentIndent)
    return ret
}

struct RefTypeUpperBoundInfo {
    RefTypeUpperBoundInfo(let upperBound: Token, let superTypes: ArrayList<TypeNode>, let superTypeBitAnds: Tokens) {}
}

func referenceType2Tokens(ret: Tokens, upperBoundInfo: RefTypeUpperBoundInfo, constraint: ArrayList<GenericConstraint>,
    constraintCommas: Tokens, body: Body) {
    let upperBound = upperBoundInfo.upperBound
    let superTypes = upperBoundInfo.superTypes
    let superTypeBitAnds = upperBoundInfo.superTypeBitAnds
    if (!superTypes.isEmpty()) {
        if (upperBound.kind != ILLEGAL) {
            ret.append(upperBound)
        } else {
            ret.append(Token(TokenKind.UPPERBOUND))
        }
        for (i in 0..superTypes.size - 1) {
            let bitAnd = superTypeBitAnds.tryGet(i) ?? Token(TokenKind.BITAND)
            ret.append(superTypes[i].toTokens()).append(bitAnd)
        }
        ret.append(superTypes[superTypes.size - 1].toTokens())
    }
    if (!constraint.isEmpty()) {
        var index = constraint.size - 1
        for (i in 0..index) {
            let comma = constraintCommas.tryGet(i) ?? Token(TokenKind.COMMA)
            ret.append(constraint[i].toTokens()).append(comma)
        }
        ret.append(constraint[index].toTokens())
    }
    ret.append(body.toTokens())
}

extend Tokens {
    func tryGet(index: Int64): ?Token {
        if (index >= size) {
            Option<Token>.None
        } else {
            Some(this[index])
        }
    }
}

extend Token {
    func tryGet(): ?Token {
        if (kind == TokenKind.ILLEGAL) {
            Option<Token>.None
        } else {
            Some(this)
        }
    }
}

func checkTokenType(tk: Token, kind: TokenKind) {
    if (tk.kind != kind) {
        throw ASTException("Illegal token kind: expected '${kind}', got '${tk.kind}'.")
    }
}

func checkTokensType(tks: Tokens, kind: TokenKind) {
    for (tk in tks) {
        checkTokenType(tk, kind)
    }
}

func checkTokenTypeAssign(tk: Token) {
    let arr = [ASSIGN, ADD_ASSIGN, SUB_ASSIGN, MUL_ASSIGN, EXP_ASSIGN, DIV_ASSIGN, MOD_ASSIGN, AND_ASSIGN, OR_ASSIGN,
        BITAND_ASSIGN, BITOR_ASSIGN, BITXOR_ASSIGN, LSHIFT_ASSIGN, RSHIFT_ASSIGN]
    for (t in arr) {
        if (tk.kind == t) {
            return
        }
    }
    throw ASTException("Illegal token kind: expected an assignment operator, got '${tk.kind}'.")
}

func checkPrimitiveType(tk: Token) {
    let arr = [INT8, INT16, INT32, INT64, INTNATIVE, UINT8, UINT16, UINT32, UINT64, UINTNATIVE, FLOAT16, FLOAT32,
        FLOAT64, RUNE, BOOLEAN, NOTHING, UNIT]
    for (t in arr) {
        if (tk.kind == t) {
            return
        }
    }
    throw ASTException("Illegal token kind: expected a primitive type, got '${tk.kind}'.")
}

func checkValid(input: Token) {
    if (isValidPosition(input)) {
        return input
    } else {
        return Token()
    }
}

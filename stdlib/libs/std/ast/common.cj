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

func checkKindValue(k: TokenKind, v: String): Bool {
    let kv: String = getTokenLiteral(k)
    if (kv == "" || k == TokenKind.UNIT_LITERAL) {
        return true
    }
    if (k == TokenKind.NL && (v == "\n" || v == "\r\n")) {
        return true
    }
    return kv == v
}

// Historical compiler-produced identifier payloads that render verbatim and
// cannot break out of the token syntax: the empty identifier token (an empty
// string carries no characters to inject), and quoted identifiers (e.g.
// "`Int8`") whose body carries no backquote or line break, so the rendered
// text re-lexes as exactly one quoted identifier token. Macro plugins (e.g.
// std.deriving) materialize such tokens through flatbuffers, so rejecting
// them breaks macro expansion.
func isHistoricalSafeIdentifierText(s: String): Bool {
    if (s.isEmpty()) {
        return true
    }
    if (s.size >= 2 && s.startsWith("`") && s.endsWith("`")) {
        let runes = s.toRuneArray()
        for (i in 1..runes.size - 1) {
            let c = runes[i]
            if (c == r'`' || c == r'\n' || c == r'\r') {
                return false
            }
        }
        return true
    }
    return false
}

// The real lexer is the ground truth for identifier rules: the ASCII
// alphabet, digit-leading restrictions and Unicode XID_Start/XID_Continue
// membership. Lexing the payload and requiring it to come back as exactly one
// token of `kind` with the identical value validates all of them without
// replicating Unicode tables, and matches the compiler byte for byte. Lexing
// diagnostics (illegal unicode, unrecognized symbol, ...) throw, which also
// counts as rejection.
func lexesToSingleToken(s: String, kind: TokenKind): Bool {
    let ts: Tokens
    try {
        ts = cangjieLex(s)
    } catch (e: Exception) {
        return false
    }
    if (ts.size != 1) {
        return false
    }
    return ts[0].kind == kind && ts[0].value == s
}

// Returns true if `s` is exactly the de-quoted content of a single-line
// STRING_LITERAL token: quoting the payload and lexing it must come back as
// exactly one STRING_LITERAL whose value equals `s`. Because the lexer stores
// the de-quoted raw text (escape sequences are preserved verbatim in the
// value), a payload accepted here can be stored as the STRING_LITERAL value
// unchanged — rendering it re-wraps the quotes and re-lexes to the identical
// token, so repeated quote/render round-trips are value-stable. Payloads whose
// quoting breaks the token structure (embedded quotes, odd trailing
// backslashes, raw line breaks, ...) do not lex back to one literal and are
// rejected.
func lexesToVerbatimStringLiteral(s: String): Bool {
    if (s.isEmpty()) {
        return false
    }
    let ts: Tokens
    try {
        ts = cangjieLex("\"" + s + "\"")
    } catch (e: Exception) {
        return false
    }
    if (ts.size != 1) {
        return false
    }
    return ts[0].kind == TokenKind.STRING_LITERAL && ts[0].value == s
}

// Single-quoted variant: the payload must be exactly the de-quoted content of
// a single-quoted string literal, e.g. the value of @Attribute['a"b']. Storing
// it as a SINGLE_QUOTED_STRING_LITERAL token renders with single quote marks
// (see tokenToString), re-lexes to one literal of the same value and keeps
// Decl.hasAttr matching the original attribute text. Payloads whose quoting
// breaks the token structure (embedded single quotes, odd trailing
// backslashes, raw line breaks, ...) do not lex back to one literal and are
// rejected.
func lexesToSingleQuotedVerbatimStringLiteral(s: String): Bool {
    if (s.isEmpty()) {
        return false
    }
    let ts: Tokens
    try {
        ts = cangjieLex("'" + s + "'")
    } catch (e: Exception) {
        return false
    }
    if (ts.size != 1) {
        return false
    }
    return ts[0].kind == TokenKind.SINGLE_QUOTED_STRING_LITERAL && ts[0].value == s
}

func containsNonAscii(runes: Array<Rune>): Bool {
    for (c in runes) {
        if (c >= r'\u{80}') {
            return true
        }
    }
    return false
}

// Returns true if `s` is safe to re-materialize as an IDENTIFIER token without
// changing the surrounding token syntax. ASCII characters are restricted to the
// identifier alphabet (letters, digits, underscores; a digit may not lead, so
// the rendered token re-lexes as exactly one IDENTIFIER instead of a numeric
// literal plus identifier). Non-ASCII runes are delegated to the real lexer
// (see lexesToSingleToken): a rune outside XID_Continue — or a whitespace or
// punctuation rune outside the ASCII alphabet — cannot come back as one
// identifier and is rejected.
func isValidIdentifierText(s: String): Bool {
    if (isHistoricalSafeIdentifierText(s)) {
        return true
    }
    let runes = s.toRuneArray()
    if (containsNonAscii(runes)) {
        return lexesToSingleToken(s, TokenKind.IDENTIFIER)
    }
    for (i in 0..runes.size) {
        let c = runes[i]
        let valid = (c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z') ||
            c == r'_' || (i > 0 && c >= r'0' && c <= r'9')
        if (!valid) {
            return false
        }
    }
    return true
}

// Decl names are not always plain identifiers: the compiler serializes
// `~init` (finalizer), `[]` (index operator) and operator-overload names
// (e.g. `==`, `!=`, `<<`) as the DECL identifier text. Accept a single lexing
// mode — identifier alphabet (no digit lead) or a non-empty run of operator
// symbols — plus the fixed mixed special names; every other ASCII rune
// (quotes, whitespace, brackets, `$`, `#`, ...) cannot lex as a decl name and
// is rejected. Non-ASCII decl names are plain identifiers, so they are
// delegated to the real lexer (see lexesToSingleToken); a mixed payload such
// as `汉==` cannot come back as one identifier and is rejected.
func isValidDeclIdentifierText(s: String): Bool {
    if (isHistoricalSafeIdentifierText(s)) {
        return true
    }
    // Compiler-produced operator overload names: subscript "[]" and call "()".
    // They render verbatim and re-lex as exactly one operator token each.
    if (s == "~init" || s == "[]" || s == "()") {
        return true
    }
    let runes = s.toRuneArray()
    if (containsNonAscii(runes)) {
        return lexesToSingleToken(s, TokenKind.IDENTIFIER)
    }
    var mode: Int64 = 0 // 1 = identifier, 2 = operator name
    for (i in 0..runes.size) {
        let c = runes[i]
        let isAlpha = (c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z') || c == r'_'
        let isDigit = c >= r'0' && c <= r'9'
        let isOper = c == r'=' || c == r'!' || c == r'<' || c == r'>' || c == r'+' ||
            c == r'-' || c == r'*' || c == r'/' || c == r'%' || c == r'&' ||
            c == r'|' || c == r'^'
        if (mode == 0 && isAlpha) {
            mode = 1
        } else if (mode == 0 && isOper) {
            mode = 2
        } else if (mode == 0) {
            // Digit-leading identifiers re-lex as numeric literals.
            return false
        } else if (mode == 1 && !(isAlpha || isDigit)) {
            return false
        } else if (mode == 2 && !isOper) {
            return false
        }
    }
    return true
}

// Package/qualified-name variant: the payload must be identifier segments
// joined by '.' or '-' separators, every separator strictly between segments
// (the shape the real lexer accepts as a package path). This rejects
// digit-leading (`123`), separator-leading (`-foo`, `.foo`) and
// separator-doubling (`a..b`, `a--b`) payloads that would re-lex into a
// different token structure. Every other ASCII rune (notably whitespace) can
// split or corrupt the token stream and is rejected; non-ASCII segments are
// delegated to the real lexer segment by segment (see lexesToSingleToken).
func isValidPackageIdentifierText(s: String): Bool {
    if (isHistoricalSafeIdentifierText(s)) {
        return true
    }
    let runes = s.toRuneArray()
    var segStart = 0
    var i = 0
    while (i <= runes.size) {
        if (i == runes.size || runes[i] == r'.' || runes[i] == r'-') {
            if (i == segStart) {
                // Leading, doubled or trailing separator.
                return false
            }
            var seg = StringBuilder()
            for (k in segStart..i) {
                seg.append(runes[k])
            }
            if (!isValidIdentifierText(seg.toString())) {
                return false
            }
            segStart = i + 1
        }
        i += 1
    }
    return true
}

// Rejected payloads are echoed back in the exception message; cap them so a
// huge forged payload cannot bloat the diagnostic itself.
func truncateForMessage(s: String): String {
    if (s.size <= 64) {
        return s
    }
    let out = StringBuilder()
    let runes = s.toRuneArray()
    let count = if (runes.size < 64) {
        runes.size
    } else {
        64
    }
    for (i in 0..count) {
        out.append(runes[i])
    }
    out.append("...")
    return out.toString()
}

/**
 * Single gate for re-materializing a flatbuffer string as an IDENTIFIER token:
 * a value that cannot re-lex as one identifier would change the surrounding
 * token syntax when the AST is rendered back via toTokens(), so it is rejected
 * at the deserialization boundary. Compiler-produced identifiers always pass.
 *
 * @throws ParseASTException when the text cannot re-lex as one identifier.
 */
func checkIdentifierText(s: String): Unit {
    if (!isValidIdentifierText(s)) {
        throw ParseASTException("Invalid identifier: '${truncateForMessage(s)}'.")
    }
}

/**
 * Same gate for DECL name positions, whose lexical space is wider (see
 * isValidDeclIdentifierText).
 *
 * @throws ParseASTException when the text cannot re-lex as one DECL name.
 */
func checkDeclIdentifierText(s: String): Unit {
    if (!isValidDeclIdentifierText(s)) {
        throw ParseASTException("Invalid identifier: '${truncateForMessage(s)}'.")
    }
}

func createIdentToken(s: String): Token {
    checkIdentifierText(s)
    return Token(TokenKind.IDENTIFIER, s)
}

// DECL name variant keeping the historical IDENTIFIER kind.
func createDeclIdentToken(s: String): Token {
    checkDeclIdentifierText(s)
    return Token(TokenKind.IDENTIFIER, s)
}

/**
 * Qualified-name variant keeping the historical IDENTIFIER kind (the value may
 * carry package qualifiers, e.g. "pkg.macro").
 *
 * @throws ParseASTException when the text cannot re-lex as one package
 * identifier.
 */
func createQualifiedIdentToken(s: String): Token {
    if (!isValidPackageIdentifierText(s)) {
        throw ParseASTException("Invalid identifier: '${truncateForMessage(s)}'.")
    }
    return Token(TokenKind.IDENTIFIER, s)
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

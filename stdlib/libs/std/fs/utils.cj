/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

/**
 * @file The file declares several util functions.
 */
package std.fs

const NULL_BYTE = "\0"
const DOT_CHAR = r'.'
const CURRENT_PATH_STRING = "."
const PATH_MAX_SIZE = 4096

type FileHandle = IntNative

@When[os != "Windows"]
let InvalidHandle: FileHandle = -1

@When[os != "Windows"]
const SLASH_CHAR = "/"

@When[os != "Windows"]
const SLASH_STRING = "/"

@When[os != "Windows"]
const CURRENT_DIRECTORY_STRING = "./"

@When[os != "Windows"]
const ROOT_DIRECTORY_STRING = "/"

@When[os != "Windows"]
const DOS_PATH_SLASH_LOCATION = 0

@When[os != "Windows"]
const UNC_PATH_SLASH_LOCATION = 0

@When[os != "Windows"]
let TMP_DIR = "/tmpDirXXXXXX\0".toArray()

@When[os != "Windows"]
let TMP_FILE = "/tmpFileXXXXXX\0".toArray()

/**
 * Before calling this function, call func checkPath to verify @param path.
 */
@When[local_mode_api == "on" && os != "Windows"]
func isAbsolutePath(path: String @local?): Bool {
    path.size > 0 && isSlash(path[0])
}

@When[local_mode_api != "on" && os != "Windows"]
func isAbsolutePath(path: String): Bool {
    path.size > 0 && isSlash(path[0])
}

@When[os != "Windows"]
func toAbsolutePath(path: Path): Path {
    PathValidator.throwIfEmptyOrContainsNullByte("path", path, true)

    let raw = path.toString()
    if (isAbsolutePath(raw)) {
        return path
    }
    return canonicalize(Path(CURRENT_PATH_STRING)).join(raw)
}

@When[local_mode_api == "on" && os != "Windows"]
func toAbsolutePath(path: Path @local!): Path @local! {
    exclave {
        PathValidator.throwIfEmptyOrContainsNullByte("path", path, true)

        let raw = path._rawPath
        if (isAbsolutePath(raw)) {
            return path
        }
        canonicalize(Path(".") @local!).join(raw)
    }
}

@When[os != "Windows"]
func isSlash(byte: Byte) {
    return byte == b'/'
}

@When[os != "Windows"]
func isRootPath(path: String) {
    return path == "/"
}

@When[os != "Windows"]
func containsSlash(path: String): Bool {
    return path.contains(SLASH_CHAR)
}

@When[os != "Windows"]
func isHandleValid(fileHandle: FileHandle): Bool {
    return fileHandle > 0
}

@When[os != "Windows"]
func skipEndSlash(path: String): Int64 {
    var lastLetterIdx = path.size - 1
    while (lastLetterIdx >= 0 && isSlash(path[lastLetterIdx])) {
        lastLetterIdx--
    }
    return lastLetterIdx
}

@When[os != "Windows"]
func processPathHeader(_: String, canonicalPath: Array<Byte>): String {
    return String.fromUtf8(canonicalPath)
}

@When[local_mode_api == "on" && os != "Windows"]
func processPathHeader(_: String @local?, canonicalPath: Array<Byte> @local!): String @local! {
    exclave {
        String.fromUtf8(canonicalPath)
    }
}

@When[os == "Windows"]
let InvalidHandle: FileHandle = 0

@When[os == "Windows"]
const SLASH_CHAR = "\\"

@When[os == "Windows"]
const SLASH_STRING = "\\"

@When[os == "Windows"]
const CURRENT_DIRECTORY_STRING = ".\\"

@When[os == "Windows"]
const ROOT_DIRECTORY_STRING = "\\"

@When[os == "Windows"]
let TMP_DIR = "\\tmpDirXXXXXX\0".toArray()

@When[os == "Windows"]
let TMP_FILE = "\\tmpFileXXXXXX\0".toArray()

@When[os == "Windows"]
const DOS_PATH_PREFIX = "\\\\?\\"

@When[os == "Windows"]
const UNC_PACH_PREFIX = "\\\\.\\"

@When[os == "Windows" && local_mode_api == "on"]
func isAbsolutePath(path: String @local?): Bool {
    // The size of path is 3 when path == "[a-z | A-Z]:\\xxxx"
    // "/xxx" or "\\xxx" is absolute path
    ((path.size >= 3) && path[0].isAsciiLetter() && (path[1] == b':') && isSlash(path[2])) ||
        (path.size >= 1 && isSlash(path[0]))
}

@When[os == "Windows" && local_mode_api != "on"]
func isAbsolutePath(path: String): Bool {
    // The size of path is 3 when path == "[a-z | A-Z]:\\xxxx"
    // "/xxx" or "\\xxx" is absolute path
    ((path.size >= 3) && path[0].isAsciiLetter() && (path[1] == b':') && isSlash(path[2])) ||
        (path.size >= 1 && isSlash(path[0]))
}

@When[os == "Windows"]
func toAbsolutePath(path: Path): Path {
    PathValidator.throwIfEmptyOrContainsNullByte("path", path, true)

    let raw = path.toString()
    if (isAbsolutePath(raw) || raw.size == 2 && raw[1] == b':') {
        return path
    }
    if (raw.size > 1 && raw[1] == b':') {
        return canonicalize(Path(CURRENT_PATH_STRING)).join(raw[2..])
    }
    return canonicalize(Path(CURRENT_PATH_STRING)).join(raw)
}

@When[local_mode_api == "on" && os == "Windows"]
func toAbsolutePath(path: Path @local!): Path @local! {
    exclave {
        PathValidator.throwIfEmptyOrContainsNullByte("path", path, true)

        let raw = path._rawPath
        if (isAbsolutePath(raw) || raw.size == 2 && raw[1] == b':') {
            return path
        }
        if (raw.size > 1 && raw[1] == b':') {
            return canonicalize(Path(".") @local!).join(raw[2..])
        }
        canonicalize(Path(".") @local!).join(raw)
    }
}

@When[os == "Windows"]
func isSlash(c: Rune) {
    return c == r'/' || c == r'\\'
}

@When[os == "Windows"]
func isSlash(b: Byte) {
    return b == b'/' || b == b'\\'
}

@When[os == "Windows"]
func isRootPath(path: String) {
    getRootLen(path) == path.size
}

@When[os == "Windows"]
func containsSlash(path: String): Bool {
    // windows can use r'/' or r'\\', so use r'\\' to convert.
    var tempPath = path.replace("/", SLASH_CHAR)
    return tempPath.contains(SLASH_CHAR)
}

@When[os == "Windows"]
func lastIndexOfSlash(path: String): Option<Int64> {
    // windows can use r'/' or r'\\', so use r'\\' to convert.
    var tempPath = path.replace("/", SLASH_CHAR)
    return tempPath.lastIndexOf(SLASH_CHAR)
}

func getParent(path: String): Path {
    let rootLen = getRootLen(path)
    // skip trailing slashes
    // end point to the first non slash rune from end, or rootLen - 1
    var end = path.size - 1
    while (end >= rootLen) {
        if (!isSlash(path[end])) {
            break
        }
        end--
    }
    // find last slash
    while (end >= rootLen) {
        if (isSlash(path[end])) {
            break
        }
        end--
    }
    // skip ending slashes
    while (end >= rootLen) {
        if (!isSlash(path[end])) {
            break
        }
        end--
    }
    return Path(path[..end + 1])
}

@When[local_mode_api == "on"]
func getParent(path: String @local!): Path @local! {
    exclave {
        let rootLen = getRootLen(path)
        var end = path.size - 1
        while (end >= rootLen) {
            if (!isSlash(path[end])) {
                break
            }
            end--
        }
        while (end >= rootLen) {
            if (isSlash(path[end])) {
                break
            }
            end--
        }
        while (end >= rootLen) {
            if (!isSlash(path[end])) {
                break
            }
            end--
        }
        var sb = StringBuilder() @local!
        sb.append(path[..end + 1])
        Path(sb.toString()) @local!
    }
}

func getFileName(path: String): String {
    let rootLen = getRootLen(path)
    var end = path.size - 1
    while (end >= rootLen) {
        if (!isSlash(path[end])) {
            break
        }
        end--
    }
    var start = end
    while (start >= rootLen) {
        if (isSlash(path[start])) {
            return path[start + 1..end + 1]
        }
        start--
    }
    path[rootLen..end + 1]
}

@When[local_mode_api == "on"]
exclave func getFileName(path: String @local?): String @local! {
    let rootLen = getRootLen(path)
    var end = path.size - 1
    while (end >= rootLen) {
        if (!isSlash(path[end])) {
            break
        }
        end--
    }
    var start = end
    while (start >= rootLen) {
        if (isSlash(path[start])) {
            var sb = StringBuilder() @local!
            sb.append(path[start + 1..end + 1])
            return sb.toString()
        }
        start--
    }
    var sb = StringBuilder() @local!
    sb.append(path[rootLen..end + 1])
    sb.toString()
}

@When[local_mode_api == "on" && os != "Windows"]
func getRootLen(path: String @local?): Int64 {
    if (path.size > 0 && isSlash(path[0])) {
        return 1
    }
    0
}

@When[local_mode_api != "on" && os != "Windows"]
func getRootLen(path: String): Int64 {
    if (path.size > 0 && isSlash(path[0])) {
        return 1
    }
    0
}

@When[os == "Windows" && local_mode_api == "on"]
func countUncRootSegments(raw: Array<Byte> @local?, start: Int64): Int64 {
    // Root boundary for UNC-shaped inputs: skip separators, recognize an
    // embedded verbatim prefix (Windows folds redundant leading separators
    // into "\\?\UNC\" / "\\?\" / "\\.\", e.g. "\\\?\UNC\server\share"), then
    // take the non-empty segments: two (server and share) after a UNC device
    // prefix or a plain UNC shape, one (volume-name slot) after a
    // single-component verbatim prefix. With fewer segments than required
    // (malformed input) the whole tail stays inside the root, so ".." can
    // never cross the share boundary (issue #1658 follow-up).
    var i = start
    while (i < raw.size && isSlash(raw[i])) {
        i++
    }
    var needed = 2
    if (i < raw.size && (raw[i] == b'?' || raw[i] == b'.') && i + 1 < raw.size && isSlash(raw[i + 1])) {
        // "<c>\<sep>UNC\<sep>" (slash-insensitive): device UNC prefix
        if (i + 5 < raw.size && (raw[i + 2] == b'U' || raw[i + 2] == b'u') &&
            (raw[i + 3] == b'N' || raw[i + 3] == b'n') &&
            (raw[i + 4] == b'C' || raw[i + 4] == b'c') && isSlash(raw[i + 5])) {
            i += 5
        } else {
            // single-component verbatim prefix: the next component is the
            // volume-name slot and stays inside the root
            i += 2
            needed = 1
        }
    }
    var seg = 0
    while (i < raw.size && seg < needed) {
        if (isSlash(raw[i])) {
            i++
            continue
        }
        while (i < raw.size && !isSlash(raw[i])) {
            i++
        }
        seg++
    }
    if (seg < needed) {
        return raw.size
    }
    // include the separator after the share so the root ends with a slash
    return if (i < raw.size) { i + 1 } else { raw.size }
}

@When[os == "Windows" && local_mode_api != "on"]
func countUncRootSegments(raw: Array<Byte>, start: Int64): Int64 {
    // Root boundary for UNC-shaped inputs: skip separators, recognize an
    // embedded verbatim prefix (Windows folds redundant leading separators
    // into "\\?\UNC\" / "\\?\" / "\\.\", e.g. "\\\?\UNC\server\share"), then
    // take the non-empty segments: two (server and share) after a UNC device
    // prefix or a plain UNC shape, one (volume-name slot) after a
    // single-component verbatim prefix. With fewer segments than required
    // (malformed input) the whole tail stays inside the root, so ".." can
    // never cross the share boundary (issue #1658 follow-up).
    var i = start
    while (i < raw.size && isSlash(raw[i])) {
        i++
    }
    var needed = 2
    if (i < raw.size && (raw[i] == b'?' || raw[i] == b'.') && i + 1 < raw.size && isSlash(raw[i + 1])) {
        // "<c>\<sep>UNC\<sep>" (slash-insensitive): device UNC prefix
        if (i + 5 < raw.size && (raw[i + 2] == b'U' || raw[i + 2] == b'u') &&
            (raw[i + 3] == b'N' || raw[i + 3] == b'n') &&
            (raw[i + 4] == b'C' || raw[i + 4] == b'c') && isSlash(raw[i + 5])) {
            i += 5
        } else {
            // single-component verbatim prefix: the next component is the
            // volume-name slot and stays inside the root
            i += 2
            needed = 1
        }
    }
    var seg = 0
    while (i < raw.size && seg < needed) {
        if (isSlash(raw[i])) {
            i++
            continue
        }
        while (i < raw.size && !isSlash(raw[i])) {
            i++
        }
        seg++
    }
    if (seg < needed) {
        return raw.size
    }
    // include the separator after the share so the root ends with a slash
    return if (i < raw.size) { i + 1 } else { raw.size }
}

@When[os == "Windows" && local_mode_api == "on"]
func getRootLen(path: String @local?): Int64 {
    let raw = unsafe { path.rawData() }
    // "c:" || "c:\\"
    if (raw.size > 1 && raw[1] == b':' && raw[0].isAsciiLetter()) {
        if (raw.size > 2 && isSlash(raw[2])) {
            return 3
        }
        return 2
    }
    // "\\\\?\\UNC\\" || "\\\\.\\UNC\\"
    if (raw.size > 7 && (raw[..8].equalsIgnoreCaseAndSlash("\\\\?\\UNC\\") ||
        raw[..8].equalsIgnoreCaseAndSlash("\\\\.\\UNC\\"))) {
        // The root spans two non-empty segments (server and share) regardless of
        // redundant separators after the prefix, so ".." can never cross the
        // share boundary (issue #1658 follow-up).
        return countUncRootSegments(raw, 8)
    }
    // "\\\\?\\" || "\\\\.\\"
    if (raw.size > 3 && (raw[..4].equalsIgnoreCaseAndSlash("\\\\?\\") || raw[..4].equalsIgnoreCaseAndSlash("\\\\.\\"))) {
        return countSeparator(raw, idx: 4, cnt: 1, fold: false)
    }
    if (isSlash(raw[0])) {
        if (raw.size > 1 && isSlash(raw[1])) {
            if (raw.size > 2 && isSlash(raw[2])) {
                // Three or more leading separators: a pure-'/' leading run
                // collapses to a single root slash (e.g. "///a/b", issue #1658);
                // a run containing '\\' keeps the UNC shape (Windows folds the
                // redundant separators into an embedded verbatim prefix if one
                // is present) and the root spans server + share, so ".." cannot
                // cross the share boundary (issue #1658 follow-up).
                var lead = 0
                while (lead < raw.size && isSlash(raw[lead])) {
                    lead++
                }
                var pureSlashRun = true
                for (j in 0..lead) {
                    if (raw[j] != b'/') {
                        pureSlashRun = false
                        break
                    }
                }
                if (pureSlashRun) {
                    return 1
                }
                return countUncRootSegments(raw, 0)
            }
            // "\\\\server\\share": fold redundant separators after the server name,
            // so that "\\\\server\\\\share\\..\\x" keeps "share" inside the root.
            return countSeparator(raw, idx: 2, cnt: 2)
        }
        // "\\"
        return 1
    }
    return 0
}

@When[os == "Windows" && local_mode_api != "on"]
func getRootLen(path: String): Int64 {
    let raw = unsafe { path.rawData() }
    // "c:" || "c:\\"
    if (raw.size > 1 && raw[1] == b':' && raw[0].isAsciiLetter()) {
        if (raw.size > 2 && isSlash(raw[2])) {
            return 3
        }
        return 2
    }
    // "\\\\?\\UNC\\" || "\\\\.\\UNC\\"
    if (raw.size > 7 && (raw[..8].equalsIgnoreCaseAndSlash("\\\\?\\UNC\\") ||
        raw[..8].equalsIgnoreCaseAndSlash("\\\\.\\UNC\\"))) {
        // The root spans two non-empty segments (server and share) regardless of
        // redundant separators after the prefix, so ".." can never cross the
        // share boundary (issue #1658 follow-up).
        return countUncRootSegments(raw, 8)
    }
    // "\\\\?\\" || "\\\\.\\"
    if (raw.size > 3 && (raw[..4].equalsIgnoreCaseAndSlash("\\\\?\\") || raw[..4].equalsIgnoreCaseAndSlash("\\\\.\\"))) {
        return countSeparator(raw, idx: 4, cnt: 1, fold: false)
    }
    if (isSlash(raw[0])) {
        if (raw.size > 1 && isSlash(raw[1])) {
            if (raw.size > 2 && isSlash(raw[2])) {
                // Three or more leading separators: a pure-'/' leading run
                // collapses to a single root slash (e.g. "///a/b", issue #1658);
                // a run containing '\\' keeps the UNC shape (Windows folds the
                // redundant separators into an embedded verbatim prefix if one
                // is present) and the root spans server + share, so ".." cannot
                // cross the share boundary (issue #1658 follow-up).
                var lead = 0
                while (lead < raw.size && isSlash(raw[lead])) {
                    lead++
                }
                var pureSlashRun = true
                for (j in 0..lead) {
                    if (raw[j] != b'/') {
                        pureSlashRun = false
                        break
                    }
                }
                if (pureSlashRun) {
                    return 1
                }
                return countUncRootSegments(raw, 0)
            }
            // "\\\\server\\share": fold redundant separators after the server name,
            // so that "\\\\server\\\\share\\..\\x" keeps "share" inside the root.
            return countSeparator(raw, idx: 2, cnt: 2)
        }
        // "\\"
        return 1
    }
    return 0
}

@When[os == "Windows" && local_mode_api == "on"]
func countSeparator(path: Array<Byte> @local?, idx!: Int64, cnt!: Int64, fold!: Bool = true): Int64 {
    var n = cnt
    var prevSlash = false
    for (i in idx..path.size) {
        if (!isSlash(path[i])) {
            prevSlash = false
            continue
        }
        // When folding, consecutive separators count as one, so that a root like
        // "\\server\\share" is not cut off in the middle of the server part;
        // with fold == false the legacy one-per-separator counting is kept.
        if (fold && prevSlash) {
            continue
        }
        prevSlash = true
        n--
        if (n == 0) {
            return i + 1
        }
    }
    return path.size
}

@When[os == "Windows" && local_mode_api != "on"]
func countSeparator(path: Array<Byte>, idx!: Int64, cnt!: Int64, fold!: Bool = true): Int64 {
    var n = cnt
    var prevSlash = false
    for (i in idx..path.size) {
        if (!isSlash(path[i])) {
            prevSlash = false
            continue
        }
        // When folding, consecutive separators count as one, so that a root like
        // "\\server\\share" is not cut off in the middle of the server part;
        // with fold == false the legacy one-per-separator counting is kept.
        if (fold && prevSlash) {
            continue
        }
        prevSlash = true
        n--
        if (n == 0) {
            return i + 1
        }
    }
    return path.size
}

@When[os == "Windows"]
func isHandleValid(fileHandle: FileHandle): Bool {
    return fileHandle != InvalidHandle
}

@When[os == "Windows"]
func skipEndSlash(path: String): Int64 {
    var lastLetterIdx = path.size - 1
    while (lastLetterIdx >= 0 && isSlash(path[lastLetterIdx])) {
        if (lastLetterIdx - 1 >= 0 && path[lastLetterIdx - 1] == b':') {
            break
        }
        lastLetterIdx--
    }
    return lastLetterIdx
}

// DOS device paths : Incoming DOS device paths normalize return DOS device paths
// UNC paths : Incoming UNC paths normalize return UNC paths
// not DOS device paths, not UNC paths
@When[os == "Windows"]
func processPathHeader(rawPath: String, canonicalPath: Array<Byte>): String {
    if (rawPath.startsWith(DOS_PATH_PREFIX)) {
        return String.fromUtf8(canonicalPath)
    } else if (rawPath.startsWith(UNC_PACH_PREFIX)) {
        canonicalPath[2] = b'.'
        return String.fromUtf8(canonicalPath)
    } else {
        return String.fromUtf8(canonicalPath[4..])
    }
}

@When[local_mode_api == "on" && os == "Windows"]
func processPathHeader(rawPath: String @local?, canonicalPath: Array<Byte> @local!): String @local! {
    exclave {
        if (rawPath.startsWith(DOS_PATH_PREFIX)) {
            return String.fromUtf8(canonicalPath)
        } else if (rawPath.startsWith(UNC_PACH_PREFIX)) {
            canonicalPath[2] = b'.'
            return String.fromUtf8(canonicalPath)
        } else {
            return String.fromUtf8(canonicalPath[4..])
        }
    }
}

// Some WIN API do not accept normal path longer than 260 bytes (including the ending '\0').
// So when path is too long, we add "\\\\?\\" to DOS path, "\\\\?\\UNC" to UNC path.
// Meanwhile, we replace '/' with '\\', since some WIN API do not accept long path with both '\\' and '/'.
@When[os == "Windows"]
func fixLongPath(path: String): String {
    if (path.size < 259) {
        return path
    }
    let raw = unsafe { path.rawData() }
    // "c:" || "c:\\"
    if (raw.size > 1 && raw[1] == b':' && raw[0].isAsciiLetter()) {
        return concatPath("\\\\?\\", path)
    }
    // "\\\\?\\UNC\\" || "\\\\.\\UNC\\"
    if (raw.size > 7 && (raw[..8].equalsIgnoreCaseAndSlash("\\\\?\\UNC\\") ||
        raw[..8].equalsIgnoreCaseAndSlash("\\\\.\\UNC\\"))) {
        return path
    }
    // "\\\\?\\" || "\\\\.\\"
    if (raw.size > 3 && (raw[..4].equalsIgnoreCaseAndSlash("\\\\?\\") || raw[..4].equalsIgnoreCaseAndSlash("\\\\.\\"))) {
        return path
    }
    if (isSlash(raw[0])) {
        // "\\\\" UNC path
        if (raw.size > 1 && isSlash(raw[1])) {
            return concatPath("\\\\?\\UNC", path[1..])
        }
    }
    return path
}

@When[local_mode_api == "on" && os == "Windows"]
exclave func fixLongPath(path: String @local!): String @local! {
    if (path.size < 259) {
        return path
    }
    let raw = unsafe { path.rawData() }
    // "c:" || "c:\\"
    if (raw.size > 1 && raw[1] == b':' && raw[0].isAsciiLetter()) {
        return concatPath("\\\\?\\", path)
    }
    // "\\\\?\\UNC\\" || "\\\\.\\UNC\\"
    if (raw.size > 7 && (raw[..8].equalsIgnoreCaseAndSlash("\\\\?\\UNC\\") ||
        raw[..8].equalsIgnoreCaseAndSlash("\\\\.\\UNC\\"))) {
        return path
    }
    // "\\\\?\\" || "\\\\.\\"
    if (raw.size > 3 && (raw[..4].equalsIgnoreCaseAndSlash("\\\\?\\") || raw[..4].equalsIgnoreCaseAndSlash("\\\\.\\"))) {
        return path
    }
    if (isSlash(raw[0])) {
        // "\\\\" UNC path
        if (raw.size > 1 && isSlash(raw[1])) {
            return concatPath("\\\\?\\UNC", path[1..])
        }
    }
    path
}

@When[os == "Windows"]
func concatPath(prefix: String, old: String): String {
    let new = Array<Byte>(prefix.size + old.size, repeat: 0)
    for (i in 0..prefix.size) {
        new[i] = prefix[i]
    }
    var (oldIdx, newIdx) = (0, prefix.size)
    while (oldIdx < old.size) {
        if (old[oldIdx] == b'/') {
            new[newIdx] = b'\\'
        } else {
            new[newIdx] = old[oldIdx]
        }
        oldIdx++
        newIdx++
    }
    return unsafe { String.fromUtf8Unchecked(new) }
}

@When[local_mode_api == "on" && os == "Windows"]
exclave func concatPath(prefix: String, old: String @local?): String @local! {
    let new: Array<Byte> @local! = Array<Byte>(prefix.size + old.size, repeat: 0)
    for (i in 0..prefix.size) {
        new[i] = prefix[i]
    }
    var (oldIdx, newIdx) = (0, prefix.size)
    while (oldIdx < old.size) {
        if (old[oldIdx] == b'/') {
            new[newIdx] = b'\\'
        } else {
            new[newIdx] = old[oldIdx]
        }
        oldIdx++
        newIdx++
    }
    unsafe { String.fromUtf8Unchecked(new) }
}

@When[os != "Windows"]
func fixLongPath(path: String): String {
    return path
}

@When[local_mode_api == "on" && os != "Windows"]
func fixLongPath(path: String @local?): String @local? {
    path
}

/// Validate the `FsError` returned by a native call and throw `FSException`
/// with the native error details (error code and message) when it reports a
/// failure.
///
/// # Throws
/// - [FSException](fs_package_exceptions.md#class-fsexception): if the
///   native result is null, or reports `rtnCode < 0`.
func throwOnFsError(resultptr: CPointer<FsError>, msg: String): Unit {
    unsafe {
        if (resultptr.isNull()) {
            throw FSException("Memory allocation failed in native code.")
        }
        let result = resultptr.read()
        LibC.free(resultptr)
        if (result.rtnCode < 0) {
            try {
                let errMessage = result.msg.toString()
                throw FSException("${msg}: error code '${result.rtnCode}', ${errMessage.trimAscii()}.")
            } finally {
                LibC.free(result.msg)
            }
        }
        LibC.free(result.msg)
    }
}

func callNativeFunc(path: String, nativeFunc: CFunc<(CString) -> CPointer<FsError>>, errMsgPrefix: String): Unit {
    unsafe {
        let cPath = LibC.mallocCString(path)
        let resultptr = nativeFunc(cPath)
        LibC.free(cPath)
        throwOnFsError(resultptr, errMsgPrefix)
    }
}

func callNativeFunc(
    path1: String,
    path2: String,
    nativeFunction: CFunc<(CString, CString) -> Int8>,
    msg: String
): Unit {
    unsafe {
        try (cPath1 = LibC.mallocCString(path1).asResource(), cPath2 = LibC.mallocCString(path2).asResource()) {
            var ret: Int8 = nativeFunction(cPath1.value, cPath2.value)
            if (ret < 0) {
                throw FSException("${msg} for paths '${path1}' and '${path2}': native function returned error code '${ret}'.")
            }
        }
    }
}

/**
 * Invoke a native function that takes two paths and reports failures
 * through `FsError`, throwing `FSException` with the native error details
 * (error code and message) when the native call fails or reports an error.
 *
 * # Throws
 * - [FSException](fs_package_exceptions.md#class-fsexception): if the
 *   native function cannot be invoked, or reports `rtnCode < 0`.
 */
func callNativeFunc(
    path1: String,
    path2: String,
    nativeFunction: CFunc<(CString, CString) -> CPointer<FsError>>,
    msg: String
): Unit {
    unsafe {
        try (cPath1 = LibC.mallocCString(path1).asResource(), cPath2 = LibC.mallocCString(path2).asResource()) {
            let resultptr = nativeFunction(cPath1.value, cPath2.value)
            throwOnFsError(resultptr, msg)
        }
    }
}

extend Array<Byte> {
    @When[os == "Windows" && local_mode_api == "on"]
    func equalsIgnoreCaseAndSlash(this @local?, that: String): Bool {
        // size is the same, and not 0
        var (b1, b2): (Byte, Byte)
        for (i in 0..this.size) {
            b1 = this[i]
            b2 = that[i]
            if (isSlash(b1)) {
                if (!isSlash(b2)) {
                    return false
                }
                continue
            }
            if (!byteEqualsIgnoreAsciiCase(b1, b2)) {
                return false
            }
        }
        return true
    }

    @When[os == "Windows" && local_mode_api != "on"]
    func equalsIgnoreCaseAndSlash(that: String): Bool {
        // size is the same, and not 0
        var (b1, b2): (Byte, Byte)
        for (i in 0..this.size) {
            b1 = this[i]
            b2 = that[i]
            if (isSlash(b1)) {
                if (!isSlash(b2)) {
                    return false
                }
                continue
            }
            if (!byteEqualsIgnoreAsciiCase(b1, b2)) {
                return false
            }
        }
        return true
    }

    @When[local_mode_api == "on"]
    func byteEqualsIgnoreAsciiCase(this @local?, b1: Byte, b2: Byte): Bool {
        if (b1 == b2) {
            return true
        }
        // b1 in 'A' ~ 'Z', and the lower case of b1 equals to b2
        if (b1 >= b'A' && b1 <= b'Z' && (b1 + 32) == b2) {
            return true
        }
        if (b2 >= b'A' && b2 <= b'Z' && (b2 + 32) == b1) {
            return true
        }
        return false
    }

    @When[local_mode_api != "on"]
    func byteEqualsIgnoreAsciiCase(b1: Byte, b2: Byte): Bool {
        if (b1 == b2) {
            return true
        }
        // b1 in 'A' ~ 'Z', and the lower case of b1 equals to b2
        if (b1 >= b'A' && b1 <= b'Z' && (b1 + 32) == b2) {
            return true
        }
        if (b2 >= b'A' && b2 <= b'Z' && (b2 + 32) == b1) {
            return true
        }
        return false
    }
}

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
 * This file defines Directory related classes.
 */
package std.fs

import std.collection.*

public class Directory {
    /*
     * @throws IllegalArgumentException while path is empty, or path is current directory,
     * or path is root directory, or path contains null character.
     * @throws FSException while path is exist, or while recursive is false
     * and the middle path is not exist.
     */
    public static func create(path: String, recursive!: Bool = false): Unit {
        let normalPath = removeTralingSlashChar(path)
        if (exists(normalPath)) {
            throw FSException("Cannot create directory: '${path}' already exists.")
        }
        if (recursive) {
            Directory.createRecursive(normalPath)
        } else {
            Directory.createNoRecursive(normalPath)
        }
    }

    /*
     * @throws IllegalArgumentException while path is empty, or path is current directory,
     * or path is root directory, or path contains null character.
     * @throws FSException while path is exist, or while recursive is false
     * and the middle path is not exist.
     */
    public static func create(path: Path, recursive!: Bool = false): Unit {
        create(path.toString(), recursive: recursive)
    }

    /*
     * @throws FSException while path is not exist or failed to create temporary directory
     * @throws IllegalArgumentException while path is empty or path contains null character
     */
    public static func createTemp(directoryPath: String): Path {
        createTemp(Path(directoryPath))
    }

    /*
     * @throws FSException while path is not exist or failed to create temporary directory.
     * @throws IllegalArgumentException while path is empty or path contains null character
     */
    public static func createTemp(directoryPath: Path): Path {
        var directoryPathArr = unsafe { canonicalize(directoryPath).toString().rawData() }

        // Append Six random characters and r'\0'
        var tmpStr = TMP_DIR
        var tempArr = Array<Byte>(directoryPathArr.size + tmpStr.size, repeat: 0)
        directoryPathArr.copyTo(tempArr, 0, 0, directoryPathArr.size)
        tmpStr.copyTo(tempArr, 0, directoryPathArr.size, tmpStr.size)
        unsafe {
            var arrPtr: CPointerHandle<Byte> = acquireArrayRawData(tempArr)
            var ret: Bool = CJ_FS_CreateTempDir(arrPtr.pointer)
            releaseArrayRawData(arrPtr)
            if (!ret) {
                throw FSException("Failed to create temporary directory '${directoryPath}'.")
            }
        }
        return Path(String.fromUtf8(tempArr.slice(0, tempArr.size - 1)))
    }

    public static func isEmpty(path: Path): Bool {
        isEmpty(path.toString())
    }

    public static func isEmpty(path: String): Bool {
        unsafe {
            let absPath = checkDirectoryPath(Path(path))
            let cPath: CString = LibC.mallocCString(absPath.toString())
            let ret = CJ_FS_ISDirEmpty(cPath)
            LibC.free(cPath)
            if (ret < 0) {
                throw FSException("Failed to check if directory '${path}' is empty.")
            }
            return ret == 0
        }
    }

    public static func readFrom(path: Path): Array<FileInfo> {
        let fileInfos = ArrayList<FileInfo>()
        walk(path) {
            info =>
                fileInfos.add(info)
                true
        }
        return fileInfos.toArray()
    }

    public static func readFrom(path: String): Array<FileInfo> {
        readFrom(Path(path))
    }

    /*
     * @throws FSException if the input path is not a directory.
     * @throws FSException if get handle of the directory failed.
     */
    public static func walk(path: Path, f: (FileInfo) -> Bool): Unit {
        let absPath = checkDirectoryPath(path)
        let absPathStr = absPath.toString()

        func walkFuncWrapper(cstr: CString): Bool {
            let fileName = cstr.toString()
            unsafe { LibC.free(cstr) }
            let fullPathName = String.join([absPathStr, fileName], delimiter: SLASH_STRING)
            f(FileInfo(Path(fullPathName), false))
        }

        var dirHandle: UIntNative = 0
        let cPath = unsafe { LibC.mallocCString(absPathStr) }
        let firstFile = unsafe { CJ_FS_GetDirHandleAndFirstFile(cPath, inout dirHandle) }
        unsafe { LibC.free(cPath) }
        if (dirHandle == 0) {
            throw FSException("Failed to obtain directory listing for '${path}'.")
        }

        // firstFile only has value on windows
        try {
            if (!firstFile.isNull() && !walkFuncWrapper(firstFile)) {
                return
            }

            while (true) {
                let cstr = unsafe { CJ_FS_ReadDirHandle(dirHandle) }
                if (cstr.isNull() || !walkFuncWrapper(cstr)) {
                    return
                }
            }
        } finally {
            unsafe { CJ_FS_CloseDirHandle(dirHandle) }
        }
    }

    public static func walk(path: String, f: (FileInfo) -> Bool): Unit {
        walk(Path(path), f)
    }

    private static func createSubDirectory(parent: String, name: String): String {
        PathValidator.throwIfEmptyOrContainsNullByte("name", name, false)
        if (containsSlash(name)) {
            throw FSException("Directory name '${name}' cannot contain path separator.")
        }
        let pathStr = String.join([parent, name], delimiter: SLASH_STRING)
        if (exists(pathStr)) {
            throw FSException("Cannot create subdirectory: '${name}' already exists in '${pathStr}'.")
        }
        callNativeFunc(pathStr, CJ_FS_DirCreate, "Failed to create directory '${pathStr}'")
        return pathStr
    }

    private static func copyDirectory(srcDir: String, destDir: String): Int64 {
        let srcQueue = ArrayList<String>()
        let destQueue = ArrayList<String>()
        srcQueue.add(srcDir)
        destQueue.add(destDir)
        let fail = Box<Bool>(false)
        while (!srcQueue.isEmpty()) {
            let index = srcQueue.size - 1
            walkAndCopy(srcQueue, destQueue, index, fail)
            if (fail.value) {
                return -1
            }
            srcQueue.remove(at: index)
            destQueue.remove(at: index)
        }
        return 0
    }

    /// Copy one regular file with `CJ_FS_CopyREF` and report failure through
    /// `fail`; `false` is returned when the copy fails.
    private static func tryCopyRegularFile(srcPath: String, destPath: String, fail: Box<Bool>): Bool {
        unsafe {
            try (srcString = LibC.mallocCString(srcPath).asResource(), destString = LibC.mallocCString(destPath)
                .asResource()) {
                let resultptr = CJ_FS_CopyREF(srcString.value, destString.value)
                if (resultptr.isNull()) {
                    fail.value = true
                    return false
                }
                let result = resultptr.read()
                LibC.free(resultptr)
                try {
                    if (result.rtnCode < 0) {
                        fail.value = true
                        return false
                    }
                } finally {
                    LibC.free(result.msg)
                }
            }
        }
        return true
    }

    private static func walkAndCopy(srcQueue: ArrayList<String>, destQueue: ArrayList<String>, index: Int64,
        fail: Box<Bool>): Unit {
        let (curSrcDir, curDestDir) = (srcQueue[index], destQueue[index])
        walk(curSrcDir) {
            info =>
                var fName = info.path.fileName
                if (fName.isEmpty()) {
                    throw FSException("File name is empty.")
                }
                if (info.isDirectory()) {
                    let destPath = Path(curDestDir).join(fName)
                    var destPathStr = if (exists(destPath)) {
                        destPath.toString()
                    } else {
                        createSubDirectory(curDestDir, fName)
                    }
                    destQueue.add(destPathStr)
                    srcQueue.add(info.path.toString())
                    return true
                }
                unsafe {
                    var srcPath = info.path.toString()
                    var destPath = Path(curDestDir).join(fName).toString()
                    if (info.isRegular()) {
                        if (!tryCopyRegularFile(srcPath, destPath, fail)) {
                            return false
                        }
                    } else if (info.isSymbolicLink()) {
                        try (srcString = LibC.mallocCString(srcPath).asResource(), destString = LibC
                            .mallocCString(destPath)
                            .asResource()) {
                            let ret = CJ_FS_CopyLink(srcString.value, destString.value)
                            if (ret < 0) {
                                fail.value = true
                                return false
                            }
                        }
                    } else {
                        // Preserve the original semantics: unsupported entry
                        // types (FIFOs, sockets, device nodes) fail the
                        // directory copy instead of being silently skipped.
                        fail.value = true
                        return false
                    }
                }
                return true
        }
    }

    /*
     * @throws FSException while sourceDirPath is not exist,
     * or destinationDirPath is exit while overwrite is false, or failed to copy,
     * or destinationDirPath is in sourceDirPath.
     * @throws IllegalArgumentException while path contains null character.
     */
    static func copy(sourceDirPath: String, destinationDirPath: String, overwrite: Bool): Unit {
        PathValidator.throwIfEmptyOrContainsNullByte("sourceDirPath", sourceDirPath, true)
        PathValidator.throwIfEmptyOrContainsNullByte("destinationDirPath", destinationDirPath, true)
        if (!exists(sourceDirPath)) {
            throw FSException("Cannot copy: source directory '${sourceDirPath}' does not exist.")
        }
        if (!overwrite && exists(destinationDirPath)) {
            throw FSException("Cannot copy to '${destinationDirPath}': directory already exists and overwrite is false.")
        }

        if (!exists(destinationDirPath)) {
            Directory.create(destinationDirPath, recursive: true)
        }
        let srcFullPath = canonicalize(sourceDirPath).toString()
        let destFullPath = canonicalize(destinationDirPath).toString()
        if (destFullPath == srcFullPath) {
            return
        }
        if (destFullPath.startsWith(srcFullPath) && destFullPath.removePrefix(srcFullPath).startsWith(SLASH_STRING)) {
            throw FSException("Cannot copy: destination '${destinationDirPath}' is a subdirectory of source '${sourceDirPath}'.")
        }
        if (copyDirectory(srcFullPath, destFullPath) == -1) {
            throw FSException("Failed to copy directory from '${sourceDirPath}' to '${destinationDirPath}'.")
        }
    }

    /*
     * @throws FSException if parent directory does not exists
     * @throws FSException if path is null or system create directory failed
     */
    private static func createNoRecursive(path: String): Unit {
        let parent = Path(path).parent
        if (!parent.isEmpty() && !exists(parent)) {
            throw FSException("Failed to create directory '${path}': parent directory '${parent}' does not exist.")
        }
        callNativeFunc(path, CJ_FS_DirCreate, "Failed to create directory '${path}'")
    }

    /*
     * @throws IllegalArgumentException if path is invalid
     */
    private static func removeTralingSlashChar(path: String): String {
        // cannot create path "", "./" or "/" or r'\0'
        if (path.isEmpty() || path == CURRENT_DIRECTORY_STRING || path == ROOT_DIRECTORY_STRING || path.contains(
            NULL_BYTE)) {
            throw IllegalArgumentException("Invalid path '${path}': cannot create directory.")
        }

        // skip the end r'/'
        var lastLetterIdx: Int64 = skipEndSlash(path)

        // cannot create path "/[/]*/",
        if (lastLetterIdx < 0) {
            throw IllegalArgumentException("Invalid path '${path}': cannot create directory.")
        }
        return path[..=lastLetterIdx]
    }

    /*
     * @throws FSException if directory path already exists
     * @throws FSException if system create directory failed
     */
    private static func createRecursive(path: String): Unit {
        callNativeFunc(path, CJ_FS_DirCreateRecursive, "Failed to recursive create directory '${path}'")
    }
}

func checkDirectoryPath(path: Path): Path {
    let info = FileInfo(path)
    if (!info.isDirectory()) {
        throw FSException("Invalid argument 'path': '${path}' is not a directory.")
    }
    return info.path
}

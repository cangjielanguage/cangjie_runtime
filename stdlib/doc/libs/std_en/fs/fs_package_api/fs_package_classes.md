# Classes

## class Directory

```cangjie
public class Directory {}
```

Function: Represents a directory in the file system, providing capabilities for creation, movement, copying, deletion, attribute querying, and directory traversal.

> **Note:**
>
> An illegal path refers to any of the following cases:
>
> - Path contains illegal characters such as spaces, tabs, line breaks, etc.
> - Path contains invalid characters such as special characters or control characters.
> - Path contains non-existent directories or files.
> - Path contains inaccessible directories or files due to insufficient permissions or being locked.

When inputting paths, avoid using illegal characters to ensure path validity for correct access to target files or directories.

### static func create(Path, Bool)

```cangjie
public static func create(path: Path, recursive!: Bool = false): Unit
```

Function: Creates a directory.

Specifies whether to create recursively. If recursive creation is required, non-existent directories in the path will be created level by level.

> **Note:**
>
> - On Windows, with the default configuration, the Win32 path length limit is 260 characters (total path, including the drive letter and the terminating NUL); creating a directory is effectively limited to 248 characters (12 fewer than for files, reserved for the legacy short-name alias of files inside the directory). Creation beyond these limits fails with error code -2 (ENOENT, "No such file or directory").
> - A path prefixed with `\\?\` is passed to the system unchanged and is not subject to the limits above (extended-length paths are capped at about 32767 characters; UNC paths must use the `\\?\UNC\` prefix). The prefix disables system path normalization (`.` and `..` are no longer resolved), so use it only with trusted input or validate each component up front (at most 255 characters, no illegal characters) to avoid its misuse as a path-traversal bypass.
> - When `recursive` is `true`, level-by-level creation follows existing intermediate symbolic links in the path (consistent with the `mkdir -p` convention). The creation does not check for or prevent concurrent replacement of intermediate components with symbolic links, so the directory must not be treated as a security boundary. To guard against this, use a parent directory with restricted permissions and verify the actual path after creation (for example with `canonicalize`).

Parameters:

- path: [Path](fs_package_structs.md#struct-path) - The directory path to be created.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to create directories recursively. true for recursive creation, false for non-recursive creation (default: false).

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the directory already exists (including `.`, an existing root such as `C:\` on Windows, or a dangling symbolic link), intermediate directories do not exist during non-recursive creation, insufficient permissions, or other reasons prevent directory creation.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the path is empty, consists only of path separators (such as `/` and `//` on Unix, or `/` and `\` on Windows), is exactly the current-directory spelling (`./` on Unix, `.\` on Windows), or contains null characters.

### static func create(String, Bool)

```cangjie
public static func create(path: String, recursive!: Bool = false): Unit
```

Function: Creates a directory.

Specifies whether to create recursively. If recursive creation is required, non-existent directories in the path will be created level by level.

> **Note:**
>
> - On Windows, with the default configuration, the Win32 path length limit is 260 characters (total path, including the drive letter and the terminating NUL); creating a directory is effectively limited to 248 characters (12 fewer than for files, reserved for the legacy short-name alias of files inside the directory). Creation beyond these limits fails with error code -2 (ENOENT, "No such file or directory").
> - A path prefixed with `\\?\` is passed to the system unchanged and is not subject to the limits above (extended-length paths are capped at about 32767 characters; UNC paths must use the `\\?\UNC\` prefix). The prefix disables system path normalization (`.` and `..` are no longer resolved), so use it only with trusted input or validate each component up front (at most 255 characters, no illegal characters) to avoid its misuse as a path-traversal bypass.
> - When `recursive` is `true`, level-by-level creation follows existing intermediate symbolic links in the path (consistent with the `mkdir -p` convention). The creation does not check for or prevent concurrent replacement of intermediate components with symbolic links, so the directory must not be treated as a security boundary. To guard against this, use a parent directory with restricted permissions and verify the actual path after creation (for example with `canonicalize`).

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The directory path string to be created.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to create directories recursively. true for recursive creation, false for non-recursive creation (default: false).

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the directory already exists (including `.`, an existing root such as `C:\` on Windows, or a dangling symbolic link), intermediate directories do not exist during non-recursive creation, insufficient permissions, or other reasons prevent directory creation.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the path is empty, consists only of path separators (such as `/` and `//` on Unix, or `/` and `\` on Windows), is exactly the current-directory spelling (`./` on Unix, `.\` on Windows), or contains null characters.

### static func createTemp(Path)

```cangjie
public static func createTemp(directoryPath: Path): Path
```

Function: Creates a temporary directory under the specified directory.

Parameters:

- directoryPath: [Path](fs_package_structs.md#struct-path) - The directory path in [Path](fs_package_structs.md#struct-path) format.

Returns:

- [Path](./fs_package_structs.md#struct-path) - The path corresponding to the temporary directory.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the directory does not exist or creation fails for other reasons.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the directory is empty or contains null characters.

### static func createTemp(String)

```cangjie
public static func createTemp(directoryPath: String): Path
```

Function: Creates a temporary directory under the specified directory.

Parameters:

- directoryPath: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The directory path string.

Returns:

- [Path](./fs_package_structs.md#struct-path) - The path corresponding to the temporary directory.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the directory does not exist or creation fails for other reasons.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the directory is empty or contains null characters.

### static func isEmpty(Path)

```cangjie
public static func isEmpty(path: Path): Bool
```

Function: Checks if the specified directory is empty.

> **Note:**
>
> - A relative path is first converted to an absolute path; if the converted path exceeds the platform path limit (usually 4096 bytes on Linux, 1024 bytes on macOS, and the default 260 characters on Windows), this function throws [FSException](fs_package_exceptions.md#class-fsexception) even when the original spelling (for example, padded with `./`) can be accessed.
> - Entry inspection also concatenates the directory path with entry names (Linux/macOS) or a wildcard (Windows); if the result exceeds the platform limit, this function throws [FSException](fs_package_exceptions.md#class-fsexception) instead of returning `true` or `false`. Avoid overly long paths or paths padded with `./`, and keep the path length under control before calling.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The path corresponding to the directory to be checked.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if the directory is empty, false otherwise.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the specified path does not exist, is not a directory, or an error occurs in the underlying interface during checking.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the specified path is empty or contains null characters.

### static func isEmpty(String)

```cangjie
public static func isEmpty(path: String): Bool
```

Function: Checks if the specified directory is empty.

> **Note:**
>
> - A relative path is first converted to an absolute path; if the converted path exceeds the platform path limit (usually 4096 bytes on Linux, 1024 bytes on macOS, and the default 260 characters on Windows), this function throws [FSException](fs_package_exceptions.md#class-fsexception) even when the original spelling (for example, padded with `./`) can be accessed.
> - Entry inspection also concatenates the directory path with entry names (Linux/macOS) or a wildcard (Windows); if the result exceeds the platform limit, this function throws [FSException](fs_package_exceptions.md#class-fsexception) instead of returning `true` or `false`. Avoid overly long paths or paths padded with `./`, and keep the path length under control before calling.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The path string corresponding to the directory to be checked.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if the directory is empty, false otherwise.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the specified path does not exist, is not a directory, or an error occurs in the underlying interface during checking.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the specified path is empty or contains null characters.

### static func readFrom(Path)

```cangjie
public static func readFrom(path: Path): Array<FileInfo>
```

Function: Retrieves the list of sub-items in the current directory.

The order of sub-items in the array depends on the system's file sorting.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The path corresponding to the directory whose sub-items are to be read.

Returns:

- [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[FileInfo](fs_package_structs.md#struct-fileinfo)> - The list of sub-items in the current directory.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the specified path does not exist, is not a directory, or fails to retrieve member information.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the specified path is empty or contains null characters.

> **Note:**
>
> - On Unix-like platforms (such as Linux and macOS), file names may contain arbitrary bytes: if the directory contains an entry whose name is not valid UTF-8, this function cannot convert it to a string and throws [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) during the strict UTF-8 validation (the entry is not skipped). Ensure the target directory contains only valid UTF-8 names, or catch the exception.
> - On Windows, file names are stored as UTF-16 and are converted to UTF-8 before being returned: for an entry whose name contains UTF-16 sequences that cannot be mapped to UTF-8 (such as unpaired surrogates), the affected part of the name is replaced with U+FFFD. The returned name differs from the real file name, and the entry can no longer be addressed by that name through [exists](./fs_package_funcs.md#func-existspath), file opening, or removal; use platform-native interfaces to operate on such entries.
> - Directory copy ([copy](./fs_package_funcs.md#func-copypath-path-bool)) throws [FSException](./fs_package_exceptions.md#class-fsexception) on such an entry and may leave already-copied sub-items behind.

### static func readFrom(String)

```cangjie
public static func readFrom(path: String): Array<FileInfo>
```

Function: Retrieves the list of sub-items in the current directory.

The order of sub-items in the array depends on the system's file sorting.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The path string corresponding to the directory whose sub-items are to be read.

Returns:

- [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[FileInfo](./fs_package_structs.md#struct-fileinfo)> - The list of sub-items in the current directory.

Exceptions:

- [FSException](./fs_package_exceptions.md#class-fsexception) - Throws an exception if the specified path does not exist, is not a directory, or fails to retrieve member information.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the specified path is empty or contains null characters.

> **Note:**
>
> If the directory contains an entry whose name is not valid UTF-8: on Unix-like platforms, [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) is thrown; on Windows, the name is returned with U+FFFD replacing the unmappable part and the entry can no longer be addressed by that name. See the note in [Directory.readFrom(Path)](#static-func-readfrompath).

### static func walk(Path, (FileInfo)->Bool)

```cangjie
public static func walk(path: Path, f: (FileInfo)->Bool): Unit
```

Function: Traverses sub-items (non-recursive, excluding sub-directories' sub-items) under the directory corresponding to `path` and executes a callback function for each sub-item.

The `walk` function exits when traversal completes or the callback function `f` returns false. The traversal order depends on the system's file sorting.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The path corresponding to the directory to be traversed.
- f: ([FileInfo](./fs_package_structs.md#struct-fileinfo)) -> [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The callback function executed for each sub-item. The input parameter is the metadata of the sub-item, and the return value indicates whether to continue traversal.

Exceptions:

- [FSException](./fs_package_exceptions.md#class-fsexception) - Throws an exception if the specified path does not exist, is not a directory, or fails to retrieve member information.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the specified path is empty or contains null characters.

> **Note:**
>
> If the directory contains an entry whose name is not valid UTF-8: on Unix-like platforms, [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) is thrown; on Windows, the name is returned with U+FFFD replacing the unmappable part and the entry can no longer be addressed by that name. See the note in [Directory.readFrom(Path)](#static-func-readfrompath).

### static func walk(String, (FileInfo)->Bool)

```cangjie
public static func walk(path: String, f: (FileInfo)->Bool): Unit
```

Function: Traverses sub-items (non-recursive, excluding sub-directories' sub-items) under the directory corresponding to `path` and executes a callback function for each sub-item.

The `walk` function exits when traversal completes or the callback function `f` returns false. The traversal order depends on the system's file sorting.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The path string corresponding to the directory to be traversed.
- f: ([FileInfo](./fs_package_structs.md#struct-fileinfo)) -> [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The callback function executed for each sub-item. The input parameter is the metadata of the sub-item, and the return value indicates whether to continue traversal.

Exceptions:

- [FSException](./fs_package_exceptions.md#class-fsexception) - Throws an exception if the specified path does not exist, is not a directory, or fails to retrieve member information.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the specified path is empty or contains null characters.

> **Note:**
>
> If the directory contains an entry whose name is not valid UTF-8: on Unix-like platforms, [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) is thrown; on Windows, the name is returned with U+FFFD replacing the unmappable part and the entry can no longer be addressed by that name. See the note in [Directory.readFrom(Path)](#static-func-readfrompath).

## class File

```cangjie
public class File <: Resource & IOStream & Seekable {
    public init(path: String, mode: OpenMode)
    public init(path: Path, mode: OpenMode)
}
```

Function: Provides functions for file operations, including opening, creating, closing, moving, copying, deleting, stream-based read/write operations, attribute querying, and other functions.

> **Note:**
>
> On macOS and iOS, a single read or write operation on a `File` must not exceed `INT_MAX` (2147483647 bytes); larger calls throw [FSException](fs_package_exceptions.md#class-fsexception). Split larger transfers into multiple calls not exceeding this limit. The same limit applies to `File.writeTo` and `File.appendTo`: for `File.writeTo`, split larger data into multiple writes (for example, `writeTo` for the first chunk followed by `appendTo` for the rest); for `File.appendTo`, split larger data into multiple `appendTo` calls, each not exceeding this limit.

> **Note:**
>
> An illegal path refers to any of the following cases:
>
> - Path contains illegal characters such as spaces, tabs, line breaks, etc.
> - Path contains invalid characters such as special characters or control characters.
> - Path contains non-existent directories or files.
> - Path contains inaccessible directories or files due to insufficient permissions or being locked.

When inputting paths, avoid using illegal characters to ensure path validity for correct access to target files or directories.

> **Warning:**
>
> The created [File](fs_package_classes.md#class-file) object will open the corresponding file by default. Call the [close](fs_package_classes.md#func-close) function promptly after use to avoid resource leaks.

Parent Types:

- [Resource](../../core/core_package_api/core_package_interfaces.md#interface-resource)
- [IOStream](../../io/io_package_api/io_package_interfaces.md#interface-iostream)
- [Seekable](../../io/io_package_api/io_package_interfaces.md#interface-seekable)

### prop fileDescriptor

```cangjie
public prop fileDescriptor: FileDescriptor
```

Function: Retrieves file descriptor information.

Type: [FileDescriptor](fs_package_structs.md#struct-filedescriptor)

### prop info

```cangjie
public prop info: FileInfo
```

Function: Retrieves file metadata information.

> **Note:**
>
> - `info` returns a snapshot of the path at the time the file was opened (a [FileInfo](fs_package_structs.md#struct-fileinfo) object cached at construction), not live metadata of the handle. Its `size`, timestamps, and other properties are still queried on the fly via that path, but the path itself is not updated as the file changes.
> - If the file is renamed via [rename](./fs_package_funcs.md#func-renamestring-string-bool) or deleted via [remove](./fs_package_funcs.md#func-removestring-bool) while it is open, the handle remains valid and `read`/`write`/`length` still work; however, path-based properties such as `info.size` are queried via the old path and may throw [FSException](fs_package_exceptions.md#class-fsexception). The `error code '-1'` in the exception message is the failure return value of the underlying native interface, not a system error code. `info.path` still returns the old path spelling used at open time and does not follow renames.
> - For the live size of an open file, use [length](#prop-length) (handle-based); for metadata of the new path, construct a new `FileInfo` with the new path. On the same `File` object, the data channel (`read`/`write`/`length`) and the metadata channel (`info`) are not guaranteed to agree after a rename or remove under the open handle.

Type: [FileInfo](fs_package_structs.md#struct-fileinfo)

### prop length

```cangjie
public prop length: Int64
```

Function: Retrieves the byte count of data from the file header to the file tail.

> **Note:**
>
> On POSIX platforms such as Linux and macOS, a directory can be opened only in read-only mode, and this property returns `-1` for it; sockets and other types whose size cannot be obtained, or an invalid or closed handle, also return `-1`; on Windows, a directory usually cannot be opened as a file, and constructing a [File](fs_package_classes.md#class-file) throws [FSException](fs_package_exceptions.md#class-fsexception). Check whether the returned value is negative before using it, and do not treat `-1` as a valid byte count (for example, as an array length).

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

<!--Del_sink-->
### prop length

```cangjie
public prop length: Int64 @local!
```

Function: Obtains the number of data bytes from the beginning to the end of the file.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.
> - On POSIX platforms such as Linux and macOS, a directory can be opened only in read-only mode, and this property returns `-1` for it; sockets and other types whose size cannot be obtained, or an invalid or closed handle, also return `-1`; on Windows, a directory usually cannot be opened as a file, and constructing a [File](fs_package_classes.md#class-file) throws [FSException](fs_package_exceptions.md#class-fsexception). Check whether the returned value is negative before using it, and do not treat `-1` as a valid byte count (for example, as an array length).

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) @local!

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_length_file.txt", recursive: true)

    // Create a file and write 3 bytes
    let writeData: Array<Byte> = [65, 66, 67] // ABC
    File.writeTo("./test_local_length_file.txt", writeData)

    // Open the `@local!` file and obtain the file length
    let path: String @local! = "./test_local_length_file.txt"
    let file: File @local! = File(path, OpenMode.Read) @local!
    println("File length: ${file.length}")

    // Close the file
    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_length_file.txt", recursive: true)
}
```

Output:

```text
File length: 3
```

<!--DelEnd_sink-->
### init(Path, OpenMode)

```cangjie
public init(path: Path, mode: OpenMode)
```

Function: Creates a [File](fs_package_classes.md#class-file) object.

Specifies the file path and opening mode (read/write permissions). The path supports both relative and absolute paths.

Parameters:

- path: [Path](fs_package_structs.md#struct-path) - The file path.
- mode: [OpenMode](fs_package_enums.md#enum-openmode) - The file opening mode.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the file does not exist when opened in read-only mode, the parent directory does not exist, or other reasons prevent file opening.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the path is empty or contains null characters.

### init(String, OpenMode)

```cangjie
public init(path: String, mode: OpenMode)
```

Function: Creates a [File](fs_package_classes.md#class-file) object.

Specifies the file path and opening mode (read/write permissions). The path supports both relative and absolute paths.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The file path string.
- mode: [OpenMode](fs_package_enums.md#enum-openmode) - The file opening mode.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the file does not exist when opened in read-only mode, the parent directory does not exist, or other reasons prevent file opening.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the path is an empty string or contains null characters.

<!--Del_sink-->
### init(this @local!, String @local!, OpenMode @local!)

```cangjie
public exclave init(this @local!, path: String @local!, mode: OpenMode @local!)
```

Function: Creates a [File](fs_package_classes.md#class-file) object.

The file path and the file open mode (read/write permission) must be specified; both relative and absolute paths are supported.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- this @local! - The `@local!` instance being constructed.
- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) @local! - The file path string.
- mode: [OpenMode](fs_package_enums.md#enum-openmode) @local! - The file open mode.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the file is opened in read-only mode but does not exist, if the parent directory of the file does not exist, or if the file cannot be opened for other reasons.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if path is an empty string or path contains a null character.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_init_file.txt", recursive: true)

    // Create a File object in the local region
    let path: String @local! = "./test_local_init_file.txt"
    let file: File @local! = File(path, OpenMode.ReadWrite) @local!

    // Verify that the file is created successfully
    println("Was the file created successfully? ${exists("./test_local_init_file.txt")}")

    // Close the file
    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_init_file.txt", recursive: true)
}
```

Output:

```text
Was the file created successfully? true
```

<!--DelEnd_sink-->
### static func appendTo(Path, Array\<Byte>)

```cangjie
public static func appendTo(path: Path, buffer: Array<Byte>): Unit
```

Function: Opens the file at the specified path and writes the buffer in append mode. Creates the file if it does not exist.

Parameters:

- path: [Path](fs_package_structs.md#struct-path) - The file path.
- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The bytes to be written.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if file opening or writing fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the file path is empty or contains null characters.

### static func appendTo(String, Array\<Byte>)

```cangjie
public static func appendTo(path: String, buffer: Array<Byte>): Unit
```

Function: Opens the file at the specified path and writes the buffer in append mode. Creates the file if it does not exist.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The file path string.
- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The bytes to be written.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if file opening or writing fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the file path is an empty string or contains null characters.

### static func create(Path)

```cangjie
public static func create(path: Path): File
```

Function: Creates a file at the specified path and returns a [File](#class-file) instance in write-only mode.

> **Note:**
>
> - This function is not thread-safe: the existence check and the actual creation are not atomic. When multiple threads or processes concurrently create files at the same path, they may overwrite each other's files.
> - Do not use this function when multiple threads or processes may concurrently create files at the same path, or when the path resides in a directory that others can modify.

Parameters:

- path: [Path](fs_package_structs.md#struct-path) - The file path.

Returns:

- [File](fs_package_classes.md#class-file) - The [File](fs_package_classes.md#class-file) instance.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the parent directory of the path does not exist or the file already exists.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the file path is empty or contains null characters.

### static func create(String)

```cangjie
public static func create(path: String): File
```

Function: Creates a file at the specified path and returns a [File](#class-file) instance in write-only mode.

> **Note:**
>
> - This function is not thread-safe: the existence check and the actual creation are not atomic. When multiple threads or processes concurrently create files at the same path, they may overwrite each other's files.
> - Do not use this function when multiple threads or processes may concurrently create files at the same path, or when the path resides in a directory that others can modify.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The file path string.

Returns:

- [File](fs_package_classes.md#class-file) - The [File](fs_package_classes.md#class-file) instance.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Throws an exception if the parent directory of the path does not exist or the file already exists.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the file path is an empty string or contains null characters.

### static func createTemp(Path)

```cangjie
public static func createTemp(directoryPath: Path): File
```

Function: Creates a temporary file under the specified directory.

<!--Del_sink-->
### static func readFrom(String)

```cangjie
public static exclave func readFrom(path: String @local!): Array<Byte> @local!
```

Function: Reads the entire content of the file corresponding to the specified path; the returned byte array is bound to the caller's local region.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) @local! - The file path string.

Returns:

- [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> @local! - The byte array of the file content.

Exceptions:

- [FSException](./fs_package_exceptions.md#class-fsexception) - Thrown if the specified path does not exist or reading the file content fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the specified path is empty or contains a null character.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_read_from.txt", recursive: true)

    // Create the file and write data first
    let writeData: Array<Byte> = [74, 75, 76] // JKL
    File.writeTo("./test_local_read_from.txt", writeData)

    // Read the entire file content in the local region
    let path: String @local! = "./test_local_read_from.txt"
    let readData: Array<Byte> @local! = File.readFrom(path)
    println("Bytes read: ${readData.size}")
    println("Content: ${readData[0]}, ${readData[1]}, ${readData[2]}")

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_read_from.txt", recursive: true)
}
```

Output:

```text
Bytes read: 3
Content: 74, 75, 76
```

<!--DelEnd_sink-->

### static func writeTo(Path, Array\<Byte>)

```cangjie
public static func writeTo(path: Path, buffer: Array<Byte>): Unit
```

Function: Opens the file at the specified path and writes `buffer` to it in overwrite mode: if the file exists, it is truncated to zero bytes; if it does not exist, a new file is created.

Parameters:

- path: [Path](fs_package_structs.md#struct-path) - The file path.
- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The bytes to write.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if opening or writing the file fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the file path is empty or contains a null character.

> **Note:**
>
> On macOS and iOS, a single write must not exceed `INT_MAX` (2147483647 bytes); larger calls throw [FSException](fs_package_exceptions.md#class-fsexception). Split larger data into multiple writes (for example, write the first chunk via `writeTo` and append the rest via `appendTo`).

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_write_file.txt", recursive: true)

    // Create the file path to be written
    let testFile = Path("./test_write_file.txt")

    // Create the data to write
    var data: Array<Byte> = [77, 78, 79] // MNO

    // Write the data to the file via File.writeTo
    File.writeTo(testFile, data)

    // Verify the write result by reading the content back via File.readFrom
    let readData = File.readFrom("./test_write_file.txt")

    // Check whether the file content is correct
    println("Is the file content correct? result: ${readData == data}")

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_write_file.txt", recursive: true)
}
```

Output:

```text
Is the file content correct? result: true
```

### static func writeTo(String, Array\<Byte>)

```cangjie
public static func writeTo(path: String, buffer: Array<Byte>): Unit
```

Function: Opens the file at the specified path and writes `buffer` to it in overwrite mode: if the file exists, it is truncated to zero bytes; if it does not exist, a new file is created.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The file path string.
- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The bytes to write.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if opening or writing the file fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the file path is an empty string or contains a null character.

> **Note:**
>
> On macOS and iOS, a single write must not exceed `INT_MAX` (2147483647 bytes); larger calls throw [FSException](fs_package_exceptions.md#class-fsexception). Split larger data into multiple writes (for example, write the first chunk via `writeTo` and append the rest via `appendTo`).

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_write_file.txt", recursive: true)

    // Create the data to write
    var data: Array<Byte> = [77, 78, 79] // MNO

    // Write the data to the file via File.writeTo
    File.writeTo("./test_write_file.txt", data)

    // Verify the write result by reading the content back via File.readFrom
    let readData = File.readFrom("./test_write_file.txt")

    // Check whether the file content is correct
    println("Is the file content correct? result: ${readData == data}")

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_write_file.txt", recursive: true)
}
```

Output:

```text
Is the file content correct? result: true
```

### func canRead()

```cangjie
public func canRead(): Bool
```

Function: Determines whether the current [File](fs_package_classes.md#class-file) object is readable.

The return value is determined by the `openMode` used to create the file object; it returns false after the file object is closed.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - true means readable; false means not readable or the file object is closed.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_canread_file.txt", recursive: true)

    // Create a test file
    let file = File("./test_canread_file.txt", OpenMode.ReadWrite)

    // Check whether the file is readable
    let readable = file.canRead()

    // Print the result
    println("File is readable: ${readable}")

    // Close the file
    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_canread_file.txt", recursive: true)
}
```

Output:

```text
File is readable: true
```

### func canWrite()

```cangjie
public func canWrite(): Bool
```

Function: Determines whether the current [File](fs_package_classes.md#class-file) object is writable.

The return value is determined by the `openMode` used to create the file object; it returns false after the file object is closed.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - true means writable; false means not writable or the file object is closed.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_canwrite_file.txt", recursive: true)

    // Create a test file
    let file = File.create("./test_canwrite_file.txt")

    // Check whether the file is writable
    let writable = file.canWrite()

    // Print the result
    println("File is writable: ${writable}")

    // Close the file
    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_canwrite_file.txt", recursive: true)
}
```

Output:

```text
File is writable: true
```

<!--Del_sink-->
### func close()

```cangjie
public exclave func close(this @local!): Unit
```

Function: Closes the current [File](fs_package_classes.md#class-file) object.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- this @local! - The current `@local!` instance on which the method is called.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the close fails.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_close_file.txt", recursive: true)

    // Create a File object in the local region
    let path: String @local! = "./test_local_close_file.txt"
    let file: File @local! = File(path, OpenMode.ReadWrite) @local!

    // Close the file
    file.close()
    println("File is closed after close: ${file.isClosed()}")

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_close_file.txt", recursive: true)
}
```

Output:

```text
File is closed after close: true
```

<!--DelEnd_sink-->

<!--Del_sink-->
### func flush()

```cangjie
public func flush(this @local?): Unit
```

Function: Writes the buffered data to the stream. Since [File](fs_package_classes.md#class-file) has no buffer, this function has no actual effect.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- this @local? - The current `@local?` instance on which the method is called.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_flush_file.txt", recursive: true)

    // Create a File object in the local region
    let path: String @local! = "./test_local_flush_file.txt"
    let file: File @local! = File(path, OpenMode.ReadWrite) @local!

    // Explicitly bind the `@local?` receiver
    let localFile: File @local? = file

    // Flush the buffer (File has no buffer, so this function has no actual effect)
    localFile.flush()
    println("File is open after flush: ${!localFile.isClosed()}")

    // Close the file
    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_flush_file.txt", recursive: true)
}
```

Output:

```text
File is open after flush: true
```

<!--DelEnd_sink-->

<!--Del_sink-->
### func isClosed()

```cangjie
public func isClosed(this @local?): Bool
```

Function: Determines whether the current [File](fs_package_classes.md#class-file) object is closed.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- this @local? - The current `@local?` instance on which the method is called.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - true if closed, false if not closed.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_isclosed_file.txt", recursive: true)

    // Create a File object in the local region
    let path: String @local! = "./test_local_isclosed_file.txt"
    let file: File @local! = File(path, OpenMode.ReadWrite) @local!

    // Explicitly bind the `@local?` receiver
    let localFile: File @local? = file

    // Check whether the file is closed
    println("File is closed before close: ${localFile.isClosed()}")

    // Close the file
    file.close()
    println("File is closed after close: ${localFile.isClosed()}")

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_isclosed_file.txt", recursive: true)
}
```

Output:

```text
File is closed before close: false
File is closed after close: true
```

<!--DelEnd_sink-->

<!--Del_sink-->
### func read(Array\<Byte>)

```cangjie
public exclave func read(this @local!, buffer: Array<Byte> @local!): Int64
```

Function: Reads data from the file into buffer.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- this @local! - The current `@local!` instance on which the method is called.
- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> @local! - The buffer that holds the read data.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - If the read succeeds, returns the number of bytes read; returns 0 if the file has been fully read.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if buffer is empty.
- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the read fails, the file is closed, or the file is not readable.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_read_file.txt", recursive: true)

    // Create the file and write data first
    let writeData: Array<Byte> = [89, 90, 91] // YZ[
    File.writeTo("./test_local_read_file.txt", writeData)

    // Open the `@local!` file for reading
    let path: String @local! = "./test_local_read_file.txt"
    let file: File @local! = File(path, OpenMode.Read) @local!

    // Allocate the `@local!` buffer
    let buffer: Array<Byte> @local! = [0, 0, 0]

    // Read data
    let bytesRead = file.read(buffer)
    println("Bytes read: ${bytesRead}")
    println("Content: ${buffer[0]}, ${buffer[1]}, ${buffer[2]}")

    // Close the file
    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_read_file.txt", recursive: true)
}
```

Output:

```text
Bytes read: 3
Content: 89, 90, 91
```

<!--DelEnd_sink-->

<!--Del_sink-->
### func seek(SeekPosition)

```cangjie
public func seek(this @local!, sp: SeekPosition): Int64
```

Function: Moves the cursor to the specified position.

The specified position cannot precede the beginning of the file; the position may exceed the end of the file, but the maximum offset from the beginning of the file must not exceed the maximum value allowed by the current file system, which is close to the maximum file size allowed by the current file system, generally the maximum file size minus 4096 bytes.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- this @local! - The current `@local!` instance on which the method is called.
- sp: [SeekPosition](../../io/io_package_api/io_package_enums.md#enum-seekposition) - The position to move the cursor to.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - Returns the offset (in bytes) from the beginning of the file to the position after the jump.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the specified position does not satisfy the above conditions or the file cannot seek.

Example:

<!-- verify -->
```cangjie
import std.fs.*
import std.io.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_seek_file.txt", recursive: true)

    // Create the file and write data first
    let writeData: Array<Byte> = [65, 66, 67] // ABC
    File.writeTo("./test_local_seek_file.txt", writeData)

    // Open the `@local!` file for reading
    let path: String @local! = "./test_local_seek_file.txt"
    let file: File @local! = File(path, OpenMode.Read) @local!

    // Allocate the `@local!` buffer
    let buffer: Array<Byte> @local! = [0]

    // Read one byte; the cursor is at 1
    file.read(buffer)
    println("First byte: ${buffer[0]}")

    // Move the cursor back to the beginning of the file
    let pos = file.seek(SeekPosition.Begin(0))
    println("Position after seek: ${pos}")

    // Read the first byte again
    file.read(buffer)
    println("First byte after seek: ${buffer[0]}")

    // Close the file
    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_seek_file.txt", recursive: true)
}
```

Output:

```text
First byte: 65
Position after seek: 0
First byte after seek: 65
```

<!--DelEnd_sink-->

### func setLength(Int64)

```cangjie
public func setLength(length: Int64): Unit
```

Function: Truncates the current file to the specified length. When `length` is greater than the current file length, the file is padded with zeros up to the target length. This method does not change the read/write position of the file.

Parameters:

- length: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The length to truncate the file to.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the specified length is negative.
- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the file truncation operation fails.

Example:

<!-- verify -->
```cangjie
import std.fs.*
import std.io.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_setlength_file.txt", recursive: true)

    // Create a test file and write data
    var writeData: Array<Byte> = [65, 66, 67, 68, 69] // ABCDE
    File.writeTo("./test_setlength_file.txt", writeData)

    // Open the file
    let file = File("./test_setlength_file.txt", OpenMode.ReadWrite)

    // Get the original file length
    let originalLength = file.length
    println("Original file length: ${originalLength}")

    // Truncate the file length to 3 bytes
    file.setLength(3)

    // Get the new file length
    let newLength = file.length
    println("New file length: ${newLength}")

    // Read the file content after truncation
    file.seek(SeekPosition.Begin(0))
    var buffer: Array<Byte> = [0, 0, 0]
    file.read(buffer)
    println("File content after truncation: ${buffer}")

    // Extend the file length to 6 bytes
    file.setLength(6)

    // Get the extended file length
    let extendedLength = file.length
    println("Extended file length: ${extendedLength}")

    // Close the file
    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_setlength_file.txt", recursive: true)
}
```

Output:

```text
Original file length: 5
New file length: 3
File content after truncation: [65, 66, 67]
Extended file length: 6
```

### func write(Array\<Byte>)

```cangjie
public func write(buffer: Array<Byte>): Unit
```

Function: Writes the data in `buffer` to the file.

> **Note:**
>
> On macOS and iOS, a single `write` call must not exceed `INT_MAX` (2147483647 bytes); larger calls throw [FSException](fs_package_exceptions.md#class-fsexception). Split larger data into multiple calls not exceeding this limit.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The buffer of data to write; the function returns directly if `buffer` is empty.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the write fails, only part of the data is written, the file is closed, or the file is not writable.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_write_file.txt", recursive: true)

    // Create the data to write
    var data: Array<Byte> = [77, 78, 79] // MNO

    // Open the file and write the data via write
    let file = File("./test_write_file.txt", OpenMode.ReadWrite)
    file.write(data)

    // Verify the write result by reading the content back via File.readFrom
    let readData = File.readFrom("./test_write_file.txt")

    // Check whether the file content is correct
    println("Is the file content correct? result: ${readData == data}")

    file.close()

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_write_file.txt", recursive: true)
}
```

Output:

```text
Is the file content correct? result: true
```

## class HardLink

```cangjie
public class HardLink
```

Function: Provides interfaces for handling filesystem hard links.

### static func create(Path, Path)

```cangjie
public static func create(link: Path, to!: Path): Unit
```

Function: Creates a new hard link to an existing path. If the new path already exists, it will not be overwritten.

Parameters:

- link: [Path](fs_package_structs.md#struct-path) - Name of the new path.
- to!: [Path](fs_package_structs.md#struct-path) - Name of the existing path.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path parameter is empty or contains null characters.
- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when hard link creation fails.

### static func create(String, String)

```cangjie
public static func create(link: String, to!: String): Unit
```

Function: Creates a new hard link to an existing path. If the new path already exists, it will not be overwritten.

Parameters:

- link: [String](../../core/core_package_api/core_package_structs.md#struct-string) - Name of the new path.
- to!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - Name of the existing path.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path parameter is empty or contains null characters.
- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when hard link creation fails.

## class SymbolicLink

```cangjie
public class SymbolicLink
```

Function: Provides interfaces for handling filesystem symbolic links.

### static func create(Path, Path)

```cangjie
public static func create(link: Path, to!: Path): Unit
```

Function: Creates a new symbolic link to an existing path.

> **Note:**
>
> - On Windows, when creating a symbolic link to a non-existent target, a file symbolic link will be created. If the target path is later created as a directory, the symbolic link will not function.
> - Ensure the target of the symbolic link is valid UTF-8. This function does not validate the target encoding: on Unix-like platforms, a link whose target contains non-UTF-8 bytes can still be created, but [readFrom](#static-func-readfrompath-bool) throws [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) when reading it back because the target cannot be converted to a string. On Windows, the link target is stored as UTF-16, and sequences that cannot be mapped to UTF-8 are replaced with U+FFFD when read back. Do not rely on non-UTF-8 targets.

Parameters:

- link: [Path](fs_package_structs.md#struct-path) - The symbolic link to be created.
- to!: [Path](fs_package_structs.md#struct-path) - The target path of the symbolic link to be created.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path parameter is empty or contains null characters.
- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when symbolic link creation fails.

### static func create(String, String)

```cangjie
public static func create(link: String, to!: String): Unit
```

Function: Creates a new symbolic link to an existing path.

> **Note:**
>
> - On Windows, when creating a symbolic link to a non-existent target, a file symbolic link will be created. If the target path is later created as a directory, the symbolic link will not function.
> - Ensure the target of the symbolic link is valid UTF-8. This function does not validate the target encoding: on Unix-like platforms, a link whose target contains non-UTF-8 bytes can still be created, but [readFrom](#static-func-readfrompath-bool) throws [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) when reading it back because the target cannot be converted to a string. On Windows, the link target is stored as UTF-16, and sequences that cannot be mapped to UTF-8 are replaced with U+FFFD when read back. Do not rely on non-UTF-8 targets.

Parameters:

- link: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The symbolic link to be created.
- to!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The target path of the symbolic link to be created.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path parameter is empty or contains null characters.
- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when symbolic link creation fails.

### static func readFrom(Path, Bool)

```cangjie
public static func readFrom(path: Path, recursive!: Bool = false): Path
```

Function: Retrieves the target of the specified symbolic link. When 'recursive' is set to 'true', it follows the link to the final target and returns the full path of the target. When 'recursive' is set to 'false', it reads the current target link and returns it.

Parameters:

- path: [Path](fs_package_structs.md#struct-path) - Address of the symbolic link.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to recursively read the target address. Default is 'false'.

Returns:

- [Path](fs_package_structs.md#struct-path) - Target address of the symbolic link.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path parameter is empty or contains null characters, or when the path is not a symbolic link. On Unix-like platforms, also thrown when the symbolic link target contains non-UTF-8 bytes (on Windows, the unmappable parts are replaced with U+FFFD in the returned path and this exception is not thrown).
- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when reading the symbolic link fails.

> **Note:**
>
> On Windows, this function resolves only genuine NTFS symbolic links (IO_REPARSE_TAG_SYMLINK). Other reparse points, such as directory junctions, pass the FileInfo.isSymbolicLink() type check but cause this function to throw an FSException when recursive is false; when recursive is true, the function resolves the final target through the fully-resolved path branch and is not affected.

### static func readFrom(String, Bool)

```cangjie
public static func readFrom(path: String, recursive!: Bool = false): Path
```

Function: Retrieves the target of the specified symbolic link. When 'recursive' is set to 'true', it follows the link to the final target and returns the full path of the target. When 'recursive' is set to 'false', it reads the current target link and returns it.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - Address of the symbolic link.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to recursively read the target address. Default is 'false'.

Returns:

- [Path](fs_package_structs.md#struct-path) - Target address of the symbolic link.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path parameter is empty or contains null characters, or when the path is not a symbolic link. On Unix-like platforms, also thrown when the symbolic link target contains non-UTF-8 bytes (on Windows, the unmappable parts are replaced with U+FFFD in the returned path and this exception is not thrown).
- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when reading the symbolic link fails.

> **Note:**
>
> On Windows, this function resolves only genuine NTFS symbolic links (IO_REPARSE_TAG_SYMLINK). Other reparse points, such as directory junctions, pass the FileInfo.isSymbolicLink() type check but cause this function to throw an FSException when recursive is false; when recursive is true, the function resolves the final target through the fully-resolved path branch and is not affected.
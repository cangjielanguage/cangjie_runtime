# Functions

## func canonicalize(Path)

```cangjie
public func canonicalize(path: Path): Path
```

Function: Normalizes a [Path](fs_package_structs.md#struct-path) instance to obtain its canonical absolute path form.

All intermediate references and symbolic links will be resolved (symbolic links under UNC paths cannot be canonicalized). For example, for the path "/foo/test/../test/bar.txt", this function will return "/foo/test/bar.txt".

> **Note:**
>
> - This function requires the path to actually exist: it performs an existence pre-check first, and if the pre-check fails, it throws [FSException](fs_package_exceptions.md#class-fsexception) (path does not exist or permission denied) directly without canonicalizing.
> - On Windows, paths with the `\\?\` or `\\?\UNC\` prefix are passed to the file system as-is, and ".." is not folded; such paths containing ".." may therefore fail the literal pre-check and throw FSException.
> - Device namespace paths such as `\\.\PhysicalDrive0` are not supported: [exists](#func-existsstring) returns false, canonicalize throws FSException, and opening such a path may falsely report that the "parent path does not exist".
> - The semantics differ from [Path.normalize](./fs_package_structs.md#func-normalize): normalize only performs string normalization without accessing the file system; see the note in normalize for details.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The [Path](fs_package_structs.md#struct-path) instance to be canonicalized.

Returns:

- [Path](fs_package_structs.md#struct-path) - The canonicalized [Path](fs_package_structs.md#struct-path) instance.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the path does not exist, cannot be accessed due to insufficient permissions, disappears after the existence pre-check, or cannot be canonicalized.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator. On Unix-like platforms, if the resolved real path is not valid UTF-8, this exception is also thrown; use platform-native interfaces for such paths.

## func canonicalize(String)

```cangjie
public func canonicalize(path: String): Path
```

Function: Constructs a [Path](fs_package_structs.md#struct-path) instance from the path string and canonicalizes it to obtain its canonical absolute path form.

All intermediate references and symbolic links will be resolved (symbolic links under UNC paths cannot be canonicalized). For example, for the path "/foo/test/../test/bar.txt", this function will return "/foo/test/bar.txt".

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The path string to be canonicalized.

Returns:

- [Path](fs_package_structs.md#struct-path) - The canonicalized [Path](fs_package_structs.md#struct-path) instance.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the path does not exist, cannot be accessed due to insufficient permissions, disappears after the existence pre-check, or cannot be canonicalized.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator. On Unix-like platforms, if the resolved real path is not valid UTF-8, this exception is also thrown; use platform-native interfaces for such paths.

<!--Del_sink-->
## func canonicalize(String)

```cangjie
public func canonicalize(path: String @local!): Path @local!
```

Function: Constructs a [Path](fs_package_structs.md#struct-path) instance from the path string and canonicalizes it to obtain the canonical path in absolute form; the returned [Path](fs_package_structs.md#struct-path) instance is bound to the caller's local region.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) @local! - The path string to be canonicalized.

Returns:

- [Path](fs_package_structs.md#struct-path) @local! - The canonicalized [Path](fs_package_structs.md#struct-path) instance.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the path does not exist, cannot be accessed due to insufficient permissions, disappears after the existence pre-check, or cannot be canonicalized.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the path is empty or contains a string terminator. On Unix-like platforms, if the resolved real path is not valid UTF-8, this exception is also thrown; use platform-native interfaces for such paths.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_canonicalize.txt", recursive: true)

    // Create a test file
    let writeData: Array<Byte> = [67, 65, 78] // CAN
    File.writeTo("./test_local_canonicalize.txt", writeData)

    // Canonicalize the path string in the local region
    let path: String @local! = "./test_local_canonicalize.txt"
    let canonicalPath: Path @local! = canonicalize(path)

    // The canonicalized result is an absolute path; print the file name in it for verification
    println("Canonical file name: ${String(canonicalPath.fileName)}")

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_canonicalize.txt", recursive: true)
}
```

Output:

```text
Canonical file name: test_local_canonicalize.txt
```

<!--DelEnd_sink-->

<!--Del_sink-->
## func canonicalize(Path)

```cangjie
public func canonicalize(path: Path @local!): Path @local!
```

Function: Canonicalizes a [Path](fs_package_structs.md#struct-path) instance to obtain the canonical path in absolute form; the returned [Path](fs_package_structs.md#struct-path) instance is bound to the caller's local region.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) @local! - The [Path](fs_package_structs.md#struct-path) instance to be canonicalized.

Returns:

- [Path](fs_package_structs.md#struct-path) @local! - The canonicalized [Path](fs_package_structs.md#struct-path) instance.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the path does not exist, cannot be accessed due to insufficient permissions, disappears after the existence pre-check, or cannot be canonicalized.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the path is empty or contains a string terminator. On Unix-like platforms, if the resolved real path is not valid UTF-8, this exception is also thrown; use platform-native interfaces for such paths.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_canonicalize_path.txt", recursive: true)

    // Create a test file
    let writeData: Array<Byte> = [80, 65, 84] // PAT
    File.writeTo("./test_local_canonicalize_path.txt", writeData)

    // Canonicalize the Path instance in the local region
    let rawPath: String @local! = "./test_local_canonicalize_path.txt"
    let path: Path @local! = Path(rawPath) @local!
    let canonicalPath: Path @local! = canonicalize(path)

    // The canonicalized result is an absolute path; print the file name in it for verification
    println("Canonical file name: ${String(canonicalPath.fileName)}")

    // Delete; comment out the following line if you want to keep the file
    removeIfExists("./test_local_canonicalize_path.txt", recursive: true)
}
```

Output:

```text
Canonical file name: test_local_canonicalize_path.txt
```

<!--DelEnd_sink-->
## func copy(Path, Path, Bool)

```cangjie
public func copy(sourcePath: Path, to!: Path, overwrite!: Bool = false): Unit
```

Function: Implements file system copy functionality for copying files or directories.

When the target location exists and `overwrite` is `true`, this function requires that the type of `sourcePath` matches the type of `to`. For example, if `sourcePath` is of type `Directory`, `to` should also be of type `Directory`; otherwise, the function will throw an FSException. Currently supported file types include directories (Directory), regular files (Regular file), and symbolic links (SymbolicLink). On Windows, when the source path is a reparse point other than an NTFS symbolic link (for example, a directory junction), the copy fails with an FSException because reading the link target rejects reparse points whose tag is not IO_REPARSE_TAG_SYMLINK.

> **Note:**
>
> - `copy` is not an atomic operation. When the copy fails, the destination may already have been created: when copying a directory, the destination directory may have been created before the exception is thrown (e.g. because the destination lies inside the source directory's subtree: `FSException: Cannot copy: destination '...' is a subdirectory of source '...'.`); when copying a file, the destination file may have been created with empty or partial content, and streaming-copy paths (on Unix-like platforms both `overwrite` values, and on Windows `overwrite: false`) leave partial content when the source read is interrupted; on Windows `overwrite: true` is implemented by the system `CopyFileW`, and the residual state of the destination after a failure is decided by the system. After such a failure, empty directories or partially copied files created by this call may be left behind; the source file and source directory themselves are unaffected. Callers must clean up these leftovers themselves on the exception path; retrying with `overwrite: false` will first fail because the leftover destination already exists.
> - When `overwrite` is `true` and the destination already exists, the original content of the destination is overwritten; if the copy fails midway, the original data is destroyed. Back up important data beforehand.
> - When `overwrite` is `true` and the destination already exists as a read-only file, the overwrite copy fails and throws an [FSException](fs_package_exceptions.md#class-fsexception), and the destination file remains unchanged (the underlying Windows `CopyFileW` returns `ERROR_ACCESS_DENIED`; the underlying Linux `open` returns `EACCES`). To overwrite a read-only file, first clear the read-only bit of the destination via [FileInfo.setWritable](./fs_package_structs.md#func-setwritablebool), then copy.
> - std.fs provides no public API to set the modification, creation, or access time; to preserve the source timestamps, set them explicitly after copying via native system interfaces (e.g. Windows `SetFileTime`, POSIX `utimensat`). The read-only attribute can be adjusted via [FileInfo.setWritable](./fs_package_structs.md#func-setwritablebool). Timestamps have second-level precision; the sub-second part is truncated (see the property notes such as [FileInfo.creationTime](./fs_package_structs.md#prop-creationtime)).
> - `copy` never follows symbolic links: when `sourcePath` or `to` refers to a symbolic link (including paths with a trailing `/` or `/.`), only the link itself is copied, never the content it points to; a trailing `/` or `/.` in the path does not change the behavior of `copy` (for example, `copy("dir/", to: "out")` still copies the directory recursively, while `copy("link/", to: "out")` copies only the link itself). The never-follow-links semantics above apply on Unix-like platforms (such as Linux).

When the source is a regular file, the metadata semantics of the copy (modification time and the read-only attribute) depend on the `overwrite` parameter and the platform; on Linux they additionally depend on whether the destination already exists; the two paths of the same API are not guaranteed to be consistent:

| Scenario | Windows | Linux |
| --- | --- | --- |
| `overwrite: false` (streaming copy) | mtime is the current time; the source mtime is not preserved; the read-only attribute is not propagated | mtime is the current time; the source mtime is not preserved; the destination is created with the source permission bits narrowed by the umask, so the read-only attribute propagates; when the destination already exists, the copy fails and the existing destination is never truncated |
| `overwrite: true` (native copy) | The source mtime and file attributes are preserved (backed by `CopyFileW`); the read-only attribute is propagated | mtime is the current time; the source mtime is not preserved. A missing destination is created with the source permission bits narrowed by the umask; an existing destination is emptied first, the new content is written, and its mode is then converged to the source permission bits |

On Linux the destination inherits the source permission bits (including the set-user-ID, set-group-ID, and sticky bits): a newly created destination is subject to the umask, while an overwritten destination is converged to the source permission bits. The table above applies only when the source is a regular file. When the source is a directory, the directory itself is treated as newly created, and every regular file inside is always copied natively (regardless of the top-level `overwrite` parameter): on Windows the source mtime and file attributes are preserved; on Linux the source permission bits are propagated (narrowed by the umask for freshly created destinations, converged to the source permission bits for overwritten ones) and the mtime is the copy time. When the source is a symbolic link, it is handled according to the link's own semantics, and the table does not apply.

Parameters:

- sourcePath: [Path](./fs_package_structs.md#struct-path) - The source file path to be copied.
- to!: [Path](./fs_package_structs.md#struct-path) - The target path.
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to overwrite the target path, default value is `false`.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the source and target file types are inconsistent, when `overwrite` is `false` and the target path exists, or when `overwrite` is `true` and the target is a read-only file.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

## func copy(String, String, Bool)

```cangjie
public func copy(sourcePath: String, to!: String, overwrite!: Bool = false): Unit
```

Function: Implements file system copy functionality for copying files or directories.

When the target location exists and `overwrite` is `true`, this function requires that the type of `sourcePath` matches the type of `to`. For example, if `sourcePath` is of type `Directory`, `to` should also be of type `Directory`; otherwise, the function will throw an FSException. Currently supported file types include directories (Directory), regular files (Regular file), and symbolic links (SymbolicLink). On Windows, when the source path is a reparse point other than an NTFS symbolic link (for example, a directory junction), the copy fails with an FSException because reading the link target rejects reparse points whose tag is not IO_REPARSE_TAG_SYMLINK.

> **Note:**
>
> A failed copy may leave behind empty directories or partially copied files created by this call; see the note in [copy(Path, Path, Bool)](#func-copypath-path-bool) for details. Metadata semantics (modification time and the read-only attribute) are also described there.
>
> `copy` never follows symbolic links: when `sourcePath` or `to` refers to a symbolic link (including paths with a trailing `/` or `/.`), only the link itself is copied, never the content it points to; a trailing `/` or `/.` in the path does not change the behavior of `copy` (for example, `copy("dir/", to: "out")` still copies the directory recursively, while `copy("link/", to: "out")` copies only the link itself). The never-follow-links semantics above apply on Unix-like platforms (such as Linux).

Parameters:

- sourcePath: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The source file path to be copied.
- to!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The target path.
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to overwrite the target path, default value is `false`.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the source and target file types are inconsistent, when `overwrite` is `false` and the target path exists, or when `overwrite` is `true` and the target is a read-only file.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

## func exists(Path)

```cangjie
public func exists(path: Path): Bool
```

Function: Determines whether the target path exists.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The target path to be checked.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the target path exists.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

> **Note:**
>
> - `exists` determines whether the directory entry itself exists: it does not follow the symbolic link at the end of the path to check its target (intermediate path components are still resolved), so a dangling symbolic link (the link entry exists but its target does not) also returns `true`; on Unix-like platforms, a path ending with `/` or `/.` is an exception, where the system requires the tail to resolve to a directory and follows the final symbolic link, so a dangling symbolic link returns `false` in that case.
> - To check whether the link target exists, call [canonicalize](#func-canonicalizepath) (which throws [FSException](fs_package_exceptions.md#class-fsexception) when the target does not exist), or open the target directly and catch the exception.
> - `exists` also returns `false` when access is denied or another error occurs, which is indistinguishable from a nonexistent path. To distinguish them, check the error code with native system interfaces; use them only for error classification, not for authorization or security decisions.

## func exists(String)

```cangjie
public func exists(path: String): Bool
```

Function: Determines whether the target path exists.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The target path to be checked.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the target path exists.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

> **Note:**
>
> - `exists` determines whether the directory entry itself exists: it does not follow the symbolic link at the end of the path to check its target (intermediate path components are still resolved), so a dangling symbolic link (the link entry exists but its target does not) also returns `true`; on Unix-like platforms, a path ending with `/` or `/.` is an exception, where the system requires the tail to resolve to a directory and follows the final symbolic link, so a dangling symbolic link returns `false` in that case.
> - To check whether the link target exists, call [canonicalize](#func-canonicalizepath) (which throws [FSException](fs_package_exceptions.md#class-fsexception) when the target does not exist), or open the target directly and catch the exception.
> - `exists` also returns `false` when access is denied or another error occurs, which is indistinguishable from a nonexistent path. To distinguish them, check the error code with native system interfaces; use them only for error classification, not for authorization or security decisions.

<!--Del_sink-->
## func exists(Path)

```cangjie
public func exists(path: Path @local?): Bool
```

Function: Determines whether the target path exists.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.
> - Determines whether the directory entry itself exists: does not follow the symbolic link at the end of the path to check its target (intermediate path components are still resolved), so a dangling symbolic link (the link entry exists but its target does not) also returns `true`; on Unix-like platforms, a path ending with `/` or `/.` is an exception, where the system requires the tail to resolve to a directory and follows the final symbolic link, so a dangling symbolic link returns `false` in that case.
> - To check whether the link target exists, call [canonicalize](#func-canonicalizepath) (which throws [FSException](fs_package_exceptions.md#class-fsexception) when the target does not exist), or open the target directly and catch the exception.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) @local? - The target path to check.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the target path exists.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the path is empty or contains a string terminator.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_exists_path.txt", recursive: true)

    // Construct the `@local?` Path instance in the local region
    let rawPath: String @local! = "./test_local_exists_path.txt"
    let path: Path @local? = Path(rawPath) @local!

    // Check the file that does not exist
    println("File exists before creation: ${exists(path)}")

    // Create the file
    let writeData: Array<Byte> = [69, 120, 105, 115, 116] // "Exist"
    File.writeTo("./test_local_exists_path.txt", writeData)

    // Check the file that exists
    println("File exists after creation: ${exists(path)}")

    // Clean up the test file
    removeIfExists("./test_local_exists_path.txt", recursive: true)
    println("File exists after removal: ${exists(path)}")
}
```

Output:

```text
File exists before creation: false
File exists after creation: true
File exists after removal: false
```

<!--DelEnd_sink-->

<!--Del_sink-->
## func exists(String)

```cangjie
public func exists(path: String @local?): Bool
```

Function: Determines whether the target path exists.

> **Note:**
>
> - Experimental API, for test verification only; the specification and implementation may still change; use with caution.
> - Platform not supported: OpenHarmony.
> - Determines whether the directory entry itself exists: does not follow the symbolic link at the end of the path to check its target (intermediate path components are still resolved), so a dangling symbolic link (the link entry exists but its target does not) also returns `true`; on Unix-like platforms, a path ending with `/` or `/.` is an exception, where the system requires the tail to resolve to a directory and follows the final symbolic link, so a dangling symbolic link returns `false` in that case.
> - To check whether the link target exists, call [canonicalize](#func-canonicalizepath) (which throws [FSException](fs_package_exceptions.md#class-fsexception) when the target does not exist), or open the target directly and catch the exception.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) @local? - The target path to check.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the target path exists.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the path is empty or contains a string terminator.

Example:

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // Delete first to avoid creation failure
    removeIfExists("./test_local_exists_string.txt", recursive: true)

    // Bind the `@local?` path string in the local region
    let path: String @local? = "./test_local_exists_string.txt"

    // Check the file that does not exist
    println("File exists before creation: ${exists(path)}")

    // Create the file
    let writeData: Array<Byte> = [69, 120, 105, 115, 116] // "Exist"
    File.writeTo("./test_local_exists_string.txt", writeData)

    // Check the file that exists
    println("File exists after creation: ${exists(path)}")

    // Clean up the test file
    removeIfExists("./test_local_exists_string.txt", recursive: true)
    println("File exists after removal: ${exists(path)}")
}
```

Output:

```text
File exists before creation: false
File exists after creation: true
File exists after removal: false
```

<!--DelEnd_sink-->
## func remove(Path, Bool)

```cangjie
public func remove(path: Path, recursive!: Bool = false): Unit
```

Function: Deletes a file or directory.

When the target is a directory, you can choose whether to recursively delete the directory.

> **Note:**
>
> Recursive deletion (`recursive: true`) deletes the directory contents item by item and is not atomic. If deleting a child item fails, the operation throws an exception and stops, but items already deleted are not restored. The exception message describes the failure of the root path only and does not guarantee that the specific failed child item is identified.
>
> When the target is a symbolic link, only the link itself is removed; the link is never followed and the content it points to is not deleted, and a trailing `/` or `/.` in the path does not change this behavior. If an entry inside a recursively deleted directory is concurrently replaced with a symbolic link pointing outside the tree, the operation either fails with an exception or removes only that link itself, but in neither case is the content pointed to by the link deleted.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The target path.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to recursively delete the directory, default value is `false`.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the specified directory does not exist or deletion fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

## func remove(String, Bool)

```cangjie
public func remove(path: String, recursive!: Bool = false): Unit
```

Function: Deletes a file or directory.

When the target is a directory, you can choose whether to recursively delete the directory.

> **Note:**
>
> Recursive deletion (`recursive: true`) deletes the directory contents item by item and is not atomic. If deleting a child item fails, the operation throws an exception and stops, but items already deleted are not restored. The exception message describes the failure of the root path only and does not guarantee that the specific failed child item is identified.
>
> When the target is a symbolic link, only the link itself is removed; the link is never followed and the content it points to is not deleted, and a trailing `/` or `/.` in the path does not change this behavior. If an entry inside a recursively deleted directory is concurrently replaced with a symbolic link pointing outside the tree, the operation either fails with an exception or removes only that link itself, but in neither case is the content pointed to by the link deleted.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The target path.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to recursively delete the directory, default value is `false`.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the specified directory does not exist or deletion fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

## func removeIfExists(Path, Bool)

```cangjie
public func removeIfExists(path: Path, recursive!: Bool = false): Bool
```

Function: Checks if the target exists, and if it does, executes the [remove](#func-removepath-bool) method and returns `true`.

When `recursive` is `true`, the deletion process is the same as [remove](#func-removepath-bool) and is also not atomic.

> **Note:**
>
> This function consists of two steps, an existence check followed by deletion, and is not atomic. If the same path is concurrently deleted or recreated by another thread or process, an [FSException](fs_package_exceptions.md#class-fsexception) may be thrown: on Windows, error code `-2` (the file no longer exists) or `-5` (access denied, which may be caused by concurrent recreation, the file being in use, read-only status, or insufficient permissions) is common; on Linux, error code `-2` (`ENOENT`) or `-13` (`EACCES`) is common. That is, the `Bool` return contract may fail under concurrent races. In single-threaded scenarios, deleting a non-existent path still returns `false` without throwing an exception. For concurrent cleanup, callers should serialize operations on the same path; when catching exceptions, treat only `-2` (`ENOENT`) as "already deleted", and for `-5` or `-13` (`EACCES`) retry or re-check whether the target exists before deciding.

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The target path.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to recursively delete the directory, default value is `false`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the target path exists.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when deletion fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

> **Note:**
>
> This function first checks whether the target exists with [exists](#func-existspath). If `exists` returns `false` because of insufficient permissions or another error, this function also returns `false` without attempting deletion; if the target exists but deletion fails, [FSException](fs_package_exceptions.md#class-fsexception) is thrown. To distinguish failure causes, check error codes with native system interfaces before deletion and use them only for error classification.

## func removeIfExists(String, Bool)

```cangjie
public func removeIfExists(path: String, recursive!: Bool = false): Bool
```

Function: Checks if the target exists, and if it does, executes the [remove](#func-removestring-bool) method and returns `true`.

When `recursive` is `true`, the deletion process is the same as [remove](#func-removestring-bool) and is also not atomic.

> **Note:**
>
> This function consists of two steps, an existence check followed by deletion, and is not atomic. If the same path is concurrently deleted or recreated by another thread or process, an [FSException](fs_package_exceptions.md#class-fsexception) may be thrown: on Windows, error code `-2` (the file no longer exists) or `-5` (access denied, which may be caused by concurrent recreation, the file being in use, read-only status, or insufficient permissions) is common; on Linux, error code `-2` (`ENOENT`) or `-13` (`EACCES`) is common. That is, the `Bool` return contract may fail under concurrent races. In single-threaded scenarios, deleting a non-existent path still returns `false` without throwing an exception. For concurrent cleanup, callers should serialize operations on the same path; when catching exceptions, treat only `-2` (`ENOENT`) as "already deleted", and for `-5` or `-13` (`EACCES`) retry or re-check whether the target exists before deciding.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The target path.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to recursively delete the directory, default value is `false`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the target path exists.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when deletion fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

> **Note:**
>
> This function first checks whether the target exists with [exists](#func-existsstring). If `exists` returns `false` because of insufficient permissions or another error, this function also returns `false` without attempting deletion; if the target exists but deletion fails, [FSException](fs_package_exceptions.md#class-fsexception) is thrown. To distinguish failure causes, check error codes with native system interfaces before deletion and use them only for error classification.

## func rename(Path, Path, Bool)

```cangjie
public func rename(sourcePath: Path, to!: Path, overwrite!: Bool = false): Unit
```

Function: Renames the file or directory specified by `sourcePath` to the name given by `to`. `sourcePath` must be an existing file or directory path. When `to` is an existing file or directory path, the specific behavior is determined by `overwrite`: if `overwrite` is `true`, the existing file or directory is deleted first, and then the rename is performed; if `to` refers to a symbolic link (including paths with a trailing `/` or `/.`), the deletion affects only the link itself and does not affect the content it points to; if the target location is a directory, all content inside the directory is recursively deleted, so use this with caution. If `overwrite` is `false` and the target location exists, an exception is thrown.

> **Note:**
>
> `rename` never follows symbolic links: when `to` refers to a symbolic link (including paths with a trailing `/` or `/.`), the deletion of the target affects only the link itself, not the content it points to; likewise, a trailing `/` or `/.` in `sourcePath` affects only the link itself. The never-follow-links semantics above applies on Unix-like platforms (such as Linux); the current Windows implementation still deletes existing content at the target location before performing the rename.

Parameters:

- sourcePath: [Path](./fs_package_structs.md#struct-path) - The path to be renamed.
- to!: [Path](./fs_package_structs.md#struct-path) - The target path.
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to overwrite the target path, default value is `false`.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the operating system fails to execute the rename method.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

## func rename(String, String, Bool)

```cangjie
public func rename(sourcePath: String, to!: String, overwrite!: Bool = false): Unit
```

Function: Renames the file or directory specified by `sourcePath` to the name given by `to`. `sourcePath` must be an existing file or directory path. When `to` is an existing file or directory path, the specific behavior is determined by `overwrite`: if `overwrite` is `true`, the existing file or directory is deleted first, and then the rename is performed; if `to` refers to a symbolic link (including paths with a trailing `/` or `/.`), the deletion affects only the link itself and does not affect the content it points to; if the target location is a directory, all content inside the directory is recursively deleted, so use this with caution. If `overwrite` is `false` and the target location exists, an exception is thrown.

> **Note:**
>
> `rename` never follows symbolic links: when `to` refers to a symbolic link (including paths with a trailing `/` or `/.`), the deletion of the target affects only the link itself, not the content it points to; likewise, a trailing `/` or `/.` in `sourcePath` affects only the link itself. The never-follow-links semantics above applies on Unix-like platforms (such as Linux); the current Windows implementation still deletes existing content at the target location before performing the rename.

Parameters:

- sourcePath: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The path to be renamed.
- to!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The target path.
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to overwrite the target path, default value is `false`.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the operating system fails to execute the rename method.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.
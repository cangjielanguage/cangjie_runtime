# Functions

## func canonicalize(Path)

```cangjie
public func canonicalize(path: Path): Path
```

Function: Normalizes a [Path](fs_package_structs.md#struct-path) instance to obtain its canonical absolute path form.

All intermediate references and symbolic links will be resolved (symbolic links under UNC paths cannot be canonicalized). For example, for the path "/foo/test/../test/bar.txt", this function will return "/foo/test/bar.txt".

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The [Path](fs_package_structs.md#struct-path) instance to be canonicalized.

Returns:

- [Path](fs_package_structs.md#struct-path) - The canonicalized [Path](fs_package_structs.md#struct-path) instance.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the path does not exist or cannot be canonicalized.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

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

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the path does not exist or cannot be canonicalized.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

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

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the path does not exist or cannot be canonicalized.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the path is empty or contains a string terminator.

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

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown if the path does not exist or cannot be canonicalized.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the path is empty or contains a string terminator.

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

When the target location exists and `overwrite` is `true`, this function requires that the type of `sourcePath` matches the type of `to`. For example, if `sourcePath` is of type `Directory`, `to` should also be of type `Directory`; otherwise, the function will throw an FSException. Currently supported file types include directories (Directory), regular files (Regular file), and symbolic links (SymbolicLink).

> **Note:**
>
> - `copy` is not an atomic operation. When the copy fails, for example because the destination lies inside the source directory's subtree, the destination directory may already have been created before the exception is thrown (e.g. `FSException: Cannot copy: destination '...' is a subdirectory of source '...'.`). After such a failure, empty directories or partially copied files created by this call may be left behind; the source directory itself is unaffected. Callers must clean up these leftovers themselves on the exception path; retrying with `overwrite: false` will first fail because the leftover destination already exists.
> - When `overwrite` is `true` and the destination already exists as a read-only file, the overwrite copy fails and throws an [FSException](fs_package_exceptions.md#class-fsexception), and the destination file remains unchanged (the underlying Windows `CopyFileW` returns `ERROR_ACCESS_DENIED`; the underlying Linux `open` returns `EACCES`). To overwrite a read-only file, first clear the read-only bit of the destination via [FileInfo.setWritable](./fs_package_structs.md#func-setwritablebool), then copy.
> - std.fs provides no public API to set the modification, creation, or access time; to preserve the source timestamps, set them explicitly after copying via native system interfaces (e.g. Windows `SetFileTime`, POSIX `utimensat`). The read-only attribute can be adjusted via [FileInfo.setWritable](./fs_package_structs.md#func-setwritablebool). Timestamps have second-level precision; the sub-second part is truncated (see the property notes such as [FileInfo.creationTime](./fs_package_structs.md#prop-creationtime)).

When the source is a regular file, the metadata semantics of the copy (modification time and the read-only attribute) depend on the `overwrite` parameter and the platform (regardless of whether the destination already exists); the two paths of the same API are not guaranteed to be consistent:

| Scenario | Windows | Linux |
| --- | --- | --- |
| `overwrite: false` (streaming copy) | mtime is the current time; the source mtime is not preserved; the read-only attribute is not propagated | mtime is the current time; the source mtime is not preserved; the read-only attribute is not propagated |
| `overwrite: true` (native copy) | The source mtime and file attributes are preserved (backed by `CopyFileW`); the read-only attribute is propagated | mtime is the current time; the source mtime is not preserved; the read-only attribute (permission bits) is propagated (backed by `fchmod` copying the source permissions) |

The table above applies only when the source is a regular file. When the source is a directory, the directory itself is treated as newly created, and every regular file inside is always copied natively (regardless of the top-level `overwrite` parameter): on Windows the source mtime and file attributes are preserved; on Linux the permission bits are propagated and the mtime is the copy time. When the source is a symbolic link, it is handled according to the link's own semantics, and the table does not apply.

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

When the target location exists and `overwrite` is `true`, this function requires that the type of `sourcePath` matches the type of `to`. For example, if `sourcePath` is of type `Directory`, `to` should also be of type `Directory`; otherwise, the function will throw an FSException. Currently supported file types include directories (Directory), regular files (Regular file), and symbolic links (SymbolicLink).

> **Note:**
>
> A failed copy may leave behind empty directories or partially copied files created by this call; see the note in [copy(Path, Path, Bool)](#func-copypath-path-bool) for details. Metadata semantics (modification time and the read-only attribute) are also described there.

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

Parameters:

- path: [Path](./fs_package_structs.md#struct-path) - The target path.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to recursively delete the directory, default value is `false`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the target path exists.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when deletion fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

## func removeIfExists(String, Bool)

```cangjie
public func removeIfExists(path: String, recursive!: Bool = false): Bool
```

Function: Checks if the target exists, and if it does, executes the [remove](#func-removestring-bool) method and returns `true`.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The target path.
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to recursively delete the directory, default value is `false`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the target path exists.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when deletion fails.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.

## func rename(Path, Path, Bool)

```cangjie
public func rename(sourcePath: Path, to!: Path, overwrite!: Bool = false): Unit
```

Function: Renames the file or directory specified by `sourcePath` to the name given by `to`. `sourcePath` must be an existing file or directory path. When `to` is an existing file or directory path, the specific behavior is determined by `overwrite`. If `overwrite` is `true`, the existing file or directory will be deleted before performing the rename operation; otherwise, an exception will be thrown.

> **Note:**
>
> When `overwrite` is `true`, an implicit behavior of `rename` is to delete the original file or directory at the target location. If the target location is a directory, all contents within the directory will be recursively deleted. Use with caution.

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

Function: Renames the file or directory specified by `sourcePath` to the name given by `to`. `sourcePath` must be an existing file or directory path. When `to` is an existing file or directory path, the specific behavior is determined by `overwrite`. If `overwrite` is `true`, the existing file or directory will be deleted before performing the rename operation; if `overwrite` is `false`, an exception will be thrown.

> **Note:**
>
> When `overwrite` is `true`, an implicit behavior of `rename` is to delete the original file or directory at the target location. If the target location is a directory, all contents within the directory will be recursively deleted. Use with caution.

Parameters:

- sourcePath: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The path to be renamed.
- to!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The target path.
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether to overwrite the target path, default value is `false`.

Exceptions:

- [FSException](fs_package_exceptions.md#class-fsexception) - Thrown when the operating system fails to execute the rename method.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the path is empty or contains a string terminator.
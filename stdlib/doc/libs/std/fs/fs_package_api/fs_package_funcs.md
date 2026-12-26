# 函数

## func canonicalize(Path)

```cangjie
public func canonicalize(path: Path): Path
```

功能：将 [Path](fs_package_structs.md#struct-path) 实例规范化，获取绝对路径形式的规范化路径。

所有的中间引用和软链接都会处理（UNC 路径下的软链接无法被规范化），例如，对于路径 "/foo/test/../test/bar.txt"，该函数会返回 "/foo/test/bar.txt"。

> **注意：**
>
> - 本函数要求路径实际存在：先做存在性预检，预检失败时直接抛出 [FSException](fs_package_exceptions.md#class-fsexception)（path does not exist or permission denied），不再执行规范化。
> - Windows 上，带 `\\?\` 或 `\\?\UNC\` 前缀的路径会被原样交给文件系统，".." 不会被折叠，含 ".." 的此类路径可能按字面预检失败而抛出 FSException。
> - `\\.\PhysicalDrive0` 等设备命名空间路径不受支持：[exists](#func-existsstring) 返回 false，canonicalize 抛出 FSException，打开此类路径还可能误报“父路径不存在”。
> - 本函数与 [Path.normalize](./fs_package_structs.md#func-normalize) 语义不同：normalize 仅做字符串规范化、不访问文件系统，具体差异见 normalize 的说明。

参数：

- path: [Path](./fs_package_structs.md#struct-path) - 待规范化的 [Path](fs_package_structs.md#struct-path) 实例。

返回值：

- [Path](fs_package_structs.md#struct-path) - 规范化后的 [Path](fs_package_structs.md#struct-path) 实例。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 路径不存在、无权限访问、检查后消失或无法规范化时抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常；类 Unix 平台上，若解析得到的真实路径包含非 UTF-8 字节，也会抛出该异常，此类路径请使用平台原生接口处理。

示例：

<!-- run -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test/../test_canonicalize_path.txt", recursive: true)

    // 创建一个测试路径
    let testPath = Path("./test/../test_canonicalize_path.txt")

    // 打开文件
    Directory.create(testPath, recursive: true)

    // 规范化路径
    let canonicalPath = canonicalize(testPath)

    // 验证结果
    println("Original path: ${testPath}")
    println("Canonical path: ${canonicalPath}")

    // 删除测试路径，如果想保留目录就注释下面这行代码
    removeIfExists("./test/../test_canonicalize_path.txt", recursive: true)
}
```

可能的运行结果：

```text
Original path: ./test/../test_canonicalize_path.txt
Canonical path: /home/user/test/test_canonicalize_path.txt
```

## func canonicalize(String)

```cangjie
public func canonicalize(path: String): Path
```

功能：用 path 字符串构造 [Path](fs_package_structs.md#struct-path) 实例，并进行规范化，获取绝对路径形式的规范化路径。

所有的中间引用和软链接都会处理 （UNC 路径下的软链接无法被规范化），例如，对于路径 "/foo/test/../test/bar.txt"，该函数会返回 "/foo/test/bar.txt"。

参数：

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 待规范化的路径字符串。

返回值：

- [Path](fs_package_structs.md#struct-path) - 规范化后的 [Path](fs_package_structs.md#struct-path) 实例。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 路径不存在、无权限访问、检查后消失或无法规范化时抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常；类 Unix 平台上，若解析得到的真实路径包含非 UTF-8 字节，也会抛出该异常，此类路径请使用平台原生接口处理。

示例：

<!-- run -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test/../test_canonicalize_string.txt", recursive: true)

    // 创建一个测试路径字符串
    let testPath = "./test/../test_canonicalize_string.txt"

    // 创建目录
    Directory.create(testPath, recursive: true)

    // 规范化路径
    let canonicalPath = canonicalize(testPath)

    // 验证结果
    println("Original path: ${testPath}")
    println(
        "Canonical paths match: ${canonicalPath.toString() == canonicalize("./test_canonicalize_string.txt").toString()}")

    // 删除测试路径，如果想保留目录就注释下面这行代码
    removeIfExists("./test/../test_canonicalize_string.txt", recursive: true)
}
```

可能的运行结果：

```text
Original path: ./test/../test_canonicalize_string.txt
Canonical paths match: true
```

<!--Del_sink-->
## func canonicalize(String)

```cangjie
public func canonicalize(path: String @local!): Path @local!
```

功能：用 path 字符串构造 [Path](fs_package_structs.md#struct-path) 实例，并进行规范化，获取绝对路径形式的规范化路径；返回的 [Path](fs_package_structs.md#struct-path) 实例绑定在调用者的 local region 中。

> **注意：**
>
> - 实验性 API，仅用于测试验证，规范和实现仍可能发生变化，请谨慎使用。
> - 不支持平台：OpenHarmony。

参数：

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) @local! - 待规范化的路径字符串。

返回值：

- [Path](fs_package_structs.md#struct-path) @local! - 规范化后的 [Path](fs_package_structs.md#struct-path) 实例。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 路径不存在、无权限访问、检查后消失或无法规范化时抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常；类 Unix 平台上，若解析得到的真实路径包含非 UTF-8 字节，也会抛出该异常，此类路径请使用平台原生接口处理。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_local_canonicalize.txt", recursive: true)

    // 创建一个测试文件
    let writeData: Array<Byte> = [67, 65, 78] // CAN
    File.writeTo("./test_local_canonicalize.txt", writeData)

    // 在 local region 中规范化路径字符串
    let path: String @local! = "./test_local_canonicalize.txt"
    let canonicalPath: Path @local! = canonicalize(path)

    // 规范化结果为绝对路径，这里输出其中的文件名进行验证
    println("Canonical file name: ${String(canonicalPath.fileName)}")

    // 删除，如果想保留就注释下面这行代码
    removeIfExists("./test_local_canonicalize.txt", recursive: true)
}
```

运行结果：

```text
Canonical file name: test_local_canonicalize.txt
```

<!--DelEnd_sink-->

<!--Del_sink-->
## func canonicalize(Path)

```cangjie
public func canonicalize(path: Path @local!): Path @local!
```

功能：将 [Path](fs_package_structs.md#struct-path) 实例规范化，获取绝对路径形式的规范化路径；返回的 [Path](fs_package_structs.md#struct-path) 实例绑定在调用者的 local region 中。

> **注意：**
>
> - 实验性 API，仅用于测试验证，规范和实现仍可能发生变化，请谨慎使用。
> - 不支持平台：OpenHarmony。

参数：

- path: [Path](./fs_package_structs.md#struct-path) @local! - 待规范化的 [Path](fs_package_structs.md#struct-path) 实例。

返回值：

- [Path](fs_package_structs.md#struct-path) @local! - 规范化后的 [Path](fs_package_structs.md#struct-path) 实例。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 路径不存在、无权限访问、检查后消失或无法规范化时抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常；类 Unix 平台上，若解析得到的真实路径包含非 UTF-8 字节，也会抛出该异常，此类路径请使用平台原生接口处理。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_local_canonicalize_path.txt", recursive: true)

    // 创建一个测试文件
    let writeData: Array<Byte> = [80, 65, 84] // PAT
    File.writeTo("./test_local_canonicalize_path.txt", writeData)

    // 在 local region 中规范化 Path 实例
    let rawPath: String @local! = "./test_local_canonicalize_path.txt"
    let path: Path @local! = Path(rawPath) @local!
    let canonicalPath: Path @local! = canonicalize(path)

    // 规范化结果为绝对路径，这里输出其中的文件名进行验证
    println("Canonical file name: ${String(canonicalPath.fileName)}")

    // 删除，如果想保留就注释下面这行代码
    removeIfExists("./test_local_canonicalize_path.txt", recursive: true)
}
```

运行结果：

```text
Canonical file name: test_local_canonicalize_path.txt
```

<!--DelEnd_sink-->
## func copy(Path, Path, Bool)

```cangjie
public func copy(sourcePath: Path, to!: Path, overwrite!: Bool = false): Unit
```

功能：文件系统的拷贝功能，可复制指定的文件或目录至目标位置。

当前支持的拷贝类型包括：目录（Directory）、常规文件（Regular file）、符号链接（SymbolicLink）。

若目标位置已存在且开启覆盖模式，要求源路径与目标路径对应的类型保持一致（例如源路径为目录类型则目标路径也需为目录类型，不可为文件类型），类型不一致时将抛出 FSException 异常。

> **注意：**
>
> - `copy` 不是原子操作。失败时目标可能已被创建：拷贝目录时可能已先创建目标目录再抛出异常（如目标位于源目录子树内，抛 `FSException: Cannot copy: destination '...' is a subdirectory of source '...'.`）；拷贝文件时目标文件可能已创建但内容为空或不完整，流式拷贝路径（类 Unix 平台上两种 `overwrite` 取值、Windows 上 `overwrite: false`）在源读取中断时会残留部分内容，Windows 上 `overwrite: true` 由系统 `CopyFileW` 实现、失败时目标残留形态由系统决定。失败后可能残留本次调用创建的空目录或部分文件；源文件与源目录本身不受影响。调用方需在异常路径自行清理这些残留；若按 `overwrite: false` 重试，会先因残留的目标已存在而失败。
> - 开启 `overwrite: true` 且目标已存在时，目标原有内容会被清空或覆盖，拷贝中途失败时原有数据已被破坏；需要保留原有数据时请先备份。
> - 当 `overwrite` 为 `true` 且目标位置已存在为只读文件时，覆盖拷贝会失败并抛出 [FSException](fs_package_exceptions.md#class-fsexception)，目标文件保持不变（Windows 底层 `CopyFileW` 返回 `ERROR_ACCESS_DENIED`，Linux 底层 `open` 返回 `EACCES`）。需要覆盖只读文件时，请先通过 [FileInfo.setWritable](./fs_package_structs.md#func-setwritablebool) 清除目标文件的只读位后再拷贝。
> - std.fs 未提供设置修改时间、创建时间或访问时间的公开 API；需要保留源时间戳时，请借助系统原生接口（如 Windows `SetFileTime`、POSIX `utimensat`）在拷贝后显式设置，只读属性可通过 [FileInfo.setWritable](./fs_package_structs.md#func-setwritablebool) 调整。时间戳精度为秒级，亚秒部分会被截断（见 [FileInfo.creationTime](./fs_package_structs.md#prop-creationtime) 等属性说明）。
> - Windows 上，源路径为目录联接（junction）等非 NTFS 符号链接的重解析点时，拷贝需要读取符号链接的目标，将因重解析点类型不是 IO_REPARSE_TAG_SYMLINK 而抛出 FSException 异常。
> - `copy` 不会跟随符号链接：当 `sourcePath` 或 `to` 指向符号链接（包括末尾带 `/` 或 `/.` 的路径）时，仅拷贝链接本身，不拷贝链接指向的内容；路径末尾的 `/` 或 `/.` 不会改变 `copy` 的行为（例如 `copy("dir/", to: "out")` 仍按目录递归拷贝，`copy("link/", to: "out")` 仅拷贝链接本身）。上述不跟随符号链接的语义适用于类 Unix 平台（如 Linux）。

源为常规文件时，拷贝的元数据（修改时间、只读属性）语义取决于 `overwrite` 参数与运行平台，Linux 上还取决于目标是否已存在；同一 API 的两条路径不保证一致：

| 场景 | Windows | Linux |
| --- | --- | --- |
| `overwrite: false`（流式拷贝） | mtime 为当前时间，不保留源 mtime；只读属性不传播 | mtime 为当前时间，不保留源 mtime；目标以源文件的权限位经 umask 收窄创建，只读属性随之传播；目标已存在时复制失败，不会截断既有目标 |
| `overwrite: true`（原生拷贝） | 保留源 mtime 与文件属性（底层调用 `CopyFileW`），只读属性传播 | mtime 为当前时间，不保留源 mtime。目标不存在时以源文件的权限位经 umask 收窄创建；目标已存在时清空旧内容、写入新内容，并将权限收敛为源文件的权限位 |

源为常规文件时，Linux 上目标的权限继承源文件的权限位（含 set-user-ID、set-group-ID 与 sticky 位）：新建目标受 umask 约束，覆盖既有目标时收敛为源权限位。上表仅适用于源为常规文件的场景。源为目录时，目录本身按新建目录处理，目录内每个常规文件始终按原生拷贝处理（与顶层 `overwrite` 参数无关）：Windows 保留源 mtime 与文件属性，Linux 传播源文件的权限位（新建目标经 umask 收窄，覆盖既有目标时收敛为源权限位）、mtime 为拷贝时刻。源为符号链接时按链接自身的语义处理，上表不适用。

参数：

- sourcePath: [Path](./fs_package_structs.md#struct-path) - 待拷贝的文件地址。
- to!: [Path](./fs_package_structs.md#struct-path) - 目标地址。
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否覆盖目标地址，默认值为 `false`。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 如果源文件类型和目标文件类型不一致会抛出异常；关闭覆盖模式且目标地址存在，或开启覆盖模式但目标为只读文件时也会抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_copy_source.txt", recursive: true)
    removeIfExists("./test_copy_target.txt", recursive: true)

    // 创建源文件
    var data: Array<Byte> = [67, 111, 112, 121] // "Copy"
    File.writeTo("./test_copy_source.txt", data)

    // 复制文件
    copy(Path("./test_copy_source.txt"), to: Path("./test_copy_target.txt"), overwrite: false)

    // 验证复制结果
    if (exists("./test_copy_target.txt")) {
        let content = File.readFrom("./test_copy_target.txt")
        println("File copied successfully, content: ${content}")
    } else {
        println("File copy failed")
    }

    // 清理测试文件
    removeIfExists("./test_copy_source.txt", recursive: true)
    removeIfExists("./test_copy_target.txt", recursive: true)
}
```

运行结果：

```text
File copied successfully, content: [67, 111, 112, 121]
```

## func copy(String, String, Bool)

```cangjie
public func copy(sourcePath: String, to!: String, overwrite!: Bool = false): Unit
```

功能：文件系统的拷贝功能，可复制指定的文件或目录至目标位置。

当前支持的拷贝类型包括：目录（Directory）、常规文件（Regular file）、符号链接（SymbolicLink）。

若目标位置已存在且开启覆盖模式，要求源路径与目标路径对应的类型保持一致（例如源路径为目录类型则目标路径也需为目录类型，不可为文件类型），类型不一致时将抛出 FSException 异常。

> **注意：**
>
> 拷贝失败后可能残留本次创建的空目录或部分文件，详见 [copy(Path, Path, Bool)](#func-copypath-path-bool) 的说明。元数据（修改时间、只读属性）语义同样见该节说明。
>
> Windows 上，源路径为目录联接（junction）等非 NTFS 符号链接的重解析点时，拷贝需要读取符号链接的目标，将因重解析点类型不是 IO_REPARSE_TAG_SYMLINK 而抛出 FSException 异常。
> `copy` 不会跟随符号链接：当 `sourcePath` 或 `to` 指向符号链接（包括末尾带 `/` 或 `/.` 的路径）时，仅拷贝链接本身，不拷贝链接指向的内容；路径末尾的 `/` 或 `/.` 不会改变 `copy` 的行为（例如 `copy("dir/", to: "out")` 仍按目录递归拷贝，`copy("link/", to: "out")` 仅拷贝链接本身）。上述不跟随符号链接的语义适用于类 Unix 平台（如 Linux）。

参数：

- sourcePath: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 待拷贝的文件地址。
- to!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 目标地址。
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否覆盖目标地址，默认值为 `false`。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 如果源文件类型和目标文件类型不一致会抛出异常；关闭覆盖模式且目标地址存在，或开启覆盖模式但目标为只读文件时也会抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_copy_source.txt", recursive: true)
    removeIfExists("./test_copy_target.txt", recursive: true)

    // 创建源文件
    var data: Array<Byte> = [67, 111, 112, 121] // "Copy"
    File.writeTo("./test_copy_source.txt", data)

    // 复制文件
    copy("./test_copy_source.txt", to: "./test_copy_target.txt", overwrite: false)

    // 验证复制结果
    if (exists("./test_copy_target.txt")) {
        let content = File.readFrom("./test_copy_target.txt")
        println("File copied successfully, content: ${content}")
    } else {
        println("File copy failed")
    }

    // 清理测试文件
    removeIfExists("./test_copy_source.txt", recursive: true)
    removeIfExists("./test_copy_target.txt", recursive: true)
}
```

运行结果：

```text
File copied successfully, content: [67, 111, 112, 121]
```

## func exists(Path)

```cangjie
public func exists(path: Path): Bool
```

功能：判断目标地址是否存在。

参数：

- path: [Path](./fs_package_structs.md#struct-path) - 待判断的目标地址。

返回值：

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 目标地址是否存在。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

> **注意：**
>
> - `exists` 按“目录项是否存在”判定：不跟随路径末端的符号链接去检查目标（中间路径组件仍会解析），悬空符号链接（链接条目存在但其指向的目标不存在）也返回 `true`；类 Unix 平台上路径末尾带 `/` 或 `/.` 时例外，此时系统要求末端解析为目录、会跟随末端符号链接，悬空符号链接返回 `false`。
> - 需要判断链接目标是否存在时，可调用 [canonicalize](#func-canonicalizepath)（目标不存在时抛出 [FSException](fs_package_exceptions.md#class-fsexception)），或直接打开目标并捕获异常。
> - `exists` 在无权限访问或其他错误时也返回 `false`，与路径不存在不可区分。需要区分时，请使用系统原生接口检查错误码；这些接口仅用于错误分类，不应用于授权或安全判定。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_exists_path.txt", recursive: true)

    // 检查不存在的文件
    let notExist = exists(Path("./test_exists_path.txt"))
    println("File exists before creation: ${notExist}")

    // 创建文件
    var data: Array<Byte> = [69, 120, 105, 115, 116, 115] // "Exists"
    File.writeTo("./test_exists_path.txt", data)

    // 检查存在的文件
    let exist = exists(Path("./test_exists_path.txt"))
    println("File exists after creation: ${exist}")

    // 清理测试文件
    removeIfExists("./test_exists_path.txt", recursive: true)
}
```

运行结果：

```text
File exists before creation: false
File exists after creation: true
```

## func exists(String)

```cangjie
public func exists(path: String): Bool
```

功能：判断目标地址是否存在。

参数：

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 待判断的目标地址。

返回值：

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 目标地址是否存在。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

> **注意：**
>
> - `exists` 按“目录项是否存在”判定：不跟随路径末端的符号链接去检查目标（中间路径组件仍会解析），悬空符号链接（链接条目存在但其指向的目标不存在）也返回 `true`；类 Unix 平台上路径末尾带 `/` 或 `/.` 时例外，此时系统要求末端解析为目录、会跟随末端符号链接，悬空符号链接返回 `false`。
> - 需要判断链接目标是否存在时，可调用 [canonicalize](#func-canonicalizepath)（目标不存在时抛出 [FSException](fs_package_exceptions.md#class-fsexception)），或直接打开目标并捕获异常。
> - `exists` 在无权限访问或其他错误时也返回 `false`，与路径不存在不可区分。需要区分时，请使用系统原生接口检查错误码；这些接口仅用于错误分类，不应用于授权或安全判定。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_exists_string.txt", recursive: true)

    // 检查不存在的文件
    let notExist = exists("./test_exists_string.txt")
    println("File exists before creation: ${notExist}")

    // 创建文件
    var data: Array<Byte> = [69, 120, 105, 115, 116, 115] // "Exists"
    File.writeTo("./test_exists_string.txt", data)

    // 检查存在的文件
    let exist = exists("./test_exists_string.txt")
    println("File exists after creation: ${exist}")

    // 清理测试文件
    removeIfExists("./test_exists_string.txt", recursive: true)
}
```

运行结果：

```text
File exists before creation: false
File exists after creation: true
```

<!--Del_sink-->
## func exists(Path)

```cangjie
public func exists(path: Path @local?): Bool
```

功能：判断目标地址是否存在。

> **注意：**
>
> - 实验性 API，仅用于测试验证，规范和实现仍可能发生变化，请谨慎使用。
> - 不支持平台：OpenHarmony。
> - 按“目录项是否存在”判定：不跟随路径末端的符号链接去检查目标（中间路径组件仍会解析），悬空符号链接（链接条目存在但其指向的目标不存在）也返回 `true`；类 Unix 平台上路径末尾带 `/` 或 `/.` 时例外，此时系统要求末端解析为目录、会跟随末端符号链接，悬空符号链接返回 `false`。
> - 需要判断链接目标是否存在时，可调用 [canonicalize](#func-canonicalizepath)（目标不存在时抛出 [FSException](fs_package_exceptions.md#class-fsexception)），或直接打开目标并捕获异常。

参数：

- path: [Path](./fs_package_structs.md#struct-path) @local? - 待判断的目标地址。

返回值：

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 目标地址是否存在。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_local_exists_path.txt", recursive: true)

    // 在 local region 中构造 `@local?` Path 实例
    let rawPath: String @local! = "./test_local_exists_path.txt"
    let path: Path @local? = Path(rawPath) @local!

    // 检查不存在的文件
    println("File exists before creation: ${exists(path)}")

    // 创建文件
    let writeData: Array<Byte> = [69, 120, 105, 115, 116] // "Exist"
    File.writeTo("./test_local_exists_path.txt", writeData)

    // 检查存在的文件
    println("File exists after creation: ${exists(path)}")

    // 清理测试文件
    removeIfExists("./test_local_exists_path.txt", recursive: true)
    println("File exists after removal: ${exists(path)}")
}
```

运行结果：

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

功能：判断目标地址是否存在。

> **注意：**
>
> - 实验性 API，仅用于测试验证，规范和实现仍可能发生变化，请谨慎使用。
> - 不支持平台：OpenHarmony。
> - 按“目录项是否存在”判定：不跟随路径末端的符号链接去检查目标（中间路径组件仍会解析），悬空符号链接（链接条目存在但其指向的目标不存在）也返回 `true`；类 Unix 平台上路径末尾带 `/` 或 `/.` 时例外，此时系统要求末端解析为目录、会跟随末端符号链接，悬空符号链接返回 `false`。
> - 需要判断链接目标是否存在时，可调用 [canonicalize](#func-canonicalizepath)（目标不存在时抛出 [FSException](fs_package_exceptions.md#class-fsexception)），或直接打开目标并捕获异常。

参数：

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) @local? - 待判断的目标地址。

返回值：

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 目标地址是否存在。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_local_exists_string.txt", recursive: true)

    // 在 local region 中绑定 `@local?` 路径字符串
    let path: String @local? = "./test_local_exists_string.txt"

    // 检查不存在的文件
    println("File exists before creation: ${exists(path)}")

    // 创建文件
    let writeData: Array<Byte> = [69, 120, 105, 115, 116] // "Exist"
    File.writeTo("./test_local_exists_string.txt", writeData)

    // 检查存在的文件
    println("File exists after creation: ${exists(path)}")

    // 清理测试文件
    removeIfExists("./test_local_exists_string.txt", recursive: true)
    println("File exists after removal: ${exists(path)}")
}
```

运行结果：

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

功能：删除文件或目录。

当目标是文件夹时，可选择是否递归删除文件夹。

> **注意：**
>
> 递归删除（`recursive: true`）会逐项删除目录内容，不是原子操作。若删除某个子项失败，操作会抛出异常并终止，但此前已删除的子项不会恢复；异常信息只描述根路径的失败，不保证能定位到具体失败的子项。
>
> 当目标为符号链接时，仅删除链接本身，不会跟随链接删除其指向的内容；路径末尾的 `/` 或 `/.` 不会改变此行为。递归删除过程中，若目录内的条目被并发替换为指向目录外的符号链接，操作可能失败并抛出异常，也可能仅删除该链接本身，但均不会删除链接指向的内容。

参数：

- path: [Path](./fs_package_structs.md#struct-path) - 目标路径。
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否递归删除文件夹，默认值为 `false`。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 如果指定目录不存在或删除失败，则抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists(Path("./test_remove_file.txt"), recursive: true)

    // 创建测试文件
    var data: Array<Byte> = [82, 101, 109, 111, 118, 101] // "Remove"
    File.writeTo(Path("./test_remove_file.txt"), data)

    // 验证文件存在
    let fileExistsBefore = exists(Path("./test_remove_file.txt"))
    println("File exists before remove: ${fileExistsBefore}")

    // 删除文件
    remove(Path("./test_remove_file.txt"), recursive: false)

    // 验证文件已删除
    let fileExistsAfter = exists(Path("./test_remove_file.txt"))
    println("File exists after remove: ${fileExistsAfter}")
}
```

运行结果：

```text
File exists before remove: true
File exists after remove: false
```

## func remove(String, Bool)

```cangjie
public func remove(path: String, recursive!: Bool = false): Unit
```

功能：删除文件或目录。

当目标是文件夹时，可选择是否递归删除文件夹。

> **注意：**
>
> 递归删除（`recursive: true`）会逐项删除目录内容，不是原子操作。若删除某个子项失败，操作会抛出异常并终止，但此前已删除的子项不会恢复；异常信息只描述根路径的失败，不保证能定位到具体失败的子项。
>
> 当目标为符号链接时，仅删除链接本身，不会跟随链接删除其指向的内容；路径末尾的 `/` 或 `/.` 不会改变此行为。递归删除过程中，若目录内的条目被并发替换为指向目录外的符号链接，操作可能失败并抛出异常，也可能仅删除该链接本身，但均不会删除链接指向的内容。

参数：

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 目标路径。
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否递归删除文件夹，默认值为 `false`。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 如果指定目录不存在或删除失败，则抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_remove_file.txt", recursive: true)

    // 创建测试文件
    var data: Array<Byte> = [82, 101, 109, 111, 118, 101] // "Remove"
    File.writeTo("./test_remove_file.txt", data)

    // 验证文件存在
    let fileExistsBefore = exists("./test_remove_file.txt")
    println("File exists before remove: ${fileExistsBefore}")

    // 删除文件
    remove("./test_remove_file.txt", recursive: false)

    // 验证文件已删除
    let fileExistsAfter = exists("./test_remove_file.txt")
    println("File exists after remove: ${fileExistsAfter}")
}
```

运行结果：

```text
File exists before remove: true
File exists after remove: false
```

## func removeIfExists(Path, Bool)

```cangjie
public func removeIfExists(path: Path, recursive!: Bool = false): Bool
```

功能：判断目标是否存在，如果存在则执行 [remove](#func-removepath-bool) 方法，并返回 `true`。

当 `recursive` 为 `true` 时，删除过程与 [remove](#func-removepath-bool) 相同，同样不是原子操作。

> **注意：**
>
> 本函数由“存在性检查 + 删除”两步组成，不是原子操作。若同一路径同时被其他线程或进程删除、重建，可能抛出 [FSException](fs_package_exceptions.md#class-fsexception)：Windows 常见错误码 `-2`（文件已不存在）、`-5`（访问拒绝，可能由并发重建、文件被占用、只读或权限不足引起），Linux 常见错误码 `-2`（`ENOENT`）、`-13`（`EACCES`），即 `Bool` 返回值契约在并发竞态下可能失效。单线程删除不存在的路径仍返回 `false`、不抛异常。需要并发清理时，调用方应对同一路径的操作串行化；捕获异常时，仅可将 `-2`（`ENOENT`）视为“已删除”，对 `-5` 或 `-13`（`EACCES`）应重试或重新检查目标是否存在后再决定。

参数：

- path: [Path](./fs_package_structs.md#struct-path) - 目标路径。
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否递归删除文件夹，默认值为 `false`。

返回值：

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 目标地址是否存在。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 如果删除失败，抛出此异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

> **注意：**
>
> 本函数先以 [exists](#func-existspath) 判断目标是否存在。当目标因权限不足等原因导致 `exists` 返回 `false` 时，本函数随之返回 `false`，不会尝试删除；若目标存在但删除失败，则抛出 [FSException](fs_package_exceptions.md#class-fsexception)。需要区分失败原因时，请在删除前用系统原生接口检查错误码，且仅用于错误分类。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_removeifexists_file.txt", recursive: true)

    // 创建测试文件
    var data: Array<Byte> = [82, 101, 109, 111, 118, 101, 73, 102, 69, 120, 105, 115, 116, 115] // "RemoveIfExists"
    File.writeTo("./test_removeifexists_file.txt", data)

    // 验证文件存在
    let fileExistsBefore = exists("./test_removeifexists_file.txt")
    println("File exists before removeIfExists: ${fileExistsBefore}")

    // 删除文件
    let result1 = removeIfExists(Path("./test_removeifexists_file.txt"), recursive: false)
    println("removeIfExists result for existing file: ${result1}")

    // 再次尝试删除不存在的文件
    let result2 = removeIfExists(Path("./test_removeifexists_file.txt"), recursive: false)
    println("removeIfExists result for non-existing file: ${result2}")
}
```

运行结果：

```text
File exists before removeIfExists: true
removeIfExists result for existing file: true
removeIfExists result for non-existing file: false
```

## func removeIfExists(String, Bool)

```cangjie
public func removeIfExists(path: String, recursive!: Bool = false): Bool
```

功能：判断目标是否存在，如果存在则执行 [remove](#func-removestring-bool) 方法，并返回 `true`。

当 `recursive` 为 `true` 时，删除过程与 [remove](#func-removestring-bool) 相同，同样不是原子操作。

> **注意：**
>
> 本函数由“存在性检查 + 删除”两步组成，不是原子操作。若同一路径同时被其他线程或进程删除、重建，可能抛出 [FSException](fs_package_exceptions.md#class-fsexception)：Windows 常见错误码 `-2`（文件已不存在）、`-5`（访问拒绝，可能由并发重建、文件被占用、只读或权限不足引起），Linux 常见错误码 `-2`（`ENOENT`）、`-13`（`EACCES`），即 `Bool` 返回值契约在并发竞态下可能失效。单线程删除不存在的路径仍返回 `false`、不抛异常。需要并发清理时，调用方应对同一路径的操作串行化；捕获异常时，仅可将 `-2`（`ENOENT`）视为“已删除”，对 `-5` 或 `-13`（`EACCES`）应重试或重新检查目标是否存在后再决定。

参数：

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 目标路径。
- recursive!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否递归删除文件夹，默认值为 `false`。

返回值：

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 目标地址是否存在。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 如果删除失败，抛出此异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

> **注意：**
>
> 本函数先以 [exists](#func-existsstring) 判断目标是否存在。当目标因权限不足等原因导致 `exists` 返回 `false` 时，本函数随之返回 `false`，不会尝试删除；若目标存在但删除失败，则抛出 [FSException](fs_package_exceptions.md#class-fsexception)。需要区分失败原因时，请在删除前用系统原生接口检查错误码，且仅用于错误分类。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_removeifexists_file.txt", recursive: true)

    // 创建测试文件
    var data: Array<Byte> = [82, 101, 109, 111, 118, 101, 73, 102, 69, 120, 105, 115, 116, 115] // "RemoveIfExists"
    File.writeTo("./test_removeifexists_file.txt", data)

    // 验证文件存在
    let fileExistsBefore = exists("./test_removeifexists_file.txt")
    println("File exists before removeIfExists: ${fileExistsBefore}")

    // 删除文件
    let result1 = removeIfExists("./test_removeifexists_file.txt", recursive: false)
    println("removeIfExists result for existing file: ${result1}")

    // 再次尝试删除不存在的文件
    let result2 = removeIfExists("./test_removeifexists_file.txt", recursive: false)
    println("removeIfExists result for non-existing file: ${result2}")
}
```

运行结果：

```text
File exists before removeIfExists: true
removeIfExists result for existing file: true
removeIfExists result for non-existing file: false
```

## func rename(Path, Path, Bool)

```cangjie
public func rename(sourcePath: Path, to!: Path, overwrite!: Bool = false): Unit
```

功能：将 `sourcePath` 指定的文件或者目录重命名为由 `to` 给定的名称，`sourcePath` 必须是现有文件或者目录的路径。如果 `to` 是现有文件或者目录的路径时，其具体行为由 `overwrite` 指定：如果 `overwrite` 为 `true`，将会删除现有的文件或者目录，再执行重命名操作；如果 `to` 指向符号链接（包括末尾带 `/` 或 `/.` 的路径），删除时仅作用于链接本身，不影响其指向的内容；如果目标位置是目录，将会递归删除目录内的所有内容，需要谨慎使用。`overwrite` 为 `false` 时，目标位置已存在则抛出异常。

> **注意：**
>
> `rename` 不会跟随符号链接：当 `to` 指向符号链接（包括末尾带 `/` 或 `/.` 的路径）时，删除目标时仅作用于链接本身，不跟随其目标；`sourcePath` 末尾带 `/` 或 `/.` 时同样仅作用于链接本身。上述不跟随符号链接的语义适用于类 Unix 平台（如 Linux）；Windows 平台当前实现仍为先删除目标位置的已有内容再执行重命名。

参数：

- sourcePath: [Path](./fs_package_structs.md#struct-path) - 待重命名的地址。
- to!: [Path](./fs_package_structs.md#struct-path) - 目标地址。
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否覆盖目标地址，默认值为 `false`。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 操作系统执行 rename 方法失败时抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_rename_source.txt", recursive: true)
    removeIfExists("./test_rename_target.txt", recursive: true)

    // 创建源文件
    var data: Array<Byte> = [82, 101, 110, 97, 109, 101] // "Rename"
    File.writeTo("./test_rename_source.txt", data)

    // 重命名文件
    rename(Path("./test_rename_source.txt"), to: Path("./test_rename_target.txt"), overwrite: false)

    // 验证重命名结果
    let sourceExists = exists("./test_rename_source.txt")
    let targetExists = exists("./test_rename_target.txt")
    println("Source file exists after rename: ${sourceExists}")
    println("Target file exists after rename: ${targetExists}")

    if (targetExists) {
        let content = File.readFrom("./test_rename_target.txt")
        println("Renamed file content: ${content}")
    }

    // 清理测试文件
    removeIfExists("./test_rename_target.txt", recursive: true)
}
```

运行结果：

```text
Source file exists after rename: false
Target file exists after rename: true
Renamed file content: [82, 101, 110, 97, 109, 101]
```

## func rename(String, String, Bool)

```cangjie
public func rename(sourcePath: String, to!: String, overwrite!: Bool = false): Unit
```

功能：将 `sourcePath` 指定的文件或者目录重命名为由 `to` 给定的名称，`sourcePath` 必须是现有文件或者目录的路径。如果 `to` 是现有文件或者目录的路径时，其具体行为由 `overwrite` 指定：如果 `overwrite` 为 `true`，将会删除现有的文件或者目录，再执行重命名操作；如果 `to` 指向符号链接（包括末尾带 `/` 或 `/.` 的路径），删除时仅作用于链接本身，不影响其指向的内容；如果目标位置是目录，将会递归删除目录内的所有内容，需要谨慎使用。`overwrite` 为 `false` 时，目标位置已存在则抛出异常。

> **注意：**
>
> `rename` 不会跟随符号链接：当 `to` 指向符号链接（包括末尾带 `/` 或 `/.` 的路径）时，删除目标时仅作用于链接本身，不跟随其目标；`sourcePath` 末尾带 `/` 或 `/.` 时同样仅作用于链接本身。上述不跟随符号链接的语义适用于类 Unix 平台（如 Linux）；Windows 平台当前实现仍为先删除目标位置的已有内容再执行重命名。

参数：

- sourcePath: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 待重命名的地址。
- to!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 目标地址。
- overwrite!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否覆盖目标地址，默认值为 `false`。

异常：

- [FSException](fs_package_exceptions.md#class-fsexception) - 操作系统执行 rename 方法失败时抛出异常。
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 路径为空或包含字符串结束符时抛出异常。

示例：

<!-- verify -->
```cangjie
import std.fs.*

main(): Unit {
    // 创建前先删除，以防创建失败
    removeIfExists("./test_rename_source.txt", recursive: true)
    removeIfExists("./test_rename_target.txt", recursive: true)

    // 创建源文件
    var data: Array<Byte> = [82, 101, 110, 97, 109, 101] // "Rename"
    File.writeTo("./test_rename_source.txt", data)

    // 重命名文件
    rename("./test_rename_source.txt", to: "./test_rename_target.txt", overwrite: false)

    // 验证重命名结果
    let sourceExists = exists("./test_rename_source.txt")
    let targetExists = exists("./test_rename_target.txt")
    println("Source file exists after rename: ${sourceExists}")
    println("Target file exists after rename: ${targetExists}")

    if (targetExists) {
        let content = File.readFrom("./test_rename_target.txt")
        println("Renamed file content: ${content}")
    }

    // 清理测试文件
    removeIfExists("./test_rename_target.txt", recursive: true)
}
```

运行结果：

```text
Source file exists after rename: false
Target file exists after rename: true
Renamed file content: [82, 101, 110, 97, 109, 101]
```

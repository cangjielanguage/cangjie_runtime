# 函数

## func execute(String, Array\<String>, ?Path, ?Map\<String, String>, ProcessRedirect, ProcessRedirect,ProcessRedirect, ?Duration)

```cangjie
public func execute(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Inherit,
    stdErr!: ProcessRedirect = Inherit,
    timeout!: ?Duration = None
): Int64
```

功能：根据输入参数创建并运行一个子进程，等待该子进程运行完毕并返回子进程退出状态。

> **注意：**
>
> - 不支持平台：iOS。
> - 在 `Windows` 平台上，在子进程执行完成后立即删除子进程的可执行文件可能删除失败并抛出异常，异常信息为 `Access is denied`，如果遇到该问题，可以在一小段延迟后重新尝试删除该文件，详细实现可参考示例。
> - 在非 Windows 平台，当 `command` 不包含 `/`（如 `"date"`）时，会按 PATH 中的目录依次查找该命令。使用的 PATH 按以下规则确定：`environment` 指定了且其中包含 `PATH` 时，使用该 `PATH`；`environment` 未指定时，使用当前进程的 `PATH`；`environment` 指定了但其中不含 `PATH` 时，使用系统默认搜索路径（此时不会使用当前进程的 `PATH`）。PATH 中的空项（如 `":/bin"` 的第一段）和相对目录（如 `"bin"`）会到当前目录下查找；子进程启动时会先进入 `workingDirectory`（未指定时为当前进程的工作目录），因此查找的就是该目录。若希望命令始终从固定位置执行，请使用完整路径（如 `/usr/bin/date`）指定 `command`，或将 PATH 中的空项和相对目录移除。
> - 在 Windows 平台，当 `command` 不包含 `:`、`\` 或 `/`（如 `"notepad"`）时，会按以下顺序查找该命令：`environment` 指定了且其中包含 `Path`（区分大小写）时，先在该 `Path` 的目录中查找；随后依次查找 `workingDirectory` 目录（未指定时为当前盘符的根目录）、系统目录（System32）、Windows 目录、当前进程的 `PATH` 目录。查找路径中的空项（如 `";C:\bin"` 的第一段）会到当前盘符的根目录下查找；命令不含 `.exe` 后缀时会自动补上 `.exe` 再查找。若希望命令始终从固定位置执行，请使用完整路径（如 `C:\Windows\System32\notepad.exe`）指定 `command`。
> - 环境变量是进程级共享状态。启动子进程时会读取或继承当前进程的环境变量：在 `Windows` 平台按名称查找 `command` 时，若在 `environment` 指定的 `Path`（如有）、工作目录及系统目录中均未找到，会回退读取当前进程的 `Path` 环境变量。多线程环境下，如该读取与另一线程修改环境变量同时进行，结果未定义。请避免在启动子进程的同时修改环境变量，或由调用方保证同步。

参数：

- command: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 指定子进程命令，`command` 不允许包含空字符。
- arguments: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[String](../../core/core_package_api/core_package_structs.md#struct-string)> - 指定子进程参数，`arguments` 不允许数组中字符串中包含空字符。
- workingDirectory!: ?[Path](../../fs/fs_package_api/fs_package_structs.md#struct-path) - 命名可选参数，指定子进程的工作路径，默认继承当前进程工作路径，路径必须为存在的目录且不允许为空路径或包含空字符。
- environment!: ?[Map](../../collection/collection_package_api/collection_package_interface.md#interface-mapk-v)\<[String](../../core/core_package_api/core_package_structs.md#struct-string), [String](../../core/core_package_api/core_package_structs.md#struct-string)> - 命名可选参数，指定子进程环境变量，默认继承当前进程环境变量，`key` 不允许字符串中包含空字符或 `'='`，value 不允许字符串中包含空字符。
- stdIn!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准输入，默认继承当前进程标准输入。
- stdOut!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准输出，默认继承当前进程标准输出。
- stdErr!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准错误，默认继承当前进程标准错误。
- timeout!: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - 命名可选参数，指定等待子进程超时时间，默认为不超时, `timeout` 指定为 `0` 或负值时表示不超时。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 返回子进程退出状态，若子进程正常退出，返回子进程退出码，若子进程被信号杀死，返回导致子进程终止的信号编号。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception)

    - 当入参 `command` 包含空字符
    - 或者 `arguments` 数组中字符串中包含空字符
    - 或者 `workingDirectory` 不是存在的目录或为空路径或包含空字符
    - 或者 `environment` 表中 `key` 字符串中包含空字符或 `'='`
    - 或者 `value` 字符串中包含空字符时，抛出异常。

- [ProcessException](process_package_exceptions.md#class-processexception) - 当内存分配失败，或者 `command` 对应的命令不存在，或者 `stdIn`、`stdOut`、`stdErr` 为重定向到文件的模式并且输入的文件已被关闭或删除时，抛出异常。
- [TimeoutException](../../core/core_package_api/core_package_exceptions.md#class-timeoutexception) - 当等待子进程超时时，抛出异常。

示例：

<!-- verify -->
```cangjie
import std.process.*

main(): Int64 {
    // 执行简单命令并获取退出码
    let exitCode = execute("echo", ["Hello, World!"])
    println("退出码: ${exitCode}")
    return 0
}
```

运行结果：

```text
Hello, World!
退出码: 0
```

## func executeWithOutput(String, Array\<String>, ?Path, ?Map\<String, String>, ProcessRedirect, ProcessRedirect, ProcessRedirect)

```cangjie
public func executeWithOutput(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Pipe,
    stdErr!: ProcessRedirect = Pipe
): (Int64, Array<Byte>, Array<Byte>)
```

功能：根据输入参数创建并运行一个子进程，等待该子进程运行完毕并返回子进程退出状态、标准输出和标准错误。输出流、错误流中包含大量输出的场景不适用于本函数，建议通过 [SubProcess](process_package_classes.md#class-subprocess) 中提供的标准流属性结合 `wait` 函数自行处理。

> **注意：**
>
> - 不支持平台：iOS。
> - 在非 Windows 平台，当 `command` 不包含 `/`（如 `"date"`）时，会按 PATH 中的目录依次查找该命令。使用的 PATH 按以下规则确定：`environment` 指定了且其中包含 `PATH` 时，使用该 `PATH`；`environment` 未指定时，使用当前进程的 `PATH`；`environment` 指定了但其中不含 `PATH` 时，使用系统默认搜索路径（此时不会使用当前进程的 `PATH`）。PATH 中的空项（如 `":/bin"` 的第一段）和相对目录（如 `"bin"`）会到当前目录下查找；子进程启动时会先进入 `workingDirectory`（未指定时为当前进程的工作目录），因此查找的就是该目录。若希望命令始终从固定位置执行，请使用完整路径（如 `/usr/bin/date`）指定 `command`，或将 PATH 中的空项和相对目录移除。
> - 在 Windows 平台，当 `command` 不包含 `:`、`\` 或 `/`（如 `"notepad"`）时，会按以下顺序查找该命令：`environment` 指定了且其中包含 `Path`（区分大小写）时，先在该 `Path` 的目录中查找；随后依次查找 `workingDirectory` 目录（未指定时为当前盘符的根目录）、系统目录（System32）、Windows 目录、当前进程的 `PATH` 目录。查找路径中的空项（如 `";C:\bin"` 的第一段）会到当前盘符的根目录下查找；命令不含 `.exe` 后缀时会自动补上 `.exe` 再查找。若希望命令始终从固定位置执行，请使用完整路径（如 `C:\Windows\System32\notepad.exe`）指定 `command`。
> - 环境变量是进程级共享状态。启动子进程时会读取或继承当前进程的环境变量：在 `Windows` 平台按名称查找 `command` 时，若在 `environment` 指定的 `Path`（如有）、工作目录及系统目录中均未找到，会回退读取当前进程的 `Path` 环境变量。多线程环境下，如该读取与另一线程修改环境变量同时进行，结果未定义。请避免在启动子进程的同时修改环境变量，或由调用方保证同步。
> - 当 `stdOut` 或 `stdErr` 使用 `Pipe` 时，函数会等待所有持有管道写端的进程结束，而不只等待直接子进程。派生进程继承管道写端时，函数会等待它退出或关闭对应标准流。
> - 后台启动长期运行进程时，可使用 `Inherit` 或 `Discard`，避免派生进程持有输出管道导致函数阻塞。

参数：

- command: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 指定子进程命令，`command` 不允许包含空字符。
- arguments: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[String](../../core/core_package_api/core_package_structs.md#struct-string)> - 指定子进程参数，`arguments` 不允许数组中字符串中包含空字符。
- workingDirectory!: ?[Path](../../fs/fs_package_api/fs_package_structs.md#struct-path) - 命名可选参数，指定子进程的工作路径，默认继承当前进程工作路径，路径必须为存在的目录且不允许为空路径或包含空字符。
- environment!: ?[Map](../../collection/collection_package_api/collection_package_interface.md#interface-mapk-v)\<[String](../../core/core_package_api/core_package_structs.md#struct-string), [String](../../core/core_package_api/core_package_structs.md#struct-string)> - 命名可选参数，指定子进程环境变量，默认继承当前进程环境变量，`key` 不允许字符串中包含空字符或 `'='`，value 不允许字符串中包含空字符。
- stdIn!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准输入，默认继承当前进程标准输入。
- stdOut!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准输出，默认继承当前进程标准输出。
- stdErr!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准错误，默认继承当前进程标准错误。

返回值：

- ([Int64](../../core/core_package_api/core_package_intrinsics.md#int64), [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)>, [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)>) - 子进程执行返回结果，包含子进程退出状态（若子进程正常退出，返回子进程退出码，若子进程被信号杀死，返回导致子进程终止的信号编号），进程标准输出结果和进程错误结果。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception)
    - 当入参 `command` 包含空字符
    - 或者 `arguments` 数组中字符串中包含空字符
    - 或者 `workingDirectory` 不是存在的目录或为空路径或包含空字符
    - 或者 `environment` 表中 `key` 字符串中包含空字符或 `'='`
    - 或者 `value` 字符串中包含空字符时，抛出异常。
- [ProcessException](process_package_exceptions.md#class-processexception)
    - 当内存分配失败
    - 或者 `command` 对应的命令不存在
    - 或者子进程不存在
    - 或者标准流读取异常
    - 或者 `stdIn`、`stdOut`、`stdErr` 为重定向到文件的模式并且输入的文件已被关闭或删除时，抛出异常。

示例：

<!-- verify -->
```cangjie
import std.process.*

main(): Int64 {
    // 执行命令并捕获其输出
    let (exitCode, stdout, stderr) = executeWithOutput("echo", ["-n", "Hello, World!"])
    let stdoutStr = String.fromUtf8(stdout)
    let stderrStr = String.fromUtf8(stderr)
    println("退出码: ${exitCode}")
    println("标准输出: ${stdoutStr}")
    println("标准错误: ${stderrStr}")
    return 0
}
```

运行结果：

```text
退出码: 0
标准输出: Hello, World!
标准错误: 
```

## func findProcess(Int64)

```cangjie
public func findProcess(pid: Int64): Process
```

功能：根据输入进程 `id` 绑定一个进程实例。

> **注意：**
>
> 在 `iOS` 平台上，传入非当前进程的 pid 会抛出异常。

参数：

- pid: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 进程 `id`。

返回值：

- [Process](process_package_classes.md#class-process) - 返回进程 `id` 对应的进程实例。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 当输入进程 `id` 大于 [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) 最大值或小于 `0` 时，抛出异常。
- [ProcessException](process_package_exceptions.md#class-processexception) - 当内存分配失败或 `pid` 对应的进程不存在时，抛出异常。

示例：

<!-- run -->
```cangjie
import std.process.*

main(): Int64 {
    // 获取当前进程ID
    let currentPid = Process.current.pid
    println("当前进程PID: ${currentPid}")

    // 根据PID查找进程
    let process = findProcess(currentPid)
    println("找到的进程PID: ${process.pid}")
    println("进程名称: ${process.name}")
    println("进程命令: ${process.command}")
    return 0
}
```

可能的运行结果：

```text
当前进程PID: 72451
找到的进程PID: 72451
进程名称: main
进程命令: ./main
```

## func launch(String, Array\<String>, ?Path, ?Map\<String, String>, ProcessRedirect, ProcessRedirect, ProcessRedirect)

```cangjie
public func launch(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Inherit,
    stdErr!: ProcessRedirect = Inherit
): SubProcess
```

功能：根据输入参数创建并运行一个子进程，并返回一个子进程实例。调用该函数创建子进程后，需要调用 `wait` 或 `waitOutput` 函数，否则该子进程结束后成为僵尸进程的资源不会被回收。

> **注意：**
>
> - 不支持平台：iOS。
> - 在非 Windows 平台，当 `command` 不包含 `/`（如 `"date"`）时，会按 PATH 中的目录依次查找该命令。使用的 PATH 按以下规则确定：`environment` 指定了且其中包含 `PATH` 时，使用该 `PATH`；`environment` 未指定时，使用当前进程的 `PATH`；`environment` 指定了但其中不含 `PATH` 时，使用系统默认搜索路径（此时不会使用当前进程的 `PATH`）。PATH 中的空项（如 `":/bin"` 的第一段）和相对目录（如 `"bin"`）会到当前目录下查找；子进程启动时会先进入 `workingDirectory`（未指定时为当前进程的工作目录），因此查找的就是该目录。若希望命令始终从固定位置执行，请使用完整路径（如 `/usr/bin/date`）指定 `command`，或将 PATH 中的空项和相对目录移除。
> - 在 Windows 平台，当 `command` 不包含 `:`、`\` 或 `/`（如 `"notepad"`）时，会按以下顺序查找该命令：`environment` 指定了且其中包含 `Path`（区分大小写）时，先在该 `Path` 的目录中查找；随后依次查找 `workingDirectory` 目录（未指定时为当前盘符的根目录）、系统目录（System32）、Windows 目录、当前进程的 `PATH` 目录。查找路径中的空项（如 `";C:\bin"` 的第一段）会到当前盘符的根目录下查找；命令不含 `.exe` 后缀时会自动补上 `.exe` 再查找。若希望命令始终从固定位置执行，请使用完整路径（如 `C:\Windows\System32\notepad.exe`）指定 `command`。
> - 环境变量是进程级共享状态。启动子进程时会读取或继承当前进程的环境变量：在 `Windows` 平台按名称查找 `command` 时，若在 `environment` 指定的 `Path`（如有）、工作目录及系统目录中均未找到，会回退读取当前进程的 `Path` 环境变量。多线程环境下，如该读取与另一线程修改环境变量同时进行，结果未定义。请避免在启动子进程的同时修改环境变量，或由调用方保证同步。
> - `launch` 成功不保证子进程随后仍然存活。若子进程在 exec 前被终止，`launch` 可能已经返回成功，此时应以 `wait` 或 `waitOutput` 的结果为准。

参数：

- command: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 指定子进程命令，`command` 不允许包含空字符。
- arguments: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[String](../../core/core_package_api/core_package_structs.md#struct-string)> - 指定子进程参数，`arguments` 不允许数组中字符串中包含空字符。
- workingDirectory!: ?[Path](../../fs/fs_package_api/fs_package_structs.md#struct-path) - 命名可选参数，指定子进程的工作路径，默认继承当前进程工作路径，路径必须为存在的目录且不允许为空路径或包含空字符。
- environment!: ?[Map](../../collection/collection_package_api/collection_package_interface.md#interface-mapk-v)\<[String](../../core/core_package_api/core_package_structs.md#struct-string), [String](../../core/core_package_api/core_package_structs.md#struct-string)> - 命名可选参数，指定子进程环境变量，默认继承当前进程环境变量，`key` 不允许字符串中包含空字符或 `'='`，value 不允许字符串中包含空字符。
- stdIn!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准输入，默认继承当前进程标准输入。
- stdOut!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准输出，默认继承当前进程标准输出。
- stdErr!: [ProcessRedirect](process_package_enums.md#enum-processredirect) - 命名可选参数，指定子进程重定向标准错误，默认继承当前进程标准错误。

返回值：

- [SubProcess](process_package_classes.md#class-subprocess) - 返回一个子进程实例。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception)
    - 当入参 `command` 包含空字符
    - 或者 `arguments` 数组中字符串中包含空字符
    - 或者 `workingDirectory` 不是存在的目录或为空路径或包含空字符
    - 或者 `environment` 表中 `key` 字符串中包含空字符或 `'='`
    - 或者 `value` 字符串中包含空字符时，抛出异常。
- [ProcessException](process_package_exceptions.md#class-processexception) - 当内存分配失败，或者 `command` 对应的命令不存在，或者 `stdIn`、`stdOut`、`stdErr` 为重定向到文件的模式并且输入的文件已被关闭或删除时，抛出异常。

示例：

<!-- run -->
```cangjie
import std.process.*

main(): Int64 {
    // 启动一个子进程
    let subprocess = launch("sleep", ["2s"])
    println("启动的进程PID: ${subprocess.pid}")
    println("进程名称: ${subprocess.name}")
    println("进程命令: ${subprocess.command}")

    // 等待进程完成
    let exitCode = subprocess.wait()
    println("进程退出码: ${exitCode}")
    return 0
}
```

运行结果：

```text
启动的进程PID: 72451
进程名称: sleep
进程命令: sleep
进程退出码: 0
```

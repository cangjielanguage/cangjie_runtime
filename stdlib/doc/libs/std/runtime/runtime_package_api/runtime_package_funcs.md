# 函数

## func blackBox\<T>(T)

```cangjie
public func blackBox<T>(input: T): T
```

功能：指示编译器传入的变量进入优化黑盒，无法进行死代码消除等优化。

参数：

- input: T - 进入优化黑洞的变量。

返回值：

- T - 若变量仍需被使用，则可使用该返回值进行调用。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

main() {
    // 使用blackBox防止编译器优化掉某些计算
    let value = 42
    let result = blackBox(value)
    println("输入值: ${value}")
    println("通过blackBox返回的值: ${result}")

    return 0
}
```

运行结果：

```text
输入值: 42
通过blackBox返回的值: 42
```

## func dumpHeapData(Path)

```cangjie
public func dumpHeapData(path: Path): Unit
```

功能：生成堆内存快照信息，写入指定路径的文件。

> **注意：**
>
> - 如果 `path` 处已经存在文件，该文件由创建方创建和维护，请确保该文件的权限符合安全要求。
> - `path` 是符号链接时，快照会写入该链接指向的文件；该文件已存在时，原有内容会被覆盖。
> - 请将快照文件保存在自己信任且安全的目录中。

参数：

- path: [Path](../../fs/fs_package_api/fs_package_structs.md#struct-path) - 生成堆内存快照文件的文件路径。

异常：

- MemoryInfoException - 生成堆内存快照失败时，抛出此异常。
- [IllegalArgumentException](./../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 当路径验证失败时，抛出此异常。
- [FSException](../../fs/fs_package_api/fs_package_exceptions.md#class-fsexception) - 当目录或文件无法访问时，会抛出此异常。

示例：

<!-- run -->
```cangjie
import std.runtime.*
import std.fs.*

main() {
    // 创建一个临时路径用于存储堆内存快照
    let snapshotPath = Path("heap_snapshot.txt")

    // 生成堆内存快照
    dumpHeapData(snapshotPath)

    // 删除生成的堆内存快照文件
    removeIfExists(snapshotPath)
    return 0
}
```

## func gc(Bool)

```cangjie
public func gc(heavy!: Bool = false): Unit
```

功能：执行 [gc](runtime_package_funcs.md#func-gcbool)。

参数：

- heavy!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - [gc](runtime_package_funcs.md#func-gcbool) 执行程度，如果为 true，执行会慢，内存收集的多一些，默认值为 false。

示例：

<!-- run -->
```cangjie
import std.runtime.*

main() {
    // 执行轻量级垃圾回收
    gc()

    // 执行重量级垃圾回收
    gc(heavy: true)
    return 0
}
```

## func GC(Bool) <sup>(deprecated)</sup>

```cangjie
public func GC(heavy!: Bool = false): Unit
```

功能：执行 [GC](runtime_package_funcs.md#func-gcbool-deprecated)。

> **注意：**
>
> 未来版本即将废弃，使用[gc](runtime_package_funcs.md#func-gcbool) 替代。

参数：

- heavy!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - [GC](runtime_package_funcs.md#func-gcbool-deprecated) 执行程度，如果为 true，执行会慢，内存收集的多一些，默认值为 false。

示例：

<!-- run -->
```cangjie
import std.runtime.*

main() {
    // 执行轻量级垃圾回收（已弃用，请使用gc()）
    GC()

    // 执行重量级垃圾回收（已弃用，请使用gc(heavy: true)）
    GC(heavy: true)
    return 0
}
```

## func getAllocatedHeapSize()

```cangjie
public func getAllocatedHeapSize(): Int64
```

功能：获取仓颉堆已被使用的大小，单位为 byte。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 仓颉堆已被使用的大小，单位为 byte。

示例：

<!-- run -->
```cangjie
import std.runtime.*

main() {
    // 获取当前堆内存使用量
    let allocatedSize = getAllocatedHeapSize()
    println("当前分配的堆内存大小: ${allocatedSize} 字节")

    return 0
}
```

可能的运行结果：

```text
当前分配的堆内存大小: 255208 字节
```

<!--Del_sink-->
## func getAllocatedLocalObjectSize()

```cangjie
public func getAllocatedLocalObjectSize(): Int64
```

功能：获取已激活 local region 占用的内存大小，单位为 byte。

局部对象的内存使用量不计入 [getAllocatedHeapSize](runtime_package_funcs.md#func-getallocatedheapsize) 的统计结果。

> **注意：**
>
> - 实验性 API，仅用于测试验证，规范和实现仍可能发生变化，请谨慎使用。
> - 不支持平台：OpenHarmony。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 已激活 local region 占用的内存大小，单位为 byte。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

main(): Unit {
    // 返回值对活跃 backing chunk 逐一计量：当前分配 chunk 仅计入已使用的部分（不含未使用的尾部），
    // 其余 chunk 计入整个容量；数值随分配情况变化，没有稳定的固定值，这里仅验证其非负
    let size = getAllocatedLocalObjectSize()
    println("Local region size >= 0: ${size >= 0}")
}
```

运行结果：

```text
Local region size >= 0: true
```

<!--DelEnd_sink-->
## func getBlockingThreadCount()

```cangjie
public func getBlockingThreadCount(): Int64
```

功能：获取阻塞的仓颉线程数。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 阻塞的仓颉线程数。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

main() {
    // 获取当前阻塞的线程数
    let blockingThreads = getBlockingThreadCount()
    println("当前阻塞的线程数: ${blockingThreads}")

    return 0
}
```

运行结果：

```text
当前阻塞的线程数: 0
```

## func getGCCount()

```cangjie
public func getGCCount(): Int64
```

功能：获取触发 GC 的次数。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 触发 GC 的次数。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

main() {
    // 获取GC触发次数
    let gcCount = getGCCount()
    println("GC触发次数: ${gcCount}")

    return 0
}
```

运行结果：

```text
GC触发次数: 0
```

## func getGCFreedSize()

```cangjie
public func getGCFreedSize(): Int64
```

功能：获取触发 GC 后，成功回收的内存，单位为 byte。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 触发 GC 后，成功回收的内存，单位为 byte。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

main() {
    // 获取GC回收的内存大小
    let gcFreedSize = getGCFreedSize()
    println("GC回收的内存大小: ${gcFreedSize} 字节")

    return 0
}
```

运行结果：

```text
GC回收的内存大小: 0 字节
```

## func getGCTime()

```cangjie
public func getGCTime(): Int64
```

功能：获取触发的 GC 总耗时，单位为 us。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 触发的 GC 总耗时，单位为 us。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

main() {
    // 获取GC总耗时
    let gcTime = getGCTime()
    println("GC总耗时: ${gcTime} 微秒")

    return 0
}
```

运行结果：

```text
GC总耗时: 0 微秒
```

## func getMaxHeapSize()

```cangjie
public func getMaxHeapSize(): Int64
```

功能：获取仓颉堆可以使用的最大值，单位为 byte。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 仓颉堆可以使用的最大值，单位为 byte。

示例：

<!-- run -->
```cangjie
import std.runtime.*

main() {
    // 获取堆的最大大小
    let maxHeapSize = getMaxHeapSize()
    println("堆的最大大小: ${maxHeapSize} 字节")

    return 0
}
```

可能的运行结果：

```text
堆的最大大小: 268435456 字节
```

## func getNativeThreadCount()

```cangjie
public func getNativeThreadCount(): Int64
```

功能：获取物理线程数。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 物理线程数。

示例：

<!-- run -->
```cangjie
import std.runtime.*

main() {
    // 获取物理线程数
    let nativeThreadCount = getNativeThreadCount()
    println("物理线程数: ${nativeThreadCount}")

    return 0
}
```

可能的运行结果：

```text
物理线程数: 1
```

## func getProcessorCount()

```cangjie
public func getProcessorCount(): Int64
```

功能：获取处理器数量。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 处理器数量。

示例：

<!-- run -->
```cangjie
import std.runtime.*

main() {
    // 获取处理器数量
    let processorCount = getProcessorCount()
    println("处理器数量: ${processorCount}")

    return 0
}
```

可能的运行结果：

```text
处理器数量: 16
```

## func getThreadCount()

```cangjie
public func getThreadCount(): Int64
```

功能：获取仓颉当前的线程数量。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 仓颉当前的线程数量。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

main() {
    // 获取当前仓颉线程数量
    let threadCount = getThreadCount()
    println("当前仓颉线程数量: ${threadCount}")

    return 0
}
```

运行结果：

```text
当前仓颉线程数量: 1
```

## func getUsedHeapSize()

```cangjie
public func getUsedHeapSize(): Int64
```

功能：在 Linux、OpenHarmony、HarmonyOS、Android 平台下获取仓颉堆实际占用的物理内存大小, 单位为 byte。在 Windows、macOS、iOS 平台下获取仓颉进程实际占用的物理内存大小, 单位为 byte。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 仓颉堆或仓颉进程实际占用的物理内存大小，单位为 byte。

示例：

<!-- run -->
```cangjie
import std.runtime.*

main() {
    // 获取当前使用的堆内存大小
    let usedHeapSize = getUsedHeapSize()
    println("当前使用的堆内存大小: ${usedHeapSize} 字节")

    return 0
}
```

可能的运行结果：

```text
当前使用的堆内存大小: 614400 字节
```

## func isGCRunning()

```cangjie
public func isGCRunning(): Bool
```

功能：GC 状态查询函数，用于检测当前虚拟机中是否有垃圾回收过程正在执行。

返回值：

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 正在执行返回 `true`，否则返回 `false`。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

main() {
    // 调用GC状态查询函数
    let gcStatus = isGCRunning()
    println("当前GC运行状态: ${gcStatus}")
}
```

运行结果：

```text
当前GC运行状态: false
```

## func registerSignalHandler(Signal, SignalHandlerFunc)

```cangjie
public func registerSignalHandler(sig: Signal, handler: SignalHandlerFunc): Unit
```

功能：注册信号的处理函数。同一个信号可以注册多个函数，信号触发时函数按照先进先出策略执行。如果 [SignalHandlerFunc](./runtime_package_types.md#type-signalhandlerfunc) 的返回值是 `true` 则停止后续函数的执行，否则继续执行后续函数，直到所有注册的函数执行完。

> **注意：**
>
> - 不支持平台：Windows。
> - 仅支持前 31 个可被捕获的非实时信号；在 Linux 和 macOS 上，SIGUSR1 由运行时保留用于堆转储，收到 SIGUSR1 时运行时会在当前工作目录生成 `item_data.dat`，且不会执行 SIGUSR1 的默认终止行为；在 OHOS 上，SIGUSR2 由运行时保留用于 profile 数据转储。
> - 暂不支持 SIGBUS、SIGFPE、SIGSEGV 等中断信号。
> - handler 暂不支持成员函数和 foreign 函数。

参数：

- sig: [Signal](./runtime_package_class.md#class-signal) - 目标信号。
- handler: [SignalHandlerFunc](./runtime_package_types.md#type-signalhandlerfunc) - 信号处理函数。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 若信号值超过 31 则抛出异常。

示例：

<!-- run -->
```cangjie
import std.runtime.*
import std.env.*
import std.posix.*

func signalHandler1(sigValue: Int32): Bool {
    println("signalHandler1 接收到信号: ${sigValue}")
    let stop: Bool = false
    println("signalHandler1 是否停止后续？${stop}")
    return stop
}

func signalHandler2(sigValue: Int32): Bool {
    println("signalHandler2 接收到信号: ${sigValue}")
    let stop: Bool = false
    println("signalHandler2 是否停止后续？${stop}")
    return stop
}

func sendSignal(sig: Int32): Unit {
    kill(Int32(getProcessId()), sig)
    sleep(Duration.second)
}

let signal: Int32 = 3 // 信号值, 3 表示 SIGQUIT

main() {
    // 注册信号处理器
    registerSignalHandler(Signal(signal, "custom"), signalHandler1)
    registerSignalHandler(Signal(signal, "custom"), signalHandler2)
    println("信号处理器注册成功")

    spawn {
        sendSignal(signal) // 模拟信号发送
    }
    sleep(Duration.second * 1)
    println("end")
    return 0
}
```

可能的运行结果：

```text
信号处理器注册成功
17202 E CJNative Handle signal: 3.
signalHandler1 接收到信号: 3
signalHandler1 是否停止后续？false
signalHandler2 接收到信号: 3
signalHandler2 是否停止后续？false
Quit (core dumped)
```

## func resetSignalHandler(Array\<Signal>)

```cangjie
public func resetSignalHandler(sigs: Array<Signal>): Unit
```

功能：清空注册的信号处理函数，如果输入信号为空，则清空所有信号的注册函数。

> **注意：**
>
> - 不支持平台：Windows。
> - 仅支持前 31 个可被捕获的非实时信号；在 Linux 和 macOS 上，SIGUSR1 由运行时保留用于堆转储，收到 SIGUSR1 时运行时会在当前工作目录生成 `item_data.dat`，且不会执行 SIGUSR1 的默认终止行为；在 OHOS 上，SIGUSR2 由运行时保留用于 profile 数据转储。
> - 暂不支持 SIGBUS、SIGFPE、SIGSEGV 等中断信号。

参数：

- sigs: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Signal](./runtime_package_class.md#class-signal)> - 需要被重置的信号列表。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 若信号值超过 31 则抛出异常。

示例：

<!-- run -->
```cangjie
import std.runtime.*
import std.env.*
import std.posix.*

func signalHandler1(sigValue: Int32): Bool {
    println("signalHandler1 接收到信号: ${sigValue}")
    let stop: Bool = false
    println("signalHandler1 是否停止后续？${stop}")
    return stop
}

func signalHandler2(sigValue: Int32): Bool {
    println("signalHandler2 接收到信号: ${sigValue}")
    let stop: Bool = false
    println("signalHandler2 是否停止后续？${stop}")
    return stop
}

func sendSignal(sig: Int32): Unit {
    kill(Int32(getProcessId()), sig)
    sleep(Duration.second)
}

let signal: Int32 = 3 // 信号值，3 表示 SIGQUIT

main() {
    // 注册信号处理器
    registerSignalHandler(Signal(signal, "custom"), signalHandler1)
    registerSignalHandler(Signal(signal, "custom"), signalHandler2)
    println("信号处理器注册成功")

    // 重置信号处理器
    resetSignalHandler([Signal(signal, "custom")])
    println("信号处理器重置成功，期望无处理函数执行")
    spawn {
        sendSignal(signal) // 模拟信号发送
    }
    sleep(Duration.second * 1)
    println("end")
    return 0
}
```

可能的运行结果：

```text
信号处理器注册成功
信号处理器重置成功，期望无处理函数执行
23888 E CJNative Handle signal: 3.
Quit (core dumped)
```

## func setGCThreshold(UInt64)

```cangjie
public func setGCThreshold(value: UInt64): Unit
```

功能：设置用户期望触发 [gc](runtime_package_funcs.md#func-gcbool) 的堆阈值，单位为 KB。在默认 WGC 模式下，该值作为堆自适应阈值的上限，在下一次 GC 结束后生效：实际堆阈值更新为自适应阈值与 `value` 的较小值；当仓颉堆大小达到实际阈值时触发 [gc](runtime_package_funcs.md#func-gcbool)，阈值触发的 GC 受 GC 最小间隔限制。

> **注意：**
>
> - `value` 大于自适应阈值时不改变触发阈值。
> - 在分代 GC 模式（`cjEnableGC=2`）下，运行期调用本函数不影响 young/mixed 阈值。
> - `value` 为 0 时设置被忽略并输出运行时错误日志，不抛出异常。

参数：

- value: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - 用户期望的 GC 堆阈值（自适应阈值的上限），单位为 KB。

示例：
设置用户期望的 [gc](runtime_package_funcs.md#func-gcbool) 堆阈值上限为 2MB。

<!-- run -->

```cangjie
import std.runtime.*

main() {
    setGCThreshold(2048)
}
```

## func SetGCThreshold(UInt64) <sup>(deprecated)</sup>

```cangjie
public func SetGCThreshold(value: UInt64): Unit
```

功能：同 [setGCThreshold(UInt64)](./runtime_package_funcs.md#func-setgcthresholduint64)，修改用户期望触发 [GC](runtime_package_funcs.md#func-gcbool-deprecated) 的堆阈值，单位为 KB。

> **注意：**
>
> 未来版本即将废弃，使用[setGCThreshold(UInt64)](./runtime_package_funcs.md#func-setgcthresholduint64) 替代。

参数：

- value: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - 用户期望的 GC 堆阈值（自适应阈值的上限），单位为 KB。

示例：
设置用户期望的 [GC](runtime_package_funcs.md#func-gcbool-deprecated) 堆阈值上限为 2MB。

<!-- run -->

```cangjie
import std.runtime.*

main() {
    SetGCThreshold(2048)
}
```

## func startCPUProfiling()

```cangjie
public func startCPUProfiling(): Unit
```

功能：启动 CPU profiler 跟踪。

> **注意：**
>
> [startCPUProfiling](./runtime_package_funcs.md#func-startcpuprofiling)与[stopCPUProfiling(Path)](./runtime_package_funcs.md#func-stopcpuprofilingpath)两个函数必须一一对应。

异常：

- [Exception](../../core/core_package_api/core_package_exceptions.md#class-exception) - 若调用了[startCPUProfiling](./runtime_package_funcs.md#func-startcpuprofiling)后，没有调用[stopCPUProfiling(Path)](./runtime_package_funcs.md#func-stopcpuprofilingpath)，而是又调用了[startCPUProfiling](./runtime_package_funcs.md#func-startcpuprofiling)则抛出异常。

示例：

<!-- verify -->
```cangjie
import std.runtime.*
import std.fs.*

main() {
    let output = Path("./cpu_profile.txt")

    // 启动CPU性能分析
    startCPUProfiling()
    println("此处执行了一些CPU密集型任务")
    stopCPUProfiling(output)

    // 删除输出文件
    removeIfExists(output)
    return 0
}
```

运行结果：

```text
此处执行了一些CPU密集型任务
```

## func stopCPUProfiling(Path)

```cangjie
public func stopCPUProfiling(path: Path): Unit
```

功能：停止 CPU profiler 跟踪，并将记录写入指定路径的文件。

> **注意：**
>
> - [startCPUProfiling](./runtime_package_funcs.md#func-startcpuprofiling) 与 [stopCPUProfiling(Path)](./runtime_package_funcs.md#func-stopcpuprofilingpath) 两个函数必须一一对应。
> - `path` 是符号链接时，记录会写入该链接指向的文件。若输出文件已存在，其原有内容会被覆盖。
> - 请将记录文件保存在自己信任且安全的目录中。

参数：

- path: [Path](../../fs/fs_package_api/fs_package_structs.md#struct-path) - 生成记录文件的文件路径。

异常：

- [Exception](../../core/core_package_api/core_package_exceptions.md#class-exception) - 若没有调用了 [startCPUProfiling](./runtime_package_funcs.md#func-startcpuprofiling)，直接调用[stopCPUProfiling(Path)](./runtime_package_funcs.md#func-stopcpuprofilingpath) 则抛出异常。

示例：
<!-- associated_example -->
参见 [func startCPUProfiling](#func-startcpuprofiling) 示例。

## func unregisterSignalHandler(Signal, SignalHandlerFunc)

```cangjie
public func unregisterSignalHandler(sig: Signal, handler: SignalHandlerFunc): Unit
```

功能：取消注册信号的处理函数。

> **注意：**
>
> - 不支持平台：Windows。
> - 仅支持前 31 个可被捕获的非实时信号；在 Linux 和 macOS 上，SIGUSR1 由运行时保留用于堆转储，收到 SIGUSR1 时运行时会在当前工作目录生成 `item_data.dat`，且不会执行 SIGUSR1 的默认终止行为；在 OHOS 上，SIGUSR2 由运行时保留用于 profile 数据转储。
> - 暂不支持 SIGBUS、SIGFPE、SIGSEGV 等中断信号。
> - handler 暂不支持成员函数和 foreign 函数。

参数：

- sig: [Signal](./runtime_package_class.md#class-signal) - 需要取消注册的信号。
- handler: [SignalHandlerFunc](./runtime_package_types.md#type-signalhandlerfunc) - 需要取消注册的信号处理函数。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 若信号值超过 31 则抛出异常。

示例：

<!-- run -->
```cangjie
import std.runtime.*
import std.env.*
import std.posix.*

func signalHandler1(sigValue: Int32): Bool {
    println("signalHandler1 接收到信号: ${sigValue}")
    let stop: Bool = false
    println("signalHandler1 是否停止后续？${stop}")
    return stop
}

func signalHandler2(sigValue: Int32): Bool {
    println("signalHandler2 接收到信号: ${sigValue}")
    let stop: Bool = false
    println("signalHandler2 是否停止后续？${stop}")
    return stop
}

func sendSignal(sig: Int32): Unit {
    kill(Int32(getProcessId()), sig)
    sleep(Duration.second)
}

let signal: Int32 = 3 // 信号值，3 表示 SIGQUIT

main() {
    // 注册信号处理器
    registerSignalHandler(Signal(signal, "custom"), signalHandler1)
    registerSignalHandler(Signal(signal, "custom"), signalHandler2)
    println("信号处理器注册成功")

    // 注销信号处理器
    unregisterSignalHandler(Signal(signal, "custom"), signalHandler1)
    println("信号处理器1，注销成功，期望仅调用信号处理器2")
    spawn {
        sendSignal(signal) // 模拟信号发送
    }
    sleep(Duration.second * 1)
    println("end")
    return 0
}
```

可能的运行结果：

```text
信号处理器注册成功
信号处理器1，注销成功，期望仅调用信号处理器2
signalHandler2 接收到信号: 3
signalHandler2 是否停止后续？false
Quit (core dumped)
```

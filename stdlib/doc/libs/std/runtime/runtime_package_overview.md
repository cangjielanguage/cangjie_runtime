# std.runtime

## 功能介绍

runtime 包的作用是与程序的运行时环境进行交互，提供了一系列函数和变量，用于控制、管理和监视程序的执行。

Cangjie 语言使用自动垃圾回收机制来管理内存，runtime 包提供了手动触发垃圾回收、设置垃圾回收的阈值、获取内存统计信息等功能，用于对垃圾回收进行调控和监测。

> **注意：** 在 Linux 和 macOS 上，SIGUSR1 由运行时保留用于堆转储，收到 SIGUSR1 时运行时会在当前工作目录生成 `item_data.dat`，且不会执行 SIGUSR1 的默认终止行为；在 OHOS 上，SIGUSR2 由运行时保留用于 profile 数据转储。

## API 列表

### 类型别名

| 类型别名                                                                                                 | 功能                 |
| -------------------------------------------------------------------------------------------------------- | -------------------- |
| [SignalHandlerFunc](./runtime_package_api/runtime_package_types.md#type-signalhandlerfunc) | 信号处理函数的别名。 |

### 函数

|              函数名          |           功能           |
| --------------------------- | ------------------------ |
| [blackBox\<T>(T)](./runtime_package_api/runtime_package_funcs.md#func-blackboxtt) | 指示编译器传入的变量进入优化黑盒，无法进行死代码消除等优化。 |
| [dumpHeapData(Path)](./runtime_package_api/runtime_package_funcs.md#func-dumpheapdatapath) | 生成堆内存快照信息，写入指定路径的文件。 |
| [GC(Bool) <sup>(deprecated)</sup>](./runtime_package_api/runtime_package_funcs.md#func-gcbool-deprecated) | 执行 GC。 |
| [gc(Bool)](./runtime_package_api/runtime_package_funcs.md#func-gcbool) | 执行 GC。 |
| [getAllocatedHeapSize](./runtime_package_api/runtime_package_funcs.md#func-getallocatedheapsize) | 获取仓颉堆已被使用的大小，单位为 byte。 |
| [getBlockingThreadCount](./runtime_package_api/runtime_package_funcs.md#func-getblockingthreadcount) | 获取阻塞的仓颉线程数。 |
| [getGCCount](./runtime_package_api/runtime_package_funcs.md#func-getgccount) | 获取触发 GC 的次数。 |
| [getGCFreedSize](./runtime_package_api/runtime_package_funcs.md#func-getgcfreedsize) | 获取触发 GC 后，成功回收的内存，单位为 byte。 |
| [getGCTime](./runtime_package_api/runtime_package_funcs.md#func-getgctime) | 获取触发的 GC 总耗时，单位为 us。 |
| [getMaxHeapSize](./runtime_package_api/runtime_package_funcs.md#func-getmaxheapsize) | 获取仓颉堆可以使用的最大值，单位为 byte。 |
| [getNativeThreadCount](./runtime_package_api/runtime_package_funcs.md#func-getnativethreadcount) | 获取物理线程数。 |
| [getProcessorCount](./runtime_package_api/runtime_package_funcs.md#func-getprocessorcount) | 获取处理器数量。 |
| [getThreadCount](./runtime_package_api/runtime_package_funcs.md#func-getthreadcount) | 获取仓颉当前的线程数量。 |
| [getUsedHeapSize](./runtime_package_api/runtime_package_funcs.md#func-getusedheapsize) | 在 Linux、OpenHarmony、HarmonyOS、Android 平台下获取仓颉堆实际占用的物理内存大小，单位为 byte。在 Windows、macOS、iOS 平台下获取仓颉进程实际占用的物理内存大小，单位为 byte。 |
| [SetGCThreshold(UInt64) <sup>(deprecated)</sup>](./runtime_package_api/runtime_package_funcs.md#func-setgcthresholduint64-deprecated) | 设置用户期望的 GC 堆阈值上限，单位为 KB；在默认 WGC 模式下于下一次 GC 结束后生效。 |
| [setGCThreshold(UInt64)](./runtime_package_api/runtime_package_funcs.md#func-setgcthresholduint64) | 设置用户期望的 GC 堆阈值上限，单位为 KB；在默认 WGC 模式下于下一次 GC 结束后生效。 |
| [startCPUProfiling](./runtime_package_api/runtime_package_funcs.md#func-startcpuprofiling) | 启动 CPU profiler 跟踪。 |
| [stopCPUProfiling(Path)](./runtime_package_api/runtime_package_funcs.md#func-stopcpuprofilingpath) | 停止 CPU profiler 跟踪，并将记录写入指定路径的文件。 |
| [unregisterSignalHandler(Signal, SignalHandlerFunc)](./runtime_package_api/runtime_package_funcs.md#func-unregistersignalhandlersignal-signalhandlerfunc) | 取消注册信号的处理函数。 |

### 结构体

|              结构体名              |                功能                 |
| --------------------------------- | ---------------------------------- |
| [MemoryInfo <sup>(deprecated)</sup>](./runtime_package_api/runtime_package_structs.md#struct-memoryinfo-deprecated) | 提供获取一些堆内存统计数据的接口。 |
| [ProcessorInfo <sup>(deprecated)</sup>](./runtime_package_api/runtime_package_structs.md#struct-processorinfo-deprecated) | 提供获取一些处理器信息的接口。 |
| [ThreadInfo <sup>(deprecated)</sup>](./runtime_package_api/runtime_package_structs.md#struct-threadinfo-deprecated) | 提供获取一些仓颉线程统计数据的接口。 |

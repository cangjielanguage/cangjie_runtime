# 类型别名

## type SignalHandlerFunc

```cangjie
public type SignalHandlerFunc = (Int32) -> Bool
```

功能：定义一个信号处理函数 (Int32) -> Bool，在注册信号回调函数时，可以同一个信号注册多个回调函数组成函数处理链。函数返回值是 `true` 则停止后续函数的执行，否则继续执行后续函数，直到所有注册的函数执行完。如果该信号的处理的最后一个函数返回值是 `false` 则会继续执行该信号的默认行为，否则不会执行该信号的默认行为；但运行时保留信号属于例外，不会执行默认行为（如 Linux 和 macOS 上的 SIGUSR1）。

> **注意：**
>
> 不支持平台：Windows。

示例：

<!-- verify -->
```cangjie
import std.runtime.*

func signalHandler(sigValue: Int32): Bool {
    println("signalHandler 接收到信号: ${sigValue}")
    let stop: Bool = false
    println("signalHandler 是否停止后续？${stop}")
    return stop
}

main() {
    let isSignalHandlerFunc = {_: Int32 => return true} is SignalHandlerFunc
    println("是否是信号处理函数: ${isSignalHandlerFunc}")
    println("是否是信号处理函数: ${signalHandler is SignalHandlerFunc}")
}
```

可能的运行结果：

```text
是否是信号处理函数: true
是否是信号处理函数: true
```

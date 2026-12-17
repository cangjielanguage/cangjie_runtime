# 异常类

## class SocketException

```cangjie
public class SocketException <: IOException {
    public init()
    public init(message: String)
}
```

功能：提供套接字相关的异常处理。

> **注意：**
>
> `SocketException` 的异常消息可能原样包含调用方传入的输入内容（如主机名、地址、路径等），且其中的控制字符（如回车 `\r`、换行 `\n`）不会被转义。将异常消息写入日志或进行展示前，请先对消息内容做转义或清洗，避免日志注入等安全问题（参见 CWE-117）。

父类型：

- [IOException](../../io/io_package_api/io_package_exceptions.md#class-ioexception)

### init()

```cangjie
public init()
```

功能：创建 [SocketException](net_package_exceptions.md#class-socketexception) 实例。

示例：

<!-- verify -->
```cangjie
import std.net.*

main(): Int64 {
    try {
        throw SocketException()
    } catch (e: SocketException) {
        println("Caught SocketException: ${e.message}")
        println("Exception type: ${e}")
    }
    return 0
}
```

运行结果：

```text
Caught SocketException: 
Exception type: SocketException
```

### init(String)

```cangjie
public init(message: String)
```

功能：根据异常信息创建 [SocketException](net_package_exceptions.md#class-socketexception) 实例。

参数：

- message: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 异常提示信息。

示例：

<!-- verify -->
```cangjie
import std.net.*

main(): Int64 {
    try {
        throw SocketException("Connection failed")
    } catch (e: SocketException) {
        println("Caught SocketException: ${e.message}")
        println("Exception type: ${e}")
    }
    return 0
}
```

运行结果：

```text
Caught SocketException: Connection failed
Exception type: SocketException: Connection failed
```

## class SocketTimeoutException

```cangjie
public class SocketTimeoutException <: Exception {
    public init()
    public init(message: String)
}
```

功能：提供套接字操作超时相关的异常处理。

父类型：

- [Exception](../../core/core_package_api/core_package_exceptions.md#class-exception)

### init()

```cangjie
public init()
```

功能：创建 [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) 实例。

示例：

<!-- verify -->
```cangjie
import std.net.*

main(): Int64 {
    try {
        throw SocketTimeoutException()
    } catch (e: SocketTimeoutException) {
        println("Caught SocketTimeoutException: ${e.message}")
        println("Exception type: ${e}")
    }
    return 0
}
```

运行结果：

```text
Caught SocketTimeoutException: 
Exception type: SocketTimeoutException
```

### init(String)

```cangjie
public init(message: String)
```

功能：根据异常信息创建 [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) 实例。

参数：

- message: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 异常提示信息。

示例：

<!-- verify -->
```cangjie
import std.net.*

main(): Int64 {
    try {
        throw SocketTimeoutException("Operation timed out")
    } catch (e: SocketTimeoutException) {
        println("Caught SocketTimeoutException: ${e.message}")
        println("Exception type: ${e}")
    }
    return 0
}
```

运行结果：

```text
Caught SocketTimeoutException: Operation timed out
Exception type: SocketTimeoutException: Operation timed out
```

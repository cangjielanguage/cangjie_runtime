# 异常类

## class FSException

```cangjie
public class FSException <: IOException {
    public init()
    public init(message: String)
}
```

功能：文件流异常类，继承了 IO 流异常类。

> **注意：**
>
> 异常消息用于诊断和排障，不构成稳定的消息格式契约：消息措辞、错误码展示方式、路径回显形态（包括 `\`/`/` 分隔符、是否使用绝对路径或原始参数、是否截断）可能随平台、系统语言或实现版本变化。调用方不应依赖精确消息文本进行逻辑判断或日志解析；需要判断错误类型或状态时，应使用异常类型、API 返回值或专门的状态接口。

父类型：

- [IOException](../../io/io_package_api/io_package_exceptions.md#class-ioexception)

### init()

```cangjie
public init()
```

功能：构造一个文件异常实例，无异常提示信息。

示例：

<!-- run -->
```cangjie
import std.fs.*

main() {
    // 使用默认的构造函数创建FSException实例
    let exception = FSException()
}
```

### init(String)

```cangjie
public init(message: String)
```

功能：构造一个文件异常实例，有异常提示信息。

参数：

- message: [String](../../core/core_package_api/core_package_structs.md#struct-string) - 错误信息。

示例：

<!-- run -->
```cangjie
import std.fs.*

main() {
    // 使用带消息的构造函数创建FSException实例
    let exception = FSException("自定义异常信息")
}
```

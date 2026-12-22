# std.io

## 功能介绍

io 包提供程序与外部设备进行数据交换的能力。

I/O 操作是指程序与外部设备进行数据交换的操作。仓颉提供了流式 I/O 操作的通用接口和一些特殊实现。输入输出流类似一个数据通道，承载一段有序数据，程序从输入流读取数据（来自文件、网络等），往输出流（通往文件、网络等）写入数据。

## 线程安全

std.io 中的流类型（ByteBuffer、BufferedInputStream、BufferedOutputStream、ChainedInputStream、MultiOutputStream、StringReader、StringWriter）均非线程安全：内部未做同步，多线程并发调用同一实例的方法可能产生数据丢失、状态不一致或异常。

如需在多线程环境中共享流实例，请通过外部同步手段（如 std.sync 提供的锁）保护，或为每个线程使用独立的流实例。

## 内存使用说明

std.io 的 API 按数据承载方式分为两类：

- **整体驻留型**：ByteBuffer、BufferedInputStream/BufferedOutputStream 的内部缓冲、readString/readToEnd 的返回值等，会把数据完整保存在内存中。
- **流式分块型**：copy、StringReader 的按行/按字符读取等，按固定块处理数据。

处理大流时建议：优先使用流式分块型 API（如 copy 到文件流、StringReader 按行处理）；必须整体驻留时（如 ByteBuffer 承载数据、readString），按峰值内存约为数据量的 2~3 倍评估运行时堆上限（可通过 std.runtime 的 getMaxHeapSize() 函数查询）。内存不足时抛出的 OutOfMemoryError 类型为 Error，无法通过 catch (e: Exception) 捕获，默认将导致进程终止。

## API 列表

### 函数

|              函数名            |             功能           |
| ----------------------------- | -------------------------- |
| [copy(InputStream, OutputStream)](./io_package_api/io_package_funcs.md#func-copyinputstream-outputstream) | 将一个输入流中未被读取的数据拷贝到另一个输出流中。|
| [readString\<T>(T) where T <: InputStream & Seekable](./io_package_api/io_package_funcs.md#func-readstringtt-where-t--inputstream--seekable) | 读取入参中的所有剩余内容，并返回一个字符串。|
| [readStringUnchecked\<T>(T) where T <: InputStream & Seekable](./io_package_api/io_package_funcs.md#func-readstringuncheckedtt-where-t--inputstream--seekable) | 读取入参中的所有剩余内容，并返回一个字符串。该函数不会检查字符串的合法性。|
| [func readToEnd\<T>(T) where T <: InputStream & Seekable](./io_package_api/io_package_funcs.md#func-readtoendtt-where-t--inputstream--seekable) | 获取入参中未被读取的数据。|

### 接口

|              接口名          |           功能           |
| --------------------------- | ------------------------ |
| [InputStream](./io_package_api/io_package_interfaces.md#interface-inputstream) | 输入流接口。 |
| [IOStream](./io_package_api/io_package_interfaces.md#interface-iostream) | 输入输出流接口。 |
| [OutputStream](./io_package_api/io_package_interfaces.md#interface-outputstream) | 输出流接口。 |
| [Seekable](./io_package_api/io_package_interfaces.md#interface-seekable) | 移动光标接口。 |

### 类

|              类名          |           功能           |
| --------------------------- | ------------------------ |
| [BufferedInputStream\<T> where T <: InputStream](./io_package_api/io_package_classes.md#class-bufferedinputstreamt-where-t--inputstream) | 提供带缓冲区的输入流。 |
| [BufferedOutputStream\<T> where T <: OutputStream](./io_package_api/io_package_classes.md#class-bufferedoutputstreamt-where-t--outputstream) | 提供带缓冲区的输出流。 |
| [ByteBuffer](./io_package_api/io_package_classes.md#class-bytebuffer) | 基于字节数组提供对字节流的写入、读取等操作。 |
| [ChainedInputStream\<T> where T <: InputStream](./io_package_api/io_package_classes.md#class-chainedinputstreamt-where-t--inputstream) | 提供顺序从 InputStream 数组中读取数据的能力。 |
| [MultiOutputStream\<T> where T <: OutputStream](./io_package_api/io_package_classes.md#class-multioutputstreamt-where-t--outputstream) | 提供将数据同时写入到 OutputStream 数组中每个输出流中的能力。 |
| [StringReader\<T> where T <: InputStream](./io_package_api/io_package_classes.md#class-stringreadert-where-t--inputstream) | 提供从 InputStream 输入流中读出数据并转换成字符或字符串的能力。 |
| [StringWriter\<T> where T <: OutputStream](./io_package_api/io_package_classes.md#class-stringwritert-where-t--outputstream) | 提供将 String 以及一些 ToString 类型转换成指定编码格式和字节序配置的字符串并写入到输出流的能力。 |

### 枚举

|              枚举名          |           功能           |
| --------------------------- | ------------------------ |
| [SeekPosition](./io_package_api/io_package_enums.md#enum-seekposition) | 表示光标在文件中的位置。 |

### 异常类

|              异常类名          |           功能           |
| --------------------------- | ------------------------ |
| [ContentFormatException](./io_package_api/io_package_exceptions.md#class-contentformatexception) | 提供字符格式相关的异常处理。 |
| [IOException](./io_package_api/io_package_exceptions.md#class-ioexception) | 提供 IO 流相关的异常处理。 |

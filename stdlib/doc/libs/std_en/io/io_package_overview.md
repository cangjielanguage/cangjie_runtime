# std.io

## Functionality Overview

The io package provides capabilities for data exchange between programs and external devices.

I/O operations refer to data exchange operations between programs and external devices. Cangjie offers generic interfaces for stream-based I/O operations along with some specialized implementations. Input/output streams function like data channels that carry ordered data sequences. Programs read data from input streams (from files, networks, etc.) and write data to output streams (to files, networks, etc.).

## Thread Safety

The stream types in std.io (ByteBuffer, BufferedInputStream, BufferedOutputStream, ChainedInputStream, MultiOutputStream, StringReader, StringWriter) are not thread-safe: no internal synchronization is performed, and concurrent invocation of methods on the same instance from multiple threads may cause data loss, inconsistent state, or exceptions.

To share a stream instance across threads, protect it with external synchronization (such as the locks provided by std.sync), or use a separate stream instance for each thread.

## Memory Usage Guidelines

The APIs of std.io fall into two categories by how they carry data:

- **Memory-resident**: ByteBuffer, the internal buffers of BufferedInputStream/BufferedOutputStream, the return values of readString/readToEnd, etc., keep data fully in memory.
- **Streaming/chunked**: copy, line-by-line or character-by-character reading through StringReader, etc., process data in fixed-size chunks.

For large streams, prefer streaming/chunked APIs (such as copying to a file stream or processing line by line through StringReader). When data must be resident in memory (such as carrying data in ByteBuffer or using readString), evaluate the runtime heap limit assuming peak memory of about 2 to 3 times the data size (queryable through getMaxHeapSize() in std.runtime). When memory is insufficient, OutOfMemoryError is thrown — it is an Error, cannot be caught with catch (e: Exception), and by default terminates the process.

## API List

### Functions

|              Function Name             |             Functionality          |
| ------------------------------------- | --------------------------------- |
| [copy(InputStream, OutputStream)](./io_package_api/io_package_funcs.md#func-copyinputstream-outputstream) | Copies unread data from one input stream to another output stream. |
| [readString\<T>(T) where T <: InputStream & Seekable](./io_package_api/io_package_funcs.md#func-readstringtt-where-t--inputstream--seekable) | Reads all remaining content from the parameter and returns a string. |
| [readStringUnchecked\<T>(T) where T <: InputStream & Seekable](./io_package_api/io_package_funcs.md#func-readstringuncheckedtt-where-t--inputstream--seekable) | Reads all remaining content from the parameter and returns a string. This function does not validate string legality. |
| [func readToEnd\<T>(T) where T <: InputStream & Seekable](./io_package_api/io_package_funcs.md#func-readtoendtt-where-t--inputstream--seekable) | Retrieves all unread data from the parameter. |

### Interfaces

|              Interface Name         |           Functionality         |
| ---------------------------------- | ------------------------------- |
| [InputStream](./io_package_api/io_package_interfaces.md#interface-inputstream) | Input stream interface. |
| [IOStream](./io_package_api/io_package_interfaces.md#interface-iostream) | Input/output stream interface. |
| [OutputStream](./io_package_api/io_package_interfaces.md#interface-iostream) | Output stream interface. |
| [Seekable](./io_package_api/io_package_interfaces.md#interface-seekable) | Cursor movement interface. |

### Classes

|              Class Name         |           Functionality         |
| ---------------------------------- | ------------------------------- |
| [BufferedInputStream\<T> where T <: InputStream](./io_package_api/io_package_classes.md#class-bufferedinputstreamt-where-t--inputstream) | Provides buffered input stream. |
| [BufferedOutputStream\<T> where T <: OutputStream](./io_package_api/io_package_classes.md#class-bufferedoutputstreamt-where-t--outputstream) | Provides buffered output stream. |
| [ByteBuffer](./io_package_api/io_package_classes.md#class-bytebuffer) | Input stream interface. |
| [ChainedInputStream\<T> where T <: InputStream](./io_package_api/io_package_classes.md#class-chainedinputstreamt-where-t--inputstream) | Enables sequential data reading from an array of InputStreams. |
| [MultiOutputStream\<T> where T <: OutputStream](./io_package_api/io_package_classes.md#class-multioutputstreamt-where-t--outputstream) | Enables simultaneous data writing to each output stream in an OutputStream array. |
| [StringReader\<T> where T <: InputStream](./io_package_api/io_package_classes.md#class-stringreadert-where-t--inputstream) | Provides capability to read data from InputStream and convert it to characters or strings. |
| [StringWriter\<T> where T <: OutputStream](./io_package_api/io_package_classes.md#class-stringwritert-where-t--outputstream) | Provides capability to convert String and ToString-compatible types into strings with specified encoding format and endianness configuration, then write to output stream. |

### Enums

|              Enum Name         |           Functionality         |
| ---------------------------------- | ------------------------------- |
| [SeekPosition](./io_package_api/io_package_enums.md#enum-seekposition) | Input stream interface. |

### Exception Classes

|              Exception Class Name         |           Functionality         |
| ---------------------------------- | ------------------------------- |
| [ContentFormatException](./io_package_api/io_package_exceptions.md#class-contentformatexception) | Provides character format-related exception handling. |
| [IOException](./io_package_api/io_package_exceptions.md#class-ioexception) | Provides I/O stream-related exception handling. |
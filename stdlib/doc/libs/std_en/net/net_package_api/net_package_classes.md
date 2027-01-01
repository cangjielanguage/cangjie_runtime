# Class

## class IPAddress

```cangjie
sealed abstract class IPAddress <: ToString & Equatable<IPAddress> & Hashable & BigEndianOrder<IPAddress>
```

Function: This class represents an Internet Protocol (IP) address. An Internet Protocol address (IP address) is a numerical label, such as *192.0.2.1* or *2001:0db8:0000:0000:0000:ff00:0042:8329*, assigned to devices connected to a computer network that uses the Internet Protocol for communication. IP addresses serve two main functions: network interface identification and location addressing.

Parent Types:

- [ToString](../../core/core_package_api/core_package_interfaces.md#interface-tostring)
- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[IPAddress](#class-ipaddress)>
- [Hashable](../../core/core_package_api/core_package_interfaces.md#interface-hashable)
- [BigEndianOrder](../../binary/binary_package_api/binary_package_interfaces.md#interface-bigendianordert)\<[IPAddress](#class-ipaddress)>

### prop hostName

```cangjie
public prop hostName: ?String
```

Function: Returns the hostname corresponding to the current [IPAddress](net_package_classes.md#class-ipaddress) object, or None if resolution fails (currently unimplemented).

Exceptions:

- [UnsupportedException](../../core/core_package_api/core_package_exceptions.md#class-unsupportedexception) - Thrown if not a valid string.

Type: ?[String](../../core/core_package_api/core_package_structs.md#struct-string)

### prop size

```cangjie
public prop size: Int64
```

Function: Gets the byte length of the IP address object.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

### static func parse(String)

```cangjie
public static func parse(s: String): IPAddress
```

Function: Converts an IP protocol socket string to an [IPAddress](net_package_classes.md#class-ipaddress) object.

Parameters:

- s: [String](../../core/core_package_api/core_package_structs.md#struct-string) - IP protocol socket string.

Returns:

- [IPAddress](net_package_classes.md#class-ipaddress) - [IPAddress](net_package_classes.md#class-ipaddress) object.

Exceptions:

- [IllegalFormatException](../../core/core_package_api/core_package_exceptions.md#class-illegalformatexception) - Thrown if not a valid string.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let v4: IPAddress = IPAddress.parse("192.168.1.2")
    let v6: IPAddress = IPAddress.parse("2001:0250:1006:dff0:4913:2aa5:8075:7c10")
    @Assert(v4.toString(), "192.168.1.2")
    @Assert(v6.toString(), "2001:250:1006:dff0:4913:2aa5:8075:7c10")
}
```

### static func readBigEndian(Array\<Byte>)

```cangjie
public static func readBigEndian(buffer: Array<Byte>): IPAddress
```

Function: Reads an [IPAddress](net_package_classes.md#class-ipaddress) object from a byte array in big-endian order.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - Buffer containing the data to be read.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the buffer is too small to read an [IPAddress](net_package_classes.md#class-ipaddress) value.

Returns:

- [IPAddress](net_package_classes.md#class-ipaddress) - [IPAddress](net_package_classes.md#class-ipaddress) object.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let bufferV4: Array<Byte> = [0xC0, 0xA8, 0x1, 0x2]
    let bufferV6: Array<Byte> = [0x20, 0x01, 0x02, 0x50, 0x10, 0x06, 0xdf, 0xf0, 0x49, 0x13, 0x2a, 0xa5, 0x80, 0x75,
        0x7c, 0x10]
    let v4: IPAddress = IPAddress.readBigEndian(bufferV4)
    let v6: IPAddress = IPAddress.readBigEndian(bufferV6)
    @Assert(v4.toString(), "192.168.1.2")
    @Assert(v6.toString(), "2001:250:1006:dff0:4913:2aa5:8075:7c10")
}
```

### static func resolve(AddressFamily, String)

```cangjie
public static func resolve(family: AddressFamily, domain: String): Array<IPAddress>
```

Function: Resolves a domain name to obtain a list of [IPAddress](net_package_classes.md#class-ipaddress) objects.

> **Note:**
>
> - This API only parses literal IP addresses or resolves DNS names. It does not provide protection against DNS rebinding and does not filter loopback, private, link-local, unspecified, or multicast addresses.
> - When `domain` is a literal IP address that does not match the requested `family` (for example, `family` is INET6 while `domain` is an IPv4 literal), an empty array is returned. No filtering is applied when `family` is UNSPEC.
> - When `domain` comes from an untrusted source, callers should validate the resolved addresses before opening a connection, for example by allowing only `isGlobalUnicast()` addresses, to reduce risks such as SSRF, internal network probing, or access to local services.
> - Only IP literals in standard form are accepted (dotted decimal for IPv4, colon-separated hexadecimal for IPv6). Non-standard numeric spellings that some system resolvers accept (such as the decimal integer `"2130706433"`, octal `"0177.0.0.1"`, or hexadecimal `"0x7f000001"` and `"0x7f.0.0.1"`) are rejected and an empty array is returned; use the standard form instead (for example, `"127.0.0.1"` instead of `"0x7f000001"`).

Parameters:

- family: [AddressFamily](net_package_structs.md#struct-addressfamily) - Address family.
- domain: [String](../../core/core_package_api/core_package_structs.md#struct-string) - Domain name.

Returns:

- [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[IPAddress](net_package_classes.md#class-ipaddress)> - [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[IPAddress](net_package_classes.md#class-ipaddress)> object.

Example:
<!-- run -->

```cangjie
import std.net.*

main() {
    let iplist: Array<IPAddress> = IPAddress.resolve(AddressFamily.UNSPEC, "localhost")
    println(iplist)
}
// may output: [127.0.0.1, ::1]
```

### static func resolve(String)

```cangjie
public static func resolve(domain: String): Array<IPAddress>
```

Function: Resolves a domain name to obtain a list of [IPAddress](net_package_classes.md#class-ipaddress) objects.

> **Note:**
>
> - This API only parses literal IP addresses or resolves DNS names. It does not provide protection against DNS rebinding and does not filter loopback, private, link-local, unspecified, or multicast addresses.
> - When `domain` comes from an untrusted source, callers should validate the resolved addresses before opening a connection, for example by allowing only `isGlobalUnicast()` addresses, to reduce risks such as SSRF, internal network probing, or access to local services.
> - Only IP literals in standard form are accepted (dotted decimal for IPv4, colon-separated hexadecimal for IPv6). Non-standard numeric spellings that some system resolvers accept (such as the decimal integer `"2130706433"`, octal `"0177.0.0.1"`, or hexadecimal `"0x7f000001"` and `"0x7f.0.0.1"`) are rejected and an empty array is returned; use the standard form instead (for example, `"127.0.0.1"` instead of `"0x7f000001"`).

Parameters:

- domain: [String](../../core/core_package_api/core_package_structs.md#struct-string) - Domain name.

Returns:

- [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[IPAddress](net_package_classes.md#class-ipaddress)> - [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[IPAddress](net_package_classes.md#class-ipaddress)> object.

Example:
<!-- run -->

```cangjie
import std.net.*

main() {
    let iplist: Array<IPAddress> = IPAddress.resolve("localhost")
    println(iplist)
}
// may output: [127.0.0.1, ::1]
```

### static func tryParse(String)

```cangjie
public static func tryParse(s: String): ?IPAddress
```

Function: Converts an IP address string to an [IPAddress](net_package_classes.md#class-ipaddress) object, returning `None` if the string is invalid.

Parameters:

- s: [String](../../core/core_package_api/core_package_structs.md#struct-string) - IP address string.

Returns:

- ?[IPAddress](net_package_classes.md#class-ipaddress) - ?[IPAddress](net_package_classes.md#class-ipaddress) object.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let v4: ?IPAddress = IPAddress.tryParse("192.168.1.2")
    let v6: ?IPAddress = IPAddress.tryParse("2001:0250:1006:dff0:4913:2aa5:8075:7c10")
    @Assert(v4.toString(), "Some(192.168.1.2)")
    @Assert(v6.toString(), "Some(2001:250:1006:dff0:4913:2aa5:8075:7c10)")
}
```

### func getAddressBytes()

```cangjie
public func getAddressBytes(): Array<Byte>
```

Function: Returns the raw IP address of this [IPAddress](net_package_classes.md#class-ipaddress) object.

Returns:

- [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> representation of the raw IP address.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let expectV4: Array<Byte> = [0xC0, 0xA8, 0x1, 0x2]
    let expectV6: Array<Byte> = [0x20, 0x01, 0x02, 0x50, 0x10, 0x06, 0xdf, 0xf0, 0x49, 0x13, 0x2a, 0xa5, 0x80, 0x75,
        0x7c, 0x10]
    let v4: IPAddress = IPAddress.parse("192.168.1.2")
    let v6: IPAddress = IPAddress.parse("2001:0250:1006:dff0:4913:2aa5:8075:7c10")
    @Assert(v4.getAddressBytes(), expectV4)
    @Assert(v6.getAddressBytes(), expectV6)
}
```

### func getPrefix(UInt8)

```cangjie
public open func getPrefix(prefixLen: UInt8): IPPrefix
```

Function: Creates a network prefix object from this [IPAddress](net_package_classes.md#class-ipaddress) object based on the specified network prefix length.

Parameters:

- prefixLen: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - Network prefix length.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if prefixLen is out of range.

Returns:

- [IPPrefix](net_package_classes.md#class-ipprefix) - Network prefix object.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let prefix: IPPrefix = IPAddress.parse("192.168.1.2").getPrefix(24)
    @Assert(prefix.toString(), "192.168.1.2/24")
}
```

### func hashCode()

```cangjie
public func hashCode(): Int64
```

Function: Gets the `hashcode` value.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - `hashcode` value.

### func isGlobalUnicast()

```cangjie
public open func isGlobalUnicast(): Bool
```

Function: Determines whether this [IPAddress](net_package_classes.md#class-ipaddress) object is a global unicast address.

> **Note:**
>
> - IPv4-mapped (`::ffff:0:0/96`) and IPv4-compatible (`::/96`) addresses are classified by the same rules as their embedded IPv4 address; for example, `::ffff:127.0.0.1` and `::127.0.0.1` return false.
> - Unique-local addresses `fc00::/7` (RFC 4193) and the reserved non-globally-routable prefixes `2001:db8::/32` (RFC 3849), `100::/64` (RFC 6666), `64:ff9b::/96` (RFC 6052), `2001::/32` (RFC 4380), `2002::/16` (RFC 3056) return false.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if it is a global unicast address, otherwise false.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    // 2000::/3
    @Assert(IPAddress.parse("2001:250:1006:dff0:4913:2aa5:8075:7c10").isGlobalUnicast(), true)
}
```

### func isIPv4()

```cangjie
public func isIPv4(): Bool
```

Function: Determines whether this [IPAddress](net_package_classes.md#class-ipaddress) object is an IPv4 address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if it is an IPv4 address, otherwise false.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    @Assert(IPAddress.parse("192.168.1.2").isIPv4(), true)
}
```

### func isIPv6()

```cangjie
public func isIPv6(): Bool
```

Function: Determines whether this [IPAddress](net_package_classes.md#class-ipaddress) object is an IPv6 address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if it is an IPv6 address, otherwise false.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    @Assert(IPAddress.parse("2001:250:1006:dff0:4913:2aa5:8075:7c10").isIPv6(), true)
}
```

### func isLinkLocal()

```cangjie
public open func isLinkLocal(): Bool
```

Function: Determines whether this [IPAddress](net_package_classes.md#class-ipaddress) object is a link-local address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if it is a link-local address, otherwise false.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    // 169.254.0.0 ~ 169.254.255.255
    @Assert(IPAddress.parse("169.254.0.1").isLinkLocal(), true)
    // fe80::/10
    @Assert(IPAddress.parse("fe80::1").isLinkLocal(), true)
}
```

### func isLoopback()

```cangjie
public open func isLoopback(): Bool
```

Function: Determines whether this [IPAddress](net_package_classes.md#class-ipaddress) object is a loopback address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if it is a loopback address, otherwise false.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    @Assert(IPAddress.parse("127.0.0.1").isLoopback(), true)
    @Assert(IPAddress.parse("::1").isLoopback(), true)
}
```

### func isMulticast()

```cangjie
public open func isMulticast(): Bool
```

Function: Determines whether this [IPAddress](net_package_classes.md#class-ipaddress) object is a multicast address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if it is a multicast address, otherwise false.

### func isPrivate()

```cangjie
public open func isPrivate(): Bool
```

Function: Determines whether this [IPAddress](net_package_classes.md#class-ipaddress) object is a private address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if it is a private address, otherwise false.

### func isUnspecified()

```cangjie
public open func isUnspecified(): Bool
```

Function: Determines whether this [IPAddress](net_package_classes.md#class-ipaddress) object is an "unspecified" IP address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns true if it is an "unspecified" IP address, otherwise false.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    @Assert(IPAddress.parse("0.0.0.0").isUnspecified(), true)
    @Assert(IPAddress.parse("::").isUnspecified(), true)
}
```

### func writeBigEndian(Array\<Byte>)

```cangjie
public open func writeBigEndian(buffer: Array<Byte>): Int64
```

Function: Writes this [IPAddress](net_package_classes.md#class-ipaddress) object to a byte array in big-endian order.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - Buffer for storing the data to be written.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the buffer is too small to write an [IPv4Address](net_package_classes.md#class-ipv4address) or [IPv6Address](net_package_classes.md#class-ipv6address) value.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - Number of bytes written.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let buffer = Array<Byte>(128, repeat: 0)
    let expectV4: Array<Byte> = [0xC0, 0xA8, 0x1, 0x2]
    let expectV6: Array<Byte> = [0x20, 0x01, 0x02, 0x50, 0x10, 0x06, 0xdf, 0xf0, 0x49, 0x13, 0x2a, 0xa5, 0x80, 0x75,
        0x7c, 0x10]
    let v4: IPAddress = IPAddress.parse("192.168.1.2")
    let v6: IPAddress = IPAddress.parse("2001:0250:1006:dff0:4913:2aa5:8075:7c10")
    var len = v4.writeBigEndian(buffer)
    @Assert(buffer[..len] == expectV4, true)
    len = v6.writeBigEndian(buffer)
    @Assert(buffer[..len] == expectV6, true)
}
```

## class IPPrefix

```cangjie
sealed abstract class IPPrefix <: Equatable<IPPrefix> & Hashable & ToString
```

Function: This class represents an IP prefix, which is a contiguous block of IP addresses with boundaries that are powers of two (also known as an "IP subnet").

An IP prefix is specified by two pieces of information:

- Starting IP address (IPv4 or IPv6). This is the first IP address in the prefix.
- Prefix length. This specifies the length of the prefix by indicating the number of bits in the IP address, starting from the most significant bit in network byte order, that remain constant for all addresses in the prefix.

Parent Types:

- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[IPPrefix](#class-ipprefix)>
- [Hashable](../../core/core_package_api/core_package_interfaces.md#interface-hashable)
- [ToString](../../core/core_package_api/core_package_interfaces.md#interface-tostring)

### prop address

```cangjie
public prop address: IPAddress
```

Function: Gets the [IPAddress](net_package_classes.md#class-ipaddress) used to construct the current [IPPrefix](net_package_classes.md#class-ipprefix) object.

Type: [IPAddress](net_package_classes.md#class-ipaddress)

### prop prefixLength

```cangjie
public prop prefixLength: UInt8
```

Function: Gets the prefix length.

Type: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8)

### static func parse(String)

```cangjie
public static func parse(s: String): IPPrefix
```

Function: Converts an IP protocol Socket string into an [IPPrefix](net_package_classes.md#class-ipprefix) object.

Parameters:

- s: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The IP protocol Socket string.

Exceptions:

- [IllegalFormatException](../../core/core_package_api/core_package_exceptions.md#class-illegalformatexception) - Throws an exception if the string is not valid.

Returns:

- [IPPrefix](net_package_classes.md#class-ipprefix) - The [IPPrefix](net_package_classes.md#class-ipprefix) object.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let v4: IPPrefix = IPPrefix.parse("192.168.1.2/24")
    let v6: IPPrefix = IPPrefix.parse("2001:0250:1006:dff0:4913:2aa5:8075:7c10/32")
    @Assert(v4.toString(), "192.168.1.2/24")
    @Assert(v6.toString(), "2001:250:1006:dff0:4913:2aa5:8075:7c10/32")
}
```

### static func tryParse(String)

```cangjie
public static func tryParse(s: String): ?IPPrefix
```

Function: Converts an IP protocol Socket string into an [IPPrefix](net_package_classes.md#class-ipprefix) object. Returns `None` if the string is not valid.

Parameters:

- s: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The IP protocol Socket string.

Returns:

- ?[IPPrefix](net_package_classes.md#class-ipprefix) - The optional [IPPrefix](net_package_classes.md#class-ipprefix) object.

Example:
<!-- run -->
```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let v4: ?IPPrefix = IPPrefix.tryParse("192.168.1.2/24")
    let v6: ?IPPrefix = IPPrefix.tryParse("2001:0250:1006:dff0:4913:2aa5:8075:7c10/32")
    @Assert(v4.toString(), "Some(192.168.1.2/24)")
    @Assert(v6.toString(), "Some(2001:250:1006:dff0:4913:2aa5:8075:7c10/32)")
}
```

### func broadcast()

```cangjie
public open func broadcast(): IPAddress
```

Function: Returns the broadcast address of this [IPPrefix](net_package_classes.md#class-ipprefix).

Returns:

- [IPAddress](net_package_classes.md#class-ipaddress) - The broadcast address of this [IPPrefix](net_package_classes.md#class-ipprefix).

### func contains(IPAddress)

```cangjie
public func contains(rhs: IPAddress): Bool
```

Function: Checks whether this [IPPrefix](net_package_classes.md#class-ipprefix) contains the specified [IPAddress](net_package_classes.md#class-ipaddress).

Parameters:

- rhs: [IPAddress](net_package_classes.md#class-ipaddress) - The specified [IPAddress](net_package_classes.md#class-ipaddress).

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the specified [IPAddress](net_package_classes.md#class-ipaddress) is contained, otherwise `false`.

### func contains(IPPrefix)

```cangjie
public func contains(rhs: IPPrefix): Bool
```

Function: Checks whether this [IPPrefix](net_package_classes.md#class-ipprefix) contains the specified [IPPrefix](net_package_classes.md#class-ipprefix).

Parameters:

- rhs: [IPPrefix](net_package_classes.md#class-ipprefix) - The specified [IPPrefix](net_package_classes.md#class-ipprefix).

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the specified [IPPrefix](net_package_classes.md#class-ipprefix) is contained, otherwise `false`.

### func hostmask()

```cangjie
public open func hostmask(): IPAddress
```

Function: Returns the hostmask address of this [IPPrefix](net_package_classes.md#class-ipprefix).

Returns:

- [IPAddress](net_package_classes.md#class-ipaddress) - The hostmask address of this [IPPrefix](net_package_classes.md#class-ipprefix).

### func masked()

```cangjie
public open func masked(): IPPrefix
```

Function: Returns the masked [IPPrefix](net_package_classes.md#class-ipprefix) based on the prefix length. For example, `192.168.12.34/16` returns `192.168.0.0/16`, and `fc00::1:2:3:4/16` returns `fc00::/16`.

Returns:

- [IPPrefix](net_package_classes.md#class-ipprefix) - The masked [IPPrefix](net_package_classes.md#class-ipprefix) based on the prefix length.

### func netmask()

```cangjie
public open func netmask(): IPAddress
```

Function: Returns the netmask address of this [IPPrefix](net_package_classes.md#class-ipprefix).

Returns:

- [IPAddress](net_package_classes.md#class-ipaddress) - The netmask address of this [IPPrefix](net_package_classes.md#class-ipprefix).

### func network()

```cangjie
public open func network(): IPAddress
```

Function: Returns the network address of this [IPPrefix](net_package_classes.md#class-ipprefix).

Returns:

- [IPAddress](net_package_classes.md#class-ipaddress) - The network address of this [IPPrefix](net_package_classes.md#class-ipprefix).

### func overlaps(IPPrefix)

```cangjie
public func overlaps(rhs: IPPrefix): Bool
```

Function: Checks whether this [IPPrefix](net_package_classes.md#class-ipprefix) overlaps with the specified [IPPrefix](net_package_classes.md#class-ipprefix).

Parameters:

- rhs: [IPPrefix](net_package_classes.md#class-ipprefix) - The specified [IPPrefix](net_package_classes.md#class-ipprefix).

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if there is an overlap, otherwise `false`.

### func toString()

```cangjie
public func toString(): String
```

Function: Returns the string representation of the current [IPPrefix](net_package_classes.md#class-ipprefix).

Returns:

- [String](../../core/core_package_api/core_package_structs.md#struct-string) - The string representation of the current [IPPrefix](net_package_classes.md#class-ipprefix), e.g., `192.168.0.0/16` or `fc00::/16`.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let v4: IPPrefix = IPAddress.parse("192.168.1.2").getPrefix(24)
    let v6: IPPrefix = IPAddress.parse("2001:0250:1006:dff0:4913:2aa5:8075:7c10").getPrefix(32)
    @Assert(v4.toString(), "192.168.1.2/24")
    @Assert(v6.toString(), "2001:250:1006:dff0:4913:2aa5:8075:7c10/32")
}
```

### operator func ==(IPPrefix)

```cangjie
public operator func ==(rhs: IPPrefix): Bool
```

Function: Checks whether two [IPPrefix](net_package_classes.md#class-ipprefix) objects are equal.

Parameters:

- rhs: [IPPrefix](net_package_classes.md#class-ipprefix) - The [IPPrefix](net_package_classes.md#class-ipprefix) object to compare.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the objects are equal, otherwise `false`.

### operator func !=(IPPrefix)

```cangjie
public operator func !=(rhs: IPPrefix): Bool
```

Function: Checks whether two [IPPrefix](net_package_classes.md#class-ipprefix) objects are not equal.

Parameters:

- rhs: [IPPrefix](net_package_classes.md#class-ipprefix) - The [IPPrefix](net_package_classes.md#class-ipprefix) object to compare.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the objects are not equal, otherwise `false`.

## class IPSocketAddress

```cangjie
public class IPSocketAddress <: SocketAddress & Equatable<IPSocketAddress>{
    public init(address: Array<Byte>, port: UInt16)
    public init(address: String, port: UInt16)
    public init(address: IPAddress, port: UInt16)
}
```

Function: This class implements an IP protocol Socket address (IP address + port number). It provides an immutable object used for Socket binding, connection, or as a return value.

Parent Types:

- [SocketAddress](#class-socketaddress)
- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[IPSocketAddress](#class-ipsocketaddress)>

### prop address

```cangjie
public prop address: IPAddress
```

Function: Gets the IP address of the current [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) object.

Type: [IPAddress](net_package_classes.md#class-ipaddress)

### prop family

```cangjie
public prop family: AddressFamily
```

Function: Gets the address family of the current [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) object.

Note: The family is determined by the written form of the address: an IPv4-mapped IPv6 address (for example, `::ffff:192.168.0.1`) is an [IPv6Address](net_package_classes.md#class-ipv6address) and therefore reports INET6 rather than the IPv4 family of its RFC 4291 semantics.

Type: [AddressFamily](net_package_structs.md#struct-addressfamily)

### prop port

```cangjie
public prop port: UInt16
```

Function: Gets the port of the current [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) object.

Type: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16)

### prop size

```cangjie
public prop size: Int64
```

Function: Gets the raw byte length of the current [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) object.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

### init(Array\<Byte>, UInt16)

```cangjie
public init(address: Array<Byte>, port: UInt16)
```

Function: Constructs an [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) from a big-endian [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> representing the IP address and a host-order [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) port.

Parameters:

- address: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The big-endian IP address.
- port: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The host-order port.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception if the address is invalid.

### init(String, UInt16)

```cangjie
public init(address: String, port: UInt16)
```

Function: Constructs an [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) from a string representing the IP address and a host-order [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) port.

Parameters:

- address: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The IP address string.
- port: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The host-order port.

Exceptions:

- [IllegalFormatException](../../core/core_package_api/core_package_exceptions.md#class-illegalformatexception) - Throws an exception if the IP address is invalid.

### init(IPAddress, UInt16)

```cangjie
public init(address: IPAddress, port: UInt16)
```

Function: Constructs an [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) from an [IPAddress](net_package_classes.md#class-ipaddress) object and a host-order [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) port.

Parameters:

- address: [IPAddress](net_package_classes.md#class-ipaddress) - The [IPAddress](net_package_classes.md#class-ipaddress) object.
- port: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The host-order port.

### static func parse(String)

```cangjie
public static func parse(s: String): IPSocketAddress
```

Function: Converts an IP protocol Socket string into an [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) object.

Parameters:

- s: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The IP protocol Socket string.

Returns:

- [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) - The [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) object.

Exceptions:

- [IllegalFormatException](../../core/core_package_api/core_package_exceptions.md#class-illegalformatexception) - The input must be a valid socket address, such as `192.168.0.0:80` or `[fc00::1]:8080`. Otherwise, an exception is thrown.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let v4: IPSocketAddress = IPSocketAddress.parse("192.168.1.2:8080")
    let v6: IPSocketAddress = IPSocketAddress.parse("[2001:0250:1006:dff0:4913:2aa5:8075:7c10]:8080")
    @Assert(v4.address.toString(), "192.168.1.2")
    @Assert(v4.port, 8080u16)
    @Assert(v6.address.toString(), "2001:250:1006:dff0:4913:2aa5:8075:7c10")
    @Assert(v6.port, 8080u16)
    @Assert(v4.toString(), "192.168.1.2:8080")
    @Assert(v6.toString(), "[2001:250:1006:dff0:4913:2aa5:8075:7c10]:8080")
}
```

### static func tryParse(String)

```cangjie
public static func tryParse(s: String): ?IPSocketAddress
```

Function: Converts an IP protocol Socket string into an [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) object. Returns `None` if the string is not valid.

Parameters:

- s: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The IP protocol Socket string.

Returns:

- ?[IPSocketAddress](net_package_classes.md#class-ipsocketaddress) - The optional [IPSocketAddress](net_package_classes.md#class-ipsocketaddress) object.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let v4: ?IPSocketAddress = IPSocketAddress.tryParse("192.168.1.2:8080")
    let v6: ?IPSocketAddress = IPSocketAddress.tryParse("[2001:0250:1006:dff0:4913:2aa5:8075:7c10]:8080")
    @Assert(v4.getOrThrow().toString(), "192.168.1.2:8080")
    @Assert(v6.getOrThrow().toString(), "[2001:250:1006:dff0:4913:2aa5:8075:7c10]:8080")
}
```

## class IPv4Address

```cangjie
public class IPv4Address <: IPAddress & ToString & Equatable<IPv4Address> & LessOrEqual<IPv4Address> {
    public static let broadcast = IPv4Address(0xFF, 0xFF, 0xFF, 0xFF)
    public static let localhost = IPv4Address(0x7F, 0, 0, 0x01)
    public static let unspecified = IPv4Address(0, 0, 0, 0)
    public init(bits: UInt32)
    public init(a: Byte, b: Byte, c: Byte, d: Byte)
}
```

Function: This class represents an Internet Protocol version 4 (IPv4) address. Defined by [RFC 790](https://datatracker.ietf.org/doc/html/rfc790), [RFC 1918](https://datatracker.ietf.org/doc/html/rfc1918), and [RFC 2365](https://datatracker.ietf.org/doc/html/rfc2365).

Parent Types:

- [IPAddress](#class-ipaddress)
- [ToString](../../core/core_package_api/core_package_interfaces.md#interface-tostring)
- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[IPv4Address](#class-ipv4address)>
- [LessOrEqual](../../core/core_package_api/core_package_interfaces.md#interface-lessorequalt)\<[IPv4Address](#class-ipv4address)>

### static let broadcast

```cangjie
public static let broadcast = IPv4Address(0xFF, 0xFF, 0xFF, 0xFF)
```

Function: Returns the broadcast address of [IPv4Address](net_package_classes.md#class-ipv4address): `255.255.255.255`.

Type: [IPv4Address](net_package_classes.md#class-ipv4address)

### static let localhost

```cangjie
public static let localhost = IPv4Address(0x7F, 0, 0, 0x01)
```

Function: Returns the `localhost` address of [IPv4Address](net_package_classes.md#class-ipv4address): `127.0.0.1`.

Type: [IPv4Address](net_package_classes.md#class-ipv4address)

### static let unspecified

```cangjie
public static let unspecified = IPv4Address(0, 0, 0, 0)
```

Function: Returns an unspecified [IPv4Address](net_package_classes.md#class-ipv4address) address: `0.0.0.0`, which corresponds to the constant `INADDR_ANY` in other languages.

Type: [IPv4Address](net_package_classes.md#class-ipv4address)

### init(UInt32)

```cangjie
public init(bits: UInt32)
```

Function: Constructs an [IPv4Address](net_package_classes.md#class-ipv4address) address from a big-endian (network byte order) [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) value.

Parameters:

- bits: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - Big-endian (network byte order) [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) value.

### init(Byte, Byte, Byte, Byte)

```cangjie
public init(a: Byte, b: Byte, c: Byte, d: Byte)
```

Function: Constructs an [IPv4Address](net_package_classes.md#class-ipv4address) address object from four 8-bit bytes, represented textually as `a.b.c.d`.

Parameters:

- a: [Byte](../../core/core_package_api/core_package_types.md#type-byte) - 8-bit byte.
- b: [Byte](../../core/core_package_api/core_package_types.md#type-byte) - 8-bit byte.
- c: [Byte](../../core/core_package_api/core_package_types.md#type-byte) - 8-bit byte.
- d: [Byte](../../core/core_package_api/core_package_types.md#type-byte) - 8-bit byte.

### static func readBigEndian(Array\<Byte>)

```cangjie
public static func readBigEndian(buffer: Array<Byte>): IPv4Address
```

Function: Reads an [IPv4Address](net_package_classes.md#class-ipv4address) object from a byte array in big-endian order.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - Buffer containing the data to be read.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the buffer is too small to read an [IPv4Address](net_package_classes.md#class-ipv4address) value.

> **Note:**
>
> Most implementations of the [BigEndianOrder](../../binary/binary_package_api/binary_package_interfaces.md#interface-bigendianordert) interface (e.g., integer types such as `UInt16` and `UInt32`) throw an [IndexOutOfBoundsException](../../core/core_package_api/core_package_exceptions.md#class-indexoutofboundsexception) when the buffer is too small. Unlike that convention, the [IPv4Address](net_package_classes.md#class-ipv4address) implementation throws an [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception); catch this exception type accordingly.

Returns:

- [IPv4Address](net_package_classes.md#class-ipv4address) - [IPv4Address](net_package_classes.md#class-ipv4address) object.

### func getPrefix(UInt8)

```cangjie
public func getPrefix(prefixLen: UInt8): IPPrefix
```

Function: Creates a network prefix object from this [IPv4Address](net_package_classes.md#class-ipv4address) address based on the specified network prefix length.

Parameters:

- prefixLen: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - Network prefix length, must be >= 0 and <= 32.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if prefixLen is out of range.

Returns:

- [IPPrefix](net_package_classes.md#class-ipprefix) - Network prefix object.

### func isBroadcast()

```cangjie
public func isBroadcast(): Bool
```

Function: Determines whether this [IPv4Address](net_package_classes.md#class-ipv4address) object is a broadcast address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a broadcast address; otherwise, returns `false`.

### func isGlobalUnicast()

```cangjie
public func isGlobalUnicast(): Bool
```

Function: Determines whether this [IPv4Address](net_package_classes.md#class-ipv4address) object is a global unicast address.

> **Note:**
>
> - The `0.0.0.0/8` block ("this network", reserved by RFC 791) is not a global unicast range; for example, `0.0.0.1` returns `false` (`0.0.0.0` also returns `false` as the unspecified address).
> - `100.64.0.0/10` is the carrier-grade NAT shared address space (RFC 6598), which is not globally routable; for example, `100.64.0.1` returns false.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a global unicast address; otherwise, returns `false`.

### func isLinkLocal()

```cangjie
public func isLinkLocal(): Bool
```

Function: Determines whether this [IPv4Address](net_package_classes.md#class-ipv4address) object is a link-local address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a link-local address; otherwise, returns `false`.

### func isLoopback()

```cangjie
public func isLoopback(): Bool
```

Function: Determines whether this [IPv4Address](net_package_classes.md#class-ipv4address) object is a loopback address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a loopback address; otherwise, returns `false`.

### func isMulticast()

```cangjie
public func isMulticast(): Bool
```

Function: Determines whether this [IPv4Address](net_package_classes.md#class-ipv4address) object is a multicast address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a multicast address; otherwise, returns `false`.

## class IPv6Address

```cangjie
public class IPv6Address <: IPAddress & ToString & Equatable<IPv6Address> & LessOrEqual<IPv6Address> {
    public static let localhost = IPv6Address(0u16, 0, 0, 0, 0, 0, 0, 1)
    public static let unspecified = IPv6Address(0u16, 0, 0, 0, 0, 0, 0, 0)
    public init(octets: Array<Byte>, scopeId!: ?UInt32 = None)
    public init(a: UInt16, b: UInt16, c: UInt16, d: UInt16, e: UInt16, f: UInt16, g: UInt16, h: UInt16, scopeId!: ?UInt32 = None)
}
```

Function: This class represents an Internet Protocol version 6 (IPv6) address. Defined by [RFC 4291](https://datatracker.ietf.org/doc/html/rfc4291), [RFC 5952](https://datatracker.ietf.org/doc/html/rfc5952), and [RFC 4007](https://datatracker.ietf.org/doc/html/rfc4007).

Parent Types:

- [IPAddress](#class-ipaddress)
- [ToString](../../core/core_package_api/core_package_interfaces.md#interface-tostring)
- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[IPv6Address](#class-ipv6address)>
- [LessOrEqual](../../core/core_package_api/core_package_interfaces.md#interface-lessorequalt)\<[IPv6Address](#class-ipv6address)>

### static let localhost

```cangjie
public static let localhost = IPv6Address(0u16, 0, 0, 0, 0, 0, 0, 1)
```

Function: Returns the `localhost` address of [IPv6Address](net_package_classes.md#class-ipv6address): `::1`.

Type: [IPv6Address](net_package_classes.md#class-ipv6address)

### static let unspecified

```cangjie
public static let unspecified = IPv6Address(0u16, 0, 0, 0, 0, 0, 0, 0)
```

Function: Returns an unspecified [IPv6Address](net_package_classes.md#class-ipv6address) address: `::`, which corresponds to the constant `INADDR_ANY` in other languages.

Type: [IPv6Address](net_package_classes.md#class-ipv6address)

### prop scopeId

```cangjie
public prop scopeId: ?UInt32
```

Function: Gets the default scope ID.

Type: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<[UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32)>

### init(Array\<Byte>, ?UInt32)

```cangjie
public init(octets: Array<Byte>, scopeId!: ?UInt32 = None)
```

Function: Constructs an [IPv6Address](net_package_classes.md#class-ipv6address) address from a big-endian [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)>.

Parameters:

- octets: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - Big-endian byte array.
- scopeId!: ?[UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - Scope ID.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the length of octets is less than 16.

### init(UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, ?UInt32)

```cangjie
public init(a: UInt16, b: UInt16, c: UInt16, d: UInt16, e: UInt16, f: UInt16, g: UInt16, h: UInt16, scopeId!: ?UInt32 = None)
```

Function: Constructs an [IPv6Address](net_package_classes.md#class-ipv6address) address object from eight 16-bit segments, represented textually as `a:b:c:d:e:f:g:h%scopeId`.

Parameters:

- a: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - 16-bit segment.
- b: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - 16-bit segment.
- c: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - 16-bit segment.
- d: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - 16-bit segment.
- e: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - 16-bit segment.
- f: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - 16-bit segment.
- g: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - 16-bit segment.
- h: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - 16-bit segment.
- scopeId!: ?[UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - Scope ID.

### static func readBigEndian(Array\<Byte>)

```cangjie
public static func readBigEndian(buffer: Array<Byte>): IPv6Address
```

Function: Reads an [IPv6Address](net_package_classes.md#class-ipv6address) object from a byte array in big-endian order.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - Buffer containing the data to be read.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the buffer is too small to read an [IPv6Address](net_package_classes.md#class-ipv6address) value.

Returns:

- [IPv6Address](net_package_classes.md#class-ipv6address) - [IPv6Address](net_package_classes.md#class-ipv6address) object.

### func getPrefix(UInt8)

```cangjie
public func getPrefix(prefixLen: UInt8): IPPrefix
```

Function: Creates a network prefix object from this [IPv6Address](net_package_classes.md#class-ipv6address) address based on the specified network prefix length.

Parameters:

- prefixLen: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - Network prefix length, must be >= 0 and <= 128.

Exceptions:

- [IllegalFormatException](../../core/core_package_api/core_package_exceptions.md#class-illegalformatexception) - Thrown if prefixLen is out of range.

Returns:

- [IPPrefix](net_package_classes.md#class-ipprefix) - Network prefix object.

### func isGlobalUnicast()

```cangjie
public func isGlobalUnicast(): Bool
```

Function: Determines whether this [IPv6Address](net_package_classes.md#class-ipv6address) object is a global unicast address.

> **Note:**
>
> - The zone-id (scope-id) only selects the outgoing interface and does not affect the address classification.
> - IPv4-mapped (`::ffff:0:0/96`) and IPv4-compatible (`::/96`) addresses are classified by the same rules as their embedded IPv4 address; for example, `::ffff:127.0.0.1` and `::127.0.0.1` return false.
> - Unique-local addresses `fc00::/7` (RFC 4193) and the reserved non-globally-routable prefixes `2001:db8::/32` (RFC 3849), `100::/64` (RFC 6666), `64:ff9b::/96` (RFC 6052), `2001::/32` (RFC 4380), `2002::/16` (RFC 3056), `fec0::/10` (RFC 3879), `2001:2::/48` (RFC 5180), `2001:10::/28`, `2001:20::/28` (RFC 4843/5045), `3fff::/20` (RFC 9637) return false.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a global unicast address; otherwise, returns `false`.

### func isIPv4Mapped()

```cangjie
public func isIPv4Mapped(): Bool
```

Function: Determines whether this [IPv6Address](net_package_classes.md#class-ipv6address) object is an IPv4-mapped address.

Note: This check is about the written form only. The socket APIs in this package do not treat an IPv4-mapped address as its IPv4 equivalent: such an address belongs to the INET6 family, and using it in socket construction, connect or bind may either fail the same-family validation or produce platform-dependent results. To communicate over IPv4, convert it to the equivalent [IPv4Address](net_package_classes.md#class-ipv4address) first.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is an IPv4-mapped address; otherwise, returns `false`.

### func isLinkLocal()

```cangjie
public func isLinkLocal(): Bool
```

Function: Determines whether this [IPv6Address](net_package_classes.md#class-ipv6address) object is a link-local address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a link-local address; otherwise, returns `false`.

### func isLoopback()

```cangjie
public func isLoopback(): Bool
```

Function: Determines whether this [IPv6Address](net_package_classes.md#class-ipv6address) object is a loopback address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a loopback address; otherwise, returns `false`.

### func isMulticast()

```cangjie
public func isMulticast(): Bool
```

Function: Determines whether this [IPv6Address](net_package_classes.md#class-ipv6address) object is a multicast address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a multicast address; otherwise, returns `false`.

### func isPrivate()

```cangjie
public func isPrivate(): Bool
```

Function: Determines whether this [IPv6Address](net_package_classes.md#class-ipv6address) object is a private address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a private address; otherwise, returns `false`.

### func isTeredo()

```cangjie
public func isTeredo(): Bool
```

Function: Determines whether this [IPv6Address](net_package_classes.md#class-ipv6address) object is a `Teredo` address. The `Teredo` prefix is `2001::/32`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is a `Teredo` address; otherwise, returns `false`.

### func isUnspecified()

```cangjie
public func isUnspecified(): Bool
```

Function: Determines whether this [IPv6Address](net_package_classes.md#class-ipv6address) object is an "unspecified" IP address.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if it is an "unspecified" IP address; otherwise, returns `false`.

### func scope(?UInt32)

```cangjie
public func scope(scopeId: ?UInt32): IPv6Address
```

Function: Converts this [IPv6Address](net_package_classes.md#class-ipv6address) object to a new [IPv6Address](net_package_classes.md#class-ipv6address) object with the address value of this object and the specified scope ID. If the specified scope ID is `None`, the existing scope ID is removed.

Parameters:

- scopeId: ?[UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - Scope ID.

Returns:

- [IPv6Address](net_package_classes.md#class-ipv6address) - The converted [IPv6Address](net_package_classes.md#class-ipv6address) object.

### func toIPv4()

```cangjie
public func toIPv4(): ?IPv4Address
```

Function: Converts this [IPv6Address](net_package_classes.md#class-ipv6address) address to an IPv4-compatible [IPv4Address](net_package_classes.md#class-ipv4address) address. For example, `::a.b.c.d` and `::ffff:a.b.c.d` are converted to `a.b.c.d`; `::1` is converted to `0.0.0.1`. All addresses that do not start with all zeros or `::ffff` return `None`.

> **Note:**
>
> - This method accepts both the IPv4-compatible form (`::a.b.c.d`) and the IPv4-mapped form (`::ffff:a.b.c.d`). The IPv4-compatible form has been deprecated by RFC 4291; avoid constructing or relying on addresses of that form. To strictly match IPv4-mapped addresses (`::ffff:a.b.c.d`), use [toIPv4Mapped](net_package_classes.md#func-toipv4mapped).
> - This method converts only the 128 address bits and ignores `scopeId` (zone-id); scoped addresses such as `::1%1` are converted by the same rules.
> - The `0.0.0.1` returned for `::1` is only the low 32 bits of the address. It does not represent the IPv4 loopback address and is not `127.0.0.1`. This method does not classify addresses; do not use its return value for ACL or denylist comparisons (for example, comparing against `127.0.0.1`). To classify an address, call `isLoopback()`, `isUnspecified()`, or `isGlobalUnicast()` on the original [IPv6Address](net_package_classes.md#class-ipv6address). For strict IPv4-mapped semantics, use [toIPv4Mapped](net_package_classes.md#func-toipv4mapped).

Returns:

- ?[IPv4Address](net_package_classes.md#class-ipv4address) - ?[IPv4Address](net_package_classes.md#class-ipv4address) value.

### func toIPv4Mapped()

```cangjie
public func toIPv4Mapped(): ?IPv4Address
```

Function: Converts this [IPv6Address](net_package_classes.md#class-ipv6address) address to an IPv4-mapped [IPv4Address](net_package_classes.md#class-ipv4address) address. For example, `::ffff:a.b.c.d` is converted to `a.b.c.d`. All addresses that do not start with `::ffff` return `None`.

Returns:

- ?[IPv4Address](net_package_classes.md#class-ipv4address) - ?[IPv4Address](net_package_classes.md#class-ipv4address) value.

### func toString()

```cangjie
public func toString(): String
```

Function: Returns the string representation of the current [IPv6Address](net_package_classes.md#class-ipv6address).

Returns:

- [String](../../core/core_package_api/core_package_structs.md#struct-string) - The string representation of the current [IPv6Address](net_package_classes.md#class-ipv6address), for example, `2001:db8:1:2:ffff:ffff:ffff:ffff`.

### func writeBigEndian(Array\<Byte>)

```cangjie
public func writeBigEndian(buffer: Array<Byte>): Int64
```

Function: Writes this [IPv6Address](net_package_classes.md#class-ipv6address) object to a byte array in big-endian order.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - Buffer for storing the data to be written.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the buffer is too small to write an [IPv6Address](net_package_classes.md#class-ipv6address) value.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - Number of bytes written.

## class RawSocket

```cangjie
public class RawSocket {
    public init(domain: SocketDomain, `type`: SocketType, protocol: ProtocolType)
}
```

Function: [RawSocket](net_package_classes.md#class-rawsocket) provides basic socket functionality.

It allows access to sockets with specific combinations of communication domain, type, and protocol. The Socket package already supports common network protocols such as TCP and UDP, hence this type is suitable for other network programming requirements.

The socket must be explicitly closed via `close`. If it is not explicitly closed, the underlying socket resources are not guaranteed to be released immediately after the instance is garbage collected, which may cause resource leaks.

> **Note:**
>
> - Currently verified functionalities of [RawSocket](net_package_classes.md#class-rawsocket) include TCP, UDP, UDS, and ICMP protocol sockets. Other types may encounter unexpected issues.
> - Additionally, due to the open nature of the interface, using a combination of `connect` followed by `listen` may lead to unexpected problems in certain scenarios. Developers are advised to follow normal calling logic to avoid issues.

### prop localAddr <sup>(deprecated)</sup>

```cangjie
public prop localAddr: RawAddress
```

Function: Retrieves the local address of the current [RawSocket](net_package_classes.md#class-rawsocket) instance.

> **Note:**
>
> This property will be deprecated in future versions. Use [localAddress](#prop-localaddress) instead.

Type: [RawAddress](net_package_structs.md#struct-rawaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or the local address cannot be retrieved.

### prop localAddress

```cangjie
public prop localAddress: RawAddress
```

Function: Retrieves the local address of the current [RawSocket](net_package_classes.md#class-rawsocket) instance.

Type: [RawAddress](net_package_structs.md#struct-rawaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or the local address cannot be retrieved.

### prop readTimeout

```cangjie
public mut prop readTimeout: ?Duration
```

Function: Gets or sets the read timeout duration for the current [RawSocket](net_package_classes.md#class-rawsocket) instance.

> **Note:**
>
> The timeout duration is the overall time budget of a single read operation: when data is not ready, the read operation waits in multiple attempts, and the total duration does not exceed the timeout duration. After [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, close the current connection and reconnect instead of continuing to read on the same connection. `None` means waiting indefinitely.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the read timeout duration is set to a negative value.

### prop remoteAddr <sup>(deprecated)</sup>

```cangjie
public prop remoteAddr: RawAddress
```

Function: Retrieves the peer address of the current [RawSocket](net_package_classes.md#class-rawsocket) instance.

> **Note:**
>
> This property will be deprecated in future versions. Use [remoteAddress](#prop-remoteaddress) instead.

Type: [RawAddress](net_package_structs.md#struct-rawaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or the peer address cannot be retrieved.

### prop remoteAddress

```cangjie
public prop remoteAddress: RawAddress
```

Function: Retrieves the peer address of the current [RawSocket](net_package_classes.md#class-rawsocket) instance.

Type: [RawAddress](net_package_structs.md#struct-rawaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or the peer address cannot be retrieved.

### prop writeTimeout

```cangjie
public mut prop writeTimeout: ?Duration
```

Function: Gets or sets the write timeout duration for the current [RawSocket](net_package_classes.md#class-rawsocket) instance.

> **Note:**
>
> The timeout duration is the overall time budget of a single write operation: when the write operation waits for the peer to become ready multiple times, each wait only uses the remaining time, and the total waiting duration does not exceed the timeout duration. If every attempt makes non-blocking progress without waiting, the operation is not bounded by this timeout duration, and its actual total duration depends on the data size and the peer's receive rate; on Windows, `send` uses a buffered write path, and even if every write makes progress without waiting, the operation is aborted and a timeout exception is thrown once the total duration reaches this timeout duration. When [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, partial data may have been sent; close the current connection and reconnect instead of continuing to write on the same connection. Setting the timeout to `Duration.Zero` means a zero timeout: no waiting is performed, each iteration performs one non-blocking send attempt, the next attempt continues as long as progress is made, and [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown when no progress can be made; in this case, the total send duration is not bounded by the timeout duration. `None` means waiting indefinitely.
>
> On Windows, sendTo does not honor this timeout for now.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the write timeout duration is set to a negative value.

### init(SocketDomain, SocketType, ProtocolType)

```cangjie
public init(domain: SocketDomain, `type`: SocketType, protocol: ProtocolType)
```

Function: Creates a socket with a specific combination of communication domain, type, and protocol.

Parameters:

- domain: [SocketDomain](net_package_structs.md#struct-socketdomain) - The communication domain.
- \`type`: [SocketType](net_package_structs.md#struct-sockettype) - The socket type.
- protocol: [ProtocolType](net_package_structs.md#struct-protocoltype) - The protocol type.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the combination of domain, type, and protocol cannot create a socket.

### func accept(?Duration)

```cangjie
public func accept(timeout!: ?Duration = None): RawSocket
```

Function: Accepts the first connection request in the pending connection queue of the current listening [RawSocket](net_package_classes.md#class-rawsocket) instance and returns a new [RawSocket](net_package_classes.md#class-rawsocket) for communication.

Parameters:

- timeout!: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The maximum time to wait for a connection request. The default value `None` means wait indefinitely.

Returns:

- [RawSocket](net_package_classes.md#class-rawsocket) - A new [RawSocket](net_package_classes.md#class-rawsocket) instance for communication.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or the acceptance fails.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the waiting time exceeds the timeout.

### func bind(RawAddress)

```cangjie
public func bind(addr: RawAddress): Unit
```

Function: Binds the current [RawSocket](net_package_classes.md#class-rawsocket) instance to the specified socket address.

Parameters:

- addr: [RawAddress](net_package_structs.md#struct-rawaddress) - The socket address.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or the binding fails.

### func close()

```cangjie
public func close(): Unit
```

Function: Closes the current [RawSocket](net_package_classes.md#class-rawsocket) instance.

### func connect(RawAddress, ?Duration)

```cangjie
public func connect(addr: RawAddress, timeout!: ?Duration = None): Unit
```

Function: Sends a connection request to the target address.

Parameters:

- addr: [RawAddress](net_package_structs.md#struct-rawaddress) - The target address for the connection request.
- timeout!: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The maximum time to wait for the connection to be accepted. The default value `None` means wait indefinitely.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or the connection fails.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the waiting time exceeds the timeout.

### func getSocketOption(Int32, Int32, CPointer\<Byte>, CPointer\<Int32>)

```cangjie
public unsafe func getSocketOption(level: Int32, option: Int32, value: CPointer<Byte>, len: CPointer<Int32>): Unit
```

Function: Retrieves the value of a socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The socket option level.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The socket option name.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The socket option value.
- len: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Int32](../../core/core_package_api/core_package_intrinsics.md#int32)> - The length of the socket option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or retrieving the socket option fails.

### func listen(Int32)

```cangjie
public func listen(backlog: Int32): Unit
```

Function: Listens on the address bound to the current [RawSocket](net_package_classes.md#class-rawsocket) instance.

Parameters:

- backlog: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The maximum length of the pending connection queue.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or listening fails.

### func receive(Array\<Byte>, Int32)

```cangjie
public func receive(buffer: Array<Byte>, flags: Int32): Int64
```

Function: Receives data sent from the connected peer.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The array to store received data.
- flags: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Flags specifying function behavior.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The length of the data.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or data reception fails.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the read timeout is exceeded.

### func receiveFrom(Array\<Byte>, Int32)

```cangjie
public func receiveFrom(buffer: Array<Byte>, flags: Int32): (RawAddress, Int64)
```

Function: Receives data from another [RawSocket](net_package_classes.md#class-rawsocket) instance.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The array to store received data.
- flags: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Flags specifying function behavior.

Returns:

- ([RawAddress](net_package_structs.md#struct-rawaddress), [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)) - The source address of the data and its length.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or data reception fails.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the read timeout is exceeded.

### func send(Array\<Byte>, Int32)

```cangjie
public func send(buffer: Array<Byte>, flags: Int32): Unit
```

Function: Sends data to the connected peer.

> **Note:**
>
> If the [RawSocket](net_package_classes.md#class-rawsocket) is of type `DATAGRAM`, the data packet size must not exceed 65507 bytes. A single send larger than this limit has undefined behavior: it may fail, or it may be split into multiple packets. Avoid such sends.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The data to send.
- flags: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Flags specifying function behavior.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or data transmission fails.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the write timeout is exceeded.

### func sendTo(RawAddress, Array\<Byte>, Int32)

```cangjie
public func sendTo(addr: RawAddress, buffer: Array<Byte>, flags: Int32): Unit
```

Function: Sends data to the target address. If the [RawSocket](net_package_classes.md#class-rawsocket) is of type `DATAGRAM`, the data packet size must not exceed 65507 bytes.

> **Note:**
>
> A single send larger than 65507 bytes has undefined behavior: it may fail, or it may be split into multiple packets. Avoid such sends.

Parameters:

- addr: [RawAddress](net_package_structs.md#struct-rawaddress) - The target address for sending data.
- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The data to send.
- flags: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Flags specifying function behavior.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed, data transmission fails, or `sendTo` is called after `connect` on macOS.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the write timeout is exceeded.

### func setSocketOption(Int32, Int32, CPointer\<Byte>, Int32)

```cangjie
public unsafe func setSocketOption(level: Int32, option: Int32, value: CPointer<Byte>, len: Int32): Unit
```

Function: Sets a socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The socket option level.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The socket option name.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The socket option value.
- len: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The length of the socket option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the current [RawSocket](net_package_classes.md#class-rawsocket) instance is already closed or setting the socket option fails.

## class SocketAddress

```cangjie
sealed abstract class SocketAddress <: ToString & Equatable<SocketAddress> & Hashable
```

Function: This class represents a protocol-independent Socket address. It provides an immutable object used for socket binding, connection, or as a return value.

Parent Types:

- [ToString](../../core/core_package_api/core_package_interfaces.md#interface-tostring)
- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[SocketAddress](#class-socketaddress)>
- [Hashable](../../core/core_package_api/core_package_interfaces.md#interface-hashable)

### prop size

```cangjie
public prop size: Int64
```

Function: The raw byte length of the current [SocketAddress](net_package_classes.md#class-socketaddress) object.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

### prop family

```cangjie
public prop family: AddressFamily
```

Function: The address family of the current [SocketAddress](net_package_classes.md#class-socketaddress) object.

Type: [AddressFamily](net_package_structs.md#struct-addressfamily)

### func getAddressBytes()

```cangjie
public func getAddressBytes(): Array<Byte>
```

Function: Returns the raw IP address of this [SocketAddress](net_package_classes.md#class-socketaddress) object.

Returns:

- [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - An [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> representation of the raw IP address.

### operator func ==(SocketAddress)

```cangjie
public operator func ==(rhs: SocketAddress): Bool
```

Function: Determines whether two [SocketAddress](net_package_classes.md#class-socketaddress) objects are equal.

Parameters:

- rhs: [SocketAddress](net_package_classes.md#class-socketaddress) - The [SocketAddress](net_package_classes.md#class-socketaddress) object to compare.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the two [SocketAddress](net_package_classes.md#class-socketaddress)

## class TcpServerSocket

```cangjie
public class TcpServerSocket <: ServerSocket {
    public init(bindAt!: SocketAddress)
    public init(bindAt!: UInt16)
}
```

Function: A server-side socket for listening to TCP connections.

After socket creation, properties can be configured through attributes and the `setSocketOptionXX` interface.
To start listening, call `bind()` to bind the socket to a local port. The `accept()` interface will accept TCP connections, blocking until a connection is established. If there are already connections in the queue, it may return immediately.
The socket must be explicitly closed via `close`. If it is not explicitly closed, the underlying socket resources are not guaranteed to be released immediately after the instance is garbage collected, which may cause resource leaks.

Parent Types:

- [ServerSocket](net_package_interfaces.md#interface-serversocket)

### prop backlogSize

```cangjie
public mut prop backlogSize: Int64
```

Function: Sets and reads the `backlog` size.

Can only be called before invoking `bind`, otherwise an exception will be thrown.
Whether the variable takes effect depends on system behavior.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when called after `bind`.

### prop bindToDevice

```cangjie
public mut prop bindToDevice: ?String
```

Function: Sets and reads the bound network interface.

This option is a hint to the operating system; whether it takes effect depends on platform support. Windows does not support this option: the set value is only stored and never applied to the underlying socket.

> **Note:**
>
> On platforms that support `SO_BINDTODEVICE` (such as Linux), an empty string means removing the device binding per kernel semantics: the socket is not bound to any network interface and no exception is thrown. Device names are interpreted with C-string semantics and are truncated at the first `\0`, so the binding applies to the truncated name. Do not pass an empty string or a name containing `\0`; the application should validate that the device name is non-empty and contains no `\0`.

Type: ?[String](../../core/core_package_api/core_package_structs.md#struct-string)

### prop localAddress

```cangjie
public override prop localAddress: SocketAddress
```

Function: Reads the local address to which the `Socket` will be or has been bound.

Type: [SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` has been closed.

### prop receiveBufferSize

```cangjie
public mut prop receiveBufferSize: Int64
```

Function: Sets and reads the `SO_RCVBUF` attribute.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is closed.

### prop reuseAddress

```cangjie
public mut prop reuseAddress: Bool
```

Function: Sets and reads the `SO_REUSEADDR` attribute, default is `true`.

The behavior after the attribute takes effect depends on the system. Before use, refer to the system documentation for `SO_REUSEADDR/SOCK_REUSEADDR`.

Type: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool)

### prop reusePort

```cangjie
public mut prop reusePort: Bool
```

Function: Sets and reads the `SO_REUSEPORT` attribute.

It is recommended to configure this option only before binding. Modifying it after bind usually does not throw and only updates the option state, without changing the port-reuse behaviour already applied to the bound socket. On Windows, `SO_REUSEADDR` can be used instead; this attribute is not supported, and an exception will be thrown.
The default and post-configuration behavior depends on the system. Before use, refer to the system documentation for `SO_REUSEPORT`.
Enabling both `SO_REUSEADDR` and `SO_REUSEPORT` may cause unpredictable system errors. Users should configure values carefully.

Type: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown on Windows as this type is not supported.

### prop sendBufferSize

```cangjie
public mut prop sendBufferSize: Int64
```

Function: Sets and reads the `SO_SNDBUF` attribute.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is closed.

### init(SocketAddress)

```cangjie
public init(bindAt!: SocketAddress)
```

Function: Creates a [TcpServerSocket](net_package_classes.md#class-tcpserversocket) instance, not yet bound, so clients cannot connect.

Parameters:

- bindAt!: [SocketAddress](net_package_classes.md#class-socketaddress) - Specifies the local binding address. A port number of 0 means binding to a random available local address.

### init(UInt16)

```cangjie
public init(bindAt!: UInt16)
```

Function: Creates a [TcpServerSocket](net_package_classes.md#class-tcpserversocket) instance, not yet bound, so clients cannot connect.

Parameters:

- bindAt!: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - Specifies the local binding port. 0 means binding to a random available local port.

### func accept()

```cangjie
public override func accept(): TcpSocket
```

Function: Listens for or accepts client connections. Blocks until a connection is established.

> **Note:**
>
- Read-type operations on the same instance (`read`, `receiveFrom`, `accept`) share a single read session and only one of them may be in progress at a time: until the previous read-type operation finishes, a second concurrent call is rejected immediately with an [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception).

Returns:

- [TcpSocket](net_package_classes.md#class-tcpsocket) - The client socket.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when listening fails due to system reasons.
- [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception) - Thrown when another read-session operation (such as another `accept`) is already in progress on the same instance.

### func accept(?Duration)

```cangjie
public override func accept(timeout!: ?Duration): TcpSocket
```

Function: Listens for or accepts client connections.

> **Note:**
>
- Read-type operations on the same instance (`read`, `receiveFrom`, `accept`) share a single read session and only one of them may be in progress at a time: until the previous read-type operation finishes, a second concurrent call is rejected immediately with an [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception).

Parameters:

- timeout!: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - Timeout duration.

Returns:

- [TcpSocket](net_package_classes.md#class-tcpsocket) - The client socket.

Exceptions:

- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the connection times out.
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when listening fails due to system reasons.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the timeout duration is less than 0.
- [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception) - Thrown when another read-session operation (such as another `accept`) is already in progress on the same instance.

### func bind()

```cangjie
public override func bind(): Unit
```

Function: If binding to a local port fails, the socket must be `close`d. Retrying is not supported.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when binding fails due to system reasons.

### func close()

```cangjie
public override func close(): Unit
```

Function: Closes the socket. This interface can be called multiple times.

### func getSocketOption(Int32, Int32, CPointer\<Unit>, CPointer\<UIntNative>)

```cangjie
public func getSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: CPointer<UIntNative>
): Unit
```

Function: Gets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - Option value.
- valueLength: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative)> - Option value length.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails.

### func getSocketOptionBool(Int32, Int32)

```cangjie
public func getSocketOptionBool(
    level: Int32,
    option: Int32
): Bool
```

Function: Gets the specified socket option. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false`, non-`0 => true`.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The specified socket option. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false`, non-`0 => true`.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails or the option size exceeds the threshold of [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative).

### func getSocketOptionIntNative(Int32, Int32)

```cangjie
public func getSocketOptionIntNative(
    level: Int32,
    option: Int32
): IntNative
```

Function: Gets the specified socket option.

> **Note:**
>
> - When the legal value of a socket option is `-1` (for example, the default value of `SO_PEEK_OFF` at the `SOL_SOCKET` level on Linux, or the default value of `IPV6_UNICAST_HOPS` at the `IPPROTO_IPV6` level on macOS), this API cannot distinguish it from a call failure and throws an exception, with a stale error code carried in the exception message. To query such options, use the `getSocketOption(Int32, Int32, CPointer<Unit>, CPointer<UIntNative>)` API instead.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.

Returns:

- [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - The retrieved socket option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails or the option size exceeds the threshold of [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative).

### func isClosed()

```cangjie
public override func isClosed(): Bool
```

Function: Checks if the socket is closed.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if closed, otherwise `false`.

### func setSocketOption(Int32, Int32, CPointer\<Unit>, UIntNative)

```cangjie
public func setSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: UIntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - Option value.
- valueLength: [UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative) - Option value length.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func setSocketOptionBool(Int32, Int32, Bool)

```cangjie
public func setSocketOptionBool(
    level: Int32,
    option: Int32,
    value: Bool
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.
- value: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func setSocketOptionIntNative(Int32, Int32, IntNative)

```cangjie
public func setSocketOptionIntNative(
    level: Int32,
    option: Int32,
    value: IntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.
- value: [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - Option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func toString()

```cangjie
public override func toString(): String
```

Function: Returns the status information of the current [TcpServerSocket](net_package_classes.md#class-tcpserversocket).

Returns:

- [String](../../core/core_package_api/core_package_structs.md#struct-string) - A string containing the status information of the current [TcpServerSocket](net_package_classes.md#class-tcpserversocket).

## class TcpSocket

```cangjie
public class TcpSocket <: StreamingSocket & Equatable<TcpSocket> & Hashable {
    public init(address: String, port: UInt16)
    public init(address: SocketAddress)
    public init(address: SocketAddress, localAddress!: ?SocketAddress)
}
```

Function: A client for requesting TCP connections.

After the instance is created, the `connect` function can be used to establish a connection, and `close` must be explicitly called when finished. If `close` is not explicitly called, the underlying socket resources are not guaranteed to be released immediately after the instance is garbage collected, which may cause resource leaks.
This type inherits from [StreamingSocket](net_package_interfaces.md#interface-streamingsocket). Refer to the [StreamingSocket](net_package_interfaces.md#interface-streamingsocket) section for more information.

Parent Types:

- [StreamingSocket](net_package_interfaces.md#interface-streamingsocket)
- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[TcpSocket](#class-tcpsocket)>
- [Hashable](../../core/core_package_api/core_package_interfaces.md#interface-hashable)

### prop bindToDevice

```cangjie
public mut prop bindToDevice: ?String
```

Function: Sets and reads the bound network interface.

This option is a hint to the operating system; whether it takes effect depends on platform support. Windows does not support this option: the set value is only stored and never applied to the underlying socket.

> **Note:**
>
> On platforms that support `SO_BINDTODEVICE` (such as Linux), an empty string means removing the device binding per kernel semantics: the socket is not bound to any network interface and no exception is thrown. Device names are interpreted with C-string semantics and are truncated at the first `\0`, so the binding applies to the truncated name. Do not pass an empty string or a name containing `\0`; the application should validate that the device name is non-empty and contains no `\0`.

Type: ?[String](../../core/core_package_api/core_package_structs.md#struct-string)

### prop keepAlive

```cangjie
public mut prop keepAlive: ?SocketKeepAliveConfig
```

Function: Sets and reads the keep-alive attribute. `None` means keep-alive is disabled.

If not set by the user, the system default configuration will be used. Setting this configuration may be delayed or ignored by the system, depending on system capabilities.

> **Note:**
>
> - The getter of this property returns the configuration value previously set by the user, which does not necessarily reflect the keep-alive parameters actually in effect in the operating system.
> - The keep-alive parameters actually in effect in the operating system can be queried via `getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPIDLE / TCP_KEEPINTVL / TCP_KEEPCNT)`, and the support for each option varies by platform.

Type: ?[SocketKeepAliveConfig](net_package_structs.md#struct-socketkeepaliveconfig)

### prop linger

```cangjie
public mut prop linger: ?Duration
```

Function: Sets and reads the `SO_LINGER` attribute. The default value is system-dependent, and `None` indicates this option is disabled.

> **Note:**
>
> - If `SO_LINGER` is set to `Some(v)`, when the socket closes, if there are pending byte streams, we will wait for `v` duration before closing the connection. If the timeout is exceeded and the byte stream has not been sent, the connection will be abnormally terminated (closed via RST packet).
> - If `SO_LINGER` is set to `Some(Duration.Zero)`, the connection will be aborted immediately (closed via RST packet) when the socket closes.
> - The granularity of the linger duration is one second: positive values below one second are applied as one second.
> - If `SO_LINGER` is set to `None`, when the socket closes, the connection will be immediately closed. If there are pending characters to send, the connection will be closed using FIN-ACK. If there are remaining characters to send, the connection will be closed using RST.
> - On macOS/iOS, due to kernel limitations (`SO_LINGER` is counted in ticks and stored as a 16-bit signed integer), the effective wait duration is approximately 1/100 of the set value, and values greater than or equal to 32768 seconds wrap around and cause abnormal behavior. Do not rely on the precise behavior of this option on macOS/iOS; to ensure pending data is sent, explicitly flush before closing the connection (for example, call shutdown(Write) and wait) and then close it.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the timeout duration is less than 0.

### prop localAddress

```cangjie
public override prop localAddress: SocketAddress
```

Function: Reads the local address to which the `Socket` is or will be bound.

Type: [SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed or no local address is available (local address is not configured and the socket is not connected).

### prop noDelay

```cangjie
public mut prop noDelay: Bool
```

Function: Sets and reads the `TCP_NODELAY` attribute, defaulting to `true`.

This option disables the Nagle algorithm, forwarding all written bytes without delay. When set to `false`, the Nagle algorithm introduces a delay before sending packets.

Type: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool)

### prop quickAcknowledge

```cangjie
public mut prop quickAcknowledge: Bool
```

Function: Sets and reads the `TCP_QUICKACK` attribute. The value is maintained by the operating system, and its default is platform-dependent (typically `true` for newly created connections on Linux). The flag is not persistent and may be toggled by the kernel's quickack mode.

This option is similar to `noDelay` but only affects TCP ACK and the first response. Not supported on Windows and macOS systems. Reading or setting this property on unsupported platforms throws [SocketException](net_package_exceptions.md#class-socketexception).

Type: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool)

### prop readTimeout

```cangjie
public override mut prop readTimeout: ?Duration
```

Function: Sets and reads the read operation timeout duration.

If the set duration is too small, it will be set to the minimum clock cycle value; if too large, it will be set to the maximum timeout duration (2<sup>63</sup>-1 nanoseconds). The default value is `None`.

> **Note:**
>
> The timeout duration is the overall time budget of a single read operation: when data is not ready, the read operation waits in multiple attempts, and the total duration does not exceed the timeout duration. After [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, close the current connection and reconnect instead of continuing to read on the same connection. `None` means waiting indefinitely.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the timeout duration is less than 0.

### prop receiveBufferSize

```cangjie
public mut prop receiveBufferSize: Int64
```

Function: Sets and reads the `SO_RCVBUF` attribute, providing a way to specify the receive buffer size. The effectiveness of this option depends on the system.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed.

### prop remoteAddress

```cangjie
public override prop remoteAddress: SocketAddress
```

Function: Reads the remote address to which the `Socket` is or will be connected.

Type: [SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed.

### prop sendBufferSize

```cangjie
public mut prop sendBufferSize: Int64
```

Function: Sets and reads the `SO_SNDBUF` attribute, providing a way to specify the send buffer size. The effectiveness of this option depends on the system.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed.

### prop writeTimeout

```cangjie
public override mut prop writeTimeout: ?Duration
```

Function: Sets and reads the write operation timeout duration.

If the set duration is too small, it will be set to the minimum clock cycle value; if too large, it will be set to the maximum timeout duration (2<sup>63</sup>-1 nanoseconds). The default value is `None`.

> **Note:**
>
> The timeout duration is the overall time budget of a single write operation: when the write operation waits for the peer to become ready multiple times, each wait only uses the remaining time, and the total waiting duration does not exceed the timeout duration. If every attempt makes non-blocking progress without waiting, the operation is not bounded by this timeout duration, and its actual total duration depends on the data size and the peer's receive rate; on Windows, the write path uses a buffered write implementation, and even if every write makes progress without waiting, the operation is aborted and a timeout exception is thrown once the total duration reaches this timeout duration. When [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, partial data may have been sent; close the current connection and reconnect instead of continuing to write on the same connection. Setting the timeout to `Duration.Zero` means a zero timeout: no waiting is performed, each iteration performs one non-blocking send attempt, the next attempt continues as long as progress is made, and [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown when no progress can be made; in this case, the total send duration is not bounded by the timeout duration. `None` means waiting indefinitely.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the timeout duration is less than 0.

### init(SocketAddress)

```cangjie
public init(address: SocketAddress)
```

Function: Creates an unconnected socket.

Parameters:

- address: [SocketAddress](net_package_classes.md#class-socketaddress) - The address to which the socket will connect.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `address` parameter is invalid or the address is a zero address on Windows.

### init(SocketAddress, ?SocketAddress)

```cangjie
public init(address: SocketAddress, localAddress!: ?SocketAddress)
```

Function: Creates an unconnected socket and binds it to the specified local address. If the local address is `None`, a random address will be selected for binding.

This interface defaults `SO_REUSEADDR` to `true` when `localAddress` is not `None`, otherwise it may cause an "address already in use" error. To change this configuration, call `setSocketOptionBool([SocketOptions](net_package_structs.md#struct-socketoptions).SOL_SOCKET, [SocketOptions](net_package_structs.md#struct-socketoptions).SO_REUSEADDR, false)`. Additionally, both local and remote addresses must be IPv4.

Parameters:

- address: [SocketAddress](net_package_classes.md#class-socketaddress) - The address to which the socket will connect.
- localAddress!: ?[SocketAddress](net_package_classes.md#class-socketaddress) - The local address to bind.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `address` parameter is invalid or the address is a zero address on Windows.

### init(String, UInt16)

```cangjie
public init(address: String, port: UInt16)
```

Function: Creates an unconnected socket.

Parameters:

- address: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The address to which the socket will connect. Supports IPv4 and IPv6 address literals (write IPv6 addresses directly, such as `::1`, without enclosing them in square brackets), and host names; when a host name is provided, only the first resolved address is kept at construction time.
- port: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The port to which the socket will connect.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `address` parameter is invalid or the address is a zero address on Windows.

### func close()

```cangjie
public func close(): Unit
```

Function: Closes the socket. All operations except `close/isClosed` are no longer allowed. This method can be called multiple times.

### func connect(?Duration)

```cangjie
public func connect(timeout!: ?Duration = None): Unit
```

Function: Connects to the remote socket. Automatically binds the local address, so no additional binding operation is required.

> **Note:**
>
> - While `connect` is in progress, other threads calling `localAddress`, `remoteAddress` or `toString()` on the same instance will block until `connect` returns (completes or times out).
> - To abort an in-progress `connect` from another thread, call `close()` directly: `close()` is not affected by this blocking, and it interrupts `connect` and makes it throw.
> - To read address information, do so after `connect` returns; after `close()`, calling `localAddress` or `remoteAddress` throws `SocketException`.
> - When the host name provided at construction resolves to multiple addresses, only the first resolved result is attempted; the remaining results are not tried automatically. For multi-address fallback, callers can call [IPAddress.resolve](#class-ipaddress) to obtain all candidate addresses and then try connecting to each candidate in turn.

Parameters:

- timeout!: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The connection timeout duration. `None` means no timeout, and the connection operation will not retry. If the server rejects the connection, it will return a connection failure. This operation includes the binding operation, so there is no need to call the `bind` method separately.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the remote address is invalid or the connection timeout is less than 0.
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the connection cannot be established due to system reasons (e.g., socket is closed, no access permissions, system error, etc.). Retrying may succeed.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the connection times out.

### func getSocketOption(Int32, Int32, CPointer\<Unit>, CPointer\<UIntNative>)

```cangjie
public func getSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: CPointer<UIntNative>
): Unit
```

Function: Reads the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - The option value.
- valueLength: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative)> - The length of the option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails.

### func getSocketOptionBool(Int32, Int32)

```cangjie
public func getSocketOptionBool(
    level: Int32,
    option: Int32
): Bool
```

Function: Reads the specified socket option. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false`, non-zero => `true`.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The read option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails or the option size exceeds the threshold of [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative).

### func getSocketOptionIntNative(Int32, Int32)

```cangjie
public func getSocketOptionIntNative(
    level: Int32,
    option: Int32
): IntNative
```

Function: Reads the specified socket option.

> **Note:**
>
> - When the legal value of a socket option is `-1` (for example, the default value of `SO_PEEK_OFF` at the `SOL_SOCKET` level on Linux, or the default value of `IPV6_UNICAST_HOPS` at the `IPPROTO_IPV6` level on macOS), this API cannot distinguish it from a call failure and throws an exception, with a stale error code carried in the exception message. To query such options, use the `getSocketOption(Int32, Int32, CPointer<Unit>, CPointer<UIntNative>)` API instead.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.

Returns:

- [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - The option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails or the option size exceeds the threshold of [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative).

### func hashCode()

```cangjie
public override func hashCode(): Int64
```

Function: Gets the hash value of the current [TcpSocket](net_package_classes.md#class-tcpsocket) instance.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The hash value of the [TcpSocket](net_package_classes.md#class-tcpsocket) instance.

### func isClosed()

```cangjie
public func isClosed(): Bool
```

Function: Determines whether the socket has been explicitly closed by calling `close`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the socket has been explicitly closed by calling `close`; otherwise, returns `false`.

### func read(Array\<Byte>)

```cangjie
public override func read(buffer: Array<Byte>): Int64
```

Function: Reads a message. Timeout behavior is determined by `readTimeout`. See `readTimeout` for details.

> **Note:**
>
> - Due to differences in underlying system interfaces, the behavior of `read` and `write` methods varies when the connection is closed by the peer.
> - On Windows, if the peer closes the connection, calling `write` once will clear the buffer content. Subsequently calling `read` will throw a connection closed exception.
> - On Linux/macOS, if the peer closes the connection, calling `write` followed by `read` will still read the content from the buffer.

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The buffer to store the read data.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The length of the read data. Returns `0` when the remote peer closed the stream or when the local socket is closed via `close`.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the `buffer` size is 0.
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the read operation fails due to system reasons.

### func setSocketOption(Int32, Int32, CPointer\<Unit>, UIntNative)

```cangjie
public func setSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: UIntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - The option value.
- valueLength: [UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative) - The length of the option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func setSocketOptionBool(Int32, Int32, Bool)

```cangjie
public func setSocketOptionBool(
    level: Int32,
    option: Int32,
    value: Bool
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func setSocketOptionIntNative(Int32, Int32, IntNative)

```cangjie
public func setSocketOptionIntNative(
    level: Int32,
    option: Int32,
    value: IntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - The option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func toString()

```cangjie
public override func toString(): String
```

Function: Returns the status information of the current [TcpSocket](net_package_classes.md#class-tcpsocket).

Returns:

- [String](../../core/core_package_api/core_package_structs.md#struct-string) - A string containing the status information of the current [TcpSocket](net_package_classes.md#class-tcpsocket).

### func write(Array\<Byte>)

```cangjie
public override func write(payload: Array<Byte>): Unit
```

Function: Writes a message. Timeout behavior is determined by `writeTimeout`. See `writeTimeout` for details.

A zero-length `payload` is a no-op: the function returns immediately without transmitting anything and does not throw.

Parameters:

- payload: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The buffer containing the data to write.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the socket is not connected, is already closed, or the write fails due to system reasons.

## class UdpSocket

```cangjie
public class UdpSocket <: DatagramSocket {
    public init(bindAt!: SocketAddress)
    public init(bindAt!: UInt16)
}
```

Function: Provides UDP datagram communication.

After creating an instance of `UdpSocket`, the `bind()` method must be called to bind the socket, allowing it to receive datagrams without establishing a connection to a remote endpoint. `UdpSocket` can also establish connections via the `connect()/disconnect()` interfaces. The UDP protocol requires that transmitted datagrams do not exceed 64KB in size.
`UdpSocket` must be explicitly closed using `close()`. If it is not explicitly closed, the underlying socket resources are not guaranteed to be released immediately after the instance is garbage collected, which may cause resource leaks. For more information, refer to [DatagramSocket](net_package_interfaces.md#interface-datagramsocket).

Parent Type:

- [DatagramSocket](net_package_interfaces.md#interface-datagramsocket)

### prop localAddress

```cangjie
public override prop localAddress: SocketAddress
```

Function: Reads the local address to which the `Socket` is or will be bound.

Type: [SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed or no local address is available (local address is unconfigured and the socket is not connected).

### prop receiveBufferSize

```cangjie
public mut prop receiveBufferSize: Int64
```

Function: Sets and reads the `SO_RCVBUF` property.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is closed.

### prop receiveTimeout

```cangjie
public override mut prop receiveTimeout: ?Duration
```

Function: Sets and reads the timeout for `receive/receiveFrom` operations.

If the set timeout is too small, it will be adjusted to the minimum clock cycle value; if too large, it will be set to the maximum timeout (2<sup>63</sup>-1 nanoseconds). The default value is `None`.

> **Note:**
>
> The timeout duration is the upper limit of each underlying wait within a single read operation: when data is not ready, the underlying wait reuses this relative timeout value, and the total duration of the read operation may exceed this timeout duration. When [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, no data has been read. `None` means waiting indefinitely.
>
> Due to the current underlying implementation, the actual total duration of the read path may exceed the timeout duration.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the timeout is less than 0.

### prop remoteAddress

```cangjie
public override prop remoteAddress: ?SocketAddress
```

Function: Reads the remote address to which the `Socket` is connected. Returns `None` if the `Socket` is not connected.

Type: ?[SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed.

### prop reuseAddress

```cangjie
public mut prop reuseAddress: Bool
```

Function: Sets and reads the `SO_REUSEADDR` property.

The default behavior and post-configuration effects depend on the system. Before use, consult the system-specific documentation for `SO_REUSEADDR/SOCK_REUSEADDR`.

Type: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool)

### prop reusePort

```cangjie
public mut prop reusePort: Bool
```

Function: Sets and reads the `SO_REUSEPORT` property.

On Windows, `SO_REUSEADDR` can be used, but `SO_REUSEPORT` is not supported, so an exception will be thrown.
The default behavior and post-configuration effects depend on the system. Before use, consult the system-specific documentation for `SO_REUSEPORT`.

Type: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown on Windows as this property is unsupported.

### prop sendBufferSize

```cangjie
public mut prop sendBufferSize: Int64
```

Function: Sets and reads the `SO_SNDBUF` property.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is closed.

### prop sendTimeout

```cangjie
public override mut prop sendTimeout: ?Duration
```

Function: Sets and reads the timeout for `send/sendTo` operations.

If the set timeout is too small, it will be adjusted to the minimum clock cycle value; if too large, it will be set to the maximum timeout (2<sup>63</sup>-1 nanoseconds). The default value is `None`.

> **Note:**
>
> The timeout duration is the total duration budget for a single write operation: when the peer is not ready, the write operation repeatedly attempts the underlying send within the remaining budget, and aborts with a timeout exception when the budget is exhausted. On macOS, the write path uses a buffered write implementation: even if every write makes progress without waiting, the operation is aborted and a timeout exception is thrown once the total duration reaches this timeout duration. When [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, no data has been sent. Setting the timeout to `Duration.Zero` means a zero timeout: no waiting is performed, each iteration performs one non-blocking send attempt, the next attempt continues as long as progress is made, and [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown when no progress can be made; in this case, the total send duration is not bounded by the timeout duration. `None` means waiting indefinitely.
>
> Due to the current underlying implementation, this timeout takes effect separately depending on the actual send path: on all platforms, `sendTo` directly calls the underlying send interface, which does not use a timeout parameter, so this timeout does not take effect at all; on Linux/Windows, `send` internally delegates the sending to `sendTo`, so it likewise does not take effect, and the call may wait for a long time without throwing a timeout exception when the peer is not ready; on macOS, `send` goes through the write path, and due to the residual waiting loop in the underlying implementation, the actual total duration of a single `send` call may still exceed this timeout.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

### init(SocketAddress)

```cangjie
public init(bindAt!: SocketAddress)
```

Function: Creates an unbound `UdpSocket` instance.

Parameters:

- bindAt!: [SocketAddress](net_package_classes.md#class-socketaddress) - The address and port to bind.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the timeout is less than 0.

### init(UInt16)

```cangjie
public init(bindAt!: UInt16)
```

Function: Creates an unbound `UdpSocket` instance.

Parameters:

- bindAt!: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The port to bind.

### func bind()

```cangjie
public func bind(): Unit
```

Function: If binding to the local port fails, the socket must be `close`d. Retries are not supported.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when binding fails due to system reasons.

### func close()

```cangjie
public override func close(): Unit
```

Function: Closes the socket. All operations except `close/isClosed` are no longer allowed. This method can be called multiple times.

### func connect(SocketAddress)

```cangjie
public func connect(remote: SocketAddress): Unit
```

Function: Connects to a specific remote address. The configuration can be undone via `disconnect`. If the current instance is already connected, call `disconnect` to undo the current connection before connecting to a new remote address. If `connect` fails (a [SocketException](net_package_exceptions.md#class-socketexception) is thrown), the socket instance can no longer be connected; close the socket and create a new instance (consistent with the failure handling of `bind`).

Only datagrams from this remote address will be accepted. Must be called after `bind`. After this operation, the port will start receiving ICMP messages. If an abnormal message is received, `send/sendTo` may fail.

The peer filtering is guaranteed only while the connection state is stable; if `connect`/`disconnect`/`close` are invoked concurrently with `receive` on the same instance, the filtering is no longer guaranteed during and after such changes, and datagrams arriving in that window may be collected by later `receive` operations. To receive and validate the sender during concurrent connection state changes, use `receiveFrom` and validate the returned sender address yourself (see the `receive` description).

The remote address must have the same address family as the local one, and the family is determined by the written form of the address: an IPv4-mapped IPv6 address (`::ffff:x.y.z.w`) belongs to INET6. If the local address is IPv4 (for example, `0.0.0.0`) and the remote address is an IPv4-mapped form, [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) is thrown. Use the dotted IPv4 form or convert the address to the equivalent [IPv4Address](net_package_classes.md#class-ipv4address) first.

The all-zero address (`0.0.0.0` / `::`) is the unspecified address: connecting to it throws an exception on Windows; on other platforms connecting to it is equivalent to disconnecting and establishes no peer filtering. Use a concrete peer address.

> **Note:**
>
> Concurrently calling `connect`/`disconnect` on the same socket instance is not supported. If the same instance needs to be operated on from multiple threads, synchronization must be performed externally.

Parameters:

- remote: [SocketAddress](net_package_classes.md#class-socketaddress) - The remote address.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the remote address is invalid.
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the port is unbound, the connection cannot be established due to system reasons, this method is called again while the current instance is already connected, or the remote address is a zero address on Windows.

### func disconnect()

```cangjie
public func disconnect(): Unit
```

Function: Stops the connection. Cancels receiving datagrams only from the specified peer. Can be called before `connect` and can be called multiple times.

> **Note:**
>
> Concurrently calling `connect`/`disconnect` on the same socket instance is not supported. If the same instance needs to be operated on from multiple threads, synchronization must be performed externally.

Note: during and after concurrent connection state changes, the peer filtering configured by `connect` is not guaranteed, and datagrams arriving in that window may be collected by later `receive` operations.

### func getSocketOption(Int32, Int32, CPointer\<Unit>, CPointer\<UIntNative>)

```cangjie
public func getSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: CPointer<UIntNative>
): Unit
```

Function: Retrieves the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - The option value.
- valueLength: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative)> - The length of the option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails.

### func getSocketOptionBool(Int32, Int32)

```cangjie
public func getSocketOptionBool(
    level: Int32,
    option: Int32
): Bool
```

Function: Retrieves the specified socket option. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false`, non-`0 => true`.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The specified socket option. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false`, non-`0 => true`.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails or the option size exceeds the threshold of [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative).

### func getSocketOptionIntNative(Int32, Int32)

```cangjie
public func getSocketOptionIntNative(
    level: Int32,
    option: Int32
): IntNative
```

Function: Retrieves the specified socket option.

> **Note:**
>
> - When the legal value of a socket option is `-1` (for example, the default value of `SO_PEEK_OFF` at the `SOL_SOCKET` level on Linux, or the default value of `IPV6_UNICAST_HOPS` at the `IPPROTO_IPV6` level on macOS), this API cannot distinguish it from a call failure and throws an exception, with a stale error code carried in the exception message. To query such options, use the `getSocketOption(Int32, Int32, CPointer<Unit>, CPointer<UIntNative>)` API instead.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.

Returns:

- [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - The value of the specified socket option.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` fails or the option size exceeds the threshold of [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative).

### func isClosed()

```cangjie
public override func isClosed(): Bool
```

Function: Determines whether the socket has been explicitly closed via `close`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the socket has been explicitly closed via `close`; otherwise, returns `false`.

### func receive(Array\<Byte>)

```cangjie
public func receive(buffer: Array<Byte>): Int64
```

Function: Receives datagrams from the address connected via `connect`.

> **Note:**
>
> - This function filters datagrams by the peer specified via `connect` and requires a stable connection state; if `connect`/`disconnect`/`close` are invoked concurrently from other threads, the filtering is not guaranteed during and after such concurrent changes. To validate the sender yourself, use `receiveFrom` and compare the returned sender address with the peer address recorded locally before the concurrent changes (the address passed to `connect`); avoid reading the `remoteAddress` property during concurrent changes, as it may be cleared or race with them.
> - When a datagram is larger than `buffer`, the tail beyond `buffer` is silently discarded and the returned size is the number of bytes actually copied into `buffer` (the truncation semantics are the same as those of `receiveFrom`).

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The buffer to store received datagrams.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The size of the received datagram.

### func receiveFrom(Array\<Byte>)

```cangjie
public override func receiveFrom(buffer: Array<Byte>): (SocketAddress, Int64)
```

Function: Receives datagrams.

> **Note:**
>
> - When a datagram is larger than `buffer`, the tail beyond `buffer` is silently discarded on Linux/macOS, and the returned size is the number of bytes actually copied into `buffer` (that is, the size of `buffer`), never a value greater than the size of `buffer`.
> - On Windows, a [SocketException](net_package_exceptions.md#class-socketexception) is thrown when `buffer` is smaller than the datagram.
> - Allocate the receive buffer according to the maximum datagram size of the protocol (at most 65507 bytes for IPv4 and 65527 bytes for IPv6 in a single UDP datagram).
> - Read-type operations on the same instance (`read`, `receiveFrom`, `accept`) share a single read session and only one of them may be in progress at a time: until the previous read-type operation finishes, a second concurrent call is rejected immediately with an [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception).

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The buffer to store received datagrams.

Returns:

- ([SocketAddress](net_package_classes.md#class-socketaddress), [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)) - The sender's address of the received datagram and the number of bytes actually copied into `buffer` (possibly 0, never greater than the size of `buffer`).

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the instance is closed or the read fails; on Windows, also thrown when `buffer` is smaller than the datagram.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the read operation times out.
- [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception) - Thrown when another read-session operation (such as another `receiveFrom` or `read`) is already in progress on the same instance.

### func send(Array\<Byte>)

```cangjie
public func send(payload: Array<Byte>): Unit
```

Function: Sends datagrams to the address connected via `connect`.

Parameters:

- payload: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The content of the datagram to send.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the payload is empty, the size of `payload` exceeds system limits, or the system fails to send (e.g., when `connect` is called and an abnormal ICMP message is received).

> **Note:**
>
> On macOS, when `payload` is an empty array, no datagram is sent and no exception is thrown.

### func sendTo(SocketAddress, Array\<Byte>)

```cangjie
public override func sendTo(recipient: SocketAddress, payload: Array<Byte>): Unit
```

Function: Sends datagrams. May block if insufficient buffer space is available.

The recipient must have the same address family as the local address, and the family is determined by the written form of the address: an IPv4-mapped IPv6 address belongs to INET6 (see `connect`).

Parameters:

- recipient: [SocketAddress](net_package_classes.md#class-socketaddress) - The recipient's address.
- payload: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The content of the datagram to send.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the payload is empty, the size of `payload` exceeds system limits, the system fails to send (e.g., when `connect` is called and an abnormal ICMP message is received), the remote address is a zero address on Windows, or `sendTo` is called after `connect` on macOS.

### func setSocketOption(Int32, Int32, CPointer\<Unit>, UIntNative)

```cangjie
public func setSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: UIntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - The option value.
- valueLength: [UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative) - The length of the option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func setSocketOptionBool(Int32, Int32, Bool)

```cangjie
public func setSocketOptionBool(
    level: Int32,
    option: Int32,
    value: Bool
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func setSocketOptionIntNative(Int32, Int32, IntNative)

```cangjie
public func setSocketOptionIntNative(
    level: Int32,
    option: Int32,
    value: IntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - The option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` fails.

### func toString()

```cangjie
public override func toString(): String
```

Function: Returns the status information of the current [UdpSocket](net_package_classes.md#class-udpsocket).

Returns:

- [String](../../core/core_package_api/core_package_structs.md#struct-string) - A string containing the status information of the current [UdpSocket](net_package_classes.md#class-udpsocket).

## class UnixDatagramSocket

```cangjie
public class UnixDatagramSocket <: DatagramSocket {
    public init(bindAt!: SocketAddress)
    public init(bindAt!: String)
}
```

Function: Provides host communication capabilities based on datagrams.

After a [UnixDatagramSocket](net_package_classes.md#class-unixdatagramsocket) instance is created, the `bind()` interface should be explicitly called for binding. `Unix` datagram sockets do not require connection or multiple handshakes with remote endpoints. However, users can also establish and terminate connections with remote endpoints using the `connect/disconnect` interface.
Unlike UDP, UDS has no packet size limitation, with restrictions coming from the operating system and interface implementation. Under the current implementation, the internal send buffer holds 65536 bytes; the payload of a single datagram (one `send`/`sendTo` invocation) exceeding this limit is rejected with a `SocketException`.
Socket resources need to be explicitly released using the `close` interface. If they are not explicitly released, the underlying socket resources are not guaranteed to be released immediately after the instance is garbage collected, which may cause resource leaks. Refer to [DatagramSocket](net_package_interfaces.md#interface-datagramsocket) for more information. Note that `close` does not remove the socket file created by `bind`; the application must clean up the leftover file itself (for example, via `remove` from `std.fs`), otherwise the next `bind` may fail because the address is already in use.

> **Note:**
>
> This type is not supported on Windows platforms.

Parent Type:

- [DatagramSocket](net_package_interfaces.md#interface-datagramsocket)

### prop localAddress

```cangjie
public override prop localAddress: SocketAddress
```

Function: Reads the local address to which the `socket` will or has been bound.

Type: [SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `socket` is already closed.

### prop receiveBufferSize

```cangjie
public mut prop receiveBufferSize: Int64
```

Function: Sets and reads the `SO_RCVBUF` property, providing a way to specify the receive buffer size. The effectiveness of this option depends on the system.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed.

### prop receiveTimeout

```cangjie
public override mut prop receiveTimeout: ?Duration
```

Function: Sets and reads the timeout for `receive/receiveFrom` operations.

If the set time is too small, it will be set to the minimum clock cycle value; if too large, it will be set to the maximum timeout (2<sup>63</sup>-1 nanoseconds). The default value is `None`.

The timeout duration is the upper limit of each underlying wait within a single read operation: when data is not ready, the underlying wait reuses this relative timeout value, and the total duration of the read operation may exceed this timeout duration. When [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, no data has been read. `None` means waiting indefinitely.

Due to the current underlying implementation, the actual total duration of the read path may exceed the timeout duration.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the timeout is less than 0.

### prop remoteAddress

```cangjie
public override prop remoteAddress: ?SocketAddress
```

Function: Reads the remote address to which the `Socket` is connected. Returns `None` when the `Socket` is not connected.

Type: ?[SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed.

### prop sendBufferSize

```cangjie
public mut prop sendBufferSize: Int64
```

Function: Sets and reads the `SO_SNDBUF` property, providing a way to specify the send buffer size. The effectiveness of this option depends on the system.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `Socket` is already closed.

### prop sendTimeout

```cangjie
public override mut prop sendTimeout: ?Duration
```

Function: Sets and reads the timeout for `send/sendTo` operations.

If the set time is too small, it will be set to the minimum clock cycle value; if too large, it will be set to the maximum timeout (2<sup>63</sup>-1 nanoseconds). The default value is `None`.

> **Note:**
>
> The timeout duration is the total duration budget for a single write operation: when the peer is not ready, the write operation repeatedly attempts the underlying send within the remaining budget, and aborts with a timeout exception when the budget is exhausted. On macOS, the write path uses a buffered write implementation: even if every write makes progress without waiting, the operation is aborted and a timeout exception is thrown once the total duration reaches this timeout duration. When [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, no data has been sent. Setting the timeout to `Duration.Zero` means a zero timeout: no waiting is performed, each iteration performs one non-blocking send attempt, the next attempt continues as long as progress is made, and [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown when no progress can be made; in this case, the total send duration is not bounded by the timeout duration. `None` means waiting indefinitely.
>
> Due to the current underlying implementation, this timeout takes effect separately depending on the actual send path: on all platforms, `sendTo` directly calls the underlying send interface, which does not use a timeout parameter, so this timeout does not take effect at all; on platforms other than macOS, `send` internally delegates the sending to `sendTo`, so it likewise does not take effect, and the call may wait for a long time without throwing a timeout exception when the peer is not ready; on macOS, `send` goes through the write path, and due to the residual waiting loop in the underlying implementation, the actual total duration of a single `send` call may still exceed this timeout.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the timeout is less than 0.

### init(SocketAddress)

```cangjie
public init(bindAt!: SocketAddress)
```

Function: Creates an unconnected [UnixDatagramSocket](net_package_classes.md#class-unixdatagramsocket) instance.

This file type can be checked for existence using [isSock](../../posix/posix_package_api/posix_package_funcs.md#func-issockstring)() and deleted using the [unlink](../../posix/posix_package_api/posix_package_funcs.md#func-unlinkstring)() interface.

Parameters:

- bindAt!: [SocketAddress](net_package_classes.md#class-socketaddress) - The socket address to bind. The address should not exist; it will be created during `bind`.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the path is empty or already exists.

### init(String)

```cangjie
public init(bindAt!: String)
```

Function: Creates an unconnected [UnixDatagramSocket](net_package_classes.md#class-unixdatagramsocket) instance.

This file type can be checked for existence using [isSock](../../posix/posix_package_api/posix_package_funcs.md#func-issockstring)() and deleted using the [unlink](../../posix/posix_package_api/posix_package_funcs.md#func-unlinkstring)() interface.

> **Note:**
>
> Do not set `bindAt` to an empty string: on Linux, the socket binds to an `abstract` address (the name is 108 `\0` bytes), which is not subject to filesystem permission checks, and any local process can connect.

Parameters:

- bindAt!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The file address to bind. The file address should not exist; it will be created during `bind`.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when the file address is invalid.
- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the file address is empty or already exists.

### func bind()

```cangjie
public func bind(): Unit
```

Function: Binds a `Unix datagram` socket and creates a listening queue.

This interface automatically creates a socket file at the local address. If the file already exists, the binding will fail. This file type can be checked for existence using [isSock](../../posix/posix_package_api/posix_package_funcs.md#func-issockstring) and deleted using the [unlink](../../posix/posix_package_api/posix_package_funcs.md#func-unlinkstring)() interface. If the operation fails, the socket must be `close`d, and retries are not supported.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the file address already exists or file creation fails.

### func close()

```cangjie
public override func close(): Unit
```

Function: Closes the socket. All operations except `close/isClosed` are no longer allowed. The interface can be called multiple times.

### func connect(SocketAddress)

```cangjie
public func connect(remote: SocketAddress): Unit
```

Function: Connects to a specific remote address, which can be undone using `disconnect`. If the current instance is already connected, call `disconnect` to undo the current connection before connecting to a new remote address.

Only accepts packets from this remote address. By default, `bind` is executed, so no additional `bind` call is needed. After this operation, the port will start receiving ICMP packets. If an abnormal packet is received, `send/sendTo` may fail.

The peer filtering is guaranteed only while the connection state is stable: do not invoke `connect`/`disconnect`/`close` concurrently with `receive` on the same instance. During and after such concurrent changes the filtering is no longer guaranteed, and packets arriving in that window may be collected by later `receive` operations. To receive and validate the sender during concurrent connection state changes, use `receiveFrom` and validate the returned sender address yourself (see the `receive` description).

Parameters:

- remote: [SocketAddress](net_package_classes.md#class-socketaddress) - The remote socket address.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the address is not bound or the current instance is already connected.

### func connect(String)

```cangjie
public func connect(remotePath: String): Unit
```

Function: Connects to a specific remote address, which can be undone using `disconnect`. If the current instance is already connected, call `disconnect` to undo the current connection before connecting to a new remote address.

Only accepts packets from this remote address. Must be called after `bind`. After this operation, the port will start receiving ICMP packets. If an abnormal packet is received, `send/sendTo` may fail.

The peer filtering is guaranteed only while the connection state is stable: do not invoke `connect`/`disconnect`/`close` concurrently with `receive` on the same instance. During and after such concurrent changes the filtering is no longer guaranteed, and packets arriving in that window may be collected by later `receive` operations. To receive and validate the sender during concurrent connection state changes, use `receiveFrom` and validate the returned sender address yourself (see the `receive` description).

Parameters:

- remotePath: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The remote file address.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the address is not bound or the current instance is already connected.

### func disconnect()

```cangjie
public func disconnect(): Unit
```

Function: Stops the connection. Cancels receiving packets only from the specified peer. Can be called before `connect` and can be called multiple times.

Note: do not invoke `disconnect` concurrently with `receive` on the same instance; the peer filtering configured by `connect` is not guaranteed while the connection state is being changed concurrently.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when not bound.

### func getSocketOption(Int32, Int32, CPointer\<Unit>, CPointer\<UIntNative>)

```cangjie
public func getSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: CPointer<UIntNative>
): Unit
```

Function: Gets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - The option value.
- valueLength: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<UIntNative> - The option value length.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` returns a failure.

### func getSocketOptionIntNative(Int32, Int32)

```cangjie
public func getSocketOptionIntNative(
    level: Int32,
    option: Int32
): IntNative
```

Function: Gets the specified socket option.

> **Note:**
>
> - When the legal value of a socket option is `-1` (for example, the default value of `SO_PEEK_OFF` at the `SOL_SOCKET` level on Linux, or the default value of `IPV6_UNICAST_HOPS` at the `IPPROTO_IPV6` level on macOS), this API cannot distinguish it from a call failure and throws an exception, with a stale error code carried in the exception message. To query such options, use the `getSocketOption(Int32, Int32, CPointer<Unit>, CPointer<UIntNative>)` API instead.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.

Returns:

- [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - The specified socket option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `getsockopt` returns a failure or the option size exceeds the threshold of [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative).

### func isClosed()

```cangjie
public override func isClosed(): Bool
```

Function: Checks whether the socket has been explicitly closed by calling `close`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the socket has been explicitly closed by calling `close`; otherwise, returns `false`.

### func receive(Array\<Byte>)

```cangjie
public func receive(buffer: Array<Byte>): Int64
```

Function: Receives packets from the address connected via `connect`.

> **Note:**
>
> - This function filters packets by the peer specified via `connect` and requires a stable connection state; if `connect`/`disconnect`/`close` are invoked concurrently from other threads, the filtering is not guaranteed during and after such concurrent changes. To validate the sender yourself, use `receiveFrom` and compare the returned sender address with the peer address recorded locally before the concurrent changes (the address passed to `connect`); avoid reading the `remoteAddress` property during concurrent changes, as it may be cleared or race with them.
> - When a packet is larger than `buffer`, the tail beyond `buffer` is silently discarded and the returned size is the number of bytes actually copied into `buffer` (the truncation semantics are the same as those of `receiveFrom`).

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The address to store the received packets.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The size of the received packet.

### func receiveFrom(Array\<Byte>)

```cangjie
public override func receiveFrom(buffer: Array<Byte>): (SocketAddress, Int64)
```

Function: Receives packets.

> **Note:**
>
> - When a packet is larger than `buffer`, the tail beyond `buffer` is silently discarded, and the returned size is the number of bytes actually copied into `buffer` (that is, the size of `buffer`), never a value greater than the size of `buffer`.
> - Allocate the receive buffer according to the maximum packet size of the application protocol.
> - Read-type operations on the same instance (`read`, `receiveFrom`, `accept`) share a single read session and only one of them may be in progress at a time: until the previous read-type operation finishes, a second concurrent call is rejected immediately with an [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception).

Parameters:

- buffer: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The address to store the received packets.

Returns:

- ([SocketAddress](net_package_classes.md#class-socketaddress), [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)) - The sender address of the received packet and the number of bytes actually copied into `buffer` (possibly 0, never greater than the size of `buffer`).

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the instance is closed or the read fails.
- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Thrown when the read operation times out.
- [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception) - Thrown when another read-session operation (such as another `receiveFrom` or `read`) is already in progress on the same instance.

### func send(Array\<Byte>)

```cangjie
public func send(payload: Array<Byte>): Unit
```

Function: Sends packets to the address connected via `connect`.

Parameters:

- payload: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The packet content to send.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the `payload` size exceeds system limits or the system fails to send.

> **Note:**
>
> When `payload` is an empty array, no datagram is sent and no exception is thrown; `sendTo` rejects an empty payload and throws an exception.

### func sendTo(SocketAddress, Array\<Byte>)

```cangjie
public override func sendTo(recipient: SocketAddress, payload: Array<Byte>): Unit
```

Function: Sends packets. May block when there is insufficient buffer space.

Parameters:

- recipient: [SocketAddress](net_package_classes.md#class-socketaddress) - The recipient address.
- payload: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - The packet content to send.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the payload is empty, the `payload` size exceeds system limits, the system fails to send (e.g., when `connect` is called and an abnormal ICMP packet is received), or when `sendTo` is called after `connect` on macOS.

### func setSocketOption(Int32, Int32, CPointer\<Unit>, UIntNative)

```cangjie
public func setSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: UIntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - The option value.
- valueLength: [UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative) - The option value length.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` returns a failure.

### func setSocketOptionBool(Int32, Int32, Bool)

```cangjie
public func setSocketOptionBool(
    level: Int32,
    option: Int32,
    value: Bool
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` returns a failure.

### func setSocketOptionIntNative(Int32, Int32, IntNative)

```cangjie
public func setSocketOptionIntNative(
    level: Int32,
    option: Int32,
    value: IntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.
- value: [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - The option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when `setsockopt` returns a failure.

### func getSocketOptionBool(Int32, Int32)

```cangjie
public func getSocketOptionBool(
    level: Int32,
    option: Int32
): Bool
```

Function: Gets the specified socket option. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false, non-zero => true`.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The option, e.g., `SO_KEEPALIVE`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns the specified socket option value. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false`, non-zero => `true`.

## class UnixServerSocket

```cangjie
public class UnixServerSocket <: ServerSocket {
    public init(bindAt!: String)
    public init(bindAt!: SocketAddress)
}
```

Function: Provides duplex stream-based host communication server-side.

[UnixServerSocket](net_package_classes.md#class-unixserversocket) listens for connections. After creation, property values can be configured through properties and `setSocketOptionXX` interfaces. Requires calling the `bind()` interface to bind a local address and start listening for connections. Connections can be accepted via the `accept()` interface.

> **Note:**
>
> This type is not supported on Windows platforms.

Parent Types:

- [ServerSocket](net_package_interfaces.md#interface-serversocket)

### prop backlogSize

```cangjie
public mut prop backlogSize: Int64
```

Function: Sets and reads the `backlog` size. Can only be called before invoking `bind`, otherwise an exception will be thrown. Whether the variable takes effect depends on system behavior.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when called after `bind`.

### prop localAddress

```cangjie
public override prop localAddress: SocketAddress
```

Function: Reads the local address to which the `Socket` will be or has been bound.

Type: [SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when the `Socket` has been closed.

### prop receiveBufferSize

```cangjie
public mut prop receiveBufferSize: Int64
```

Function: Sets and reads the `SO_RCVBUF` property.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when the `Socket` is closed.

### prop sendBufferSize

```cangjie
public mut prop sendBufferSize: Int64
```

Function: Sets and reads the `SO_SNDBUF` property.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when the `Socket` is closed.

### init(SocketAddress)

```cangjie
public init(bindAt!: SocketAddress)
```

Function: Creates an unconnected [UnixServerSocket](net_package_classes.md#class-unixserversocket) instance.

Parameters:

- bindAt!: [SocketAddress](net_package_classes.md#class-socketaddress) - The socket address to bind.

### init(String)

```cangjie
public init(bindAt!: String)
```

Function: Creates an unconnected [UnixServerSocket](net_package_classes.md#class-unixserversocket) instance.

This file type can be checked for existence via [isSock](../../posix/posix_package_api/posix_package_funcs.md#func-issockstring) and deleted via the [unlink](../../posix/posix_package_api/posix_package_funcs.md#func-unlinkstring)() interface.

> **Note:**
>
> Do not set `bindAt` to an empty string: on Linux, the socket binds to an `abstract` address (the name is 108 `\0` bytes), which is not subject to filesystem permission checks, and any local process can connect.

Parameters:

- bindAt!: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The file address to bind.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception when the file address is invalid.

### func accept()

```cangjie
public override func accept(): UnixSocket
```

Function: Waits to accept a client connection or reads a connection from the queue.

> **Note:**
>
- Read-type operations on the same instance (`read`, `receiveFrom`, `accept`) share a single read session and only one of them may be in progress at a time: until the previous read-type operation finishes, a second concurrent call is rejected immediately with an [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception).

Returns:

- [UnixSocket](net_package_classes.md#class-unixsocket) - The connected client socket.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Thrown when the instance has been closed, or listening fails.
- [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception) - Thrown when another read-session operation (such as another `accept`) is already in progress on the same instance.

### func accept(?Duration)

```cangjie
public override func accept(timeout!: ?Duration): UnixSocket
```

Function: Waits to accept a client connection or reads a connection from the queue.

> **Note:**
>
- Read-type operations on the same instance (`read`, `receiveFrom`, `accept`) share a single read session and only one of them may be in progress at a time: until the previous read-type operation finishes, a second concurrent call is rejected immediately with an [IllegalStateException](../../core/core_package_api/core_package_exceptions.md#class-illegalstateexception).

Parameters:

- timeout!: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - Timeout duration.

Returns:

- [UnixSocket](net_package_classes.md#class-unixsocket) - The connected client socket.

Exceptions:

- [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) - Throws an exception when the connection times out.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception when the timeout duration is less than 0.

### func bind()

```cangjie
public override func bind(): Unit
```

Function: Binds a `Unix domain` socket and creates a listening queue.

This interface automatically creates a socket file at the local address. If the file already exists, binding will fail. This file type can be checked for existence via [isSock](../../posix/posix_package_api/posix_package_funcs.md#func-issockstring) and deleted via [unlink](../../posix/posix_package_api/posix_package_funcs.md#func-unlinkstring)(). After failure, the socket must be `closed`. Multiple retries are not supported.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when binding fails due to system reasons.

### func close()

```cangjie
public override func close(): Unit
```

Function: Closes the socket. All operations except `close/isClosed` are no longer allowed. This interface can be called multiple times.

### func getSocketOption(Int32, Int32, CPointer\<Unit>, CPointer\<UIntNative>)

```cangjie
public func getSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: CPointer<UIntNative>
): Unit
```

Function: Gets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - Option value.
- valueLength: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative)> - Option value length.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when `getsockopt` returns failure.

### func getSocketOptionBool(Int32, Int32)

```cangjie
public func getSocketOptionBool(
    level: Int32,
    option: Int32
): Bool
```

Function: Gets the specified socket option. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false`, non-zero => `true`.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns the specified socket option value. Converted from [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative). `0 => false`, non-zero => `true`.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when `getsockopt` returns failure or the option size exceeds the [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) threshold.

### func getSocketOptionIntNative(Int32, Int32)

```cangjie
public func getSocketOptionIntNative(
    level: Int32,
    option: Int32
): IntNative
```

Function: Gets the specified integer-type socket option.

> **Note:**
>
> - When the legal value of a socket option is `-1` (for example, the default value of `SO_PEEK_OFF` at the `SOL_SOCKET` level on Linux, or the default value of `IPV6_UNICAST_HOPS` at the `IPPROTO_IPV6` level on macOS), this API cannot distinguish it from a call failure and throws an exception, with a stale error code carried in the exception message. To query such options, use the `getSocketOption(Int32, Int32, CPointer<Unit>, CPointer<UIntNative>)` API instead.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.

Returns:

- [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - The specified socket option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when `getsockopt` returns failure or the option size exceeds the [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) threshold.

### func isClosed()

```cangjie
public override func isClosed(): Bool
```

Function: Determines whether the socket has been explicitly closed via `close`.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the socket has been explicitly closed via `close`; otherwise, returns `false`.

### func setSocketOption(Int32, Int32, CPointer\<Unit>, UIntNative)

```cangjie
public func setSocketOption(
    level: Int32,
    option: Int32,
    value: CPointer<Unit>,
    valueLength: UIntNative
): Unit
```

Function: Sets the specified integer-type socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.
- value: [CPointer](../../core/core_package_api/core_package_intrinsics.md#cpointert)\<[Unit](../../core/core_package_api/core_package_intrinsics.md#unit)> - Option value.
- valueLength: [UIntNative](../../core/core_package_api/core_package_intrinsics.md#uintnative) - Option value length.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when `setsockopt` returns failure.

### func setSocketOptionBool(Int32, Int32, Bool)

```cangjie
public func setSocketOptionBool(
    level: Int32,
    option: Int32,
    value: Bool
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.
- value: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when `setsockopt` returns failure.

### func setSocketOptionIntNative(Int32, Int32, IntNative)

```cangjie
public func setSocketOptionIntNative(
    level: Int32,
    option: Int32,
    value: IntNative
): Unit
```

Function: Sets the specified socket option.

Parameters:

- level: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Level, e.g., `SOL_SOCKET`.
- option: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - Option, e.g., `SO_KEEPALIVE`.
- value: [IntNative](../../core/core_package_api/core_package_intrinsics.md#intnative) - Option value.

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when `setsockopt` returns failure.

### func toString()

```cangjie
public override func toString(): String
```

Function: Returns the status information of the current [UnixServerSocket](net_package_classes.md#class-unixserversocket).

Returns:

- [String](../../core/core_package_api/core_package_structs.md#struct-string) - A string containing the status information of the current [UnixServerSocket](net_package_classes.md#class-unixserversocket).

## class UnixSocket

```cangjie
public class UnixSocket <: StreamingSocket {
    public init(address: SocketAddress, localAddress!: ?SocketAddress = None)
    public init(path: String, localPath!: ?String = None)
}
```

Function: Provides duplex stream-based host communication client-side.

After creating a [UnixSocket](net_package_classes.md#class-unixsocket) instance, the `connect()` interface should be called to establish a connection, and `close()` should be explicitly called to release resources when finished. If it is not explicitly closed, the underlying socket resources are not guaranteed to be released immediately after the instance is garbage collected, which may cause resource leaks. Refer to [StreamingSocket](net_package_interfaces.md#interface-streamingsocket) for more information.

> **Note:**
>
> This type is not supported on Windows platforms.

Parent Types:

- [StreamingSocket](net_package_interfaces.md#interface-streamingsocket)

### prop localAddress

```cangjie
public override prop localAddress: SocketAddress
```

Function: Reads the local address to which the `Socket` will be or has been bound.

Type: [SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when the `Socket` has been closed or no local address is available (local address not configured and socket not connected).

### prop readTimeout

```cangjie
public override mut prop readTimeout: ?Duration
```

Function: Sets and reads the read operation timeout duration.

If the set time is too small, it will be set to the minimum clock cycle value; if too large, it will be set to the maximum timeout duration (2<sup>63</sup>-1 nanoseconds). Default value is `None`.

> **Note:**
>
> The timeout duration is the upper limit of each underlying wait within a single read operation: when data is not ready, the underlying wait reuses this relative timeout value, and the total duration of the read operation may exceed this timeout duration. After [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, close the current connection and reconnect instead of continuing to read on the same connection. `None` means waiting indefinitely.
>
> Due to the current underlying implementation, the actual total duration of the read path may exceed the timeout duration.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception when the timeout duration is less than 0.

### prop receiveBufferSize

```cangjie
public mut prop receiveBufferSize: Int64
```

Function: Sets and reads the `SO_RCVBUF` property.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when the `Socket` is closed.

### prop remoteAddress

```cangjie
public override prop remoteAddress: SocketAddress
```

Function: Reads the remote address to which the `Socket` has or will connect.

Type: [SocketAddress](net_package_classes.md#class-socketaddress)

Exceptions:

- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when the `Socket` has been closed.

### prop sendBufferSize

```cangjie
public mut prop sendBufferSize: Int64
```

Function: Sets and reads the `SO_SNDBUF` property.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception when `size` is less than or equal to 0.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when `size` is greater than `Int32.Max` (2147483647).
- [SocketException](net_package_exceptions.md#class-socketexception) - Throws an exception when the `Socket` is closed.

### prop writeTimeout

```cangjie
public override mut prop writeTimeout: ?Duration
```

Function: Sets and reads the write operation timeout duration.

If the set time is too small, it will be set to the minimum clock cycle value; if too large, it will be set to the maximum timeout duration (2<sup>63</sup>-1 nanoseconds). Default value is `None`.

> **Note:**
>
> The timeout duration is the total duration budget for a single write operation: when the peer is not ready, the write operation repeatedly attempts the underlying send within the remaining budget, and aborts with a timeout exception when the budget is exhausted. The write path uses a buffered write implementation: even if every write makes progress without waiting, the operation is aborted and a timeout exception is thrown once the total duration reaches this timeout duration. When [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown on timeout, partial data may have been sent; close the current connection and reconnect instead of continuing to write on the same connection. Setting the timeout to `Duration.Zero` means a zero timeout: no waiting is performed, each iteration performs one non-blocking send attempt, the next attempt continues as long as progress is made, and [SocketTimeoutException](net_package_exceptions.md#class-sockettimeoutexception) is thrown when no progress can be made; in this case, the total send duration is not bounded by the timeout duration. `None` means waiting indefinitely.
>
> Due to the current underlying implementation, the actual total duration of the write path may exceed the timeout duration.

Type: ?[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws an exception when the timeout duration is less than 0.

### init(SocketAddress, ?SocketAddress)

```cangjie
public init(address: SocketAddress, localAddress!: ?SocketAddress = None)
```

Function: Creates an unconnected [UnixSocket](net_package_classes.md#class-unixsocket) instance.

Parameters:

- address: [SocketAddress](net_package_classes.md#class-socketaddress) - The socket address to connect.
- localAddress!: ?[SocketAddress](net_package_classes.md#class-socketaddress) - The local socket address to bind; default is `None`.

### init(String, ?String)

```cangjie
public init(path: String, localPath!: ?String = None)
```

Function: Creates an unconnected [UnixSocket](net_package_classes.md#class-unixsocket) instance.

This file type can be checked for existence via [isSock](../../posix/posix_package_api/posix_package_funcs.md#func-issockstring) and deleted via [unlink](../../posix/posix_package_api/posix_package_funcs.md#func-unlinkstring)().

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The file address to connect.
- localPath!: ?[String](../../core/core_package_api/core_package_structs.md#struct-string) - The local socket address path to bind; default is `None`.

## class UnixSocketAddress

```cangjie
public class UnixSocketAddress <: SocketAddress & Equatable<UnixSocketAddress> {
    public init(path: Array<Byte>)
    public init(path: String)
}
```

Function: This class implements Unix Domain Socket addresses. A UnixSocketAddress encapsulates the filesystem path to which a Unix Domain Socket is bound or connected, with the path length not exceeding 108 bytes.

If the path is an empty string, it represents an `unnamed` address. If the path starts with `\0`, it represents an `abstract` address. The path of a non-`abstract` address must not contain `\0` in the middle. For `abstract` addresses, the name is length-delimited per the `unix(7)` convention: constructed via `init(Array<Byte>)`, interior `\0` bytes within the name are allowed; constructed via `init(String)`, the name must not contain `\0` in the middle.

> **Note:**
>
> When an empty-string address is bound or connected on Linux, the underlying call passes an all-zero `sun_path` with length `sizeof(sockaddr_un)`, and the kernel treats it as an `abstract` address per the `unix(7)` convention (the name is 108 `\0` bytes). `abstract` addresses are not subject to filesystem permission checks, and any local process can connect. Do not use an empty-string path; the application should validate that the path is not empty.

Parent Types:

- [SocketAddress](#class-socketaddress)
- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[UnixSocketAddress](#class-unixsocketaddress)>

### prop family

```cangjie
public prop family: AddressFamily
```

Function: Gets the address family of the current [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) object, always returns [AddressFamily.UNIX](net_package_structs.md#static-const-unix).

Type: [AddressFamily](net_package_structs.md#struct-addressfamily)

### prop size

```cangjie
public prop size: Int64
```

Function: Gets the raw byte length of the current [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) object.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

### init(Array\<Byte>)

```cangjie
public init(path: Array<Byte>)
```

Function: Constructs a [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) from a filesystem path represented as an [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)>.

> **Note:**
>
> - For `abstract` addresses (path starts with a `\0` byte), the name is length-delimited per the `unix(7)` convention, and interior `\0` bytes within the name are allowed. For non-`abstract` paths, the path must not contain `\0` in the middle, otherwise an exception is thrown.
> - The path byte sequence must be valid UTF-8 encoding (including `abstract` addresses).
> - Addresses constructed from non-UTF-8 bytes are not supported: `toString()` may throw an [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) or return an empty string, and `bind`/`connect`/`sendTo` on such an address have undefined behavior (may throw an exception or bind to an empty path).
> - The constructor does not validate byte validity; the application must ensure it. To use arbitrary byte names, use the low-level [RawSocket](net_package_classes.md#class-rawsocket) API.

Parameters:

- path: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - Filesystem path byte array.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws if the address is invalid.

### init(String)

```cangjie
public init(path: String)
```

Function: Constructs a [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) from a filesystem path string.

> **Note:**
>
> The path must not contain `\0` bytes in the middle, including the name of an `abstract` address (which starts with `\0`), otherwise an exception is thrown. To construct an `abstract` address whose name contains interior `\0` bytes, use the `init(Array<Byte>)` constructor instead.

Parameters:

- path: [String](../../core/core_package_api/core_package_structs.md#struct-string) - Filesystem path string.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Throws if the address is invalid.

### func getAddressBytes()

```cangjie
public func getAddressBytes(): Array<Byte>
```

Function: Returns the raw address of this [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) object, using the fixed cross-platform effective byte layout of `sockaddr_un` (little-endian family + path bytes), without the `sun_len` field present in BSD native sockaddr.

Returns:

- [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)> - Raw IP address represented as [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<[Byte](../../core/core_package_api/core_package_types.md#type-byte)>.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let udsa1_1: UnixSocketAddress = UnixSocketAddress("/tmp/server1.sock")
    @Assert(udsa1_1.getAddressBytes(), "\u{1}\u{0}/tmp/server1.sock".toArray())
}
```

### func hashCode()

```cangjie
public func hashCode(): Int64
```

Function: Gets the `hashcode` value.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The `hashcode` value.

### func toString()

```cangjie
public func toString(): String
```

Function: Returns the string representation of the current [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress).

Returns:

- [String](../../core/core_package_api/core_package_structs.md#struct-string) - Text representation string of the current [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress), e.g. `/tmp/socket1`.

Example:
<!-- run -->

```cangjie
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

main() {
    let expect1 = "/tmp/server1.sock"
    let expect2 = "\u{0}/tmp/server1.sock"
    let udsa1_1: UnixSocketAddress = UnixSocketAddress("/tmp/server1.sock")
    let udsa2_1: UnixSocketAddress = UnixSocketAddress("/tmp/server1.sock".toArray())
    let udsa2_2: UnixSocketAddress = UnixSocketAddress("/tmp/server1.sock\u{0}\u{0}".toArray())
    let udsa3_1: UnixSocketAddress = UnixSocketAddress("\u{0}/tmp/server1.sock")
    let udsa4_1: UnixSocketAddress = UnixSocketAddress("\u{0}/tmp/server1.sock".toArray())
    let udsa4_2: UnixSocketAddress = UnixSocketAddress("\u{0}/tmp/server1.sock\u{0}\u{0}".toArray())
    @Assert(udsa1_1.toString(), expect1)
    @Assert(udsa2_1.toString(), expect1)
    @Assert(udsa2_2.toString(), expect1)
    @Assert(udsa3_1.toString(), expect2)
    @Assert(udsa1_1, udsa2_1)
    @Assert(udsa1_1, udsa2_2)
    @Assert(udsa3_1, udsa4_1)
    @Assert(udsa3_1, udsa4_2)
    @Assert(udsa4_1.toString(), expect2)
    @Assert(udsa4_2.toString(), expect2)

    try {
        UnixSocketAddress("/tmp/server1\u{0}.sock")
    } catch (e: IllegalArgumentException) {
        @Assert(true)
    }

    try {
        UnixSocketAddress("/tmp/server1.sock\u{0}\u{0}")
    } catch (e: IllegalArgumentException) {
        @Assert(true)
    }
    try {
        UnixSocketAddress("\u{0}/tmp/server1.sock\u{0}\u{0}")
    } catch (e: IllegalArgumentException) {
        @Assert(true)
    }
    try {
        UnixSocketAddress("/tmp/server1\u{0}.sock".toArray())
    } catch (e: IllegalArgumentException) {
        @Assert(true)
    }
    return
}
```

### operator func ==(UnixSocketAddress)

```cangjie
public operator func ==(rhs: UnixSocketAddress): Bool
```

Function: Determines whether two [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) objects are equal.

Parameters:

- rhs: [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) - The [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) object to compare.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the two [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) objects are equal; otherwise, returns `false`.

### operator func !=(UnixSocketAddress)

```cangjie
public operator func !=(rhs: UnixSocketAddress): Bool
```

Function: Determines whether two [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) objects are not equal.

Parameters:

- rhs: [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) - The [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) object to compare.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the two [UnixSocketAddress](net_package_classes.md#class-unixsocketaddress) objects are not equal; otherwise, returns `false`.

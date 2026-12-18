/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package std.net

import std.binary.*
import std.convert.*

const IPV4_ADDRESS_LEN: Int64 = 4
const IPV6_ADDRESS_LEN: Int64 = 16
const IPV6_HEXTET_LEN: Int64 = 2

sealed abstract class IPAddress <: ToString & Equatable<IPAddress> & Hashable & BigEndianOrder<IPAddress> {
    public prop size: Int64 {
        get() {
            match (this) {
                case v4: IPv4Address => 4
                case v6: IPv6Address => 16
                case _ => 0
            }
        }
    }

    public prop hostName: ?String {
        get() {
            throw UnsupportedException("Current not supported.")
        }
    }

    // parse a address string into IPAddress
    public static func parse(s: String): IPAddress {
        for (b in s) {
            match (b) {
                case b'.' => return parseIPv4(s, s).unwrap()
                case b':' => return parseIPv6(s, s).unwrap()
                case b'%' => throw IllegalFormatException("Missing IPv6 address: ${s}.")
                case _ => ()
            }
        }
        throw IllegalFormatException("Unable to parse IP: '${s}'.")
    }

    public static func tryParse(s: String): ?IPAddress {
        for (b in s) {
            match (b) {
                case b'.' => match (parseIPv4(s, s)) {
                    case Ok(v) => return Some(v)
                    case _ => return None
                }
                case b':' => match (parseIPv6(s, s)) {
                    case Ok(v) => return Some(v)
                    case _ => return None
                }
                case b'%' => return None
                case _ => ()
            }
        }
        return None
    }

    // resolve domain
    public static func resolve(family: AddressFamily, domain: String): Array<IPAddress> {
        match (IPAddress.tryParse(domain)) {
            case Some(ip) =>
                // A literal address must also satisfy the requested family, consistent
                // with the getaddrinfo path below. The `is` type checks are side
                // effect free, as required on the right operand of `&&` (G.EXP.03).
                if (family == AddressFamily.INET && !(ip is IPv4Address)) {
                    return []
                }
                if (family == AddressFamily.INET6 && !(ip is IPv6Address)) {
                    return []
                }
                return [ip]
            case _ =>
                if (!isDomainValid(domain)) {
                    return []
                }
                return resolveDomain(family, domain)
        }
    }

    public static func resolve(domain: String): Array<IPAddress> {
        return IPAddress.resolve(AddressFamily.UNSPEC, domain)
    }

    // get addr bytes
    public func getAddressBytes(): Array<Byte> {
        match (this) {
            case v4: IPv4Address =>
                let arr = Array<Byte>(4, repeat: 0)
                v4.writeBigEndian(arr)
                return arr
            case v6: IPv6Address =>
                let arr = Array<Byte>(IPV6_ADDRESS_LEN, repeat: 0)
                v6.writeBigEndian(arr)
                return arr
            case _ => return Array<Byte>()
        }
    }

    // is ipv4 addr
    public func isIPv4(): Bool {
        match (this) {
            case v4: IPv4Address => true
            case v6: IPv6Address => false
            case _ => throw Exception("Internal error: unexpected IPAddress type.")
        }
    }
    // is ipv6 addr
    public func isIPv6(): Bool {
        match (this) {
            case v4: IPv4Address => false
            case v6: IPv6Address => true
            case _ => throw Exception("Internal error: unexpected IPAddress type.")
        }
    }

    // either the IPv4 address "0.0.0.0" or the IPv6 address "::".
    public open func isUnspecified(): Bool {
        match (this) {
            case v4: IPv4Address => v4.isUnspecified()
            case v6: IPv6Address => v6.isUnspecified()
            case _ => false
        }
    }

    // Requirements for Internet Hosts -- Communication Layers (3.2.1.3 Addressing)
    // https://www.rfc-editor.org/rfc/rfc1122.html#section-3.2.1.3
    public open func isLoopback(): Bool {
        match (this) {
            case v4: IPv4Address => v4.isLoopback()
            case v6: IPv6Address => v6.isLoopback()
            case _ => false
        }
    }

    // Host Extensions for IP Multicasting (4. HOST GROUP ADDRESSES)
    // https://www.rfc-editor.org/rfc/rfc1112.html#section-4
    public open func isMulticast(): Bool
    // RFC 1918 allocates 10.0.0.0/8, 172.16.0.0/12, and 192.168.0.0/16 as
    // private IPv4 address subnets.
    public open func isPrivate(): Bool
    // Dynamic Configuration of IPv4 Link-Local Addresses
    // https://www.rfc-editor.org/rfc/rfc3927.html#section-2.1
    public open func isLinkLocal(): Bool
    // Whether the address is a global unicast IPv6 address or a public IPv4 address
    public open func isGlobalUnicast(): Bool

    // Obtains the IP prefix object based on the prefix length.
    public open func getPrefix(prefixLen: UInt8): IPPrefix {
        match (this) {
            case v4: IPv4Address => v4.getPrefix(prefixLen)
            case v6: IPv6Address => v6.getPrefix(prefixLen)
            case _ => throw Exception("Internal error: unexpected IPAddress type.")
        }
    }

    public open func writeBigEndian(buffer: Array<Byte>): Int64 {
        match (this) {
            case v4: IPv4Address => v4.writeBigEndian(buffer)
            case v6: IPv6Address => v6.writeBigEndian(buffer)
            case _ => throw Exception("Internal error: unexpected IPAddress type.")
        }
    }

    public static func readBigEndian(buffer: Array<Byte>): IPAddress {
        if (buffer.size == 4) {
            return IPv4Address(buffer[0], buffer[1], buffer[2], buffer[3])
        }
        if (buffer.size == 16) {
            return IPv6Address(buffer)
        }
        throw IllegalArgumentException("The buffer size must be 4 or 16.")
    }

    public operator func ==(other: IPAddress): Bool {
        match ((this, other)) {
            case (lv4: IPv4Address, rv4: IPv4Address) => lv4 == rv4
            case (lv6: IPv6Address, rv6: IPv6Address) => lv6 == rv6
            case _ => false
        }
    }
    public operator func !=(other: IPAddress): Bool {
        return !(this == other)
    }

    public func hashCode(): Int64 {
        var df = DefaultHasher()
        match (this) {
            case v4: IPv4Address => df.write(v4.toBits())
            case v6: IPv6Address => for (i in 0..v6._octets.size) {
                df.write(v6._octets[i])
                if (let Some(scopeId) <- v6.scopeId) {
                    df.write(scopeId)
                }
            }
            case _ => throw Exception("Internal error: unexpected IPAddress type.")
        }
        df.finish()
    }
}

func parseIPv4(address: String, origin: String): Result<IPv4Address> {
    if (address.size < 7) {
        return Err(IllegalFormatException("Failed to parse '${origin}': IPv4 address too short."))
    }
    if (address.size > 15) {
        return Err(IllegalFormatException("Failed to parse '${origin}': IPv4 address too long."))
    }

    var ip = Array<Byte>(IPV4_ADDRESS_LEN, repeat: 0)
    var cur = 0
    var s = address[cur..]
    var count = 0
    for (i in 0..ip.size) {
        match (parseNumber(s, 10, 1, 3, false, origin)) {
            case Ok((digit, bytes_read)) =>
                if (digit > 255) {
                    return Err(IllegalFormatException("Failed to parse '${origin}': IPv4 field value exceeds 255."))
                }
                ip[i] = UInt8(digit)
                s = s[bytes_read..]
                count++
                if (count == 4) {
                    break
                }
                if (s.size == 0) {
                    break
                }
                if (s[0] != b'.') {
                    return Err(IllegalFormatException("Failed to parse '${origin}': unexpected character."))
                }
                // skip the dot
                s = s[1..]
            case Err(e) => return Err(e)
        }
    }
    if (count != IPV4_ADDRESS_LEN) {
        return Err(IllegalFormatException("Failed to parse '${origin}': invalid IPv4 address."))
    }
    if (s.size != 0) {
        return Err(IllegalFormatException("Failed to parse '${origin}': unexpected character."))
    }

    return Ok(IPv4Address(ip[0], ip[1], ip[2], ip[3]))
}

// result, bytes_read
func parseNumber(part: String, radix: UInt32, minDigits: UInt8, maxDigits: UInt8, allowZeroPrefix: Bool, origin: String): Result<(UInt32, 
    Int64)> {
    if (part.size == 0) {
        return Err(IllegalFormatException("Failed to parse '${origin}': empty field part."))
    }
    var result = 0u32
    var digitCount = 0u8
    let hasLeadingZero = part[0] == b'0'

    for (i in 0..part.size) {
        match (part[i].toDigit(radix)) {
            case Some(digit) =>
                result *= radix
                result += digit
                digitCount += 1
                if (digitCount > maxDigits) {
                    return Err(
                        IllegalFormatException("Failed to parse '${origin}': field part width exceeds '${maxDigits}'."))
                }
            case _ => break
        }
    }
    if (digitCount < minDigits) {
        return Err(IllegalFormatException("Failed to parse '${origin}': each segment must have at least '${minDigits}' digit(s)."))
    } else if (!allowZeroPrefix && hasLeadingZero && digitCount > 1) {
        return Err(IllegalFormatException("Failed to parse '${origin}': leading zero not allowed."))
    } else {
        return Ok((result, Int64(digitCount)))
    }
}

func parseIPv6Scope(src: String, origin: String): Result<(String, ?UInt32)> {
    var scopeId: ?UInt32 = None
    var s = src
    if (let Some(v) <- origin.indexOf(b'%')) {
        let zone = s[v + 1..]
        scopeId = UInt32.tryParse(zone) ?? return Err(
            IllegalFormatException("Failed to parse '${origin}': IPv6 scope ID must be a valid UInt32 value."))
        s = s[..v]
    }
    return Ok((s, scopeId))
}

func expandIPv6Ellipsis(ip: Array<UInt8>, i: Int64, ellipsis: ?Int64, origin: String): Result<Array<UInt8>> {
    // IPv6 addresses are stored as 16 bytes; a "::" ellipsis expands to the missing zero bytes.
    if (i < IPV6_ADDRESS_LEN) {
        if (let Some(ellipsis_index) <- ellipsis) {
            let nb_zeros = IPV6_ADDRESS_LEN - i
            for (index in i - 1..=ellipsis_index : -1) {
                ip[index + nb_zeros] = ip[index]
            }
            for (index in ellipsis_index + nb_zeros - 1..=ellipsis_index : -1) {
                ip[index] = 0
            }
        } else {
            return Err(IllegalFormatException("Failed to parse '${origin}': address string too short."))
        }
    } else if (ellipsis.isSome()) {
        return Err(IllegalFormatException("Failed to parse '${origin}': not a valid network address."))
    }
    return Ok(ip)
}

func parseIPv6(src: String, origin: String): Result<IPv6Address> {
    if (src.size < 2) {
        return Err(IllegalFormatException("Failed to parse '${origin}': address string too short."))
    }
    var (s, scopeId) = match (parseIPv6Scope(src, origin)) {
        case Ok(v) => v
        case Err(e) => return Err(e)
    }

    var ellipsis: ?Int64 = None

    if (s.size >= 2 && s[0] == b':') {
        if (s[1] == b':') {
            ellipsis = 0
            s = s[2..]
            if (s.size == 0) {
                return Ok(IPv6Address.unspecified.scope(scopeId))
            }
        } else {
            return Err(IllegalFormatException("Failed to parse '${origin}': unexpected character, expected colon."))
        }
    }
    let res = innerParseIPv6(s, origin, ellipsis)
    if (res.isErr()) {
        return Err(res.unwrapErr())
    }
    let (_, o, i, e, ip) = res.unwrap()
    s = s[o..]
    ellipsis = e
    if (s.size != 0) {
        return Err(IllegalFormatException("Failed to parse '${origin}': extra characters at end of address."))
    }
    let fullIp = match (expandIPv6Ellipsis(ip, i, ellipsis, origin)) {
        case Ok(v) => v
        case Err(e) => return Err(e)
    }
    return Ok(IPv6Address(fullIp, scopeId: scopeId))
}

func parseIPv6Hextet(s: String, origin: String): Result<(UInt32, Int64)> {
    // Each IPv6 hextet is a hexadecimal field with at most four digits.
    match (parseNumber(s, 16, 0, 4, true, origin)) {
        case Ok((hex, read)) => return Ok((hex, read))
        case Err(e) => return Err(e)
    }
}

func validateMappedIPv4Position(i: Int64, ellipsis: ?Int64, origin: String): Result<Bool> {
    let mappedIPv4Start = IPV6_ADDRESS_LEN - IPV4_ADDRESS_LEN
    // The trailing IPv4 text overlaps the last hextet: its first octet has already
    // been consumed as a hextet, so the hextet being replaced begins at i - 2.
    let lastHextetStart = i - IPV6_HEXTET_LEN
    if (ellipsis.isNone() && lastHextetStart != mappedIPv4Start) {
        // Without "::" compression, an embedded IPv4 address must occupy the final
        // IPv4-sized suffix of the IPv6 byte array.
        return Err(IllegalFormatException("Failed to parse '${origin}': expected hex digits but got IPv4 address."))
    }
    if (lastHextetStart + IPV4_ADDRESS_LEN > IPV6_ADDRESS_LEN) {
        return Err(IllegalFormatException("Failed to parse '${origin}': too many hex fields."))
    }
    return Ok(true)
}

func parseMappedIPv4Suffix(src: String, s: String, bytes_read: Int64, origin: String): Result<IPv4Address> {
    return parseIPv4(src[src.size - s.size - bytes_read..], origin)
}

@OverflowWrapping
func innerParseIPv6(src: String, origin: String, e: ?Int64): Result<(Bool, Int64, Int64, ?Int64, Array<UInt8>)> {
    var ip = Array<UInt8>(IPV6_ADDRESS_LEN, repeat: 0)
    var s = src
    var i = 0
    var ellipsis = e
    while (i < IPV6_ADDRESS_LEN) {
        var bytes_read = 0
        var hextet = 0u32
        match (parseIPv6Hextet(s, origin)) {
            case Ok((hex, read)) =>
                hextet = hex
                bytes_read = read
            case Err(e) => return Err(e)
        }
        if (bytes_read == 0) {
            if (s[0] != b':') {
                return Err(IllegalFormatException("Failed to parse '${origin}': each field must have at least one digit."))
            }
            if (ellipsis.isSome()) {
                return Err(IllegalFormatException("Failed to parse '${origin}': IPv6 address can only have one ellipsis."))
            }
            ellipsis = i
            // the colon
            s = s[1..]
            if (s.size == 0) {
                break
            }
            continue
        }
        i += UInt16(hextet).writeBigEndian(ip[i..])
        s = s[bytes_read..]
        if (i == IPV6_ADDRESS_LEN || s.size == 0) {
            break
        }

        match (s[0]) {
            case ':' => s = s[1..]
            // if next byte is '.', may be is mapped-ipv4 addr
            case '.' =>
                let positionCheck = validateMappedIPv4Position(i, ellipsis, origin)
                if (positionCheck.isErr()) {
                    return Err(positionCheck.unwrapErr())
                }
                match (parseMappedIPv4Suffix(src, s, bytes_read, origin)) {
                    case Ok(ipv4) =>
                        let lastHextetStart = i - IPV6_HEXTET_LEN
                        // The IPv4 text follows a hextet prefix such as "::ffff"; replace the last hextet
                        // with the parsed IPv4 address and advance by one hextet.
                        ipv4.writeBigEndian(ip[lastHextetStart..])
                        i += IPV6_HEXTET_LEN
                        s = s[s.size..]
                    case Err(e) => return Err(e)
                }
                break
            case _ => return Err(IllegalFormatException("Failed to parse '${origin}': invalid character."))
        }
    }
    return Ok((true, src.size - s.size, i, ellipsis, ip))
}

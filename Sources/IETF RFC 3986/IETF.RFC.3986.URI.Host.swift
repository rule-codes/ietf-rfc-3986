public import Byte
public import IETF_RFC_4007
public import IETF_RFC_4291
public import IETF_RFC_791

#if Coder
    public import ASCII
    public import Binary
    import IETF_RFC_5952
#endif

extension IETF.RFC.`3986`.URI {

    @frozen public enum Host: Equatable, Hashable {

        case ipv4(IETF.RFC.`791`.IPv4.Address)

        case ipv6(IETF.RFC.`4007`.IPv6.Address)

        case registeredName(String)
    }
}

extension IETF.RFC.`3986`.URI.Host {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        try self.init(text: text, decodedFrom: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(text: String(decoding: bytes, as: UTF8.self), decodedFrom: bytes)
    }

    private init<Bytes: Swift::Collection>(text: String, decodedFrom bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        if let unit = text.utf8.first(where: { $0 >= 0x80 }) {
            throw Error.invalidCharacter(
                text,
                byte: IETF.RFC.`3986`.Grammar.notASCII(unit, in: bytes),
                reason: "non-ASCII byte in host"
            )
        }

        if text.utf8.first == 0x5B {
            guard text.utf8.last == 0x5D else {
                throw Error.invalidIPv6(text, reason: "Missing closing bracket")
            }
            self = .ipv6(try Self.scopedAddress(text.dropFirst().dropLast()))
            return
        }

        if text.utf8.allSatisfy({ $0 == 0x2E || (0x30...0x39).contains($0) }) {
            do throws(IETF.RFC.`791`.IPv4.Address.Error) {
                self = .ipv4(try IETF.RFC.`791`.IPv4.Address(ascii: text.utf8.lazy.map(Byte.init(bitPattern:))))
                return
            } catch {

            }
        }

        switch IETF.RFC.`3986`.Grammar.defect(
            in: text,
            decodedFrom: bytes,
            allowedRawByte: IETF.RFC.`3986`.Grammar.isRegNameChar
        ) {
        case nil:
            break

        case .percentEncoding(let reason):
            throw Error.invalidRegisteredName(text, reason: reason)

        case .notASCII(let byte), .refused(let byte):
            throw Error.invalidCharacter(
                text,
                byte: byte,
                reason: "Only unreserved, sub-delims, and percent-encoded allowed in registered name"
            )
        }

        self = .registeredName(IETF.RFC.`3986`.Grammar.lowercased(text))
    }

    private static func scopedAddress(_ text: Substring) throws(Error) -> IETF.RFC.`4007`.IPv6.Address {
        let percent = text.utf8.firstIndex(of: 0x25)

        let zone: IETF.RFC.`4007`.IPv6.Address.Zone?
        if let percent {
            var zoneText = text[text.utf8.index(after: percent)...]
            if zoneText.utf8.starts(with: "25".utf8) { zoneText = zoneText.dropFirst(2) }
            guard !zoneText.isEmpty else {
                throw Error.invalidIPv6(String(text), reason: "Missing zone identifier after '%25'")
            }
            do throws(IETF.RFC.`4007`.IPv6.Address.Zone.Error) {
                zone = try IETF.RFC.`4007`.IPv6.Address.Zone(Self.percentSignsDecoded(zoneText))
            } catch {
                throw Error.invalidIPv6(String(text), reason: "Invalid zone identifier")
            }
        } else {
            zone = nil
        }

        do throws(IETF.RFC.`4291`.IPv6.Address.Error) {
            let address = try IETF.RFC.`4291`.IPv6.Address(
                ascii: text[..<(percent ?? text.endIndex)].utf8.lazy.map(Byte.init(bitPattern:))
            )
            return IETF.RFC.`4007`.IPv6.Address(address: address, zone: zone)
        } catch {
            throw Error.invalidIPv6(String(text), reason: "Invalid IPv6 address")
        }
    }

    private static func percentSignsDecoded(_ text: Substring) -> String {
        var decoded = ""
        var remaining = text
        while let percent = remaining.utf8.firstIndex(of: 0x25) {
            decoded += remaining[...percent]
            remaining = remaining[remaining.utf8.index(after: percent)...]
            if remaining.utf8.starts(with: "25".utf8) { remaining = remaining.dropFirst(2) }
        }
        decoded += remaining
        return decoded
    }
}

extension IETF.RFC.`3986`.URI.Host {

    public var isLoopback: Bool {
        switch self {
        case .ipv4(let address):

            return address.octets.0.bitPattern == 127

        case .ipv6(let scopedAddress):
            return scopedAddress.address.is.loopback

        case .registeredName(let name):
            return name == "localhost"
        }
    }

    public var ipv4Address: IETF.RFC.`791`.IPv4.Address? {
        if case .ipv4(let address) = self {
            return address
        }
        return nil
    }

    public var ipv6ScopedAddress: IETF.RFC.`4007`.IPv6.Address? {
        if case .ipv6(let scopedAddress) = self {
            return scopedAddress
        }
        return nil
    }

    public var ipv6Address: IETF.RFC.`4291`.IPv6.Address? {
        if case .ipv6(let scopedAddress) = self {
            return scopedAddress.address
        }
        return nil
    }

    public var registeredNameValue: String? {
        if case .registeredName(let name) = self {
            return name
        }
        return nil
    }
}

#if Coder
    extension IETF.RFC.`3986`.URI.Host: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Host: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ host: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            Text.write(host) { buffer.append($0) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ host: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Text.write(host) { buffer.append($0.byte) }
        }
    }
#endif

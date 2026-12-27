public import Byte
public import IETF_RFC_4291
public import IETF_RFC_791

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    import IETF_RFC_5952
#endif

extension IETF.RFC.`3986`.URI {

    @frozen public enum Host: Equatable, Hashable {

        case ipv4(IETF.RFC.`791`.IPv4.Address)

        case ipv6(IETF.RFC.`4291`.IPv6.Address)

        case ipvFuture(IPvFuture)

        case registeredName(String)
    }
}

extension IETF.RFC.`3986`.URI.Host {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(text: string, decodedFrom: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(text: String(decoding: bytes, as: UTF8.self), decodedFrom: bytes)
    }

    private init<Bytes: Swift::Collection>(text: some StringProtocol, decodedFrom bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        if let unit = text.utf8.first(where: { $0 >= 0x80 }) {
            throw Error.invalidCharacter(
                String(text),
                byte: IETF.RFC.`3986`.Grammar.byte(of: unit, in: bytes),
                reason: "non-ASCII byte in host"
            )
        }

        if text.utf8.first == 0x5B {
            guard text.hasSuffix("]") else {
                throw Error.invalidIPv6(String(text), reason: "Missing closing bracket")
            }
            let literal = text.dropFirst().dropLast()
            self =
                if literal.utf8.first == 0x76 || literal.utf8.first == 0x56 {
                    .ipvFuture(try IPvFuture(literal: literal))
                } else {
                    .ipv6(try Self.address(literal))
                }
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
            throw Error.invalidRegisteredName(String(text), reason: reason)

        case .notASCII(let byte), .refused(let byte):
            throw Error.invalidCharacter(
                String(text),
                byte: byte,
                reason: "Only unreserved, sub-delims, and percent-encoded allowed in registered name"
            )
        }

        self = .registeredName(IETF.RFC.`3986`.Grammar.lowercasedHost(String(text)))
    }

    private static func address(_ text: some StringProtocol) throws(Error) -> IETF.RFC.`4291`.IPv6.Address {
        guard !text.utf8.contains(0x25) else {
            throw Error.invalidIPv6(String(text), reason: "A URI holds no zone identifier (RFC 9844)")
        }
        guard !text.utf8.contains(0x2E) || endsInIPv4Address(text) else {
            throw Error.invalidIPv6(String(text), reason: "Its last part is no IPv4 address")
        }
        do throws(IETF.RFC.`4291`.IPv6.Address.Error) {
            return try IETF.RFC.`4291`.IPv6.Address(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)))
        } catch {
            throw Error.invalidIPv6(String(text), reason: "Invalid IPv6 address")
        }
    }

    private static func endsInIPv4Address(_ text: some StringProtocol) -> Bool {
        let start = text.lastIndex(of: ":").map { text.index(after: $0) } ?? text.startIndex
        do throws(IETF.RFC.`791`.IPv4.Address.Error) {
            _ = try IETF.RFC.`791`.IPv4.Address(ascii: text[start...].utf8.lazy.map(Byte.init(bitPattern:)))
            return true
        } catch {
            return false
        }
    }
}

extension IETF.RFC.`3986`.URI.Host {

    public var isLoopback: Bool {
        switch self {
        case .ipv4(let address):

            return address.octets.0.bitPattern == 127

        case .ipv6(let address):
            return address.is.loopback

        case .ipvFuture:
            return false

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

    public var ipv6Address: IETF.RFC.`4291`.IPv6.Address? {
        if case .ipv6(let address) = self {
            return address
        }
        return nil
    }

    public var ipvFuture: IPvFuture? {
        if case .ipvFuture(let literal) = self {
            return literal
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

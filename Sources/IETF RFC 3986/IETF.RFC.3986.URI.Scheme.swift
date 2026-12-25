public import Byte

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
#endif

extension IETF.RFC.`3986`.URI {

    @frozen public struct Scheme: Equatable, Hashable {

        public let rawValue: String

        init(
            __unchecked _: Void,
            rawValue: String
        ) {
            self.rawValue = IETF.RFC.`3986`.Grammar.lowercased(rawValue)
        }
    }
}

extension IETF.RFC.`3986`.URI.Scheme {

    public typealias RawValue = String
}

extension IETF.RFC.`3986`.URI.Scheme: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`3986`.URI.Scheme: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`3986`.URI.Scheme {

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
        guard let first = text.utf8.first else {
            throw Error.empty
        }
        guard first < 0x80 else {
            throw Error.invalidStart(text, byte: IETF.RFC.`3986`.Grammar.notASCII(first, in: bytes))
        }
        guard IETF.RFC.`3986`.Grammar.isAlpha(first) else {
            throw Error.invalidStart(text, byte: Byte(bitPattern: first))
        }

        if let unit = text.utf8.first(where: { !IETF.RFC.`3986`.Grammar.isSchemeChar($0) }) {
            throw Error.invalidCharacter(
                text,
                byte: unit < 0x80 ? Byte(bitPattern: unit) : IETF.RFC.`3986`.Grammar.notASCII(unit, in: bytes),
                reason: "Only letters, digits, +, -, . allowed"
            )
        }

        self.init(__unchecked: (), rawValue: text)
    }
}

extension IETF.RFC.`3986`.URI.Scheme {

    public static let http = Self(__unchecked: (), rawValue: "http")

    public static let https = Self(__unchecked: (), rawValue: "https")

    public static let ftp = Self(__unchecked: (), rawValue: "ftp")

    public static let ftps = Self(__unchecked: (), rawValue: "ftps")

    public static let file = Self(__unchecked: (), rawValue: "file")

    public static let ws = Self(__unchecked: (), rawValue: "ws")

    public static let wss = Self(__unchecked: (), rawValue: "wss")

    public static let mailto = Self(__unchecked: (), rawValue: "mailto")

    public static let data = Self(__unchecked: (), rawValue: "data")
}

extension IETF.RFC.`3986`.URI.Scheme {

    public var value: String { rawValue }

    public var isSecure: Bool {
        switch rawValue {
        case "https", "wss", "ftps":
            return true

        default:
            return false
        }
    }

    public var isHTTP: Bool {
        rawValue == "http" || rawValue == "https"
    }

    public var defaultPort: IETF.RFC.`3986`.URI.Port? {
        switch rawValue {
        case "http": return .http
        case "https": return .https
        case "ftp": return .ftp
        case "ftps": return .ftps
        case "ws": return .http
        case "wss": return .https
        case "ldap": return .ldap
        default: return nil
        }
    }
}

extension IETF.RFC.`3986`.URI.Scheme: Comparable {
    public static func < (lhs: IETF.RFC.`3986`.URI.Scheme, rhs: IETF.RFC.`3986`.URI.Scheme) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

#if Coder
    extension IETF.RFC.`3986`.URI.Scheme: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Scheme: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            for byte in value.description.utf8 { buffer.append(ASCII.Code(byte)) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            for byte in value.description.utf8 { buffer.append(Byte(bitPattern: byte)) }
        }
    }
#endif

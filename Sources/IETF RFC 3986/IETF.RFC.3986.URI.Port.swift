public import Byte

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
#endif

extension IETF.RFC.`3986`.URI {

    @frozen public struct Port: Equatable, Hashable {

        public let value: UInt16

        init(
            __unchecked _: Void,
            value: UInt16
        ) {
            self.value = value
        }
    }
}

extension IETF.RFC.`3986`.URI.Port {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let text = String(decoding: bytes, as: UTF8.self)
        guard !text.isEmpty else {
            throw Error.empty
        }

        var result: UInt32 = 0
        for unit in text.utf8 {
            guard unit < 0x80 else {
                throw Error.invalidCharacter(text, byte: IETF.RFC.`3986`.Grammar.notASCII(unit, in: bytes))
            }
            guard (0x30...0x39).contains(unit) else {
                throw Error.invalidCharacter(text, byte: Byte(bitPattern: unit))
            }
            result = result * 10 + UInt32(unit - 0x30)
            guard result <= UInt32(UInt16.max) else {
                throw Error.overflow(text)
            }
        }

        self.init(__unchecked: (), value: UInt16(result))
    }
}

extension IETF.RFC.`3986`.URI.Port: Swift::RawRepresentable {

    public typealias RawValue = UInt16

    public var rawValue: UInt16 {
        value
    }

    public init?(rawValue: UInt16) {
        self.init(__unchecked: (), value: rawValue)
    }
}
extension IETF.RFC.`3986`.URI.Port: CustomStringConvertible {
    public var description: String {
        String(value)
    }
}

extension IETF.RFC.`3986`.URI.Port {

    public init(_ value: UInt16) {
        self.init(__unchecked: (), value: value)
    }
}

extension IETF.RFC.`3986`.URI.Port {

    public static let http = Self(80)

    public static let https = Self(443)

    public static let ftp = Self(21)

    public static let ftps = Self(990)

    public static let ssh = Self(22)

    public static let telnet = Self(23)

    public static let smtp = Self(25)

    public static let dns = Self(53)

    public static let dhcpServer = Self(67)

    public static let dhcpClient = Self(68)

    public static let pop3 = Self(110)

    public static let imap = Self(143)

    public static let snmp = Self(161)

    public static let ldap = Self(389)

    public static let ldaps = Self(636)

    public static let mysql = Self(3306)

    public static let postgresql = Self(5432)

    public static let redis = Self(6379)

    public static let mongodb = Self(27017)
}

extension IETF.RFC.`3986`.URI.Port {

    public var isWellKnown: Bool {
        value < 1024
    }

    public var isRegistered: Bool {
        value >= 1024 && value < 49152
    }

    public var isDynamic: Bool {
        value >= 49152
    }
}

extension IETF.RFC.`3986`.URI.Port: ExpressibleByIntegerLiteral {

    public init(integerLiteral value: UInt16) {
        self.init(value)
    }
}

extension IETF.RFC.`3986`.URI.Port: Comparable {
    public static func < (lhs: IETF.RFC.`3986`.URI.Port, rhs: IETF.RFC.`3986`.URI.Port) -> Bool {
        lhs.value < rhs.value
    }
}

#if Coder
    extension IETF.RFC.`3986`.URI.Port: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Port: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            for byte in String(value.value).utf8 { buffer.append(ASCII.Code(byte)) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.append(contentsOf: String(value.value).utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif

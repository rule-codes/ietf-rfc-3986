public import Byte

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
#endif

extension IETF.RFC.`3986`.URI {

    @frozen public struct Fragment: Equatable, Hashable {

        public let rawValue: String

        init(
            __unchecked _: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`3986`.URI.Fragment {

    public typealias RawValue = String
}

extension IETF.RFC.`3986`.URI.Fragment: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`3986`.URI.Fragment {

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
        switch IETF.RFC.`3986`.Grammar.defect(
            in: text,
            decodedFrom: bytes,
            allowedRawByte: IETF.RFC.`3986`.Grammar.isQueryOrFragmentChar
        ) {
        case nil:
            break

        case .notASCII(let byte):
            throw Error.invalidCharacter(text, byte: byte, reason: "non-ASCII byte in fragment")

        case .percentEncoding(let reason):
            throw Error.invalidPercentEncoding(text, reason: reason)

        case .refused(let byte):
            switch byte.bitPattern {
            case 0x23:
                throw Error.containsHash(text)

            case 0x0A, 0x0D:
                throw Error.containsNewline(text)

            default:
                throw Error.invalidCharacter(text, byte: byte, reason: "byte outside the fragment rule of RFC 3986 section 3.5")
            }
        }

        self.init(__unchecked: (), rawValue: text)
    }
}

extension IETF.RFC.`3986`.URI.Fragment: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`3986`.URI.Fragment {

    public var value: String { rawValue }

    public var string: String {
        rawValue
    }

    public var isEmpty: Bool {
        rawValue.isEmpty
    }
}

#if Coder
    extension IETF.RFC.`3986`.URI.Fragment: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Fragment: ASCII.Serializable, Binary.Serializable {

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

public import Byte

extension IETF.RFC.`3986`.URI {

    @frozen public struct Userinfo: Sendable, Equatable, Hashable {

        public let rawValue: String

        init(
            __unchecked _: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`3986`.URI.Userinfo {

    public typealias RawValue = String
}

extension IETF.RFC.`3986`.URI.Userinfo: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`3986`.URI.Userinfo {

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
            allowedRawByte: IETF.RFC.`3986`.Grammar.isUserinfoChar
        ) {
        case nil:
            self.init(__unchecked: (), rawValue: text)

        case .notASCII(let byte):
            throw Error.invalidCharacter(text, byte: byte, reason: "non-ASCII byte in userinfo")

        case .percentEncoding(let reason):
            throw Error.invalidPercentEncoding(text, reason: reason)

        case .refused(let byte):
            throw Error.invalidCharacter(
                text,
                byte: byte,
                reason: "Only unreserved, sub-delims, ':', and percent-encoded allowed"
            )
        }
    }
}

extension IETF.RFC.`3986`.URI.Userinfo: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`3986`.URI.Userinfo {

    public var user: String {
        if let colonIndex = rawValue.firstIndex(of: ":") {
            return String(rawValue[..<colonIndex])
        }
        return rawValue
    }

    public var password: String? {
        guard let colonIndex = rawValue.firstIndex(of: ":") else {
            return nil
        }
        let afterColon = rawValue.index(after: colonIndex)
        return afterColon < rawValue.endIndex ? String(rawValue[afterColon...]) : nil
    }
}

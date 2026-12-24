public import Byte

#if Coder
    public import ASCII
    public import Binary
#endif

extension IETF.RFC.`3986`.URI {

    @frozen public struct Authority: Equatable, Hashable {

        public let userinfo: IETF.RFC.`3986`.URI.Userinfo?

        public let host: IETF.RFC.`3986`.URI.Host

        public let port: IETF.RFC.`3986`.URI.Port?

        // swift-linter:disable:next raw concept
        // REASON: port = *DIGIT allows a number that URI.Port cannot hold; these are its digits exactly as written.
        public let unheldPort: String?

        init(
            __unchecked _: Void,
            userinfo: IETF.RFC.`3986`.URI.Userinfo?,
            host: IETF.RFC.`3986`.URI.Host,
            port: IETF.RFC.`3986`.URI.Port?,
            unheldPort: String? = nil
        ) {
            self.userinfo = userinfo
            self.host = host
            self.port = port
            self.unheldPort = unheldPort
        }

        public init(
            userinfo: IETF.RFC.`3986`.URI.Userinfo? = nil,
            host: IETF.RFC.`3986`.URI.Host,
            port: IETF.RFC.`3986`.URI.Port? = nil
        ) {
            self.init(__unchecked: (), userinfo: userinfo, host: host, port: port)
        }
    }
}

extension IETF.RFC.`3986`.URI.Authority {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(String(decoding: bytes, as: UTF8.self))
    }

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        var remaining = Substring(text)

        let userinfo: IETF.RFC.`3986`.URI.Userinfo?
        if let atIndex = remaining.firstIndex(of: "@") {
            do throws(IETF.RFC.`3986`.URI.Userinfo.Error) {
                userinfo = try IETF.RFC.`3986`.URI.Userinfo(remaining[..<atIndex])
            } catch {
                throw Error.invalidUserinfo(String(remaining[..<atIndex]), underlying: error)
            }
            remaining = remaining[remaining.index(after: atIndex)...]
        } else {
            userinfo = nil
        }

        let hostText: Substring
        let portText: Substring?
        if remaining.hasPrefix("[") {
            guard let closeBracket = remaining.firstIndex(of: "]") else {
                throw Error.unterminatedIPv6(text)
            }
            hostText = remaining[...closeBracket]
            let suffix = remaining[remaining.index(after: closeBracket)...]
            guard suffix.isEmpty || suffix.hasPrefix(":") else {
                throw Error.invalidCharactersAfterIPv6(String(suffix))
            }
            portText = suffix.isEmpty ? nil : suffix.dropFirst()
        } else if let colonIndex = remaining.lastIndex(of: ":") {
            hostText = remaining[..<colonIndex]
            portText = remaining[remaining.index(after: colonIndex)...]
        } else {
            hostText = remaining
            portText = nil
        }

        var port: IETF.RFC.`3986`.URI.Port?
        var unheldPort: String?
        if let portText, !portText.isEmpty {
            guard portText.utf8.allSatisfy({ (0x30...0x39).contains($0) }) else {
                throw Error.invalidPort(String(portText))
            }
            if let number = UInt16(portText) {
                port = IETF.RFC.`3986`.URI.Port(number)
            } else {
                unheldPort = String(portText)
            }
        }

        let host: IETF.RFC.`3986`.URI.Host
        do throws(IETF.RFC.`3986`.URI.Host.Error) {
            host = try IETF.RFC.`3986`.URI.Host(hostText)
        } catch {
            throw Error.invalidHost(String(hostText), underlying: error)
        }

        self.init(__unchecked: (), userinfo: userinfo, host: host, port: port, unheldPort: unheldPort)
    }
}

extension IETF.RFC.`3986`.URI.Authority.Error {
    public var description: String {
        switch self {
        case .invalidUserinfo(let value, _):
            return "Invalid userinfo: '\(value)'"

        case .invalidHost(let value, _):
            return "Invalid host: '\(value)'"

        case .invalidPort(let value):
            return "Invalid port: '\(value)'"

        case .unterminatedIPv6(let value):
            return "Unterminated IPv6 address in: '\(value)'"

        case .invalidCharactersAfterIPv6(let value):
            return "Invalid characters after IPv6 address: '\(value)'"
        }
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.invalidUserinfo(let l, _), .invalidUserinfo(let r, _)): l == r
        case (.invalidHost(let l, _), .invalidHost(let r, _)): l == r
        case (.invalidPort(let l), .invalidPort(let r)): l == r
        case (.unterminatedIPv6(let l), .unterminatedIPv6(let r)): l == r
        case (.invalidCharactersAfterIPv6(let l), .invalidCharactersAfterIPv6(let r)): l == r
        default: false
        }
    }
}

#if Coder
    extension IETF.RFC.`3986`.URI.Authority: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Authority: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ authority: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            if let userinfo = authority.userinfo {
                IETF.RFC.`3986`.URI.Userinfo.serialize(userinfo, into: &buffer)
                buffer.append(ASCII.Code.commercialAt)
            }

            IETF.RFC.`3986`.URI.Host.serialize(authority.host, into: &buffer)

            if let port = authority.port?.description ?? authority.unheldPort {
                buffer.append(ASCII.Code.colon)
                for byte in port.utf8 { buffer.append(ASCII.Code(byte)) }
            }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ authority: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            if let userinfo = authority.userinfo {
                IETF.RFC.`3986`.URI.Userinfo.serialize(userinfo, into: &buffer)
                buffer.append(ASCII.Code.commercialAt.byte)
            }

            IETF.RFC.`3986`.URI.Host.serialize(authority.host, into: &buffer)

            if let port = authority.port?.description ?? authority.unheldPort {
                buffer.append(ASCII.Code.colon.byte)
                buffer.append(contentsOf: port.utf8.lazy.map(Byte.init(bitPattern:)))
            }
        }
    }

    extension IETF.RFC.`3986`.URI.Authority {

        var text: String {
            var text = ""
            if let userinfo {
                text += userinfo.description
                text += "@"
            }
            IETF.RFC.`3986`.URI.Host.Text.write(host) { text.unicodeScalars.append(Unicode.Scalar($0.underlying)) }
            if let port = port?.description ?? unheldPort {
                text += ":"
                text += port
            }
            return text
        }
    }
#endif

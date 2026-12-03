extension IETF.RFC.`3986`.URI {
    public enum Canonicalization {}
}

#if Coder
    import Byte

    extension IETF.RFC.`3986`.URI {

        /// This URI with its host and port replaced by `authority`'s.
        ///
        /// The userinfo is kept: `authority`'s when it has one, otherwise this URI's, so
        /// `https://user@example.com/` becomes `https://user@canonical.com/`.
        public func canonical(
            authority: IETF.RFC.`3986`.URI.Authority
        ) throws(IETF.RFC.`3986`.URI.Canonicalization.Error) -> IETF.RFC.`3986`.URI {
            if let port = authority.port, port.value == 0 {
                throw .port(.range(0))
            }

            var value = ""
            if let scheme = self.scheme {
                value += "\(scheme.value):"
            }
            var host: [Byte] = []
            IETF.RFC.`3986`.URI.Host.serialize(authority.host, into: &host)
            value += "//"
            if let userinfo = authority.userinfo ?? self.userinfo {
                value += "\(userinfo.description)@"
            }
            value += String(decoding: host, as: UTF8.self)
            if let port = authority.port {
                value += ":\(port.value)"
            }
            value += self.path?.description ?? ""
            if let query = self.query {
                value += "?\(query.description)"
            }
            if let fragment = self.fragment {
                value += "#\(fragment.value)"
            }

            return IETF.RFC.`3986`.URI(unchecked: value)
        }
    }
#endif

extension IETF.RFC.`3986`.URI.Canonicalization {

    /// The authority `text` spells as `host` or `host:port`, with the reason it spells none.
    public static func authority(
        _ text: String
    ) throws(IETF.RFC.`3986`.URI.Canonicalization.Error) -> IETF.RFC.`3986`.URI.Authority {
        guard !text.isEmpty else {
            throw .host(.empty)
        }

        do throws(IETF.RFC.`3986`.URI.Authority.Error) {
            return try IETF.RFC.`3986`.URI.Authority(text)
        } catch {
            if let port = Self.port(in: text) {
                if let value = Int(port) {
                    throw .port(.range(value))
                }
                throw .port(.invalid(port))
            }
            throw .host(.invalid(text))
        }
    }

    private static func port(in authority: String) -> String? {
        if authority.hasPrefix("[") {
            guard let close = authority.firstIndex(of: "]") else {
                return nil
            }
            let suffix = authority[authority.index(after: close)...]
            guard suffix.first == ":" else {
                return nil
            }
            return String(suffix.dropFirst())
        }

        guard let colon = authority.firstIndex(of: ":") else {
            return nil
        }
        return String(authority[authority.index(after: colon)...])
    }
}

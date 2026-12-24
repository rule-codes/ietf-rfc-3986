extension IETF.RFC.`3986`.URI {
    @frozen public enum Canonicalization {}
}

#if Coder
    extension IETF.RFC.`3986`.URI {

        public func canonical(
            authority: IETF.RFC.`3986`.URI.Authority
        ) throws(IETF.RFC.`3986`.URI.Canonicalization.Error) -> IETF.RFC.`3986`.URI {
            if let port = authority.port, port.value == 0 {
                throw .port(.range(0))
            }
            if let unheld = authority.unheldPort {
                throw IETF.RFC.`3986`.URI.Canonicalization.refusal(ofUnheldPort: unheld)
            }

            if let path, !path.isAbsolute, !path.isEmpty {
                throw .path(.unrooted(path.description))
            }

            let authority = IETF.RFC.`3986`.URI.Authority(
                userinfo: authority.userinfo ?? self.userinfo,
                host: authority.host,
                port: authority.port
            )
            return IETF.RFC.`3986`.URI(
                unchecked: Self.text(
                    scheme: scheme?.value,
                    authority: authority.text,
                    path: path?.description ?? "",
                    query: query?.description,
                    fragment: fragment?.value
                )
            )
        }
    }
#endif

extension IETF.RFC.`3986`.URI.Canonicalization {

    public static func authority(
        _ text: String
    ) throws(IETF.RFC.`3986`.URI.Canonicalization.Error) -> IETF.RFC.`3986`.URI.Authority {
        guard !text.isEmpty else {
            throw .host(.empty)
        }

        let authority: IETF.RFC.`3986`.URI.Authority
        do throws(IETF.RFC.`3986`.URI.Authority.Error) {
            authority = try IETF.RFC.`3986`.URI.Authority(text)
        } catch {
            if let port = Self.port(in: text) {
                if let value = Int(port) {
                    throw .port(.range(value))
                }
                throw .port(.invalid(port))
            }
            throw .host(.invalid(text))
        }
        if let unheld = authority.unheldPort {
            throw refusal(ofUnheldPort: unheld)
        }
        guard authority.host != .registeredName("") else {
            throw .host(.empty)
        }
        return authority
    }

    static func refusal(ofUnheldPort digits: String) -> IETF.RFC.`3986`.URI.Canonicalization.Error {
        guard let value = Int(digits) else { return .port(.invalid(digits)) }
        return .port(.range(value))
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

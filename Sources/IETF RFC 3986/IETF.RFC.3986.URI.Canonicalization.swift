extension IETF.RFC.`3986`.URI {
    public enum Canonicalization {}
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
                throw IETF.RFC.`3986`.URI.Canonicalization.refusal(ofPort: unheld)
            }

            let path = self.path
            if !path.isAbsolute, !path.isEmpty {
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
                    path: path.description,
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
            if case .invalidPort(let port) = error { throw refusal(ofPort: port) }
            throw .host(.invalid(text))
        }
        if let unheld = authority.unheldPort {
            throw refusal(ofPort: unheld)
        }
        guard authority.host != .registeredName("") else {
            throw .host(.empty)
        }
        return authority
    }

    static func refusal(ofPort digits: String) -> IETF.RFC.`3986`.URI.Canonicalization.Error {
        guard let value = Int(digits) else { return .port(.invalid(digits)) }
        return .port(.range(value))
    }
}

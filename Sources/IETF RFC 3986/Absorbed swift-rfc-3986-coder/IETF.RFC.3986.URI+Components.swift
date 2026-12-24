#if Coder
    import Byte

    extension IETF.RFC.`3986`.URI {

        public init(
            scheme: IETF.RFC.`3986`.URI.Scheme,
            authority: IETF.RFC.`3986`.URI.Authority,
            path: IETF.RFC.`3986`.URI.Path,
            query: IETF.RFC.`3986`.URI.Query? = nil,
            fragment: IETF.RFC.`3986`.URI.Fragment? = nil
        ) throws(IETF.RFC.`3986`.Error) {
            try Self.requireRooted(path.description)
            self.init(
                unchecked: Self.text(
                    scheme: scheme.value,
                    authority: authority.text,
                    path: path.description,
                    query: query?.description,
                    fragment: fragment?.value
                )
            )
        }
    }
#endif

extension IETF.RFC.`3986`.URI.Cache {

    struct ParsedComponents {
        let scheme: String?
        let authority: String?
        let userinfo: String?
        // swift-linter:disable:next raw concept
        // REASON: the host text as the lexical scan of RFC 3986 section 3.2.2 finds it; URI.Host is built from it after validation.
        let host: String?
        // swift-linter:disable:next raw concept
        // REASON: the port number as the lexical scan of RFC 3986 section 3.2.3 finds it; URI.Port is built from it after validation.
        let port: UInt16?
        // swift-linter:disable:next raw concept
        // REASON: the path text as the lexical scan of RFC 3986 section 3.3 finds it; URI.Path is built from it after validation.
        let path: String?
        let query: String?
        let fragment: String?
    }
}

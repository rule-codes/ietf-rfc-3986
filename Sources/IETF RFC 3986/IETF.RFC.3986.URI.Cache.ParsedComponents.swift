extension IETF.RFC.`3986`.URI.Cache {

    struct ParsedComponents {
        let scheme: Substring?
        let authority: Substring?
        let userinfo: Substring?
        // swift-linter:disable:next raw concept
        // REASON: the host text as the lexical scan of RFC 3986 section 3.2.2 finds it; URI.Host is built from it after validation.
        let host: Substring?
        // swift-linter:disable:next raw concept
        // REASON: the port digits as the lexical scan of RFC 3986 section 3.2.3 finds them; URI.Port is built from them where it can hold the number.
        let port: Substring?
        // swift-linter:disable:next raw concept
        // REASON: the path text as the lexical scan of RFC 3986 section 3.3 finds it; URI.Path is built from it after validation.
        let path: Substring?
        let query: Substring?
        let fragment: Substring?
    }
}

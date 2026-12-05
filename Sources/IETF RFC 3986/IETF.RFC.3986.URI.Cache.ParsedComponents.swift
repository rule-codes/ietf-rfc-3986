extension IETF.RFC.`3986`.URI.Cache {

    struct ParsedComponents {
        let scheme: String?
        let authority: String?
        let userinfo: String?
        let host: String?
        let port: UInt16?
        let path: String?
        let query: String?
        let fragment: String?
    }
}

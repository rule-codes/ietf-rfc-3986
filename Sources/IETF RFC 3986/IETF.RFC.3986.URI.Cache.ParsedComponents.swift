extension IETF.RFC.`3986`.URI.Cache {

    struct ParsedComponents {
        let scheme: Substring?
        let authority: Substring?
        let userinfo: Substring?
        let hostText: Substring?
        let portText: Substring?
        let pathText: Substring
        let query: Substring?
        let fragment: Substring?
        var host: IETF.RFC.`3986`.URI.Host?
    }
}

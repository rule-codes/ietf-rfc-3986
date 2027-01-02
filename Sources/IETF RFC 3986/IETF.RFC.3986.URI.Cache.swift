extension IETF.RFC.`3986`.URI {

    @usableFromInline final class Cache: Sendable {
        let value: String
        let components: ParsedComponents

        convenience init(value: String) {
            self.init(value: value, components: Self.parseURI(value))
        }

        init(value: String, components: ParsedComponents) {
            self.value = value
            self.components = components
        }
    }
}

extension IETF.RFC.`3986`.URI.Cache {

    var scheme: IETF.RFC.`3986`.URI.Scheme? { Self.parsed(components.scheme) { try IETF.RFC.`3986`.URI.Scheme($0) } }
    var userinfo: IETF.RFC.`3986`.URI.Userinfo? { Self.parsed(components.userinfo) { try IETF.RFC.`3986`.URI.Userinfo($0) } }
    var host: IETF.RFC.`3986`.URI.Host? { components.host ?? Self.parsed(components.hostText) { try IETF.RFC.`3986`.URI.Host($0) } }
    var port: IETF.RFC.`3986`.URI.Port? { components.portText.flatMap { UInt16($0) }.map { IETF.RFC.`3986`.URI.Port($0) } }
    var path: IETF.RFC.`3986`.URI.Path { Self.parsed(components.pathText) { try IETF.RFC.`3986`.URI.Path($0) } ?? .empty }
    var query: IETF.RFC.`3986`.URI.Query? { Self.parsed(components.query) { try IETF.RFC.`3986`.URI.Query($0) } }
    var fragment: IETF.RFC.`3986`.URI.Fragment? { Self.parsed(components.fragment) { try IETF.RFC.`3986`.URI.Fragment($0) } }
}

extension IETF.RFC.`3986`.URI.Cache {

    private static func parsed<Value, Failure: Swift::Error>(
        _ string: Substring?,
        _ makeValue: (Substring) throws(Failure) -> Value
    ) -> Value? {
        guard let string else { return nil }
        do throws(Failure) {
            return try makeValue(string)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`3986`.URI.Cache {

    fileprivate static func parseURI(_ text: String) -> ParsedComponents {
        var scheme: Substring?
        var authority: Substring?
        var query: Substring?
        var fragment: Substring?

        var remaining = Substring(text)

        if let fragmentIndex = remaining.firstIndex(of: "#") {
            fragment = remaining[remaining.index(after: fragmentIndex)...]
            remaining = remaining[..<fragmentIndex]
        }

        if let queryIndex = remaining.firstIndex(of: "?") {
            query = remaining[remaining.index(after: queryIndex)...]
            remaining = remaining[..<queryIndex]
        }

        if let colonIndex = remaining.firstIndex(of: ":"),
            colonIndex > remaining.startIndex,
            !remaining[..<colonIndex].contains("/")
        {
            scheme = remaining[..<colonIndex]
            remaining = remaining[remaining.index(after: colonIndex)...]
        }

        if remaining.hasPrefix("//") {
            let afterSlashes = remaining.dropFirst(2)
            if let slash = afterSlashes.firstIndex(of: "/") {
                authority = afterSlashes[..<slash]
                remaining = afterSlashes[slash...]
            } else {
                authority = afterSlashes
                remaining = ""
            }
        }

        let path = remaining

        var userinfo: Substring?
        var host: Substring?
        var port: Substring?
        if let authority {
            (userinfo, host, port) = parseAuthority(authority)
        }

        return ParsedComponents(
            scheme: scheme,
            authority: authority,
            userinfo: userinfo,
            hostText: host,
            portText: port,
            pathText: path,
            query: query,
            fragment: fragment
        )
    }

    fileprivate static func parseAuthority(
        _ authority: Substring
    ) -> (userinfo: Substring?, host: Substring, port: Substring?) {
        var remaining = authority
        var userinfo: Substring?

        if let atIndex = remaining.lastIndex(of: "@") {
            userinfo = remaining[..<atIndex]
            remaining = remaining[remaining.index(after: atIndex)...]
        }

        if let colonIndex = remaining.lastIndex(of: ":") {
            let written = remaining[remaining.index(after: colonIndex)...]
            if written.utf8.allSatisfy({ (0x30...0x39).contains($0) }) {
                return (userinfo, remaining[..<colonIndex], written)
            }
        }

        return (userinfo, remaining, nil)
    }
}

extension IETF.RFC.`3986`.URI.Cache {

    static func validated(_ string: String) throws(IETF.RFC.`3986`.Error) -> ParsedComponents {
        if string.isEmpty { return parseURI(string) }
        guard let components = _parseAndValidate(string) else {
            throw IETF.RFC.`3986`.Error.invalidURI(string)
        }
        return components
    }

    static func _parseAndValidate(_ string: String) -> ParsedComponents? {

        guard string.utf8.allSatisfy({ $0 < 0x80 }) else { return nil }

        var components = parseURI(string)

        if let scheme = components.scheme {
            guard IETF.RFC.`3986`.Grammar.isValidScheme(scheme.utf8) else { return nil }
        }

        if let userinfo = components.userinfo {
            guard
                IETF.RFC.`3986`.Grammar.isGrammarValid(
                    userinfo.utf8,
                    allowedRawByte: IETF.RFC.`3986`.Grammar.isUserinfoChar
                )
            else { return nil }
        }

        if let host = components.hostText {
            do throws(IETF.RFC.`3986`.URI.Host.Error) {
                components.host = try IETF.RFC.`3986`.URI.Host(host)
            } catch {
                return nil
            }
        }

        let path = components.pathText
        guard
            IETF.RFC.`3986`.Grammar.isGrammarValid(
                path.utf8,
                allowedRawByte: { IETF.RFC.`3986`.Grammar.isPchar($0) || $0 == 0x2F }
            )
        else { return nil }

        if components.scheme == nil, components.hostText == nil, !path.hasPrefix("/") {
            let firstSegment = path.prefix(while: { $0 != "/" })
            guard !firstSegment.contains(":") else { return nil }
        }

        if let query = components.query {
            guard
                IETF.RFC.`3986`.Grammar.isGrammarValid(
                    query.utf8,
                    allowedRawByte: IETF.RFC.`3986`.Grammar.isQueryOrFragmentChar
                )
            else { return nil }
        }

        if let fragment = components.fragment {
            guard
                IETF.RFC.`3986`.Grammar.isGrammarValid(
                    fragment.utf8,
                    allowedRawByte: IETF.RFC.`3986`.Grammar.isQueryOrFragmentChar
                )
            else { return nil }
        }

        return components
    }
}

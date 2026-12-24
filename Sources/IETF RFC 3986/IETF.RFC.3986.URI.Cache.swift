import Byte

extension IETF.RFC.`3986`.URI {

    @usableFromInline final class Cache: Sendable {
        let value: String
        let components: ParsedComponents

        let scheme: Scheme?
        let userinfo: Userinfo?
        let host: Host?
        let port: Port?
        let path: Path?
        let query: Query?
        let fragment: Fragment?

        convenience init(value: String) {
            self.init(value: value, components: Self.parseURI(value))
        }

        init(value: String, components: ParsedComponents) {
            self.value = value
            self.components = components
            self.scheme = Self.parsed(components.scheme) { try Scheme($0) }
            self.userinfo = Self.parsed(components.userinfo) { try Userinfo($0) }
            self.host = Self.parsed(components.host) { try Host($0) }
            self.port = Self.parsed(components.port) { written throws(Port.Error) in
                try Port(ascii: written.utf8.map { Byte(bitPattern: $0) })
            }
            self.path = Self.parsed(components.path) { try Path($0) }
            self.query = Self.parsed(components.query) { try Query($0) }
            self.fragment = Self.parsed(components.fragment) { try Fragment($0) }
        }
    }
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

    // swift-linter:disable:next raw concept
    // REASON: this scan is what validates URI text into a URI; its input is the text that is not yet a URI.
    fileprivate static func parseURI(_ uri: String) -> ParsedComponents {
        var scheme: Substring?
        var authority: Substring?
        var query: Substring?
        var fragment: Substring?

        var remaining = Substring(uri)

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
            let authorityEnd = afterSlashes.firstIndex(of: "/") ?? afterSlashes.endIndex
            authority = afterSlashes[..<authorityEnd]
            remaining = afterSlashes[authorityEnd...]
        }

        let path = remaining.isEmpty ? nil : remaining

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
            host: host,
            port: port,
            path: path,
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

        let components = parseURI(string)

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

        if let host = components.host {
            do throws(IETF.RFC.`3986`.URI.Host.Error) {
                _ = try IETF.RFC.`3986`.URI.Host(host)
            } catch {
                return nil
            }
        }

        if let path = components.path {
            guard
                IETF.RFC.`3986`.Grammar.isGrammarValid(
                    path.utf8,
                    allowedRawByte: { IETF.RFC.`3986`.Grammar.isPchar($0) || $0 == 0x2F }
                )
            else { return nil }

            if components.scheme == nil, components.host == nil, !path.hasPrefix("/") {
                let firstSegment = path.prefix(while: { $0 != "/" })
                guard !firstSegment.contains(":") else { return nil }
            }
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

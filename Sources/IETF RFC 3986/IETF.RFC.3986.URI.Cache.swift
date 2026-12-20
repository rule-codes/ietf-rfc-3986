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

        init(value: String) {
            self.value = value
            let components = Self.parseURI(value)
            self.components = components
            self.scheme = Self.parsed(components.scheme) { try Scheme($0) }
            self.userinfo = Self.parsed(components.userinfo) { try Userinfo($0) }
            self.host = Self.parsed(components.host) { try Host($0) }
            self.port = components.port.flatMap { UInt16($0) }.map { Port($0) }

            self.path = Self.parsed(components.path) { try Path($0) }
            self.query = Self.parsed(components.query) { try Query($0) }
            self.fragment = Self.parsed(components.fragment) { try Fragment($0) }
        }

        init(value: String, components: ParsedComponents) {
            self.value = value
            self.components = components
            self.scheme = Self.parsed(components.scheme) { try Scheme($0) }
            self.userinfo = Self.parsed(components.userinfo) { try Userinfo($0) }
            self.host = Self.parsed(components.host) { try Host($0) }
            self.port = components.port.flatMap { UInt16($0) }.map { Port($0) }
            self.path = Self.parsed(components.path) { try Path($0) }
            self.query = Self.parsed(components.query) { try Query($0) }
            self.fragment = Self.parsed(components.fragment) { try Fragment($0) }
        }
    }
}

extension IETF.RFC.`3986`.URI.Cache {

    private static func parsed<Value, Failure: Swift::Error>(
        _ string: String?,
        _ makeValue: (String) throws(Failure) -> Value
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
        var scheme: String?
        var authority: String?
        var path: String?
        var query: String?
        var fragment: String?

        var remaining = uri

        if let fragmentIndex = remaining.firstIndex(of: "#") {
            fragment = String(remaining[remaining.index(after: fragmentIndex)...])
            remaining = String(remaining[..<fragmentIndex])
        }

        if let queryIndex = remaining.firstIndex(of: "?") {
            query = String(remaining[remaining.index(after: queryIndex)...])
            remaining = String(remaining[..<queryIndex])
        }

        if let colonIndex = remaining.firstIndex(of: ":"),
            colonIndex > remaining.startIndex
        {
            let schemeCandidate = String(remaining[..<colonIndex])

            if !schemeCandidate.contains("/") && !schemeCandidate.contains("?")
                && !schemeCandidate.contains("#")
            {
                scheme = schemeCandidate
                remaining = String(remaining[remaining.index(after: colonIndex)...])
            }
        }

        if remaining.hasPrefix("//") {
            let afterSlashes = remaining.index(remaining.startIndex, offsetBy: 2)
            var authorityEnd = remaining.endIndex

            for char in ["/", "?", "#"] {
                if let index = remaining[afterSlashes...].firstIndex(of: Character(char)) {
                    if index < authorityEnd {
                        authorityEnd = index
                    }
                }
            }

            authority = String(remaining[afterSlashes..<authorityEnd])
            remaining = String(remaining[authorityEnd...])
        }

        if !remaining.isEmpty {
            path = remaining
        }

        var userinfo: String?
        var host: String?
        var port: UInt16?
        if let auth = authority {
            (userinfo, host, port) = parseAuthority(auth)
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
        _ authority: String
    ) -> (userinfo: String?, host: String?, port: UInt16?) {
        var remaining = authority
        var userinfo: String?

        if let atIndex = remaining.lastIndex(of: "@") {
            userinfo = String(remaining[..<atIndex])
            remaining = String(remaining[remaining.index(after: atIndex)...])
        }

        if let colonIndex = remaining.lastIndex(of: ":") {
            let hostPart = String(remaining[..<colonIndex])
            let portPart = String(remaining[remaining.index(after: colonIndex)...])

            if let portValue = UInt16(portPart) {
                return (userinfo, hostPart.isEmpty ? nil : hostPart, portValue)
            }
        }

        return (userinfo, remaining.isEmpty ? nil : remaining, nil)
    }
}

extension IETF.RFC.`3986`.URI.Cache {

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

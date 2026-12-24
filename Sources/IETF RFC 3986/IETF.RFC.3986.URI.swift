public import Byte

#if Coder
    public import ASCII
    public import Binary
#else
    import ASCII
#endif

extension IETF.RFC.`3986` {

    @frozen public struct URI: Hashable {
        fileprivate let cache: Cache
    }
}

extension IETF.RFC.`3986`.URI {

    public var value: String { cache.value }
}

extension IETF.RFC.`3986`.URI {

    public static func == <S: StringProtocol>(lhs: IETF.RFC.`3986`.URI, rhs: S) -> Bool {
        lhs.value == rhs
    }

    public static func == <S: StringProtocol>(lhs: S, rhs: IETF.RFC.`3986`.URI) -> Bool {
        lhs == rhs.value
    }
}

extension IETF.RFC.`3986`.URI {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(IETF.RFC.`3986`.Error)
    where Bytes.Element == Byte {
        let string = String(decoding: bytes, as: UTF8.self)
        self.cache = Cache(value: string, components: try Cache.validated(string))
    }
}

extension IETF.RFC.`3986`.URI {

    public init(_ value: some StringProtocol) throws(IETF.RFC.`3986`.Error) {
        let stringValue = String(value)
        self.cache = Cache(value: stringValue, components: try Cache.validated(stringValue))
    }

    init(
        __unchecked _: Void,
        value: String
    ) {
        self.cache = Cache(value: value)
    }

    public init(unchecked value: String) {
        self.init(__unchecked: (), value: value)
    }

}

extension IETF.RFC.`3986`.URI {

    public var scheme: Scheme? {
        cache.scheme
    }

    public var userinfo: Userinfo? {
        cache.userinfo
    }

    public var host: Host? {
        cache.host
    }

    // swift-linter:disable:next raw concept
    // REASON: the host text exactly as written, percent-encoding and brackets kept, which Host does not hold.
    public var writtenHost: Substring? {
        cache.components.host
    }

    public var port: Port? {
        cache.port
    }

    // swift-linter:disable:next raw concept
    // REASON: port = *DIGIT allows a number that URI.Port cannot hold; these are its digits exactly as written.
    public var unheldPort: Substring? {
        guard cache.port == nil, let written = cache.components.port, !written.isEmpty else { return nil }
        return written
    }

    fileprivate var portText: String? {
        port?.description ?? unheldPort.map(String.init)
    }

    public var path: Path? {
        cache.path
    }

    public var query: Query? {
        cache.query
    }

    public var fragment: Fragment? {
        cache.fragment
    }

    fileprivate var validatedHostText: Substring? {
        guard host != nil else { return nil }
        return cache.components.host
    }

    // swift-linter:disable:next raw concept
    // REASON: this assembles the text of a URI; the host here is the host text as it is written into that text.
    fileprivate func authorityText(host: some StringProtocol, port: String?) -> String {
        var text = ""
        if let userinfo {
            text += userinfo.description
            text += "@"
        }
        text += host
        if let port {
            text += ":"
            text += port
        }
        return text
    }

    static func text(
        scheme: (some StringProtocol)?,
        authority: (some StringProtocol)?,
        path: some StringProtocol,
        query: (some StringProtocol)?,
        fragment: (some StringProtocol)?
    ) -> String {
        var text = ""
        text.reserveCapacity(
            (scheme.map { $0.utf8.count + 1 } ?? 0) + (authority.map { $0.utf8.count + 2 } ?? 0) + path.utf8.count
                + (query.map { $0.utf8.count + 1 } ?? 0) + (fragment.map { $0.utf8.count + 1 } ?? 0)
        )
        if let scheme {
            text += scheme
            text += ":"
        }
        if let authority {
            text += "//"
            text += authority
        }
        text += path
        if let query {
            text += "?"
            text += query
        }
        if let fragment {
            text += "#"
            text += fragment
        }
        return text
    }
}

extension IETF.RFC.`3986`.URI {

    public var isRelative: Bool {
        scheme == nil
    }

    public var isSecure: Bool {
        guard let uriScheme = scheme?.value else { return false }
        return ["https", "wss", "ftps"].contains(uriScheme)
    }

    public var isHTTP: Bool {
        guard let uriScheme = scheme?.value else { return false }
        return uriScheme == "http" || uriScheme == "https"
    }

    public var base: IETF.RFC.`3986`.URI? {
        guard let uriScheme = scheme,
            let uriHost = validatedHostText
        else { return nil }

        var baseString = uriScheme.value
        baseString += "://"
        baseString += uriHost
        if let writtenPort = portText {
            baseString += ":"
            baseString += writtenPort
        }
        return IETF.RFC.`3986`.URI(unchecked: baseString)
    }

    public var pathAndQuery: String? {
        guard let uriPath = path else { return nil }
        if let uriQuery = query {
            return "\(uriPath.description)?\(uriQuery.description)"
        }
        return uriPath.description
    }
}

extension IETF.RFC.`3986`.URI {

    public func normalized() -> IETF.RFC.`3986`.URI {
        let components = cache.components
        let normalizedScheme = scheme?.value.lowercased()
        let encoding = IETF.RFC.`3986`.normalizePercentEncoding

        var normalizedPath = encoding(String(components.path ?? ""))
        normalizedPath = IETF.RFC.`3986`.removeDotSegments(fromText: normalizedPath)

        var authority: String?
        if components.authority != nil {
            var text = ""
            if let userinfo = components.userinfo {
                text += encoding(String(userinfo))
                text += "@"
            }
            text += encoding(encoding(String(components.host ?? "")).lowercased())
            if let port {
                if !Self.isDefault(port: port, for: normalizedScheme) {
                    text += ":"
                    text += port.description
                }
            } else if let unheldPort {
                text += ":"
                text += unheldPort
            }
            authority = text
            if normalizedPath.isEmpty, ["http", "https", "ftp"].contains(normalizedScheme) {
                normalizedPath = "/"
            }
        }

        return IETF.RFC.`3986`.URI(
            unchecked: Self.text(
                scheme: normalizedScheme,
                authority: authority,
                path: normalizedPath,
                query: components.query.map { encoding(String($0)) },
                fragment: components.fragment.map { encoding(String($0)) }
            )
        )
    }

    private static func isDefault(port: Port, for scheme: String?) -> Bool {
        switch scheme {
        case "http": port == 80
        case "https": port == 443
        case "ftp": port == 21
        case "ldap": port == 389
        default: false
        }
    }

    public func normalizePercentEncoding() -> IETF.RFC.`3986`.URI {
        var normalizedPath = path?.description
        var normalizedQuery = query?.description

        if let pathString = normalizedPath {
            normalizedPath = IETF.RFC.`3986`.normalizePercentEncoding(pathString)
        }

        if let queryString = normalizedQuery {
            normalizedQuery = IETF.RFC.`3986`.normalizePercentEncoding(queryString)
        }

        var result = ""
        if let scheme = scheme?.value {
            result += "\(scheme):"
        }

        if let host = validatedHostText {
            result += "//\(authorityText(host: host, port: portText))"
        }

        if let path = normalizedPath {
            result += path
        }
        if let query = normalizedQuery {
            result += "?\(query)"
        }
        if let fragment = fragment?.value {
            result += "#\(fragment)"
        }

        return IETF.RFC.`3986`.URI(unchecked: result)
    }

    public func resolve(_ reference: IETF.RFC.`3986`.URI) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try resolve(Cache.validated(reference.value))
    }

    public func resolve(_ reference: some StringProtocol) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try resolve(Cache.validated(String(reference)))
    }

    private func resolve(_ ref: Cache.ParsedComponents) -> IETF.RFC.`3986`.URI {
        let base = cache.components
        let refPath = String(ref.path ?? "")

        let scheme: Substring?
        let authority: Substring?
        let path: String
        let query: Substring?

        if let refScheme = ref.scheme {
            scheme = refScheme
            authority = ref.authority
            path = IETF.RFC.`3986`.removeDotSegments(fromText: refPath)
            query = ref.query
        } else if let refAuthority = ref.authority {
            scheme = base.scheme
            authority = refAuthority
            path = IETF.RFC.`3986`.removeDotSegments(fromText: refPath)
            query = ref.query
        } else if refPath.isEmpty {
            scheme = base.scheme
            authority = base.authority
            path = String(base.path ?? "")
            query = ref.query ?? base.query
        } else if refPath.hasPrefix("/") {
            scheme = base.scheme
            authority = base.authority
            path = IETF.RFC.`3986`.removeDotSegments(fromText: refPath)
            query = ref.query
        } else {
            scheme = base.scheme
            authority = base.authority
            path = IETF.RFC.`3986`.removeDotSegments(fromText: Self.merge(base: base, reference: refPath))
            query = ref.query
        }

        return IETF.RFC.`3986`.URI(
            unchecked: Self.text(scheme: scheme, authority: authority, path: path, query: query, fragment: ref.fragment)
        )
    }

    private static func merge(base: Cache.ParsedComponents, reference: String) -> String {
        let basePath = base.path ?? ""
        if base.authority != nil, basePath.isEmpty {
            return "/\(reference)"
        }
        guard let lastSlash = basePath.lastIndex(of: "/") else {
            return reference
        }
        return basePath[...lastSlash] + reference
    }
}

extension IETF.RFC.`3986`.URI {

    public func appendingPathComponent(_ component: some StringProtocol) -> IETF.RFC.`3986`.URI {
        var newPath = path?.description ?? ""
        if !newPath.hasSuffix("/") { newPath += "/" }
        Self.appendEncoded(component, allowing: .pathSegment, to: &newPath)

        return IETF.RFC.`3986`.URI(
            unchecked: Self.text(
                scheme: scheme?.value,
                authority: validatedHostText.map { authorityText(host: $0, port: portText) },
                path: newPath,
                query: query?.description,
                fragment: fragment?.value
            )
        )
    }

    public func appendingQueryItem(
        name: some StringProtocol,
        value: (some StringProtocol)?
    ) -> IETF.RFC.`3986`.URI {
        var newQuery = ""
        if let currentQuery = query?.description {
            newQuery += currentQuery
            newQuery += "&"
        }
        Self.appendEncoded(name, allowing: .queryComponent, to: &newQuery)
        if let value {
            newQuery += "="
            Self.appendEncoded(value, allowing: .queryComponent, to: &newQuery)
        }

        return IETF.RFC.`3986`.URI(
            unchecked: Self.text(
                scheme: scheme?.value,
                authority: validatedHostText.map { authorityText(host: $0, port: portText) },
                path: path?.description ?? "",
                query: newQuery,
                fragment: fragment?.value
            )
        )
    }

    private static func appendEncoded(
        _ component: some StringProtocol,
        allowing allowed: IETF.RFC.`3986`.ByteSet,
        to text: inout String
    ) {
        for byte in component.utf8 {
            if allowed.contains(byte) {
                text.unicodeScalars.append(Unicode.Scalar(byte))
            } else {
                text += "%"
                text.unicodeScalars.append(Unicode.Scalar(IETF.RFC.`3986`.hexDigit(byte >> 4)))
                text.unicodeScalars.append(Unicode.Scalar(IETF.RFC.`3986`.hexDigit(byte & 0x0F)))
            }
        }
    }

    public func settingPath(_ path: Path?) -> IETF.RFC.`3986`.URI {
        rebuilt(path: path, query: query, fragment: fragment)
    }

    public func settingQuery(_ query: Query?) -> IETF.RFC.`3986`.URI {
        rebuilt(path: path, query: query, fragment: fragment)
    }

    private func rebuilt(path: Path?, query: Query?, fragment: Fragment?) -> IETF.RFC.`3986`.URI {
        IETF.RFC.`3986`.URI(
            unchecked: Self.text(
                scheme: scheme?.value,
                authority: validatedHostText.map { authorityText(host: $0, port: portText) },
                path: path?.description ?? "",
                query: query?.description,
                fragment: fragment?.value
            )
        )
    }

    public func settingFragment(_ fragment: Fragment?) -> IETF.RFC.`3986`.URI {
        rebuilt(path: path, query: query, fragment: fragment)
    }
}

extension IETF.RFC.`3986`.URI {

    public static func == (lhs: IETF.RFC.`3986`.URI, rhs: IETF.RFC.`3986`.URI) -> Bool {
        lhs.value == rhs.value
    }
}

extension IETF.RFC.`3986`.URI {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(value)
    }
}

extension IETF.RFC.`3986`.URI {

    public static func / (
        base: IETF.RFC.`3986`.URI,
        reference: String
    ) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try base.resolve(reference)
    }

    public static func / (
        base: IETF.RFC.`3986`.URI,
        reference: IETF.RFC.`3986`.URI
    ) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try base.resolve(reference)
    }
}

extension IETF.RFC.`3986`.URI {

    public typealias Representable = IETF.RFC.`3986`.URIRepresentable
}

extension IETF.RFC.`3986`.URI: IETF.RFC.`3986`.URIRepresentable {
    public var uri: IETF.RFC.`3986`.URI {
        self
    }
}

extension IETF.RFC.`3986`.URI: CustomStringConvertible {
    public var description: String {
        value
    }
}

extension IETF.RFC.`3986`.URI: CustomDebugStringConvertible {
    public var debugDescription: String {
        var parts: [String] = ["RFC 3986.URI"]

        if let scheme {
            parts.append("scheme: \(scheme)")
        }
        if let host = validatedHostText {
            parts.append("host: \(host)")
        }
        if let port {
            parts.append("port: \(port)")
        }
        if let path, !path.isEmpty {
            parts.append("path: \(path)")
        }
        if let query {
            parts.append("query: \(query)")
        }
        if let fragment {
            parts.append("fragment: \(fragment)")
        }

        return parts.joined(separator: ", ")
    }
}

extension IETF.RFC.`3986`.URI: Comparable {

    public static func < (lhs: IETF.RFC.`3986`.URI, rhs: IETF.RFC.`3986`.URI) -> Bool {
        lhs.value < rhs.value
    }
}

extension IETF.RFC.`3986` {

    public static func removeDotSegments(from path: URI.Path) -> URI.Path {
        path.removingDotSegments()
    }

    // swift-linter:disable:next raw concept
    // REASON: RFC 3986 section 5.2.4 works on path text; URI.Path.removingDotSegments is built on it, so a Path cannot be its input.
    static func removeDotSegments(fromText path: String) -> String {
        var input = Substring(path)
        var output = ""
        output.reserveCapacity(path.utf8.count)

        while !input.isEmpty {

            if input.hasPrefix("../") {
                input = input.dropFirst(3)
            } else if input.hasPrefix("./") || input.hasPrefix("/./") {
                input = input.dropFirst(2)
            } else if input == "/." {
                input = "/"
            } else if input.hasPrefix("/../") {
                input = input.dropFirst(3)
                output.removeSubrange((output.lastIndex(of: "/") ?? output.startIndex)...)
            } else if input == "/.." {
                input = "/"
                output.removeSubrange((output.lastIndex(of: "/") ?? output.startIndex)...)
            } else if input == "." || input == ".." {
                input = ""
            } else {
                let end = input.dropFirst().firstIndex(of: "/") ?? input.endIndex
                output += input[..<end]
                input = input[end...]
            }
        }

        return output
    }

}

extension IETF.RFC.`3986` {

    public static func isValidURI(_ string: String) -> Bool {
        string.isEmpty || IETF.RFC.`3986`.URI.Cache._parseAndValidate(string) != nil
    }

    public static func isValidHTTP(_ string: String) -> Bool {
        guard let scheme = URI.Cache._parseAndValidate(string)?.scheme else { return false }
        let name = Grammar.lowercased(String(scheme))
        return name == "http" || name == "https"
    }
}

#if Coder
    extension IETF.RFC.`3986`.URI: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            for byte in value.description.utf8 { buffer.append(ASCII.Code(byte)) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.append(contentsOf: value.description.utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif

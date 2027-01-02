public import Byte

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
#else
    import ASCII
#endif

extension IETF.RFC.`3986` {

    @frozen public struct URI: Hashable, Sendable {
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

    public var authority: Authority? {
        guard let written = cache.components.authority else { return nil }
        do throws(Authority.Error) {
            return try Authority(written)
        } catch {
            return nil
        }
    }

    public var userinfo: Userinfo? {
        cache.userinfo
    }

    public var host: Host? {
        cache.host
    }

    public var writtenHost: Host.Written? {
        cache.components.hostText.map(Host.Written.init)
    }

    public var port: Port? {
        cache.port
    }

    public var unheldPort: Substring? {
        guard cache.port == nil, let written = cache.components.portText, !written.isEmpty else { return nil }
        return written
    }

    public var displayText: String {
        guard let written = cache.components.userinfo, let colon = written.firstIndex(of: ":") else { return value }
        let password = written[written.index(after: colon)...]
        var text = value
        text.removeSubrange(password.startIndex..<password.endIndex)
        return text
    }

    fileprivate var portText: String? {
        port?.description ?? unheldPort.map(String.init)
    }

    public var path: Path {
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
        return cache.components.hostText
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
            (scheme.map { $0.utf8.count &+ 1 } ?? 0) &+ (authority.map { $0.utf8.count &+ 2 } ?? 0) &+ path.utf8.count
                &+ (query.map { $0.utf8.count &+ 1 } ?? 0) &+ (fragment.map { $0.utf8.count &+ 1 } ?? 0)
        )
        if let scheme {
            text += scheme
            text += ":"
        }
        if let authority {
            text += "//"
            text += authority
        } else if path.hasPrefix("//") {
            text += "/."
        } else if scheme == nil, path.prefix(while: { $0 != "/" }).contains(":") {
            text += "./"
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

    public static func references(in text: some StringProtocol) -> [IETF.RFC.`3986`.URI] {
        var found: [IETF.RFC.`3986`.URI] = []
        var rest = Substring(text)
        while let opening = rest.firstIndex(where: { $0 == "<" || $0 == "\"" }) {
            let closer: Character = rest[opening] == "<" ? ">" : "\""
            let start = rest.index(after: opening)
            rest = rest[start...]
            guard let closing = rest.firstIndex(of: closer) else { continue }
            let inside = rest[..<closing]
            guard !inside.contains(where: { $0 == "<" || $0 == "\"" }) else { continue }
            rest = rest[rest.index(after: closing)...]
            var written = Substring(inside.filter { !$0.isWhitespace })
            if written.hasPrefix("URL:") {
                written = written.dropFirst(4)
            }
            guard !written.isEmpty, let components = Cache._parseAndValidate(String(written)) else { continue }
            found.append(IETF.RFC.`3986`.URI(cache: Cache(value: String(written), components: components)))
        }
        return found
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

    public var pathAndQuery: String {
        let components = cache.components
        var path = components.pathText
        if !IETF.RFC.`3986`.Grammar.isGrammarValid(
            path.utf8,
            allowedRawByte: { IETF.RFC.`3986`.Grammar.isPchar($0) || $0 == 0x2F }
        ) {
            path = ""
        }
        guard let query = components.query,
            IETF.RFC.`3986`.Grammar.isGrammarValid(
                query.utf8,
                allowedRawByte: IETF.RFC.`3986`.Grammar.isQueryOrFragmentChar
            )
        else { return String(path) }
        return "\(path)?\(query)"
    }
}

extension IETF.RFC.`3986`.URI {

    public func normalized() -> IETF.RFC.`3986`.URI {
        let components = cache.components
        let normalizedScheme = scheme?.value
        let encoding = IETF.RFC.`3986`.normalizePercentEncoding

        var normalizedPath = encoding(String(components.pathText))
        if normalizedScheme != nil {
            normalizedPath = IETF.RFC.`3986`.removeDotSegments(fromText: normalizedPath)
        }

        var authority: String?
        if let hostText = components.hostText {
            var text = ""
            if let userinfo = components.userinfo {
                text += encoding(String(userinfo))
                text += "@"
            }
            text += IETF.RFC.`3986`.Grammar.lowercasedHost(encoding(String(hostText)))
            if let port {
                if port != scheme?.defaultPort {
                    text += ":"
                    text += port.description
                }
            } else if let unheldPort {
                text += ":"
                text += unheldPort
            }
            authority = text
            if normalizedPath.isEmpty, normalizedScheme != nil {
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

    public func normalizePercentEncoding() -> IETF.RFC.`3986`.URI {
        let components = cache.components
        let encoding = IETF.RFC.`3986`.normalizePercentEncoding

        return IETF.RFC.`3986`.URI(
            unchecked: Self.text(
                scheme: components.scheme,
                authority: components.authority.map { encoding(String($0)) },
                path: encoding(String(components.pathText)),
                query: components.query.map { encoding(String($0)) },
                fragment: components.fragment.map { encoding(String($0)) }
            )
        )
    }

    public func resolve(_ reference: IETF.RFC.`3986`.URI) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try resolve(Cache.validated(reference.value))
    }

    public func resolve(_ reference: some StringProtocol) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try resolve(Cache.validated(String(reference)))
    }

    public func isSameDocumentReference(_ reference: IETF.RFC.`3986`.URI) throws(IETF.RFC.`3986`.Error) -> Bool {
        try resolve(reference).settingFragment(nil) == settingFragment(nil)
    }

    private func resolve(
        _ ref: Cache.ParsedComponents
    ) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        let base = cache.components
        guard base.scheme != nil else {
            throw IETF.RFC.`3986`.Error.invalidURI(value + ": a base URI has a scheme (RFC 3986 section 5.1)")
        }
        let refPath = String(ref.pathText)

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
            path = String(base.pathText)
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
        let basePath = base.pathText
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
        var newPath = String(cache.components.pathText)
        if !newPath.hasSuffix("/") { newPath += "/" }
        Self.appendEncoded(component, allowing: .pathSegment, to: &newPath)

        return rebuilt(path: newPath, query: cache.components.query, fragment: cache.components.fragment)
    }

    public func appendingQueryItem(
        name: some StringProtocol,
        value: (some StringProtocol)?
    ) -> IETF.RFC.`3986`.URI {
        var newQuery = ""
        if let currentQuery = cache.components.query {
            newQuery += currentQuery
            newQuery += "&"
        }
        Self.appendEncoded(name, allowing: .queryComponent, to: &newQuery)
        if let value {
            newQuery += "="
            Self.appendEncoded(value, allowing: .queryComponent, to: &newQuery)
        }

        return rebuilt(
            path: cache.components.pathText,
            query: Substring(newQuery),
            fragment: cache.components.fragment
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

    public func settingPath(_ path: Path) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        let newPath = path.description
        if cache.components.authority != nil {
            try Self.requireRooted(newPath)
        }
        return rebuilt(path: newPath, query: cache.components.query, fragment: cache.components.fragment)
    }

    public func settingQuery(_ query: Query?) -> IETF.RFC.`3986`.URI {
        rebuilt(
            path: cache.components.pathText,
            query: (query?.description).map { Substring($0) },
            fragment: cache.components.fragment
        )
    }

    public func settingFragment(_ fragment: Fragment?) -> IETF.RFC.`3986`.URI {
        rebuilt(
            path: cache.components.pathText,
            query: cache.components.query,
            fragment: (fragment?.value).map { Substring($0) }
        )
    }

    private func rebuilt(
        path: some StringProtocol,
        query: Substring?,
        fragment: Substring?
    ) -> IETF.RFC.`3986`.URI {
        IETF.RFC.`3986`.URI(
            unchecked: Self.text(
                scheme: scheme?.value,
                authority: cache.components.authority,
                path: path,
                query: query,
                fragment: fragment
            )
        )
    }

    static func requireRooted(_ path: some StringProtocol) throws(IETF.RFC.`3986`.Error) {
        guard path.isEmpty || path.hasPrefix("/") else {
            throw IETF.RFC.`3986`.Error.invalidComponent(
                "path '\(path)': with an authority a path is empty or begins with '/' (RFC 3986 section 3.3)"
            )
        }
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
        let path = self.path
        if !path.isEmpty {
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

    public static func removeDotSegments(fromPath text: String) throws(URI.Path.Error) -> String {
        try URI.Path.validate(text, decodedFrom: text.utf8.lazy.map(Byte.init(bitPattern:)))
        return removeDotSegments(fromText: text)
    }

    static func removeDotSegments(fromText text: String) -> String {
        guard hasDotSegment(text) else { return text }

        var output = ""
        output.reserveCapacity(text.utf8.count)
        var rooted = text.utf8.first == 0x2F
        var rest = text[...].utf8.dropFirst(rooted ? 1 : 0)
        while true {
            let end = rest.firstIndex(of: 0x2F)
            let segment = if let end { rest[..<end] } else { rest }
            let isParent = segment.elementsEqual("..".utf8)
            let isDotSegment = isParent || segment.elementsEqual(".".utf8)

            if isParent, rooted { removeLastSegment(of: &output) }
            if rooted, !isDotSegment || end == nil { output += "/" }
            if !isDotSegment {
                output += Substring(segment)
                rooted = true
            }
            guard let end else { return output }
            rest = rest[rest.index(after: end)...]
        }
    }

    private static func removeLastSegment(of output: inout String) {
        output.removeSubrange((output.utf8.lastIndex(of: 0x2F) ?? output.startIndex)...)
    }

    private static func hasDotSegment(_ text: String) -> Bool {
        var dots = 0
        var other = false
        for byte in text.utf8 {
            switch byte {
            case 0x2F:
                if !other, dots > 0 { return true }
                dots = 0
                other = false

            case 0x2E:
                if dots < 2 { dots += 1 } else { other = true }

            default:
                other = true
            }
        }
        return !other && dots > 0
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
            IETF.RFC.`3986`.write(value.description) { buffer.append($0) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.append(bitPatterns: value.description.utf8)
        }
    }
#endif

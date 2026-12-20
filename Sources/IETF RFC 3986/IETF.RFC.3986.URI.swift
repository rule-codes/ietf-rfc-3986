import ASCII
public import Byte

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
        guard IETF.RFC.`3986`.isValidURI(string) else {
            throw IETF.RFC.`3986`.Error.invalidURI(string)
        }
        self.init(__unchecked: (), value: string)
    }
}

extension IETF.RFC.`3986`.URI {

    public init(_ value: some StringProtocol) throws(IETF.RFC.`3986`.Error) {
        let stringValue = String(value)

        if stringValue.isEmpty {
            self.cache = Cache(value: stringValue)
            return
        }

        guard let components = Cache._parseAndValidate(stringValue) else {
            throw IETF.RFC.`3986`.Error.invalidURI(stringValue)
        }
        self.cache = Cache(value: stringValue, components: components)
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

    public var port: Port? {
        cache.port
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

    fileprivate var validatedHostText: String? {
        guard host != nil else { return nil }
        return cache.components.host
    }

    // swift-linter:disable:next raw concept
    // REASON: this assembles the text of a URI; the host here is the host text as it is written into that text.
    fileprivate func authorityText(host: String, port: Port?) -> String {
        var text = ""
        if let userinfo {
            text += "\(userinfo.description)@"
        }
        text += host
        if let port {
            text += ":\(port)"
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

        var baseString = "\(uriScheme.value)://\(uriHost)"
        if let uriPort = port {
            baseString += ":\(uriPort.value)"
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

        let normalizedScheme = scheme?.value.lowercased()
        let normalizedHost = validatedHostText?.lowercased()
        var normalizedPort = port
        var normalizedPath = path?.description
        var normalizedQuery = query?.description
        let normalizedFragment = fragment?.value

        if let scheme = normalizedScheme, let port = normalizedPort {
            let isDefaultPort =
                (scheme == "http" && port == 80) || (scheme == "https" && port == 443)
                || (scheme == "ftp" && port == 21)
            if isDefaultPort {
                normalizedPort = nil
            }
        }

        if let pathString = normalizedPath, !pathString.isEmpty {
            normalizedPath = IETF.RFC.`3986`.removeDotSegments(fromText: pathString)
        }

        if let pathString = normalizedPath {
            normalizedPath = IETF.RFC.`3986`.normalizePercentEncoding(pathString)
        }
        if let queryString = normalizedQuery {
            normalizedQuery = IETF.RFC.`3986`.normalizePercentEncoding(queryString)
        }

        var result = ""
        if let scheme = normalizedScheme {
            result += "\(scheme):"
        }
        if let host = normalizedHost {
            result += "//\(authorityText(host: host, port: normalizedPort))"
        }
        if let path = normalizedPath {
            result += path
        }
        if let query = normalizedQuery {
            result += "?\(query)"
        }
        if let fragment = normalizedFragment {
            result += "#\(fragment)"
        }

        return IETF.RFC.`3986`.URI(unchecked: result)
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
            result += "//\(authorityText(host: host, port: port))"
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
        try resolve(reference.value)
    }

    public func resolve(_ reference: some StringProtocol) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        let base = cache.components
        let ref = try IETF.RFC.`3986`.URI(reference).cache.components
        let refPath = ref.path ?? ""

        let scheme: String?
        let authority: String?
        let path: String
        let query: String?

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
            path = base.path ?? ""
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

        var result = ""
        if let scheme {
            result += "\(scheme):"
        }
        if let authority {
            result += "//\(authority)"
        }
        result += path
        if let query {
            result += "?\(query)"
        }
        if let fragment = ref.fragment {
            result += "#\(fragment)"
        }
        return IETF.RFC.`3986`.URI(unchecked: result)
    }

    private static func merge(base: Cache.ParsedComponents, reference: String) -> String {
        let basePath = base.path ?? ""
        if base.authority != nil, basePath.isEmpty {
            return "/\(reference)"
        }
        guard let lastSlash = basePath.lastIndex(of: "/") else {
            return reference
        }
        return String(basePath[...lastSlash]) + reference
    }
}

extension IETF.RFC.`3986`.URI {

    public func appendingPathComponent(_ component: some StringProtocol) -> IETF.RFC.`3986`.URI {
        var result = ""

        if let uriScheme = scheme {
            result += "\(uriScheme.value):"
        }

        if let uriHost = validatedHostText {
            result += "//\(authorityText(host: uriHost, port: port))"
        }

        let encodedComponent = String(
            decoding: IETF.RFC.`3986`.percentEncode(Array(component.utf8), allowing: .pathSegment),
            as: UTF8.self
        )

        let currentPath = path?.description ?? ""
        let separator = currentPath.hasSuffix("/") ? "" : "/"
        result += currentPath + separator + encodedComponent

        if let uriQuery = query {
            result += "?\(uriQuery.description)"
        }
        if let uriFragment = fragment {
            result += "#\(uriFragment.value)"
        }

        return IETF.RFC.`3986`.URI(unchecked: result)
    }

    public func appendingQueryItem(
        name: some StringProtocol,
        value: (some StringProtocol)?
    ) -> IETF.RFC.`3986`.URI {
        var result = ""

        if let uriScheme = scheme {
            result += "\(uriScheme.value):"
        }

        if let uriHost = validatedHostText {
            result += "//\(authorityText(host: uriHost, port: port))"
        }

        if let uriPath = path {
            result += uriPath.description
        }

        let encodedName = String(
            decoding: IETF.RFC.`3986`.percentEncode(Array(name.utf8), allowing: .queryComponent),
            as: UTF8.self
        )
        let encodedValue = value.map {
            String(
                decoding: IETF.RFC.`3986`.percentEncode(Array($0.utf8), allowing: .queryComponent),
                as: UTF8.self
            )
        }

        if let currentQuery = query?.description {
            result += "?\(currentQuery)&\(encodedName)"
            if let value = encodedValue {
                result += "=\(value)"
            }
        } else {
            result += "?\(encodedName)"
            if let value = encodedValue {
                result += "=\(value)"
            }
        }

        if let uriFragment = fragment {
            result += "#\(uriFragment.value)"
        }

        return IETF.RFC.`3986`.URI(unchecked: result)
    }

    public func settingPath(_ path: Path?) -> IETF.RFC.`3986`.URI {
        rebuilt(path: path, query: query, fragment: fragment)
    }

    public func settingQuery(_ query: Query?) -> IETF.RFC.`3986`.URI {
        rebuilt(path: path, query: query, fragment: fragment)
    }

    private func rebuilt(path: Path?, query: Query?, fragment: Fragment?) -> IETF.RFC.`3986`.URI {
        var result = ""

        if let uriScheme = scheme {
            result += "\(uriScheme.value):"
        }

        if let uriHost = validatedHostText {
            result += "//\(authorityText(host: uriHost, port: port))"
        }

        if let path {
            result += path.description
        }

        if let query {
            result += "?\(query.description)"
        }

        if let fragment {
            result += "#\(fragment.value)"
        }

        return IETF.RFC.`3986`.URI(unchecked: result)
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
        var input = path
        var output = ""

        while !input.isEmpty {

            if input.hasPrefix("../") {
                input.removeFirst(3)
            } else if input.hasPrefix("./") {
                input.removeFirst(2)
            } else if input.hasPrefix("/./") {
                input = "/" + input.dropFirst(3)
            } else if input == "/." {
                input = "/"
            } else if input.hasPrefix("/../") {
                input = "/" + input.dropFirst(4)
                output = String(output[..<(output.lastIndex(of: "/") ?? output.startIndex)])
            } else if input == "/.." {
                input = "/"
                output = String(output[..<(output.lastIndex(of: "/") ?? output.startIndex)])
            } else if input == "." || input == ".." {
                input = ""
            } else {

                let startIndex = input.index(after: input.startIndex)
                if let slashIndex = input[startIndex...].firstIndex(of: "/") {
                    let segment = String(input[..<slashIndex])
                    output += segment
                    input = String(input[slashIndex...])
                } else {
                    output += input
                    input = ""
                }
            }
        }

        return output
    }

}

extension IETF.RFC.`3986` {

    public static func isValidURI(_ string: String) -> Bool {

        if string.isEmpty { return true }

        return IETF.RFC.`3986`.URI.Cache._parseAndValidate(string) != nil
    }

    public static func isValidHTTP<Representable: URIRepresentable>(_ uri: Representable) -> Bool {
        guard let scheme = uri.uri.scheme else { return false }
        return scheme.value == "http" || scheme.value == "https"
    }

    public static func isValidHTTP(_ string: String) -> Bool {
        let uri: URI
        do throws(IETF.RFC.`3986`.Error) {
            uri = try URI(string)
        } catch {
            return false
        }
        return uri.scheme?.value == "http" || uri.scheme?.value == "https"
    }
}

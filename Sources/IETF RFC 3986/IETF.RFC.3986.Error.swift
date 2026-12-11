extension IETF.RFC.`3986` {

    @frozen public enum Error: Swift::Error, Hashable, Sendable {

        case invalidURI(String)

        case invalidComponent(String)

        case conversionFailed(String)
    }
}

extension IETF.RFC.`3986`.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .invalidURI(let value):
            return
                "Invalid URI: '\(value)'. URIs must follow RFC 3986 syntax and contain only ASCII characters."

        case .invalidComponent(let component):
            return "Invalid URI component: '\(component)'"

        case .conversionFailed(let reason):
            return "URI conversion failed: \(reason)"
        }
    }
}

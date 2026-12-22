extension IETF.RFC.`3986`.URI.Canonicalization.Error {
    @frozen public enum Host: Equatable {
        case empty
        case invalid(String)
    }
}

extension IETF.RFC.`3986`.URI.Canonicalization.Error.Host: Swift.Hashable {}

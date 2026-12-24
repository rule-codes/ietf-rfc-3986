extension IETF.RFC.`3986`.URI.Canonicalization.Error {
    @frozen public enum Path: Equatable {
        case unrooted(String)
    }
}

extension IETF.RFC.`3986`.URI.Canonicalization.Error.Path: Swift.Hashable {}

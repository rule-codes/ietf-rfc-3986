extension IETF.RFC.`3986`.URI.Canonicalization.Error {
    @frozen public enum Port: Equatable {
        case invalid(String)
        case range(Int)
    }
}

extension IETF.RFC.`3986`.URI.Canonicalization.Error.Port: Swift.Hashable {}

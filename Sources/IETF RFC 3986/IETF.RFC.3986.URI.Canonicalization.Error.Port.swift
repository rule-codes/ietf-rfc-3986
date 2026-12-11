extension IETF.RFC.`3986`.URI.Canonicalization.Error {
    @frozen public enum Port: Equatable, Sendable {
        case invalid(String)
        case range(Int)
    }
}

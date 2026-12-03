extension IETF.RFC.`3986`.URI.Canonicalization.Error {
    public enum Host: Equatable, Sendable {
        case empty
        case invalid(String)
    }
}

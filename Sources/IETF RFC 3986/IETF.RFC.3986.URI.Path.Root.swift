extension IETF.RFC.`3986`.URI.Path {

    @frozen public enum Root: Sendable, Hashable {

        case rooted

        case unrooted
    }
}

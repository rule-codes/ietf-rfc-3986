extension IETF.RFC.`3986`.URI.Path {

    /// Whether a path starts at the root, with `/` (RFC 3986 §3.3, path-absolute),
    /// or not (path-rootless, path-noscheme).
    public enum Root: Sendable, Hashable {

        case rooted

        case unrooted
    }
}

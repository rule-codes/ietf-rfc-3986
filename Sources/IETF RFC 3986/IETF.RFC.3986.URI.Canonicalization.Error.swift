extension IETF.RFC.`3986`.URI.Canonicalization {
    @frozen public enum Error: Swift::Error, Equatable {
        case host(Host)
        case port(Port)
        case path(Path)
    }
}

extension IETF.RFC.`3986`.URI.Canonicalization.Error: Swift.Hashable {}

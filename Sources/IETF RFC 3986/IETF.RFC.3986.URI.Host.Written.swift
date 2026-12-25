extension IETF.RFC.`3986`.URI.Host {
    public struct Written: Hashable, Sendable {
        public let text: Substring

        init(_ text: Substring) {
            self.text = text
        }
    }
}

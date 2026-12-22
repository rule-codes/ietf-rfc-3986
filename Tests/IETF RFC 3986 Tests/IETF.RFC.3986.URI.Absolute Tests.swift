import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Absolute Tests` {

    @Test(arguments: ["https://example.com/a?b", "https://example.com", "mailto:user@example.com"])
    func `a URI with a scheme and something after it is absolute`(text: String) throws {
        let absolute = try IETF.RFC.`3986`.URI.Absolute(text)
        #expect(absolute.description == text)
        #expect(absolute.uri == text)
    }

    @Test func `a relative reference, a fragment and a bare scheme are refused`() {
        #expect(throws: IETF.RFC.`3986`.Error.invalidURI("/a: an absolute URI has a scheme")) {
            try IETF.RFC.`3986`.URI.Absolute("/a")
        }
        #expect(throws: IETF.RFC.`3986`.Error.invalidURI("https://example.com#a: an absolute URI has no fragment")) {
            try IETF.RFC.`3986`.URI.Absolute("https://example.com#a")
        }
        #expect(throws: IETF.RFC.`3986`.Error.invalidURI("https:: an absolute URI has something after its scheme")) {
            try IETF.RFC.`3986`.URI.Absolute("https:")
        }
    }
}

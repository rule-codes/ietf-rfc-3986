import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Absolute Tests` {

    @Test(.tags(.`section 4.3`, .`rule absolute-URI`), arguments: ["https://example.com/a?b", "https://example.com", "mailto:user@example.com"])
    func `a URI with a scheme and something after it is absolute`(text: String) throws {
        let absolute = try IETF.RFC.`3986`.URI.Absolute(text)
        #expect(absolute.description == text)
        #expect(absolute.uri == text)
    }

    @Test(.tags(.`section 4.3`, .`rule absolute-URI`)) func `a relative reference and a fragment are refused`() {
        #expect(throws: IETF.RFC.`3986`.Error.invalidURI("/a: an absolute URI has a scheme")) {
            try IETF.RFC.`3986`.URI.Absolute("/a")
        }
        #expect(throws: IETF.RFC.`3986`.Error.invalidURI("https://example.com#a: an absolute URI has no fragment")) {
            try IETF.RFC.`3986`.URI.Absolute("https://example.com#a")
        }
    }

    @Test(.tags(.`section 4.3`, .`rule absolute-URI`), arguments: ["https:", "file:///", "x:/", "about:", "dav:", "x:?q"])
    func `the path of an absolute URI may be empty`(text: String) throws {
        #expect(try IETF.RFC.`3986`.URI.Absolute(text).description == text)
    }
}

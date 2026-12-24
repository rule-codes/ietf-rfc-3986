import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI Tests` {

    @Test func `a URI compares with text on either side, and hashes by its text`() throws {
        let uri = try IETF.RFC.`3986`.URI("https://example.com/a")
        let text = "https://example.com/a"
        #expect(text == uri)
        #expect(!("https://example.com/b" == uri))
        #expect(try Set([uri, IETF.RFC.`3986`.URI(text), IETF.RFC.`3986`.URI("https://example.com/b")]).count == 2)
    }

    @Test func `a URI is read from ASCII bytes, and refused when they are no URI`() throws {
        #expect(try IETF.RFC.`3986`.URI(ascii: "https://example.com/a".utf8.map(Byte.init(bitPattern:))).path?.segments == ["a"])
        #expect(throws: IETF.RFC.`3986`.Error.invalidURI("a b")) {
            try IETF.RFC.`3986`.URI(ascii: "a b".utf8.map(Byte.init(bitPattern:)))
        }
    }

    @Test func `a URI represents itself`() throws {
        func text(of value: some IETF.RFC.`3986`.URI.Representable) -> String { value.uri.value }
        #expect(try text(of: IETF.RFC.`3986`.URI("https://example.com/a")) == "https://example.com/a")
    }

    @Test func `a URI without a path keeps none when its query changes`() throws {
        let base = try IETF.RFC.`3986`.URI("https://example.com")
        #expect(try base.resolve("?q=1").value == "https://example.com?q=1")
        #expect(try base.settingQuery(IETF.RFC.`3986`.URI.Query("q=1")).value == "https://example.com?q=1")
    }

    @Test func `a relative reference stays relative when its query changes`() throws {
        #expect(try IETF.RFC.`3986`.URI("/a").settingQuery(IETF.RFC.`3986`.URI.Query("q=1")).value == "/a?q=1")
    }

    #if Coder
        @Test func `a URI is made of its components`() throws {
            let authority = try IETF.RFC.`3986`.URI.Authority("user@example.com:8443")
            let path = try IETF.RFC.`3986`.URI.Path("/a/b")
            #expect(try IETF.RFC.`3986`.URI(scheme: .https, authority: authority, path: path).value == "https://user@example.com:8443/a/b")
            #expect(
                try IETF.RFC.`3986`.URI(
                    scheme: .https,
                    authority: authority,
                    path: path,
                    query: IETF.RFC.`3986`.URI.Query("q=1"),
                    fragment: IETF.RFC.`3986`.URI.Fragment("top")
                ).value == "https://user@example.com:8443/a/b?q=1#top"
            )
        }

        @Test func `a canonical URI without a path has none`() throws {
            let uri = try IETF.RFC.`3986`.URI("http://example.com")
            #expect(try uri.canonical(authority: IETF.RFC.`3986`.URI.Authority("canonical.com")).value == "http://canonical.com")
        }
    #endif
}

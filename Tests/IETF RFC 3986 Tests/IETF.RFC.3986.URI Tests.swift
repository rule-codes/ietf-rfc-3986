import Byte
import IETF_RFC_3986
import Testing

#if Coder
    import ASCII
#endif

@Suite struct `IETF.RFC.3986.URI Tests` {

    @Test(.tags(.`section 6.2.1`)) func `a URI compares with text on either side, and hashes by its text`() throws {
        let uri = try IETF.RFC.`3986`.URI("https://example.com/a")
        let text = "https://example.com/a"
        #expect(text == uri)
        #expect(!("https://example.com/b" == uri))
        #expect(try Set([uri, IETF.RFC.`3986`.URI(text), IETF.RFC.`3986`.URI("https://example.com/b")]).count == 2)
    }

    @Test func `a URI is read from ASCII bytes, and refused when they are no URI`() throws {
        #expect(try IETF.RFC.`3986`.URI(ascii: "https://example.com/a".utf8.map(Byte.init(bitPattern:))).path.segments == ["a"])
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

    @Test func `a relative reference is neither secure nor HTTP`() throws {
        let reference = try IETF.RFC.`3986`.URI("/a")
        #expect(!reference.isSecure)
        #expect(!reference.isHTTP)
        #expect(!IETF.RFC.`3986`.isValidHTTP("/a"))
    }

    @Test func `a URI taken unchecked has no component that its text does not hold`() {
        #expect(IETF.RFC.`3986`.URI(unchecked: "//a b/c").authority == nil)
        #expect(IETF.RFC.`3986`.URI(unchecked: "/a b").path == .empty)
    }

    @Test(.tags(.`section 5.2.1`, .`section 5.2.3`)) func `a base without a slash in its path gives way to the reference`() throws {
        #expect(try IETF.RFC.`3986`.URI("a:b").resolve("c").value == "a:c")
    }

    @Test func `an error names what failed`() {
        #expect(IETF.RFC.`3986`.Error.conversionFailed("why").description == "URI conversion failed: why")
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

        @Test func `a URI taken unchecked is written into ASCII codes percent-encoded`() {
            var codes: [ASCII.Code] = []
            IETF.RFC.`3986`.URI.serialize(IETF.RFC.`3986`.URI(unchecked: "http://a/\u{E9}?b%20c"), into: &codes)
            #expect(codes.map(\.byte) == [Byte](utf8: "http://a/%C3%A9?b%20c"))
        }

        @Test func `a port that no number holds is written as it was read`() throws {
            var codes: [ASCII.Code] = []
            IETF.RFC.`3986`.URI.Authority.serialize(try IETF.RFC.`3986`.URI.Authority("a:65536"), into: &codes)
            #expect(codes.map(\.byte) == [Byte](utf8: "a:65536"))
        }
    #endif
}

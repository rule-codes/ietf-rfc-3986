#if Coder
    import Coder
    import IETF_RFC_3986
    import Testing

    @Suite struct `IETF.RFC.3986.URI+Coder.Textual Tests` {

        @Test func `a URI is coded as its text`() throws {
            #expect(try IETF.RFC.`3986`.URI(coded: "https://example.com/a?b#c").coded == "https://example.com/a?b#c")
        }

        @Test func `a text that is no URI is refused with the reason`() throws {
            let text = "https://exa mple.com"
            let reason = try #require(throws: IETF.RFC.`3986`.Error.self) { try IETF.RFC.`3986`.URI(text) }
            #expect(throws: Coder::Coder.Refusal(expected: "RFC 3986 URI", text: text, reason: reason)) { try IETF.RFC.`3986`.URI(coded: text) }
        }
    }
#endif

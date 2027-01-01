import Testing

@testable import IETF_RFC_3986

enum `URI Components Tests` {}

extension `URI Components Tests` {
    @Suite
    struct `Authority as one component` {

        @Test(.tags(.`section 3.2`, .`rule authority`))
        func `Userinfo, host and port are one authority`() throws {
            let uri = try IETF.RFC.`3986`.URI("http://user@example.com:8080/a")
            #expect(try uri.authority == IETF.RFC.`3986`.URI.Authority("user@example.com:8080"))
        }

        @Test(.tags(.`section 3.2`, .`rule authority`))
        func `No authority and an empty one are two answers`() throws {
            #expect(try IETF.RFC.`3986`.URI("mailto:a@example.com").authority == nil)
            #expect(try IETF.RFC.`3986`.URI("file:///x").authority == IETF.RFC.`3986`.URI.Authority(""))
        }

        @Test
        func `A port no number type holds stays in the authority`() throws {
            #expect(try IETF.RFC.`3986`.URI("http://h:65536/").authority?.unheldPort == "65536")
        }
    }

    @Suite
    struct `Same-document reference (section 4.4)` {

        static let base = "http://a/b/c/d;p?q"

        @Test(.tags(.`section 4.4`), arguments: ["", "#s", "http://a/b/c/d;p?q#s", "d;p?q#s"])
        func `A reference to the base apart from its fragment is one`(reference: String) throws {
            let base = try IETF.RFC.`3986`.URI(Self.base + "#old")
            #expect(try base.isSameDocumentReference(IETF.RFC.`3986`.URI(reference)))
        }

        @Test(.tags(.`section 4.4`), arguments: ["?y", "g", "http://a/b/c/d;p"])
        func `A reference to anything else is not one`(reference: String) throws {
            let base = try IETF.RFC.`3986`.URI(Self.base)
            #expect(try !base.isSameDocumentReference(IETF.RFC.`3986`.URI(reference)))
        }
    }

    @Suite
    struct `Text for showing (section 3.2.1)` {

        @Test(
            .tags(.`section 3.2.1`),
            arguments: [
                ("ftp://user:secret@h/p?q#f", "ftp://user:@h/p?q#f"),
                ("ftp://:a:b@h", "ftp://:@h"),
                ("ftp://user:@h", "ftp://user:@h"),
                ("ftp://user@h:21", "ftp://user@h:21"),
                ("mailto:a:b@example.com", "mailto:a:b@example.com"),
            ]
        )
        func `What follows the first colon of the userinfo is left out`(written: String, shown: String) throws {
            #expect(try IETF.RFC.`3986`.URI(written).displayText == shown)
        }
    }

    @Suite
    struct `URI references in running text (Appendix C)` {

        @Test(.tags(.`section C`))
        func `The RFC's paragraph holds three references`() {
            let text = """
                Yes, Jim, I found it under "http://www.w3.org/Addressing/",
                but you can probably pick it up from <ftp://foo.example.
                com/rfc/>.  Note the warning in <http://www.ics.uci.edu/pub/
                ietf/uri/historical.html#WARNING>.
                """
            #expect(
                IETF.RFC.`3986`.URI.references(in: text).map(\.value) == [
                    "http://www.w3.org/Addressing/",
                    "ftp://foo.example.com/rfc/",
                    "http://www.ics.uci.edu/pub/ietf/uri/historical.html#WARNING",
                ]
            )
        }

        @Test(.tags(.`section C`))
        func `The old URL prefix is dropped`() {
            #expect(IETF.RFC.`3986`.URI.references(in: "<URL: http://a/> <URL:http://b/>").map(\.value) == ["http://a/", "http://b/"])
        }

        @Test(.tags(.`section C`))
        func `A line break after a hyphen keeps the hyphen`() {
            #expect(IETF.RFC.`3986`.URI.references(in: "<http://example.com/a-\r\n  b>").map(\.value) == ["http://example.com/a-b"])
        }

        @Test
        func `A delimiter that is never closed holds no reference`() {
            #expect(IETF.RFC.`3986`.URI.references(in: "<http://a/> and <http://b/").map(\.value) == ["http://a/"])
        }

        @Test(.tags(.`section C`))
        func `A stray delimiter or text that is no reference hides nothing`() {
            let text = "6\" pipe, a < b, \"é\" and <http://a/>, then <> and \"http://b/\""
            #expect(IETF.RFC.`3986`.URI.references(in: text).map(\.value) == ["http://a/", "http://b/"])
        }
    }
}

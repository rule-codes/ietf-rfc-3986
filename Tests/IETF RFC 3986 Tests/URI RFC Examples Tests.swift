import Testing

@testable import IETF_RFC_3986

enum `URI RFC Examples Tests` {}

extension `URI RFC Examples Tests` {
    @Suite
    struct `The examples of RFC 3986` {

        @Test(
            .tags(.`section 1.1.2`),
            arguments: [
                "ftp://ftp.is.co.za/rfc/rfc1808.txt",
                "http://www.ietf.org/rfc/rfc2396.txt",
                "ldap://[2001:db8::7]/c=GB?objectClass?one",
                "mailto:John.Doe@example.com",
                "news:comp.infosystems.www.servers.unix",
                "tel:+1-816-555-1212",
                "telnet://192.0.2.16:80/",
                "urn:oasis:names:specification:docbook:dtd:xml:4.1.2",
            ]
        )
        func `The example URIs of section 1.1.2 are read`(text: String) throws {
            #expect(try IETF.RFC.`3986`.URI(text).value == text)
        }

        @Test(.tags(.`section 1.1.1`, .`section 3`, .`rule URI`, .`rule hier-part`))
        func `The two example URIs of section 3 give their parts`() throws {
            let foo = try IETF.RFC.`3986`.URI("foo://example.com:8042/over/there?name=ferret#nose")
            #expect(foo.scheme?.value == "foo")
            #expect(foo.writtenHost?.text == "example.com")
            #expect(foo.port?.value == 8042)
            #expect(foo.path.description == "/over/there")
            #expect(foo.query?.description == "name=ferret")
            #expect(foo.fragment?.value == "nose")

            let urn = try IETF.RFC.`3986`.URI("urn:example:animal:ferret:nose")
            #expect(urn.scheme?.value == "urn")
            #expect(urn.authority == nil)
            #expect(urn.path.description == "example:animal:ferret:nose")
        }

        @Test(.tags(.`section 2.4`))
        func `A percent-encoded percent sign is not decoded twice (sections 2.1 and 2.4)`() {
            #expect(IETF.RFC.`3986`.normalizePercentEncoding("%2541") == "%2541")
        }

        @Test(.tags(.`section 2.5`), arguments: [("A", "A"), ("À", "%C3%80"), ("ア", "%E3%82%A2"), ("Laguna Beach", "Laguna%20Beach")])
        func `The characters of section 2.5 are encoded from UTF-8`(text: String, encoded: String) {
            #expect(String(decoding: IETF.RFC.`3986`.percentEncode(text.utf8), as: UTF8.self) == encoded)
        }

        @Test(.tags(.`section 3.2.2`, .`rule IP-literal`, .`rule host`), arguments: ["http://a/[x]", "http://a[1]/", "http://a/?[x]", "http://a/#]", "http://[::1]@h/", "x:[a]"])
        func `Square brackets stand only around an IP literal (section 3.2.2)`(text: String) {
            #expect(throws: IETF.RFC.`3986`.Error.self) { try IETF.RFC.`3986`.URI(text) }
        }

        @Test(.tags(.`section 3.2.2`, .`section 7.4`, .`rule IP-literal`, .`rule host`), arguments: ["192.0.2.256", "01.2.3.4", "127.1"])
        func `What is no IPv4 address is a registered name (sections 3.2.2 and 7.4)`(text: String) throws {
            #expect(try IETF.RFC.`3986`.URI.Host(text) == .registeredName(text))
        }

        @Test(
            .tags(
                .`section 3.3`,
                .`section 4.2`,
                .`rule path`,
                .`rule path-abempty`,
                .`rule path-absolute`,
                .`rule path-empty`,
                .`rule path-noscheme`,
                .`rule path-rootless`,
                .`rule pchar`,
                .`rule relative-part`,
                .`rule relative-ref`,
                .`rule segment`,
                .`rule segment-nz`,
                .`rule segment-nz-nc`
            ),
            arguments: [":a", "1a:b"]
        )
        func `A colon in the first segment of a path is no relative reference (sections 3.3 and 4.2)`(text: String) {
            #expect(throws: IETF.RFC.`3986`.Error.self) { try IETF.RFC.`3986`.URI(text) }
        }

        @Test(.tags(.`section 4.2`, .`rule relative-part`, .`rule relative-ref`))
        func `A dot segment lets a relative reference carry a colon (section 4.2)`() throws {
            let base = try IETF.RFC.`3986`.URI("http://a/b/c/d;p?q")
            #expect(try base.resolve("./this:that").value == "http://a/b/c/this:that")
        }

        @Test(.tags(.`section 5.1`))
        func `The fragment of a base has no effect on the target (section 5.1)`() throws {
            let base = try IETF.RFC.`3986`.URI("http://a/b/c/d;p?q#old")
            #expect(try base.resolve("g").value == "http://a/b/c/g")
            #expect(try base.resolve("").value == "http://a/b/c/d;p?q")
        }

        @Test(.tags(.`section 6.1`))
        func `Two URIs are compared without their fragments (section 6.1)`() throws {
            let first = try IETF.RFC.`3986`.URI("http://a/b#one")
            let second = try IETF.RFC.`3986`.URI("http://a/b#two")
            #expect(first != second)
            #expect(first.settingFragment(nil) == second.settingFragment(nil))
        }

        @Test(.tags(.`section 6.2.2`))
        func `The pair of section 6.2.2 is equal after normalization`() throws {
            let first = try IETF.RFC.`3986`.URI("example://a/b/c/%7Bfoo%7D")
            let second = try IETF.RFC.`3986`.URI("eXAMPLE://a/./b/../b/%63/%7bfoo%7d")
            #expect(first.normalized() == second.normalized())
        }

        @Test(.tags(.`section 6.2.3`), arguments: ["http://example.com/?", "http://example.com/#"])
        func `An empty query or fragment keeps its delimiter (section 6.2.3)`(text: String) throws {
            #expect(try IETF.RFC.`3986`.URI(text).normalized().value == text)
        }

        @Test(.tags(.`section 7.6`))
        func `The host of the misleading URI is the address (section 7.6)`() throws {
            let uri = try IETF.RFC.`3986`.URI("ftp://cnn.example.com&story=breaking_news@10.0.0.1/top_story.htm")
            #expect(uri.writtenHost?.text == "10.0.0.1")
            #expect(uri.host?.ipv4Address != nil)
        }

        @Test(.tags(.`section B`))
        func `The URI of Appendix B gives the five components`() throws {
            let text = "http://www.ics.uci.edu/pub/ietf/uri/#Related"
            for uri in [try IETF.RFC.`3986`.URI(text), IETF.RFC.`3986`.URI(unchecked: text)] {
                #expect(uri.scheme?.value == "http")
                #expect(try uri.authority == IETF.RFC.`3986`.URI.Authority("www.ics.uci.edu"))
                #expect(uri.path.description == "/pub/ietf/uri/")
                #expect(uri.query == nil)
                #expect(uri.fragment?.value == "Related")
            }
        }
    }
}

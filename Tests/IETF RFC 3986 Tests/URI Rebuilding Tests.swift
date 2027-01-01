import Testing

@testable import IETF_RFC_3986

enum `URI Rebuilding Tests` {}

extension `URI Rebuilding Tests` {
    @Suite
    struct `What a rebuilt URI identifies` {

        static let texts: [String] = [
            "file:///x/y", "x://u@/p", "file:////x", "x://@h:/p?#", "http://example.com:65536/a",
            "ftp://[::1]:21", "mailto:a@example.com", "urn:a:b", "a:/b", "x:y", "a/b:c", "./a:b",
            "../a", "//h", "/a//b", "?q", "#f", "", "x://h//a",
        ]

        static func components(_ uri: IETF.RFC.`3986`.URI) throws -> [String?] {
            let read = try IETF.RFC.`3986`.URI(uri.value)
            return try parts(of: read.value)
        }

        static func parts(of text: String) throws -> [String?] {
            let parts = try IETF.RFC.`3986`.URI.Cache.validated(text)
            return [parts.scheme, parts.authority, parts.pathText, parts.query, parts.fragment].map { $0.map(String.init) }
        }

        @Test(.tags(.`section 5.3`, .`rule result`), arguments: texts)
        func `A URI rebuilt with its own parts, read again, has the same components`(text: String) throws {
            let uri = try IETF.RFC.`3986`.URI(text)
            let expected = try Self.parts(of: text)
            #expect(try Self.components(uri.settingQuery(uri.query)) == expected)
            #expect(try Self.components(uri.settingFragment(uri.fragment)) == expected)
            #expect(try Self.components(uri.settingPath(uri.path)) == expected)
            #expect(try Self.components(uri.normalizePercentEncoding()) == expected)
        }

        @Test
        func `An authority with an empty host stays through every rebuilding`() throws {
            let uri = try IETF.RFC.`3986`.URI("file:///x/y")
            #expect(uri.normalized().value == "file:///x/y")
            #expect(uri.normalizePercentEncoding().value == "file:///x/y")
            #expect(uri.appendingPathComponent("z").value == "file:///x/y/z")
            #expect(uri.appendingQueryItem(name: "a", value: "1").value == "file:///x/y?a=1")
            #expect(uri.settingQuery(nil).value == "file:///x/y")
            #expect(uri.settingFragment(nil).value == "file:///x/y")
            #expect(try uri.settingPath(IETF.RFC.`3986`.URI.Path("/p")).value == "file:///p")
            #expect(try IETF.RFC.`3986`.URI("x://u@/p").normalized().value == "x://u@/p")
            #expect(try IETF.RFC.`3986`.URI("file:////x").normalized().value == "file:////x")
        }

        @Test(.tags(.`section 3.3`, .`rule path`, .`rule path-abempty`, .`rule path-absolute`, .`rule path-empty`, .`rule path-noscheme`, .`rule path-rootless`))
        func `A path that section 3.3 forbids is written so that it reads back, or refused`() throws {
            let doubled = try IETF.RFC.`3986`.URI.Path("//a/b")
            #expect(try IETF.RFC.`3986`.URI("x:y").settingPath(doubled).value == "x:/.//a/b")
            let colon = try IETF.RFC.`3986`.URI.Path("a:b")
            #expect(try IETF.RFC.`3986`.URI("x").settingPath(colon).value == "./a:b")
            let rootless = try IETF.RFC.`3986`.URI.Path("evil/x")
            #expect(throws: IETF.RFC.`3986`.Error.self) {
                try IETF.RFC.`3986`.URI("https://h/a").settingPath(rootless)
            }
        }

        @Test(arguments: [("a:/b", "/.//x"), ("a:/b/c", "..//x")])
        func `Resolution never turns a path into an authority`(base: String, reference: String) throws {
            let resolved = try IETF.RFC.`3986`.URI(base).resolve(reference)
            #expect(resolved.value == "a:/.//x")
            #expect(resolved.host == nil)
        }

        @Test
        func `Normalization never turns a path into an authority`() throws {
            #expect(try IETF.RFC.`3986`.URI("a:/.//x").normalized().value == "a:/.//x")
        }

        @Test(.tags(.`section 6.2.2.3`), arguments: ["../a", "./a:b", "a/../b", "//h/a/../b"])
        func `A relative reference keeps its dot segments`(reference: String) throws {
            #expect(try IETF.RFC.`3986`.URI(reference).normalized().value == reference)
        }

        @Test(.tags(.`section 5.1`, .`section 5.2.1`))
        func `A base has a scheme, and its fragment is dropped`() throws {
            #expect(throws: IETF.RFC.`3986`.Error.self) {
                try IETF.RFC.`3986`.URI("/a/b").resolve("c")
            }
            #expect(try IETF.RFC.`3986`.URI("http://a/b#f").resolve("").value == "http://a/b")
        }

        @Test(.tags(.`section 6.2.2.2`))
        func `Percent-encodings are normalized in the userinfo, the host and the fragment`() throws {
            let uri = try IETF.RFC.`3986`.URI("http://%7e%3a@ex%41%c3%80/%7e#%7e%c3%80")
            #expect(uri.normalized().value == "http://~%3A@exa%C3%80/~#~%C3%80")
            #expect(uri.normalizePercentEncoding().value == "http://~%3A@exA%C3%80/~#~%C3%80")
            #expect(try IETF.RFC.`3986`.URI.Host("Ex%c3%80") == .registeredName("ex%C3%80"))
        }

        @Test(
            .tags(.`section 3.2`, .`section 3.2.3`, .`section 6.2.3`, .`rule authority`, .`rule port`),
            arguments: ["http://example.com", "http://example.com/", "http://example.com:/", "http://example.com:80/"]
        )
        func `The four URIs of section 6.2.3 become one`(text: String) throws {
            #expect(try IETF.RFC.`3986`.URI(text).normalized().value == "http://example.com/")
        }

        @Test(.tags(.`section 6.2.3`))
        func `Every scheme drops its default port and gains the path of an authority`() throws {
            #expect(try IETF.RFC.`3986`.URI("ws://h:80").normalized().value == "ws://h/")
            #expect(try IETF.RFC.`3986`.URI("wss://h:443").normalized().value == "wss://h/")
            #expect(try IETF.RFC.`3986`.URI("ftps://h:990").normalized().value == "ftps://h/")
            #expect(try IETF.RFC.`3986`.URI("x://h:").normalized().value == "x://h/")
        }

        #if Coder
            @Test
            func `A URI of components refuses a rootless path under an authority`() throws {
                let authority = try IETF.RFC.`3986`.URI.Authority("h")
                let path = try IETF.RFC.`3986`.URI.Path("evil/x")
                #expect(throws: IETF.RFC.`3986`.Error.self) {
                    try IETF.RFC.`3986`.URI(scheme: .https, authority: authority, path: path)
                }
            }

            @Test
            func `A canonical URI refuses an authority before a rootless path`() throws {
                let uri = try IETF.RFC.`3986`.URI("x:a")
                let authority = try IETF.RFC.`3986`.URI.Authority("h")
                #expect(throws: IETF.RFC.`3986`.URI.Canonicalization.Error.path(.unrooted("a"))) {
                    try uri.canonical(authority: authority)
                }
            }
        #endif
    }
}

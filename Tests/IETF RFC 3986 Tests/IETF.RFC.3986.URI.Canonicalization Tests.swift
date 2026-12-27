#if Coder
    import IETF_RFC_3986
    import Testing

    typealias URI = IETF.RFC.`3986`.URI

    @Suite
    struct `IETF.RFC.3986.URI.Canonicalization Tests` {
        @Suite
        struct Unit {
            @Test
            func `canonical replaces host and port`() throws(URI.Canonicalization.Error) {
                let uri = URI(unchecked: "https://example.com:8080/path")
                let result = try uri.canonical(authority: URI.Canonicalization.authority("canonical.com:9090"))

                #expect(result == "https://canonical.com:9090/path")
            }

            @Test
            func `canonical removes the port when host omits it`() throws(URI.Canonicalization.Error) {
                let uri = URI(unchecked: "https://example.com:8080/path")
                let result = try uri.canonical(authority: URI.Canonicalization.authority("canonical.com"))

                #expect(result == "https://canonical.com/path")
            }

            @Test
            func `canonical preserves an explicit default port`() throws(URI.Canonicalization.Error) {
                let uri = URI(unchecked: "https://example.com/path")
                let result = try uri.canonical(authority: URI.Canonicalization.authority("canonical.com:443"))

                #expect(result == "https://canonical.com:443/path")
            }

            @Test
            func `canonical accepts RFC 3986 IPv6 authority`() throws(URI.Canonicalization.Error) {
                let uri = URI(unchecked: "https://example.com/path")
                let result = try uri.canonical(authority: URI.Canonicalization.authority("[2001:db8::1]:8443"))

                #expect(result == "https://[2001:db8::1]:8443/path")
            }
        }

        @Suite
        struct `Edge Case` {
            @Test
            func `canonical keeps the userinfo of the URI`() throws(URI.Canonicalization.Error) {
                let uri = URI(unchecked: "https://user@example.com/path")
                let result = try uri.canonical(authority: URI.Canonicalization.authority("canonical.com"))

                #expect(result == "https://user@canonical.com/path")
            }

            @Test
            func `canonical takes the userinfo of the authority when it has one`() throws(URI.Canonicalization.Error) {
                let uri = URI(unchecked: "https://user@example.com/path")
                let result = try uri.canonical(authority: URI.Canonicalization.authority("other:secret@canonical.com:8443"))

                #expect(result == "https://other:secret@canonical.com:8443/path")
            }

            @Test
            func `canonical rejects an empty host`() {
                let uri = URI(unchecked: "https://example.com/path")

                #expect(throws: URI.Canonicalization.Error.host(.empty)) {
                    try uri.canonical(authority: URI.Canonicalization.authority(""))
                }
            }

            @Test
            func `canonical rejects a nonnumeric port`() {
                let uri = URI(unchecked: "https://example.com/path")

                #expect(throws: URI.Canonicalization.Error.port(.invalid("invalid"))) {
                    try uri.canonical(authority: URI.Canonicalization.authority("canonical.com:invalid"))
                }
            }

            @Test(arguments: [("a b", "a b"), ("a b:80", "a b:80"), ("[::1", "[::1"), ("[::1]x", "[::1]x")])
            func `an authority with a malformed host is refused by its host`(text: String, named: String) {
                #expect(throws: URI.Canonicalization.Error.host(.invalid(named))) { try URI.Canonicalization.authority(text) }
            }

            @Test
            func `a port is refused with its number where an integer holds it, else with its text`() throws {
                #expect(throws: URI.Canonicalization.Error.port(.range(-1))) { try URI.Canonicalization.authority("[::1]:-1") }
                #expect(throws: URI.Canonicalization.Error.port(.invalid("99999999999999999999"))) {
                    try URI.Canonicalization.authority("a:99999999999999999999")
                }
                let authority = try URI.Authority("a:65536")
                #expect(throws: URI.Canonicalization.Error.port(.range(65536))) {
                    try URI(unchecked: "https://example.com/").canonical(authority: authority)
                }
            }

            @Test
            func `canonical rejects an out of range port`() {
                let uri = URI(unchecked: "https://example.com/path")

                #expect(throws: URI.Canonicalization.Error.port(.range(0))) {
                    try uri.canonical(authority: URI.Canonicalization.authority("canonical.com:0"))
                }

                #expect(throws: URI.Canonicalization.Error.port(.range(65536))) {
                    try uri.canonical(authority: URI.Canonicalization.authority("canonical.com:65536"))
                }
            }
        }

        @Suite
        struct Integration {
            @Test
            func `canonical preserves path query and fragment`() throws(URI.Canonicalization.Error) {
                let uri = URI(unchecked: "https://example.com/path?query=value#fragment")
                let result = try uri.canonical(authority: URI.Canonicalization.authority("canonical.com"))

                #expect(result == "https://canonical.com/path?query=value#fragment")
            }
        }
    }
#endif

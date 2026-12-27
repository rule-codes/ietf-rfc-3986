#if Coder
    import Byte
    import Coder
    import Cursor
    import IETF_RFC_3986
    import Parser
    import IETF_RFC_4291
    import IETF_RFC_5952
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.3986 Tests` {}

    extension `IETF.RFC.3986 Tests` {
        @Suite struct Coder {}
    }

    extension `IETF.RFC.3986 Tests`.Coder {
        @Suite struct `Scheme Tests` {}

        @Suite struct `Userinfo Tests` {}

        @Suite struct `Host Tests` {}

        @Suite struct `Port Tests` {}

        @Suite struct `Path Tests` {}

        @Suite struct `Query Tests` {}

        @Suite struct `Fragment Tests` {}

        @Suite struct `Authority Tests` {}

        @Suite struct `Percent Encoded Tests` {}

        @Suite struct `URI Tests` {}
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Scheme Tests` {

        @Test
        func `reads a scheme and stops at the colon`() throws {
            var input = [Byte](utf8: "https://example.com")[...]
            #expect(try IETF.RFC.`3986`.URI.Scheme.coder.parse(&input) == .https)
            #expect(input.first == Byte(bitPattern: 0x3A))
        }

        @Test
        func `accepts digits, plus, minus and dot after the first letter`() throws {
            var input = [Byte](utf8: "a1+b-c.d:rest")[...]
            #expect(try IETF.RFC.`3986`.URI.Scheme.coder.parse(&input).rawValue == "a1+b-c.d")
        }

        @Test
        func `rejects a scheme that does not start with a letter and restores the cursor`() {
            var input = [Byte](utf8: "1http:")[...]
            #expect(throws: IETF.RFC.`3986`.URI.Scheme.Error.invalidStart("1", byte: Byte(bitPattern: 0x31))) {
                try IETF.RFC.`3986`.URI.Scheme.coder.parse(&input)
            }
            #expect(input.count == 6)
        }

        @Test
        func `rejects empty input`() {
            var input = [Byte](utf8: "")[...]
            #expect(throws: IETF.RFC.`3986`.URI.Scheme.Error.empty) {
                try IETF.RFC.`3986`.URI.Scheme.coder.parse(&input)
            }
        }

        @Test
        func `round-trips`() throws {
            #expect(try type(of: IETF.RFC.`3986`.URI.Scheme.https).coder.serialize(IETF.RFC.`3986`.URI.Scheme.https) == [Byte](utf8: "https"))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Userinfo Tests` {

        @Test
        func `reads userinfo characters and stops at the at sign`() throws {
            var input = [Byte](utf8: "user:pass@host")[...]
            #expect(try IETF.RFC.`3986`.URI.Userinfo.coder.parse(&input).rawValue == "user:pass")
            #expect(input.first == Byte(bitPattern: 0x40))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Host Tests` {

        @Test
        func `reads a registered name`() throws {
            var input = [Byte](utf8: "example.com:8080")[...]
            #expect(try IETF.RFC.`3986`.URI.Host.coder.parse(&input) == .registeredName("example.com"))
            #expect(input.first == Byte(bitPattern: 0x3A))
        }

        @Test
        func `reads a bracketed IP literal`() throws {
            var input = [Byte](utf8: "[::1]/path")[...]
            let host = try IETF.RFC.`3986`.URI.Host.coder.parse(&input)
            #expect(host.ipv6Address == IETF.RFC.`4291`.IPv6.Address.loopback)
            #expect(input.first == Byte(bitPattern: 0x2F))
        }

        @Test
        func `rejects an unterminated IP literal and restores the cursor`() {
            var input = [Byte](utf8: "[::1")[...]
            #expect(throws: IETF.RFC.`3986`.URI.Host.Error.self) {
                try IETF.RFC.`3986`.URI.Host.coder.parse(&input)
            }
            #expect(input.count == 4)
        }

        @Test
        func `reads an empty host`() throws {
            var input = [Byte](utf8: "/path")[...]
            #expect(try IETF.RFC.`3986`.URI.Host.coder.parse(&input) == .registeredName(""))
            #expect(input.count == 5)
        }

        @Test
        func `reads a URI with an empty host`() throws {
            var input = [Byte](utf8: "file:///x")[...]
            let uri = try IETF.RFC.`3986`.URI.coder.parse(&input)
            #expect(uri.value == "file:///x")
            #expect(uri.host == .registeredName(""))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Port Tests` {

        @Test
        func `reads a decimal port`() throws {
            var input = [Byte](utf8: "8080/")[...]
            #expect(try IETF.RFC.`3986`.URI.Port.coder.parse(&input).value == 8080)
            #expect(input.first == Byte(bitPattern: 0x2F))
        }

        @Test
        func `rejects a non-digit`() {
            var input = [Byte](utf8: "x")[...]
            #expect(throws: IETF.RFC.`3986`.URI.Port.Error.empty) {
                try IETF.RFC.`3986`.URI.Port.coder.parse(&input)
            }
        }

        @Test
        func `rejects a port beyond sixteen bits`() {
            var input = [Byte](utf8: "70000")[...]
            #expect(throws: IETF.RFC.`3986`.URI.Port.Error.overflow("70000")) {
                try IETF.RFC.`3986`.URI.Port.coder.parse(&input)
            }
            #expect(input.count == 5)
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Path Tests` {

        @Test
        func `reads path characters including slashes and stops at the query`() throws {
            var input = [Byte](utf8: "/a/b%20c?x")[...]
            #expect(try IETF.RFC.`3986`.URI.Path.coder.parse(&input).description == "/a/b%20c")
            #expect(input.first == Byte(bitPattern: 0x3F))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Query Tests` {

        @Test
        func `reads query characters and stops at the hash`() throws {
            var input = [Byte](utf8: "a=1&b=2#frag")[...]
            #expect(try IETF.RFC.`3986`.URI.Query.coder.parse(&input).rawValue == "a=1&b=2")
            #expect(input.first == Byte(bitPattern: 0x23))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Fragment Tests` {

        @Test
        func `reads fragment characters`() throws {
            var input = [Byte](utf8: "section-1 rest")[...]
            #expect(try IETF.RFC.`3986`.URI.Fragment.coder.parse(&input).rawValue == "section-1")
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Authority Tests` {

        @Test
        func `reads userinfo, host and port`() throws {
            var input = [Byte](utf8: "user@example.com:8080/x")[...]
            let authority = try IETF.RFC.`3986`.URI.Authority.coder.parse(&input)
            #expect(authority.userinfo?.rawValue == "user")
            #expect(authority.host == .registeredName("example.com"))
            #expect(authority.port?.value == 8080)
            #expect(input.first == Byte(bitPattern: 0x2F))
        }

        @Test
        func `reads a bare host`() throws {
            var input = [Byte](utf8: "example.com/x")[...]
            let authority = try IETF.RFC.`3986`.URI.Authority.coder.parse(&input)
            #expect(authority.userinfo == nil)
            #expect(authority.host == .registeredName("example.com"))
            #expect(authority.port == nil)
        }

        @Test
        func `reads a bracketed IP literal host with a port`() throws {
            var input = [Byte](utf8: "[::1]:443")[...]
            let authority = try IETF.RFC.`3986`.URI.Authority.coder.parse(&input)
            #expect(authority.host.ipv6Address == IETF.RFC.`4291`.IPv6.Address.loopback)
            #expect(authority.port?.value == 443)
        }

        @Test
        func `round-trips`() throws {
            var input = [Byte](utf8: "user@example.com:8080")[...]
            let authority = try IETF.RFC.`3986`.URI.Authority.coder.parse(&input)
            #expect(try type(of: authority).coder.serialize(authority) == [Byte](utf8: "user@example.com:8080"))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Percent Encoded Tests` {

        @Test
        func `decodes a percent-encoded triplet`() throws {
            var input = [Byte](utf8: "%2Fx")[...]
            #expect(try IETF.RFC.`3986`.PercentEncoded.coder.parse(&input) == Byte(bitPattern: 0x2F))
            #expect(input.count == 1)
        }

        @Test
        func `decodes lowercase hexadecimal`() throws {
            var input = [Byte](utf8: "%2f")[...]
            #expect(try IETF.RFC.`3986`.PercentEncoded.coder.parse(&input) == Byte(bitPattern: 0x2F))
        }

        @Test
        func `rejects input that does not start with a percent`() {
            var input = [Byte](utf8: "x")[...]
            #expect(throws: IETF.RFC.`3986`.PercentEncoded.Error.expectedPercent) {
                try IETF.RFC.`3986`.PercentEncoded.coder.parse(&input)
            }
        }

        @Test(arguments: [UInt8(0x80), UInt8(0xFF)])
        func `rejects an octet of 0x80 or more as a hexadecimal digit`(octet: UInt8) {
            var input: ArraySlice<Byte> = [Byte(bitPattern: 0x25), Byte(bitPattern: octet), Byte(bitPattern: 0x30)][...]
            #expect(throws: IETF.RFC.`3986`.PercentEncoded.Error.expectedHexDigit) {
                try IETF.RFC.`3986`.PercentEncoded.coder.parse(&input)
            }
            #expect(input.count == 3)
        }

        @Test
        func `restores the cursor when no percent is read`() {
            var input = [Byte](utf8: "x2F")[...]
            #expect(throws: IETF.RFC.`3986`.PercentEncoded.Error.expectedPercent) {
                try IETF.RFC.`3986`.PercentEncoded.coder.parse(&input)
            }
            #expect(input.count == 3)
        }

        @Test
        func `rejects a truncated triplet and restores the cursor`() {
            var input = [Byte](utf8: "%2")[...]
            #expect(throws: IETF.RFC.`3986`.PercentEncoded.Error.expectedHexDigit) {
                try IETF.RFC.`3986`.PercentEncoded.coder.parse(&input)
            }
            #expect(input.count == 2)
        }

        @Test
        func `serializes uppercase`() throws {
            var buffer: [Byte] = []
            try IETF.RFC.`3986`.PercentEncoded.coder.serialize(Byte(bitPattern: 0x2F), into: &buffer)
            #expect(buffer == [Byte](utf8: "%2F"))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`URI Tests` {

        @Test
        func `parses an absolute URI with every component`() throws {
            var input = [Byte](utf8: "https://user@example.com:8080/a/b?x=1#f rest")[...]
            let uri = try IETF.RFC.`3986`.URI.coder.parse(&input)
            #expect(uri.value == "https://user@example.com:8080/a/b?x=1#f")
            #expect(uri.scheme == .https)
            #expect(uri.host == .registeredName("example.com"))
            #expect(uri.port?.value == 8080)
            #expect(uri.query?.rawValue == "x=1")
            #expect(uri.fragment?.rawValue == "f")
            #expect(input.first == Byte(bitPattern: 0x20))
        }

        @Test
        func `parses a URI without an authority`() throws {
            var input = [Byte](utf8: "mailto:a@b.example")[...]
            let uri = try IETF.RFC.`3986`.URI.coder.parse(&input)
            #expect(uri.scheme == .mailto)
            #expect(uri.value == "mailto:a@b.example")
        }

        @Test
        func `parses repeated question marks into the query and fragment`() throws {
            var input = [Byte](utf8: "https://example.com/a?b?c#d?e")[...]
            let uri = try IETF.RFC.`3986`.URI.coder.parse(&input)
            #expect(uri.path.description == "/a")
            #expect(uri.query?.description == "b?c")
            #expect(uri.fragment?.value == "d?e")
            #expect(input.isEmpty)
        }

        @Test(arguments: ["http/x", "http://a b%zz", "http://[::1", "a:/%zz", "a:b?%zz", "a:b#%zz"])
        func `rejects a malformed component and restores the cursor`(text: String) {
            var input = [Byte](utf8: text)[...]
            #expect(throws: IETF.RFC.`3986`.Error.self) {
                try IETF.RFC.`3986`.URI.coder.parse(&input)
            }
            #expect(input.count == text.utf8.count)
        }

        @Test
        func `rejects a missing scheme`() {
            var input = [Byte](utf8: "//example.com")[...]
            #expect(throws: IETF.RFC.`3986`.Error.self) {
                try IETF.RFC.`3986`.URI.coder.parse(&input)
            }
            #expect(input.count == 13)
        }

        @Test
        func `round-trips`() throws {
            let uri = try IETF.RFC.`3986`.URI("https://example.com/path?q=1")
            #expect(try type(of: uri).coder.serialize(uri) == [Byte](utf8: "https://example.com/path?q=1"))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Authority Tests` {
        @Test func `a present malformed port is committed`() {
            var input = [Byte](utf8: "example.com:invalid/path")[...]
            #expect(throws: IETF.RFC.`3986`.URI.Authority.Error.self) {
                try IETF.RFC.`3986`.URI.Authority.coder.parse(&input)
            }
            #expect(input.first == Byte(bitPattern: 0x2F))
        }

        @Test func `a missing port remains optional`() throws {
            var input = [Byte](utf8: "example.com?query")[...]
            let authority = try IETF.RFC.`3986`.URI.Authority.coder.parse(&input)
            #expect(authority.port == nil)
            #expect(input.first == Byte(bitPattern: 0x3F))
        }
    }

    extension `IETF.RFC.3986 Tests`.Coder {
        @Suite struct `Bad Escape Tests` {}
    }

    extension `IETF.RFC.3986 Tests`.Coder.`Bad Escape Tests` {

        @Test
        func `a component with a bad escape is refused and restores the cursor`() {
            var input = [Byte](utf8: "a%zz")[...]
            #expect(throws: IETF.RFC.`3986`.URI.Userinfo.Error.self) { try IETF.RFC.`3986`.URI.Userinfo.coder.parse(&input) }
            #expect(input.count == 4)
            #expect(throws: IETF.RFC.`3986`.URI.Host.Error.self) { try IETF.RFC.`3986`.URI.Host.coder.parse(&input) }
            #expect(input.count == 4)
            #expect(throws: IETF.RFC.`3986`.URI.Path.Error.self) { try IETF.RFC.`3986`.URI.Path.coder.parse(&input) }
            #expect(input.count == 4)
            #expect(throws: IETF.RFC.`3986`.URI.Query.Error.self) { try IETF.RFC.`3986`.URI.Query.coder.parse(&input) }
            #expect(input.count == 4)
            #expect(throws: IETF.RFC.`3986`.URI.Fragment.Error.self) { try IETF.RFC.`3986`.URI.Fragment.coder.parse(&input) }
            #expect(input.count == 4)
        }
    }
#endif

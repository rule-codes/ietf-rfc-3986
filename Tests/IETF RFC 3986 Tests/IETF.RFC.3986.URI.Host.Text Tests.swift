#if Coder
    import ASCII
    import Byte
    import IETF_RFC_3986
    import Testing

    enum `IETF.RFC.3986.URI.Host.Text Tests` {}

    extension `IETF.RFC.3986.URI.Host.Text Tests` {
        @Suite
        struct `RFC 3986 Host Text Tests` {

            private func text(_ host: IETF.RFC.`3986`.URI.Host) -> String {
                var codes: [ASCII.Code] = []
                IETF.RFC.`3986`.URI.Host.Text().serialize(host, into: &codes)
                return String(decoding: codes.map(\.underlying), as: UTF8.self)
            }

            @Test
            func `a registered name serializes as written`() throws {
                #expect(text(try IETF.RFC.`3986`.URI.Host("example.com")) == "example.com")
            }

            @Test
            func `a registered name outside ASCII is written percent-encoded`() {
                #expect(text(.registeredName("caf\u{E9}.example")) == "caf%C3%A9.example")
            }

            @Test
            func `a registered name outside ASCII is written into bytes percent-encoded`() {
                var bytes: [Byte] = []
                IETF.RFC.`3986`.URI.Host.serialize(.registeredName("\u{E9}"), into: &bytes)
                #expect(bytes == "%C3%A9".utf8.map(Byte.init(bitPattern:)))
            }

            @Test
            func `an IPv4 address serializes in dotted decimal`() throws {
                #expect(text(try IETF.RFC.`3986`.URI.Host("192.0.2.1")) == "192.0.2.1")
            }

            @Test
            func `an IPv6 address serializes canonically in brackets`() throws {
                #expect(text(try IETF.RFC.`3986`.URI.Host("[2001:db8:0:0:0:0:0:1]")) == "[2001:db8::1]")
            }
        }
    }
#endif

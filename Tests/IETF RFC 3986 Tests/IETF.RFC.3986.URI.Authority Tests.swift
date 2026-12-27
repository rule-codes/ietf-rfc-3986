import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Authority Tests` {

    @Test func `errors are equal by their kind and text`() {
        let port = IETF.RFC.`3986`.URI.Authority.Error.invalidPort("x")
        #expect(port == .invalidPort("x"))
        #expect(port != .invalidPort("y"))
        #expect(port != .unterminatedIPv6("x"))
        #expect(throws: IETF.RFC.`3986`.URI.Authority.Error.unterminatedIPv6("[::1")) { try IETF.RFC.`3986`.URI.Authority("[::1") }
        #expect(throws: IETF.RFC.`3986`.URI.Authority.Error.invalidCharactersAfterIPv6("x")) { try IETF.RFC.`3986`.URI.Authority("[::1]x") }
        #expect(throws: IETF.RFC.`3986`.URI.Authority.Error.invalidHost("a b", underlying: IETF.RFC.`3986`.URI.Host.Error.invalidRegisteredName("", reason: ""))) {
            try IETF.RFC.`3986`.URI.Authority("a b")
        }
        #expect(throws: IETF.RFC.`3986`.URI.Authority.Error.invalidUserinfo("a b", underlying: IETF.RFC.`3986`.URI.Host.Error.invalidRegisteredName("", reason: ""))) {
            try IETF.RFC.`3986`.URI.Authority("a b@example.com")
        }
    }

    @Test func `an IP literal has no port when none is written`() throws {
        let authority = try IETF.RFC.`3986`.URI.Authority("[::1]")
        #expect(authority.port == nil)
        #expect(authority.unheldPort == nil)
    }
}

import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Scheme Tests` {

    @Test(
        arguments: [
            ("http", false, true, 80), ("https", true, true, 443), ("ftp", false, false, 21), ("ftps", true, false, 990),
            ("ws", false, false, 80), ("wss", true, false, 443), ("mailto", false, false, nil),
        ] as [(String, Bool, Bool, UInt16?)]
    )
    func `a scheme knows its default port, and whether it is secure and HTTP`(
        name: String,
        secure: Bool,
        http: Bool,
        port: UInt16?
    ) throws {
        let scheme = try IETF.RFC.`3986`.URI.Scheme(name)
        #expect(scheme.isSecure == secure)
        #expect(scheme.isHTTP == http)
        #expect(scheme.defaultPort?.value == port)
    }

    @Test(.tags(.`section 3.1`, .`rule scheme`)) func `schemes are ordered by name, and a raw value that is none gives nil`() {
        #expect([IETF.RFC.`3986`.URI.Scheme.ws, .ftp, .http].sorted() == [.ftp, .http, .ws])
        #expect(IETF.RFC.`3986`.URI.Scheme(rawValue: "HTTP") == .http)
        #expect(IETF.RFC.`3986`.URI.Scheme(rawValue: "1a") == nil)
    }

    @Test func `the first byte outside ASCII is refused, from text and from bytes`() {
        #expect(throws: IETF.RFC.`3986`.URI.Scheme.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "Only letters, digits, +, -, . allowed")) {
            try IETF.RFC.`3986`.URI.Scheme("aé")
        }
        #expect(throws: IETF.RFC.`3986`.URI.Scheme.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "Only letters, digits, +, -, . allowed")) {
            try IETF.RFC.`3986`.URI.Scheme(ascii: [0x61, 0xC3, 0xA9].map(Byte.init(bitPattern:)))
        }
    }

    @Test(.tags(.`section 3.1`, .`rule scheme`)) func `an empty scheme and a byte outside the rule are refused by name`() {
        #expect(throws: IETF.RFC.`3986`.URI.Scheme.Error.empty) { try IETF.RFC.`3986`.URI.Scheme("") }
        #expect(throws: IETF.RFC.`3986`.URI.Scheme.Error.invalidStart("é", byte: Byte(bitPattern: 0xC3))) { try IETF.RFC.`3986`.URI.Scheme("é") }
        #expect(throws: IETF.RFC.`3986`.URI.Scheme.Error.invalidCharacter("a_é", byte: Byte(bitPattern: 0x5F), reason: "Only letters, digits, +, -, . allowed")) {
            try IETF.RFC.`3986`.URI.Scheme("a_é")
        }
    }
}

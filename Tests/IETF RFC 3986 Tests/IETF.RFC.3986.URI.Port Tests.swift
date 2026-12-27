import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Port Tests` {

    @Test(arguments: [
        (0, true, false, false), (1023, true, false, false),
        (1024, false, true, false), (49151, false, true, false),
        (49152, false, false, true), (65535, false, false, true),
    ])
    func `a port is in one of the three ranges of RFC 6335`(value: UInt16, wellKnown: Bool, registered: Bool, dynamic: Bool) {
        let port = IETF.RFC.`3986`.URI.Port(value)
        #expect(port.isWellKnown == wellKnown)
        #expect(port.isRegistered == registered)
        #expect(port.isDynamic == dynamic)
    }

    @Test func `ports are ordered by number, and every number is one`() {
        #expect(IETF.RFC.`3986`.URI.Port.http < .https)
        #expect([IETF.RFC.`3986`.URI.Port.https, .ssh, .http].sorted() == [.ssh, .http, .https])
        #expect(IETF.RFC.`3986`.URI.Port(rawValue: 8080) == 8080)
    }

    @Test func `the first byte outside ASCII is refused`() {
        #expect(throws: IETF.RFC.`3986`.URI.Port.Error.invalidCharacter("8é", byte: Byte(bitPattern: 0xC3))) {
            try IETF.RFC.`3986`.URI.Port(ascii: [0x38, 0xC3, 0xA9].map(Byte.init(bitPattern:)))
        }
    }

    @Test(arguments: [("0", 0), ("0080", 80), ("65535", 65535)] as [(String, UInt16)])
    func `a port is read from its digits, up to the largest number`(text: String, value: UInt16) throws {
        #expect(try IETF.RFC.`3986`.URI.Port(ascii: text.utf8.map(Byte.init(bitPattern:))).value == value)
    }

    @Test(arguments: ["65536", "65540", "99999", "655360"])
    func `a number past sixteen bits is refused`(text: String) {
        #expect(throws: IETF.RFC.`3986`.URI.Port.Error.overflow(text)) {
            try IETF.RFC.`3986`.URI.Port(ascii: text.utf8.map(Byte.init(bitPattern:)))
        }
    }

    @Test func `the first byte that is no digit is named`() {
        #expect(throws: IETF.RFC.`3986`.URI.Port.Error.invalidCharacter("8a", byte: Byte(bitPattern: 0x61))) {
            try IETF.RFC.`3986`.URI.Port(ascii: "8a".utf8.map(Byte.init(bitPattern:)))
        }
    }
}

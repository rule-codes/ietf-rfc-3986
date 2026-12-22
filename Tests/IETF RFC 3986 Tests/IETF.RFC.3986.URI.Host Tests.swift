import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Host Tests` {

    @Test(arguments: [
        ("127.0.0.1", true), ("127.9.9.9", true), ("128.0.0.1", false), ("[::1]", true), ("[::2]", false),
        ("localhost", true), ("LOCALHOST", true), ("example.com", false),
    ])
    func `loopback is 127.0.0.0/8, ::1 and localhost`(text: String, loopback: Bool) throws {
        #expect(try IETF.RFC.`3986`.URI.Host(text).isLoopback == loopback)
    }

    @Test func `only an IPv4 host has an IPv4 address`() throws {
        let host = try IETF.RFC.`3986`.URI.Host("192.0.2.1")
        let address = try #require(host.ipv4Address)
        #expect(host == .ipv4(address))
        #expect(try IETF.RFC.`3986`.URI.Host("example.com").ipv4Address == nil)
    }

    @Test func `the first byte outside ASCII is refused, from text and from bytes`() {
        #expect(throws: IETF.RFC.`3986`.URI.Host.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in host")) {
            try IETF.RFC.`3986`.URI.Host("aé")
        }
        #expect(throws: IETF.RFC.`3986`.URI.Host.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in host")) {
            try IETF.RFC.`3986`.URI.Host(ascii: [0x61, 0xC3, 0xA9].map(Byte.init(bitPattern:)))
        }
    }
}

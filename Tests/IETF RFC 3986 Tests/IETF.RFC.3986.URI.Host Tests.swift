import Byte
import IETF_RFC_3986
import IETF_RFC_4291
import Testing

#if Coder
    import ASCII
#endif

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

    @Test(
        .tags(.`section 3.2.2`, .`rule IP-literal`, .`rule IPvFuture`, .`rule host`),
        arguments: [
            ("[v1.fe80::a+en1]", "1", "fe80::a+en1"), ("[V7A.x]", "7a", "x"), ("[vF.a-._~!$&'()*+,;=:]", "f", "a-._~!$&'()*+,;=:"),
        ]
    )
    func `an IPvFuture literal holds its version and address`(text: String, version: String, address: String) throws {
        let literal = try #require(try IETF.RFC.`3986`.URI.Host(text).ipvFuture)
        #expect(literal.versionFlag == version)
        #expect(literal.address == address)
        #expect(literal.description == "v\(version).\(address)")
    }

    @Test(.tags(.`section 3.2.2`, .`rule IP-literal`, .`rule IPvFuture`, .`rule host`), arguments: ["[v.a]", "[v1]", "[v1.]", "[vg.a]", "[v1.a%25b]", "[v1.a/b]", "[v1.a]b]"])
    func `a literal outside the grammar of IPvFuture is refused`(text: String) {
        #expect(throws: IETF.RFC.`3986`.URI.Host.Error.self) {
            try IETF.RFC.`3986`.URI.Host(text)
        }
    }

    @Test func `a URI with an IPvFuture literal reads and writes it in brackets`() throws {
        let uri = try IETF.RFC.`3986`.URI("http://[v1.fe80::a+en1]:8080/")
        let host = try #require(uri.host)
        #expect(host.ipvFuture?.address == "fe80::a+en1")
        #expect(host.isLoopback == false)
        #if Coder
            var codes: [ASCII.Code] = []
            IETF.RFC.`3986`.URI.Host.serialize(host, into: &codes)
            #expect(codes.map(\.byte) == [Byte](utf8: "[v1.fe80::a+en1]"))
        #endif
    }

    @Test(.tags(.`section 3.2.2`, .`rule IP-literal`, .`rule host`), arguments: ["[fe80::1%25eth0]", "[fe80::1%eth0]", "[::1%25eth0]"])
    func `a zone identifier is refused on every address`(text: String) {
        #expect(throws: IETF.RFC.`3986`.URI.Host.Error.self) {
            try IETF.RFC.`3986`.URI.Host(text)
        }
    }

    @Test func `an IPv6 case holds an address of RFC 4291`() throws {
        #expect(try IETF.RFC.`3986`.URI.Host("[::1]") == .ipv6(.loopback))
    }

    @Test func `only an IP literal has an IPv6 address or a future one`() throws {
        let name = try IETF.RFC.`3986`.URI.Host("example.com")
        #expect(name.ipv6Address == nil)
        #expect(name.ipvFuture == nil)
    }

    @Test(arguments: [("[::1", "[::1", "Missing closing bracket"), ("[zz]", "zz", "Invalid IPv6 address")])
    func `a malformed IP literal is refused with its reason`(text: String, named: String, reason: String) {
        #expect(throws: IETF.RFC.`3986`.URI.Host.Error.invalidIPv6(named, reason: reason)) { try IETF.RFC.`3986`.URI.Host(text) }
    }

    @Test func `an IPv4 error names the address`() {
        #expect(IETF.RFC.`3986`.URI.Host.Error.invalidIPv4("1.2.3", reason: "why").description == "Invalid IPv4 address '1.2.3': why")
    }
}

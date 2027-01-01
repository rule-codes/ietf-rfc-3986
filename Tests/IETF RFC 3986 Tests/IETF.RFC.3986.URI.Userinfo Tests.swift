import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Userinfo Tests` {

    @Test func `a raw value that is no userinfo gives nil`() {
        #expect(IETF.RFC.`3986`.URI.Userinfo(rawValue: "user:pw")?.password == "pw")
        #expect(IETF.RFC.`3986`.URI.Userinfo(rawValue: "a@b") == nil)
    }

    @Test func `an error names the userinfo and what is wrong in it`() {
        #expect(
            IETF.RFC.`3986`.URI.Userinfo.Error.invalidCharacter("a@", byte: Byte(bitPattern: 0x40), reason: "why").description
                == "Userinfo 'a@' has invalid byte 0x40: why"
        )
        #expect(
            IETF.RFC.`3986`.URI.Userinfo.Error.invalidPercentEncoding("%", reason: "why").description
                == "Userinfo '%' has invalid percent-encoding: why"
        )
    }

    @Test func `the first byte outside ASCII is refused, from text and from bytes`() {
        #expect(throws: IETF.RFC.`3986`.URI.Userinfo.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in userinfo")) {
            try IETF.RFC.`3986`.URI.Userinfo("aé")
        }
        #expect(throws: IETF.RFC.`3986`.URI.Userinfo.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in userinfo")) {
            try IETF.RFC.`3986`.URI.Userinfo(ascii: [0x61, 0xC3, 0xA9].map(Byte.init(bitPattern:)))
        }
    }

    @Test(.tags(.`rule userinfo`)) func `a bad escape is refused, and an empty password is none`() {
        #expect(throws: IETF.RFC.`3986`.URI.Userinfo.Error.invalidPercentEncoding("a%zz", reason: "Invalid hex digits after '%'")) {
            try IETF.RFC.`3986`.URI.Userinfo("a%zz")
        }
        #expect(IETF.RFC.`3986`.URI.Userinfo(rawValue: "user:")?.password == nil)
    }
}

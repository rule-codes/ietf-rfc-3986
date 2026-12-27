import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Fragment Tests` {

    @Test func `a fragment may be empty, and a raw value that is none gives nil`() throws {
        let fragment = try IETF.RFC.`3986`.URI.Fragment("top")
        #expect(fragment.string == "top")
        #expect(!fragment.isEmpty)
        #expect(try IETF.RFC.`3986`.URI.Fragment("").isEmpty)
        #expect(IETF.RFC.`3986`.URI.Fragment(rawValue: "top") == fragment)
        #expect(IETF.RFC.`3986`.URI.Fragment(rawValue: "a#b") == nil)
    }

    @Test(arguments: ["a\nb", "a\rb"])
    func `a line break in a fragment is refused by name`(text: String) {
        #expect(throws: IETF.RFC.`3986`.URI.Fragment.Error.containsNewline(text)) { try IETF.RFC.`3986`.URI.Fragment(text) }
    }

    @Test func `an error names the fragment and what is wrong in it`() {
        #expect(IETF.RFC.`3986`.URI.Fragment.Error.containsHash("a#").description == "Fragment 'a#' cannot contain '#' character")
        #expect(IETF.RFC.`3986`.URI.Fragment.Error.containsNewline("a").description == "Fragment 'a' cannot contain newline characters")
        #expect(
            IETF.RFC.`3986`.URI.Fragment.Error.invalidCharacter("é", byte: Byte(bitPattern: 0xC3), reason: "why").description
                == "Fragment 'é' has invalid byte 0xc3: why"
        )
    }

    @Test func `the first byte outside ASCII is refused, from text and from bytes`() {
        #expect(throws: IETF.RFC.`3986`.URI.Fragment.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in fragment")) {
            try IETF.RFC.`3986`.URI.Fragment("aé")
        }
        #expect(throws: IETF.RFC.`3986`.URI.Fragment.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in fragment")) {
            try IETF.RFC.`3986`.URI.Fragment(ascii: [0x61, 0xC3, 0xA9].map(Byte.init(bitPattern:)))
        }
    }

    #if Coder
        @Test func `a fragment is written as its bytes`() throws {
            var bytes: [Byte] = []
            IETF.RFC.`3986`.URI.Fragment.serialize(try IETF.RFC.`3986`.URI.Fragment("a?b"), into: &bytes)
            #expect(bytes == [0x61, 0x3F, 0x62].map(Byte.init(bitPattern:)))
        }
    #endif
}

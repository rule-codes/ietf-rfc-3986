import Testing

@testable import IETF_RFC_3986

enum `Percent Encoding Tests` {}

extension `Percent Encoding Tests` {
    @Suite
    struct `Percent-encoding bytes` {

        @Test
        func `Encoding uses uppercase hex`() {
            let encoded = IETF.RFC.`3986`.percentEncode(Array("hello world".utf8))
            let text = String(decoding: encoded, as: UTF8.self)

            #expect(text.contains("%20"))
            #expect(!text.contains("%2a"))
        }

        @Test
        func `Encoding structural characters`() {
            let encoded = IETF.RFC.`3986`.percentEncode(Array("hello?world#test".utf8))
            let text = String(decoding: encoded, as: UTF8.self)

            #expect(text.contains("%3F"))
            #expect(text.contains("%23"))
        }

        @Test(.tags(.`section 2.3`, .`rule unreserved`))
        func `Unreserved characters are left alone`() {
            let unreserved = "hello-world_123.test~abc"
            let encoded = IETF.RFC.`3986`.percentEncode(Array(unreserved.utf8))

            #expect(String(decoding: encoded, as: UTF8.self) == unreserved)
        }

        @Test
        func `Encoding into a component character set`() {
            let encoded = IETF.RFC.`3986`.percentEncode(Array("path:with@special".utf8), allowing: .pathSegment)

            #expect(String(decoding: encoded, as: UTF8.self) == "path:with@special")
        }

        @Test
        func `Encoding an empty sequence`() {
            #expect(IETF.RFC.`3986`.percentEncode(Array("".utf8)).isEmpty)
        }

        @Test
        func `Encoding into an existing buffer`() {
            var buffer = Array("prefix=".utf8)
            IETF.RFC.`3986`.percentEncode(Array("a b".utf8), into: &buffer)

            #expect(String(decoding: buffer, as: UTF8.self) == "prefix=a%20b")
        }

        @Test(arguments: [
            "hello world",
            "test?query=value",
            "path/to/resource",
            "special!@#$%^&*()",
            "🌍🚀✨",
            "café",
            "寿司",
            "a\u{0301}",
            "   ",
        ])
        func `Encode-decode round trip`(input: String) {
            let encoded = IETF.RFC.`3986`.percentEncode(Array(input.utf8))
            let decoded = IETF.RFC.`3986`.percentDecode(encoded)

            #expect(String(decoding: decoded, as: UTF8.self) == input)
        }
    }
}

extension `Percent Encoding Tests` {
    @Suite
    struct `Percent-decoding bytes` {

        @Test(.tags(.`section 2.1`, .`rule pct-encoded`))
        func `Decoding a percent-encoded sequence`() {
            let decoded = IETF.RFC.`3986`.percentDecode(Array("hello%20world%3Ftest".utf8))

            #expect(String(decoding: decoded, as: UTF8.self) == "hello world?test")
        }

        @Test
        func `Decoding multi-byte UTF-8`() {
            let decoded = IETF.RFC.`3986`.percentDecode(Array("caf%C3%A9".utf8))

            #expect(String(decoding: decoded, as: UTF8.self) == "café")
        }

        @Test(arguments: [UInt8(0x80), UInt8(0xFF)])
        func `Decoding keeps a percent followed by an octet of 0x80 or more`(octet: UInt8) {
            let input: [UInt8] = [0x25, octet, 0x30, octet]

            #expect(IETF.RFC.`3986`.percentDecode(input) == input)
        }

        @Test
        func `Decoding an empty sequence`() {
            #expect(IETF.RFC.`3986`.percentDecode(Array("".utf8)).isEmpty)
        }

        @Test(arguments: [
            ("hello%2", "hello%2"),
            ("hello%G0", "hello%G0"),
            ("test%", "test%"),
            ("%ZZ", "%ZZ"),
        ])
        func `Invalid percent-encoding decodes to itself`(input: String, expected: String) {
            let decoded = IETF.RFC.`3986`.percentDecode(Array(input.utf8))

            #expect(String(decoding: decoded, as: UTF8.self) == expected)
        }

        @Test(arguments: [("%%41", "%A"), ("%4%41", "%4A"), ("%4", "%4"), ("%4x", "%4x"), ("%41%", "A%")])
        func `A percent that starts no escape hides none after it`(input: String, expected: String) {
            #expect(IETF.RFC.`3986`.percentDecode(Array(input.utf8)) == Array(expected.utf8))
        }

        @Test
        func `Mixed encoded and unencoded bytes`() {
            let decoded = IETF.RFC.`3986`.percentDecode(Array("hello world%20test".utf8))

            #expect(String(decoding: decoded, as: UTF8.self) == "hello world test")
        }

        @Test
        func `Consecutive percent signs`() {
            let decoded = IETF.RFC.`3986`.percentDecode(Array("test%25%25".utf8))

            #expect(String(decoding: decoded, as: UTF8.self) == "test%%")
        }
    }
}

extension `Percent Encoding Tests` {
    @Suite
    struct `Normalizing percent-encoding` {

        @Test(.tags(.`section 2.1`, .`rule pct-encoded`))
        func `Hex digits are uppercased`() {
            #expect(IETF.RFC.`3986`.normalizePercentEncoding("hello%2fworld") == "hello%2Fworld")
        }

        @Test(arguments: ["a%zzb", "a%2", "a%", "%%41"])
        func `A bad escape stays as it is written`(text: String) {
            #expect(IETF.RFC.`3986`.normalizePercentEncoding(text) == text)
        }

        @Test(.tags(.`section 2.1`, .`rule pct-encoded`))
        func `Every byte is written with two uppercase hex digits`() {
            for byte in UInt8.min...UInt8.max {
                let digits = String(byte, radix: 16, uppercase: true)
                #expect(IETF.RFC.`3986`.percentEncode([byte], allowing: IETF.RFC.`3986`.ByteSet(low: 0, high: 0)) == Array(("%" + (byte < 16 ? "0" : "") + digits).utf8))
            }
        }

        @Test(.tags(.`section 2.3`, .`rule unreserved`))
        func `Encoded unreserved characters are decoded`() {
            #expect(IETF.RFC.`3986`.normalizePercentEncoding("hello%2Dworld") == "hello-world")
        }
    }
}

extension `Percent Encoding Tests` {
    @Suite
    struct `Percent-decoding a text` {

        @Test
        func `decodes the bytes as UTF-8`() {
            #expect(IETF.RFC.`3986`.percentDecodedText("p%3ass%2F%C3%A9") == "p:ss/é")
            #expect(IETF.RFC.`3986`.percentDecodedText("plain") == "plain")
        }

        @Test(arguments: ["%", "%2", "a%2", "%zz", "%ff"])
        func `refuses a bad escape and bytes that are no UTF-8`(text: String) {
            #expect(IETF.RFC.`3986`.percentDecodedText(text) == nil)
        }
    }
}

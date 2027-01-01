import IETF_RFC_3986
import Testing

@Suite struct `URI RFC Rules Tests` {

    private static let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
    private static let unreserved = letters + "0123456789-._~"
    private static let subDelims = "!$&'()*+,;="
    private static let ascii = (UInt8(0)..<128).map { Character(Unicode.Scalar($0)) }

    private static func accepted(_ isAccepted: (String) -> Bool) -> Set<Character> {
        Set(ascii.filter { isAccepted(String($0)) })
    }

    private static func taken(by read: (String) throws -> Void) -> Set<Character> {
        accepted { text in
            do {
                try read(text)
                return true
            } catch {
                return false
            }
        }
    }

    @Test(.tags(.`section 2.2`, .`section 2.3`, .`rule gen-delims`, .`rule reserved`, .`rule sub-delims`, .`rule unreserved`))
    func `the reserved and unreserved sets hold their characters and no others (sections 2.2 and 2.3)`() {
        typealias Characters = IETF.RFC.`3986`.CharacterSet
        #expect(Self.accepted { Characters.unreserved.contains(Character($0)) } == Set(Self.unreserved))
        #expect(Self.accepted { Characters.genDelims.contains(Character($0)) } == Set(":/?#[]@"))
        #expect(Self.accepted { Characters.subDelims.contains(Character($0)) } == Set(Self.subDelims))
        #expect(Self.accepted { Characters.reserved.contains(Character($0)) } == Set(":/?#[]@" + Self.subDelims))
    }

    @Test(
        .tags(
            .`section 2`,
            .`section 3.1`,
            .`section 3.2.1`,
            .`section 3.2.2`,
            .`section 3.4`,
            .`section 3.5`,
            .`section A`,
            .`rule IP-literal`,
            .`rule fragment`,
            .`rule host`,
            .`rule pchar`,
            .`rule query`,
            .`rule reg-name`,
            .`rule scheme`,
            .`rule segment`,
            .`rule segment-nz`,
            .`rule segment-nz-nc`,
            .`rule userinfo`
        )
    ) func `each component takes the characters of its rule and no others (section 3)`() {
        typealias URI = IETF.RFC.`3986`.URI
        let segment = Self.unreserved + Self.subDelims + ":@"
        #expect(Self.accepted { URI.Scheme(rawValue: $0) != nil } == Set(Self.letters))
        #expect(Self.accepted { URI.Scheme(rawValue: "a" + $0) != nil } == Set(Self.letters + "0123456789+-."))
        #expect(Self.accepted { URI.Userinfo(rawValue: $0) != nil } == Set(Self.unreserved + Self.subDelims + ":"))
        #expect(Self.taken { _ = try URI.Host($0) } == Set(Self.unreserved + Self.subDelims))
        #expect(Self.taken { _ = try URI.Path(segments: [$0]) } == Set(segment))
        #expect(Self.taken { _ = try URI.Path($0) } == Set(segment + "/"))
        #expect(Self.accepted { URI.Query(rawValue: $0) != nil } == Set(segment + "/?"))
        #expect(Self.accepted { URI.Fragment(rawValue: $0) != nil } == Set(segment + "/?"))
    }

    @Test(.tags(.`section 2.1`, .`rule pct-encoded`)) func `a percent sign takes two hexadecimal digits of either case (section 2.1)`() {
        let digits = Set("0123456789ABCDEFabcdef")
        #expect(Self.accepted { IETF.RFC.`3986`.isValidURI("%" + $0 + "0") } == digits)
        #expect(Self.accepted { IETF.RFC.`3986`.isValidURI("%0" + $0) } == digits)
    }

    @Test(.tags(.`section 2.2`, .`rule gen-delims`, .`rule reserved`, .`rule sub-delims`)) func `an encoded reserved character is not the character (section 2.2)`() throws {
        for character in ":/?#[]@" + Self.subDelims {
            let encoded = String(decoding: IETF.RFC.`3986`.percentEncode(Array(String(character).utf8)), as: UTF8.self)
            #expect(encoded.count == 3)
            #expect(IETF.RFC.`3986`.normalizePercentEncoding(encoded) == encoded)
        }
        let written = try IETF.RFC.`3986`.URI("http://a/b;c")
        let encoded = try IETF.RFC.`3986`.URI("http://a/b%3Bc")
        #expect(written.normalized() != encoded.normalized())
    }

    @Test(.tags(.`section 2.4`)) func `a URI is split before its octets are decoded (sections 2.4 and 7.3)`() throws {
        let uri = try IETF.RFC.`3986`.URI("http://a/b%2Fc/d%3Fe?f=g%26h%3Di&j=%2523#k%23l")
        #expect(uri.path.segments.map { IETF.RFC.`3986`.percentDecodedText($0) } == ["b/c", "d?e"])
        #expect(uri.query?.parameters.map(\.key) == ["f", "j"])
        #expect(uri.query?.first(for: "f").flatMap { IETF.RFC.`3986`.percentDecodedText($0) } == "g&h=i")
        #expect(uri.query?.first(for: "j").flatMap { IETF.RFC.`3986`.percentDecodedText($0) } == "%23")
        #expect(uri.fragment.flatMap { IETF.RFC.`3986`.percentDecodedText($0.value) } == "k#l")
    }

    @Test(
        .tags(.`section 3.2.2`, .`section A`, .`rule IP-literal`, .`rule IPv6address`, .`rule h16`, .`rule host`, .`rule ls32`),
        arguments: [
            "1:2:3:4:5:6:7:8", "1:2:3:4:5:6:1.2.3.4", "::2:3:4:5:6:7:8", "::3:4:5:6:1.2.3.4", "1::3:4:5:6:7:8", "::4:5:6:7:8",
            "1:2::4:5:6:7:8", "1:2:3::5:6:7:8", "1:2:3:4::6:7:8", "1:2:3:4:5::7:8", "1:2:3:4:5::1.2.3.4", "1:2:3:4:5:6::8",
            "1:2:3:4:5:6:7::", "::1.2.3.4", "::8", "::", "0001:00aB:FFFF::0",
        ]
    )
    func `an IPv6 address is written in one of the nine forms (section 3.2.2)`(address: String) throws {
        #expect(try IETF.RFC.`3986`.URI("http://[\(address)]/").host?.ipv6Address != nil)
    }

    @Test(
        .tags(.`section 3.2.2`, .`section A`, .`rule IP-literal`, .`rule IPv6address`, .`rule h16`, .`rule host`, .`rule ls32`),
        arguments: [
            "", ":", "1", "1:2:3:4:5:6:7", "1:2:3:4:5:6:7:8:9", "1:2:3:4:5:6:7::8", "::1:2:3:4:5:6:7:8", "1:2:3:4:5:6:7:8::",
            "1::2::3", ":::", ":1:2:3:4:5:6:7:8", "1:2:3:4:5:6:7:", "00001::", "g::", "1.2.3.4", "::1.2.3", "::1.2.3.256",
            "::01.2.3.4", "1.2.3.4::", "::1.2.3.4:5", "1:2:3:4:5:6:7:1.2.3.4", "::1 ",
        ]
    )
    func `other text in brackets is no IPv6 address (section 3.2.2)`(text: String) {
        #expect(throws: IETF.RFC.`3986`.Error.self) { try IETF.RFC.`3986`.URI("http://[\(text)]/") }
    }

    @Test(.tags(.`section 3.2.2`, .`section 7.4`, .`section A`, .`rule IP-literal`, .`rule IPv4address`, .`rule dec-octet`, .`rule host`))
    func `an octet of an IPv4 address is a number from 0 to 255 without a leading zero (section 3.2.2)`() throws {
        for number in 0...299 {
            let host = try IETF.RFC.`3986`.URI.Host("1.2.3.\(number)")
            #expect((host.ipv4Address != nil) == (number < 256))
        }
        for text in ["1.2.3.00", "1.2.3.007", "1.2.3", "1.2.3.4.5", "1.2.3.", ".1.2.3", "0x1.2.3.4", "16909060"] {
            #expect(try IETF.RFC.`3986`.URI.Host(text).ipv4Address == nil)
        }
    }

    @Test(
        .tags(
            .`section 1.1.1`,
            .`section 3`,
            .`section 3.3`,
            .`section A`,
            .`rule URI`,
            .`rule hier-part`,
            .`rule path`,
            .`rule path-abempty`,
            .`rule path-absolute`,
            .`rule path-empty`,
            .`rule path-noscheme`,
            .`rule path-rootless`,
            .`rule pchar`,
            .`rule segment`,
            .`rule segment-nz`,
            .`rule segment-nz-nc`
        ),
        arguments: [
            ("http://a", "", true), ("http://a/", "/", true), ("http://a//b", "//b", true), ("x:/a/b", "/a/b", false),
            ("x:a:b/c", "a:b/c", false), ("x:", "", false), ("a/b:c", "a/b:c", false), ("/a", "/a", false), ("", "", false),
        ]
    )
    func `each of the five path rules gives its path (section 3.3)`(text: String, path: String, authority: Bool) throws {
        let uri = try IETF.RFC.`3986`.URI(text)
        #expect(uri.path.description == path)
        #expect((uri.authority != nil) == authority)
    }

    @Test(
        .tags(.`section 4.1`, .`section 4.2`, .`section A`, .`rule URI-reference`, .`rule relative-part`, .`rule relative-ref`),
        arguments: [("//h/p", "h", "/p"), ("/p", nil, "/p"), ("p/q", nil, "p/q"), ("?q", nil, ""), ("#f", nil, "")] as [(String, String?, String)]
    )
    func `a reference without a scheme is relative, in each of its forms (sections 4.1 and 4.2)`(text: String, host: String?, path: String) throws {
        let reference = try IETF.RFC.`3986`.URI(text)
        #expect(reference.isRelative)
        #expect(reference.host?.registeredNameValue == host)
        #expect(reference.path.description == path)
        #expect(throws: IETF.RFC.`3986`.Error.self) { try IETF.RFC.`3986`.URI.Absolute(reference) }
    }

    @Test(.tags(.`section 5.3`, .`rule result`)) func `every component is kept as undefined, empty or written when a URI is put together again (section 5.3)`() throws {
        let base = try IETF.RFC.`3986`.URI("x:")
        for authority in ["", "//", "//h", "//u@h:1"] {
            for path in ["", "/", "/p"] {
                for query in ["", "?", "?q"] {
                    for fragment in ["", "#", "#f"] {
                        let text = "x:" + authority + path + query + fragment
                        #expect(try base.resolve(text).value == text)
                    }
                }
            }
        }
    }

    @Test(.tags(.`section 6.2.2.1`)) func `scheme and host lose their case, and no other component does (section 6.2.2.1)`() throws {
        let uri = try IETF.RFC.`3986`.URI("HTTP://User@www.EXAMPLE.com/Path?Query=%3a#Fragment")
        #expect(uri.normalized().value == "http://User@www.example.com/Path?Query=%3A#Fragment")
    }
}

import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Path Tests` {

    @Test func `segments make a rooted path, or an unrooted one when asked`() throws {
        let rooted = try IETF.RFC.`3986`.URI.Path(segments: ["a b", "c"])
        #expect(rooted.description == "/a b/c")
        #expect(rooted.root == .rooted)
        let unrooted = try IETF.RFC.`3986`.URI.Path(segments: ["a", "b"], root: .unrooted)
        #expect(unrooted.description == "a/b")
        #expect(unrooted.root == .unrooted)
    }

    @Test func `a segment holds no separator and no whitespace but a space`() {
        #expect(throws: IETF.RFC.`3986`.URI.Path.Error.segmentContainsSeparator("a/b")) {
            try IETF.RFC.`3986`.URI.Path(segments: ["a/b"])
        }
        #expect(throws: IETF.RFC.`3986`.URI.Path.Error.segmentContainsWhitespace("a\tb")) {
            try IETF.RFC.`3986`.URI.Path(segments: ["a\tb"])
        }
        #expect(throws: IETF.RFC.`3986`.URI.Path.Error.segmentContainsWhitespace("a\nb")) {
            try IETF.RFC.`3986`.URI.Path(segments: ["a\nb"])
        }
    }

    @Test func `appending and deleting segments keep the root`() throws {
        let path = try IETF.RFC.`3986`.URI.Path("/a/b")
        #expect(try path.appending("c").description == "/a/b/c")
        #expect(try path.appending(contentsOf: ["c", "d"]).description == "/a/b/c/d")
        #expect(path.deletingLastSegment().description == "/a")
        let unrooted = try IETF.RFC.`3986`.URI.Path("a")
        #expect(try unrooted.appending("b").description == "a/b")
        #expect(unrooted.deletingLastSegment().deletingLastSegment().isEmpty)
    }

    @Test func `a path is a collection of its segments`() {
        let path: IETF.RFC.`3986`.URI.Path = ["a", "b", "c"]
        #expect(path.isAbsolute)
        #expect(path.count == 3)
        #expect(path.firstSegment == "a")
        #expect(path.lastSegment == "c")
        #expect(path.map { $0 } == ["a", "b", "c"])
        #expect(path[path.index(after: path.startIndex)] == "b")
        #expect(path.index(path.startIndex, offsetBy: 3) == path.endIndex)
    }

    @Test func `the first byte outside ASCII is refused, from text and from bytes`() {
        #expect(throws: IETF.RFC.`3986`.URI.Path.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in path")) {
            try IETF.RFC.`3986`.URI.Path("aé")
        }
        #expect(throws: IETF.RFC.`3986`.URI.Path.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in path")) {
            try IETF.RFC.`3986`.URI.Path(ascii: [0x61, 0xC3, 0xA9].map(Byte.init(bitPattern:)))
        }
    }
}

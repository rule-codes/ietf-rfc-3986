import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Path Tests` {

    @Test func `segments make a rooted path, or an unrooted one when asked`() throws {
        let rooted = try IETF.RFC.`3986`.URI.Path(segments: ["a%20b", "c"])
        #expect(rooted.description == "/a%20b/c")
        #expect(rooted.root == .rooted)
        let unrooted = try IETF.RFC.`3986`.URI.Path(segments: ["a", "b"], root: .unrooted)
        #expect(unrooted.description == "a/b")
        #expect(unrooted.root == .unrooted)
    }

    @Test(.tags(.`rule pchar`, .`rule segment`, .`rule segment-nz`, .`rule segment-nz-nc`)) func `a segment holds pchar and full percent-encodings only`() {
        #expect(throws: IETF.RFC.`3986`.URI.Path.Error.segmentContainsSeparator("a/b")) {
            try IETF.RFC.`3986`.URI.Path(segments: ["a/b"])
        }
        for segment in ["a b", "a\tb", "a\nb", "a?b", "a#b", "a^b", "[a]", "%zz"] {
            #expect(throws: IETF.RFC.`3986`.URI.Path.Error.self) { try IETF.RFC.`3986`.URI.Path(segments: [segment]) }
        }
    }

    @Test func `a segment outside ASCII is refused`() {
        #expect(throws: IETF.RFC.`3986`.URI.Path.Error.self) { try IETF.RFC.`3986`.URI.Path(segments: ["\u{E9}"]) }
    }

    @Test func `path text holds pchar, the separator and full percent-encodings only`() throws {
        for text in ["fred@example.com", "/a/b;v=1.1/c,d", "/%7Bx%7D", ""] {
            #expect(try IETF.RFC.`3986`.URI.Path(text).description == text)
        }
        for text in ["/a b", "/a?b#c", "/a^b", "/a[0]", "/a%2"] {
            #expect(throws: IETF.RFC.`3986`.URI.Path.Error.self) { try IETF.RFC.`3986`.URI.Path(text) }
        }
    }

    @Test func `an array literal outside pchar stops the program`() async {
        await #expect(processExitsWith: .failure) {
            let path: IETF.RFC.`3986`.URI.Path = ["a?b"]
            _ = path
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

    @Test(
        .tags(.`section 5.2.4`),
        arguments: [
            ("", ""), ("/", "/"), ("/a/b", "/a/b"), ("/a//b/", "/a//b/"), ("/.a/b../...", "/.a/b../..."),
            ("/a/b/c/./../../g", "/a/g"), ("mid/content=5/../6", "mid/6"), (".", ""), ("..", ""), ("../a", "a"),
            ("./a", "a"), ("/.", "/"), ("/..", "/"), ("/a/.", "/a/"), ("/a/..", "/"), ("/a/../..", "/"),
            ("a/..", "/"), ("/../a", "/a"), ("//..//a", "//a"),
        ]
    )
    func `path text loses its dot segments`(path: String, expected: String) throws {
        #expect(try IETF.RFC.`3986`.removeDotSegments(fromPath: path) == expected)
    }

    @Test func `removing dot segments refuses what a path refuses`() {
        for text in ["/a b/..", "/é", "/a%2"] {
            #expect(throws: IETF.RFC.`3986`.URI.Path.Error.self) {
                try IETF.RFC.`3986`.removeDotSegments(fromPath: text)
            }
        }
    }

    @Test func `a path of one dot segment is its root alone`() throws {
        #expect(try IETF.RFC.`3986`.removeDotSegments(from: IETF.RFC.`3986`.URI.Path("/.")).description == "/")
        #expect(try IETF.RFC.`3986`.removeDotSegments(from: IETF.RFC.`3986`.URI.Path("/..")).description == "/")
    }

    @Test(.tags(.`section 5.2.4`), arguments: [("/.../a", "/.../a"), ("/a/..../b/..", "/a/..../"), ("/.a/./b.", "/.a/b."), ("/a//../b", "/a/b")])
    func `only one or two dots alone are a dot segment`(path: String, expected: String) throws {
        #expect(try IETF.RFC.`3986`.removeDotSegments(fromPath: path) == expected)
    }

    @Test func `an index outside the segments stops the program`() async {
        await #expect(processExitsWith: .failure) {
            let path: IETF.RFC.`3986`.URI.Path = ["a"]
            print(path[1])
        }
        await #expect(processExitsWith: .failure) {
            let path: IETF.RFC.`3986`.URI.Path = ["a"]
            print(path.index(after: .max))
        }
    }
}

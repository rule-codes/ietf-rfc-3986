import IETF_RFC_3986
import Testing

@Suite struct `URI Empty Path Tests` {

    @Test func `the empty path is a value of its own, apart from the root`() throws {
        let empty = IETF.RFC.`3986`.URI.Path.empty
        #expect(try empty == IETF.RFC.`3986`.URI.Path(""))
        #expect(try empty == IETF.RFC.`3986`.URI.Path(segments: [], root: .unrooted))
        #expect(empty.description.isEmpty)
        #expect(empty.isEmpty)
        #expect(!empty.isAbsolute)

        let root: IETF.RFC.`3986`.URI.Path = []
        #expect(root.description == "/")
        #expect(root.isEmpty)
        #expect(root != empty)
    }

    @Test(arguments: ["https://example.com", "", "?q", "#f"])
    func `a URI that writes no path has the empty one`(text: String) throws {
        let uri = try IETF.RFC.`3986`.URI(text)
        #expect(uri.path == .empty)
        #expect(uri.value == text)
    }

    @Test func `path and query of an empty path keep the query`() throws {
        #expect(try IETF.RFC.`3986`.URI("https://example.com").pathAndQuery.isEmpty)
        #expect(try IETF.RFC.`3986`.URI("?q").pathAndQuery == "?q")
        #expect(try IETF.RFC.`3986`.URI("#f").pathAndQuery.isEmpty)
    }

    @Test(arguments: [
        ("http://a/b c?q", "?q"), ("http://a/b?q q", "/b"), ("http://a/%2?%zz", ""), ("http://a/b/?", "/b/?"), ("a//b??#f", "a//b??"),
    ])
    func `path and query leaves out a part of unchecked text that is not valid`(text: String, expected: String) {
        #expect(IETF.RFC.`3986`.URI(unchecked: text).pathAndQuery == expected)
    }

    @Test func `setting the empty path removes the path`() throws {
        let uri = try IETF.RFC.`3986`.URI("https://example.com/a?q#f")
        #expect(try uri.settingPath(.empty).value == "https://example.com?q#f")
    }
}

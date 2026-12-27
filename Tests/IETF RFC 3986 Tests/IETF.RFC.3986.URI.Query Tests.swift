import Byte
import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Query Tests` {

    @Test func `parameters make the text, a missing value without an equals sign`() throws {
        let query = try IETF.RFC.`3986`.URI.Query([("a", "1"), ("flag", nil), ("b", "")])
        #expect(query.rawValue == "a=1&flag&b=")
        #expect(query.string == "a=1&flag&b=")
        #expect(try IETF.RFC.`3986`.URI.Query([]).isEmpty)
        #expect(!query.isEmpty)
    }

    @Test func `a key gives every value it has, in order`() throws {
        let query = try IETF.RFC.`3986`.URI.Query("a=1&b=2&a=3&a")
        #expect(query["a"] == ["1", "3", nil])
        #expect(query["c"].isEmpty)
        #expect(query.keys == ["a", "b"])
    }

    @Test func `appending adds a parameter at the end and removing takes every one with the key`() throws {
        let query = try IETF.RFC.`3986`.URI.Query("a=1&b=2&a=3")
        #expect(try query.appending(key: "c", value: "4").rawValue == "a=1&b=2&a=3&c=4")
        #expect(try query.appending(key: "c", value: String?.none).rawValue == "a=1&b=2&a=3&c")
        #expect(query.removing(key: "a").rawValue == "b=2")
    }

    @Test func `a query is a collection of its parameters`() {
        let query: IETF.RFC.`3986`.URI.Query = [(key: "a", value: "1"), (key: "b", value: nil)]
        #expect(query.rawValue == "a=1&b")
        #expect(query.count == 2)
        #expect(query.map(\.key) == ["a", "b"])
        #expect(query[query.index(after: query.startIndex)].key == "b")
        #expect(query.index(query.startIndex, offsetBy: 2) == query.endIndex)
    }

    @Test func `a dictionary literal keeps the order it is written in`() {
        let query: IETF.RFC.`3986`.URI.Query = ["b": "2", "a": "1"]
        #expect(query.rawValue == "b=2&a=1")
    }

    @Test func `queries are equal, and hash alike, by their text`() throws {
        let query = try IETF.RFC.`3986`.URI.Query("a=1")
        #expect(query == "a=1")
        #expect(!(query == "a=2"))
        #expect(try Set([query, IETF.RFC.`3986`.URI.Query([("a", "1")]), IETF.RFC.`3986`.URI.Query("a=2")]).count == 2)
    }

    @Test func `a raw value that is no query gives nil`() {
        #expect(IETF.RFC.`3986`.URI.Query(rawValue: "a=1")?.rawValue == "a=1")
        #expect(IETF.RFC.`3986`.URI.Query(rawValue: "a#b") == nil)
    }

    @Test func `an error names the query and what is wrong in it`() {
        #expect(IETF.RFC.`3986`.URI.Query.Error.keyContainsNewline("k").description == "Query parameter key 'k' contains newline")
        #expect(
            IETF.RFC.`3986`.URI.Query.Error.valueContainsNewline("k", value: "v").description
                == "Query parameter 'k' has value 'v' containing newline"
        )
        #expect(
            IETF.RFC.`3986`.URI.Query.Error.invalidCharacter("a#", byte: Byte(bitPattern: 0x23), reason: "why").description
                == "Query 'a#' has invalid byte 0x23: why"
        )
        #expect(
            IETF.RFC.`3986`.URI.Query.Error.invalidPercentEncoding("%", reason: "why").description
                == "Query '%' has invalid percent-encoding: why"
        )
    }

    @Test func `the first byte outside ASCII is refused, from text and from bytes`() {
        #expect(throws: IETF.RFC.`3986`.URI.Query.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in query")) {
            try IETF.RFC.`3986`.URI.Query("aé")
        }
        #expect(throws: IETF.RFC.`3986`.URI.Query.Error.invalidCharacter("aé", byte: Byte(bitPattern: 0xC3), reason: "non-ASCII byte in query")) {
            try IETF.RFC.`3986`.URI.Query(ascii: [0x61, 0xC3, 0xA9].map(Byte.init(bitPattern:)))
        }
    }

    @Test func `empty parts are no parameters, and only the first equals sign divides`() throws {
        let query = try IETF.RFC.`3986`.URI.Query("&a=1=2&&=b&c=&d&")
        #expect(query.parameters.map(\.key) == ["a", "", "c", "d"])
        #expect(query.parameters.map(\.value) == ["1=2", "b", "", nil])
    }

    @Test func `an index outside the parameters stops the program`() async {
        await #expect(processExitsWith: .failure) {
            let query: IETF.RFC.`3986`.URI.Query = [("a", "b")]
            print(query[1])
        }
        await #expect(processExitsWith: .failure) {
            let query: IETF.RFC.`3986`.URI.Query = [("a", "b")]
            print(query.index(after: .max))
        }
    }
}

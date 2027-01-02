import IETF_RFC_3986_Test_Support
import Testing

@Suite
struct `IETF.RFC.3986.Laws Tests` {

    @Test
    func `the URI that a value stands for is written as a URI reference`() throws {
        let uri = try IETF.RFC.`3986`.URI("https://user@example.com:8080/a/b?c=d#e")

        #expect(IETF.RFC.`3986`.Laws.reads(uri))
        #expect(!IETF.RFC.`3986`.Laws.reads(IETF.RFC.`3986`.URI(unchecked: "not a URI")))
    }
}

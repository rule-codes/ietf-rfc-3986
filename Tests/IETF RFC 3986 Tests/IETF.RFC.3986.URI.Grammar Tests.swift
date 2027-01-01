import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.URI.Grammar Tests` {

    @Test(.tags(.`section 3.2.3`, .`rule port`), arguments: ["http://example.com:/", "http://example.com:"])
    func `a port may be empty`(text: String) throws {
        let uri = try IETF.RFC.`3986`.URI(text)
        #expect(uri.host == .registeredName("example.com"))
        #expect(uri.port == nil)
        #expect(uri.unheldPort == nil)
        #expect(uri.normalized().value.hasPrefix("http://example.com"))
        #expect(!uri.normalized().value.hasSuffix(":"))
    }

    @Test(.tags(.`section 3.2.3`, .`rule port`)) func `a sign is no digit of a port`() {
        #expect(throws: IETF.RFC.`3986`.Error.self) { try IETF.RFC.`3986`.URI("http://h:+80/") }
        #expect(throws: IETF.RFC.`3986`.URI.Authority.Error.invalidPort("+80")) { try IETF.RFC.`3986`.URI.Authority("h:+80") }
    }

    @Test(.tags(.`section 3.2.3`, .`rule port`)) func `a port that URI.Port cannot hold is seen, not dropped`() throws {
        let uri = try IETF.RFC.`3986`.URI("http://h:65536/a")
        #expect(uri.port == nil)
        #expect(uri.unheldPort == "65536")
        #expect(uri.base?.value == "http://h:65536")
        #expect(uri.normalized().value == "http://h:65536/a")
        #expect(uri.appendingPathComponent("b").value == "http://h:65536/a/b")

        let authority = try IETF.RFC.`3986`.URI.Authority("h:65536")
        #expect(authority.port == nil)
        #expect(authority.unheldPort == "65536")
        #expect(authority != (try IETF.RFC.`3986`.URI.Authority("h")))
        #expect(throws: IETF.RFC.`3986`.URI.Canonicalization.Error.port(.range(65536))) {
            try IETF.RFC.`3986`.URI.Canonicalization.authority("h:65536")
        }
    }

    @Test(.tags(.`rule reg-name`), arguments: ["a%zz", "a%2", "%"])
    func `a registered name holds full percent-encodings`(name: String) {
        #expect(throws: IETF.RFC.`3986`.URI.Host.Error.self) { try IETF.RFC.`3986`.URI.Host(name) }
        #expect(throws: IETF.RFC.`3986`.Error.self) { try IETF.RFC.`3986`.URI("http://" + name + "/") }
    }

    @Test(.tags(.`rule reg-name`)) func `an empty host and no authority are two answers`() throws {
        #expect(try IETF.RFC.`3986`.URI("file:///etc/hosts").host == .registeredName(""))
        #expect(try IETF.RFC.`3986`.URI("file:///etc/hosts").writtenHost?.text.isEmpty == true)
        #expect(try IETF.RFC.`3986`.URI("mailto:John.Doe@example.com").host == nil)
        #expect(try IETF.RFC.`3986`.URI("file:///etc/hosts").normalized().value == "file:///etc/hosts")
        #expect(try IETF.RFC.`3986`.URI.Host("") == .registeredName(""))
        #expect(try IETF.RFC.`3986`.URI.Authority("").host == .registeredName(""))
        #expect(try IETF.RFC.`3986`.URI.Authority("u@").host == .registeredName(""))
        #expect(try IETF.RFC.`3986`.URI.Authority(":80").port == 80)
        #expect(throws: IETF.RFC.`3986`.URI.Canonicalization.Error.host(.empty)) {
            try IETF.RFC.`3986`.URI.Canonicalization.authority(":80")
        }
    }

    @Test(.tags(.`section 3.4`, .`section 3.5`, .`rule fragment`, .`rule query`), arguments: ["a b", "a^b", "a[b", "a]b", "%zz", "a%2"])
    func `a query and a fragment refuse text outside their rules`(text: String) {
        #expect(throws: IETF.RFC.`3986`.URI.Query.Error.self) { try IETF.RFC.`3986`.URI.Query(text) }
        #expect(throws: IETF.RFC.`3986`.URI.Fragment.Error.self) { try IETF.RFC.`3986`.URI.Fragment(text) }
    }

    @Test func `a query and a fragment hold pchar, the slash and the question mark`() throws {
        let text = "a=/?:@!$&'()*+,;=%20"
        #expect(try IETF.RFC.`3986`.URI.Query(text).description == text)
        #expect(try IETF.RFC.`3986`.URI.Fragment(text).value == text)
    }

    @Test func `a literal of a query outside its rule stops the program`() async {
        await #expect(processExitsWith: .failure) {
            let query: IETF.RFC.`3986`.URI.Query = ["q": "a b"]
            _ = query
        }
        await #expect(processExitsWith: .failure) {
            let query: IETF.RFC.`3986`.URI.Query = [(key: "a#", value: nil)]
            _ = query
        }
    }
}

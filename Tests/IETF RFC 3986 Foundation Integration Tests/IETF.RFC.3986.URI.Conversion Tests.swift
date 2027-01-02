import Foundation
import IETF_RFC_3986
import IETF_RFC_3986_Foundation_Integration
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang)
struct `IETF.RFC.3986.URI.Conversion Tests` {

    typealias URI = IETF.RFC.`3986`.URI

    @Test
    func `a URL keeps the bytes of its URI, and gives the URI back`() throws {
        let uri = try URI("https://example.com/path?query=value#fragment")
        let url = try URL(uri)

        #expect(url.absoluteString == uri.value)
        #expect(try URI(url) == uri)
    }

    @Test
    func `a relative reference makes a URL without a scheme`() throws {
        #expect(try URL(try URI("/path/to/resource?x=1")).scheme == nil)
    }

    @Test
    func `the empty URI is valid, and Foundation has no URL for it`() throws {
        let uri = try URI("")

        #expect(throws: URI.Conversion.Error.noURL(uri, written: nil)) { try URL(uri) }
    }

    @Test
    func `a URI that Foundation writes in another way is refused, with what it wrote`() throws {
        let uri = URI(unchecked: "https://example.com/a b")
        let written = try #require(URL(string: "https://example.com/a%20b"))

        #expect(throws: URI.Conversion.Error.noURL(uri, written: written)) { try URL(uri) }
    }

    @Test
    func `a URL or components that RFC 3986 refuses make no URI, with the reason`() throws {
        let text = "http://[fe80::1%25en0]/"
        let url = try #require(URL(string: text))
        let components = try #require(URLComponents(string: text))
        let reason = try #require(throws: IETF.RFC.`3986`.Error.self) { try URI(text) }

        #expect(throws: URI.Conversion.Error.noURI(text, reason)) { try URI(url) }
        #expect(throws: URI.Conversion.Error.noURI(text, reason)) { try URI(components) }
    }

    @Test
    func `components that make no URL make no URI`() {
        var components = URLComponents()
        components.path = "//path"

        #expect(throws: URI.Conversion.Error.noText(components)) { try URI(components) }
    }

    @Test
    func `empty components make the empty relative reference`() throws {
        #expect(try URI(URLComponents()).value.isEmpty)
    }

    @Test
    func `every case says what could not be made`() throws {
        let uri = URI(unchecked: "a")
        let url = try #require(URL(string: "b"))
        let reason = IETF.RFC.`3986`.Error.invalidURI("c")
        let components = URLComponents()

        #expect(URI.Conversion.Error.noURL(uri, written: nil).description == "Foundation has no URL for the URI 'a'.")
        #expect(
            URI.Conversion.Error.noURL(uri, written: url).description
                == "Foundation writes the URI 'a' as 'b', which is not byte-identical."
        )
        #expect(URI.Conversion.Error.noURI("c", reason).description == "'c' is no URI: \(reason.description)")
        #expect(
            URI.Conversion.Error.noText(components).description == "These URL components make no URL: \(components)"
        )
    }
}

public import Foundation
public import IETF_RFC_3986

extension IETF.RFC.`3986`.URI.Conversion {

    public enum Error: Swift::Error, Hashable {

        case noURL(IETF.RFC.`3986`.URI, written: URL?)

        case noURI(String, IETF.RFC.`3986`.Error)

        case noText(URLComponents)
    }
}

extension IETF.RFC.`3986`.URI.Conversion.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .noURL(let uri, let written):
            guard let written else { return "Foundation has no URL for the URI '\(uri.value)'." }
            return "Foundation writes the URI '\(uri.value)' as '\(written.absoluteString)', which is not byte-identical."

        case .noURI(let text, let error):
            return "'\(text)' is no URI: \(error.description)"

        case .noText(let components):
            return "These URL components make no URL: \(components)"
        }
    }
}

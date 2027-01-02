public import Foundation
public import IETF_RFC_3986

extension URL {

    public init(_ uri: IETF.RFC.`3986`.URI) throws(IETF.RFC.`3986`.URI.Conversion.Error) {
        guard let url = URL(string: uri.value) else {
            throw .noURL(uri, written: nil)
        }
        guard url.absoluteString == uri.value else {
            throw .noURL(uri, written: url)
        }
        self = url
    }
}

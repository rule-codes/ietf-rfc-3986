public import Foundation
public import IETF_RFC_3986

extension IETF.RFC.`3986`.URI {

    public init(_ url: URL) throws(Conversion.Error) {
        let text = url.absoluteString
        do throws(IETF.RFC.`3986`.Error) {
            try self.init(text)
        } catch {
            throw .noURI(text, error)
        }
    }
}

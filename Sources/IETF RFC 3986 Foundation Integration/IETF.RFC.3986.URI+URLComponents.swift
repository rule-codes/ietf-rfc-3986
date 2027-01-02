public import Foundation
public import IETF_RFC_3986

extension IETF.RFC.`3986`.URI {

    public init(_ components: URLComponents) throws(Conversion.Error) {
        guard let text = components.string else {
            throw .noText(components)
        }
        do throws(IETF.RFC.`3986`.Error) {
            try self.init(text)
        } catch {
            throw .noURI(text, error)
        }
    }
}

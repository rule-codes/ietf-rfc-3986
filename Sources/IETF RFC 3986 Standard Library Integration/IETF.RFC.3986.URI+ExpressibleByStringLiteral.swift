public import IETF_RFC_3986

extension IETF.RFC.`3986`.URI: ExpressibleByStringLiteral {

    @inlinable
    public init(stringLiteral value: Swift::String) {
        do throws(IETF.RFC.`3986`.Error) {
            self = try IETF.RFC.`3986`.URI(value)
        } catch {
            fatalError("URI literal failed to parse: \(value): \(error)")
        }
    }
}

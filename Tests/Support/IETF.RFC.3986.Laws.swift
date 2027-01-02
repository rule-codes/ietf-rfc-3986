public import IETF_RFC_3986

extension IETF.RFC.`3986` {
    public enum Laws {}
}

extension IETF.RFC.`3986`.Laws {

    public static func reads<Subject: IETF.RFC.`3986`.URIRepresentable>(_ subject: Subject) -> Bool {
        let uri = subject.uri
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(uri.value) == uri
        } catch {
            return false
        }
    }
}

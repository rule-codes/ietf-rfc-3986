import Testing

@testable import IETF_RFC_3986

enum `Set Character Tests` {}

extension `Set Character Tests` {
    @Suite
    struct `Set<Character> from a character set` {

        @Test
        func `a character set converts to a set of characters`() {

            let reserved = Set<Character>(IETF.RFC.`3986`.CharacterSet.reserved)
            #expect(reserved.contains(":"))
            #expect(reserved.contains("/"))

            let unreserved = Set<Character>(IETF.RFC.`3986`.CharacterSet.unreserved)
            #expect(unreserved.contains("a"))
            #expect(unreserved.contains("-"))

            let query = Set<Character>(IETF.RFC.`3986`.CharacterSet.query)
            #expect(query.contains("?"))
            #expect(query.contains("&"))
        }
    }
}

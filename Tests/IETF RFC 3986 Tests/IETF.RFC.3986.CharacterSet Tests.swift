import IETF_RFC_3986
import Testing

@Suite struct `IETF.RFC.3986.CharacterSet Tests` {

    @Test func `a set changes in place as its copying operations do`() {
        typealias Characters = IETF.RFC.`3986`.CharacterSet
        var union = Characters.genDelims
        union.formUnion(.subDelims)
        #expect(union == .reserved)
        var intersection = Characters.reserved
        intersection.formIntersection(.genDelims)
        #expect(intersection == .genDelims)
        var difference = Characters.reserved
        difference.formSymmetricDifference(.subDelims)
        #expect(difference == .genDelims)
    }

    @Test func `updating adds a character and gives the one it replaces`() {
        var characters = IETF.RFC.`3986`.CharacterSet()
        #expect(characters.update(with: "a") == nil)
        #expect(characters.update(with: "a") == "a")
        #expect(characters.contains("a"))
    }
}

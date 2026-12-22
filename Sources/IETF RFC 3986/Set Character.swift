extension Set<Character> {

    public init(_ characterSet: IETF.RFC.`3986`.CharacterSet) {
        self = characterSet.characters
    }
}

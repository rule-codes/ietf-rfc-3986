extension IETF.RFC.`3986`.URI.Host {

    @frozen public struct IPvFuture: Hashable, Sendable {

        public let versionFlag: String

        public let address: String

        public init(
            versionFlag: some StringProtocol,
            address: some StringProtocol
        ) throws(IETF.RFC.`3986`.URI.Host.Error) {
            let version = String(versionFlag)
            let address = String(address)
            guard !version.isEmpty, version.utf8.allSatisfy(Self.isHexadecimal) else {
                throw IETF.RFC.`3986`.URI.Host.Error.invalidIPvFuture(
                    version,
                    reason: "The version is one or more hexadecimal digits"
                )
            }
            guard !address.isEmpty, address.utf8.allSatisfy(Self.isAddress) else {
                throw IETF.RFC.`3986`.URI.Host.Error.invalidIPvFuture(
                    address,
                    reason: "The address is one or more unreserved, sub-delims or colons"
                )
            }
            self.versionFlag = IETF.RFC.`3986`.Grammar.lowercased(version)
            self.address = IETF.RFC.`3986`.Grammar.lowercased(address)
        }
    }
}

extension IETF.RFC.`3986`.URI.Host.IPvFuture {

    init(literal: some StringProtocol) throws(IETF.RFC.`3986`.URI.Host.Error) {
        let units = literal.utf8
        guard let dot = units.firstIndex(of: 0x2E) else {
            throw IETF.RFC.`3986`.URI.Host.Error.invalidIPvFuture(String(literal), reason: "Missing '.' after the version")
        }
        try self.init(
            versionFlag: literal[units.index(after: units.startIndex)..<dot],
            address: literal[units.index(after: dot)...]
        )
    }

    private static func isHexadecimal(_ byte: UInt8) -> Bool {
        (0x30...0x39).contains(byte) || (0x41...0x46).contains(byte) || (0x61...0x66).contains(byte)
    }

    private static func isAddress(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x30...0x39, 0x41...0x5A, 0x61...0x7A: true
        case 0x2D, 0x2E, 0x5F, 0x7E: true
        case 0x21, 0x24, 0x26...0x2C, 0x3B, 0x3D: true
        case 0x3A: true
        default: false
        }
    }
}

extension IETF.RFC.`3986`.URI.Host.IPvFuture: CustomStringConvertible {
    public var description: String { "v\(versionFlag).\(address)" }
}

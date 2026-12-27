import Byte

#if Coder
    import ASCII
#endif

extension IETF.RFC.`3986` {
    public enum Grammar {}
}

extension IETF.RFC.`3986`.Grammar {

    @inlinable
    public static func isUnreserved(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x41...0x5A, 0x61...0x7A, 0x30...0x39: true
        case 0x2D, 0x2E, 0x5F, 0x7E: true
        default: false
        }
    }

    @inlinable
    public static func isSubDelim(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x21, 0x24, 0x26, 0x27, 0x28, 0x29: true
        case 0x2A, 0x2B, 0x2C, 0x3B, 0x3D: true
        default: false
        }
    }

    @inlinable
    public static func isPchar(_ byte: UInt8) -> Bool {
        isUnreserved(byte) || isSubDelim(byte)
            || byte == 0x3A || byte == 0x40 || byte == 0x25
    }

    @inlinable
    public static func isUserinfoChar(_ byte: UInt8) -> Bool {
        isUnreserved(byte) || isSubDelim(byte)
            || byte == 0x3A || byte == 0x25
    }

    @inlinable
    public static func isRegNameChar(_ byte: UInt8) -> Bool {
        isUnreserved(byte) || isSubDelim(byte) || byte == 0x25
    }

    @inlinable
    public static func isQueryOrFragmentChar(_ byte: UInt8) -> Bool {
        isPchar(byte) || byte == 0x2F || byte == 0x3F
    }

    @inlinable
    public static func isAlpha(_ byte: UInt8) -> Bool {
        (byte >= 0x41 && byte <= 0x5A) || (byte >= 0x61 && byte <= 0x7A)
    }

    @inlinable
    public static func isSchemeChar(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x41...0x5A, 0x61...0x7A, 0x30...0x39: true
        case 0x2B, 0x2D, 0x2E: true
        default: false
        }
    }

    @inlinable
    public static func isValidScheme<Bytes: Swift::Collection>(_ bytes: Bytes) -> Bool
    where Bytes.Element == UInt8 {
        guard let first = bytes.first, isAlpha(first) else { return false }
        return bytes.dropFirst().allSatisfy(isSchemeChar)
    }

    @inlinable
    public static func isHexDigit(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x30...0x39, 0x41...0x46, 0x61...0x66: true
        default: false
        }
    }

    @inlinable
    public static func isGrammarValid<Bytes: Swift::Collection>(
        _ bytes: Bytes,
        allowedRawByte isAllowed: (UInt8) -> Bool
    ) -> Bool where Bytes.Element == UInt8 {
        var iterator = bytes.makeIterator()
        while let byte = iterator.next() {
            if byte == 0x25 {
                guard let hi = iterator.next(), let lo = iterator.next(),
                    isHexDigit(hi), isHexDigit(lo)
                else { return false }
            } else if !isAllowed(byte) {
                return false
            }
        }
        return true
    }
}

extension IETF.RFC.`3986`.Grammar {

    static func lowercased(_ text: String) -> String {
        text.utf8.contains { (0x41...0x5A).contains($0) } ? text.lowercased() : text
    }

    static func lowercasedHost(_ text: String) -> String {
        guard text.utf8.contains(0x25) else { return lowercased(text) }
        var result: [UInt8] = []
        result.reserveCapacity(text.utf8.count)
        var hexDigits = 0
        for unit in text.utf8 {
            if hexDigits > 0 {
                hexDigits -= 1
                result.append((0x61...0x66).contains(unit) ? unit - 0x20 : unit)
            } else {
                if unit == 0x25 { hexDigits = 2 }
                result.append((0x41...0x5A).contains(unit) ? unit + 0x20 : unit)
            }
        }
        return String(decoding: result, as: UTF8.self)
    }
}

extension IETF.RFC.`3986`.Grammar {

    static func byte<Bytes: Swift::Collection>(of unit: UInt8, in bytes: Bytes) -> Byte
    where Bytes.Element == Byte {
        guard unit & 0x80 != 0, let byte = bytes.first(where: { $0.bitPattern >= 0x80 }) else { return Byte(bitPattern: unit) }
        return byte
    }

    static func defect<Bytes: Swift::Collection>(
        in text: some StringProtocol,
        decodedFrom bytes: Bytes,
        allowedRawByte isAllowed: (UInt8) -> Bool
    ) -> Defect? where Bytes.Element == Byte {
        guard let defect = defect(in: text, allowedRawByte: isAllowed) else { return nil }
        guard let unit = text.utf8.first(where: { $0 >= 0x80 }) else { return defect }
        return .notASCII(byte(of: unit, in: bytes))
    }

    private static func defect(
        in text: some StringProtocol,
        allowedRawByte isAllowed: (UInt8) -> Bool
    ) -> Defect? {
        var iterator = text.utf8.makeIterator()
        while let unit = iterator.next() {
            if unit == 0x25 {
                guard let high = iterator.next(), let low = iterator.next() else {
                    return .percentEncoding(reason: "'%' must be followed by 2 hex digits")
                }
                guard isHexDigit(high), isHexDigit(low) else {
                    return .percentEncoding(reason: "Invalid hex digits after '%'")
                }
            } else if !isAllowed(unit) {
                return .refused(Byte(bitPattern: unit))
            }
        }
        return nil
    }
}

#if Coder
    extension IETF.RFC.`3986` {

        static func write(_ text: String, _ append: (ASCII.Code) -> Void) {
            percentEncode(text.utf8, allowing: ByteSet(low: .max, high: .max)) { append(ASCII.Code($0 & 0x7F)) }
        }
    }
#endif

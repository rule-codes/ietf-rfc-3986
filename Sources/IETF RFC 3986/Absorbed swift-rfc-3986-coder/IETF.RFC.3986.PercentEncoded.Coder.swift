#if Coder
    import ASCII
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`3986`.PercentEncoded {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`3986`.PercentEncoded.Coder {
        public typealias Output = Byte

        public typealias Failure = IETF.RFC.`3986`.PercentEncoded.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Byte {
            let start = input.checkpoint

            guard let percent = input.next(), percent.bitPattern == 0x25 else {
                input.seek(to: start)
                throw .expectedPercent
            }
            guard let first = input.next(), let high = IETF.RFC.`3986`.hexDigitValue(first.bitPattern) else {
                input.seek(to: start)
                throw .expectedHexDigit
            }
            guard let second = input.next(), let low = IETF.RFC.`3986`.hexDigitValue(second.bitPattern) else {
                input.seek(to: start)
                throw .expectedHexDigit
            }
            return Byte(bitPattern: (high << 4) | low)
        }

        public borrowing func serialize(_ output: Byte, into buffer: inout Buffer) throws(Failure) {
            buffer.append(Byte(bitPattern: 0x25))
            buffer.append(Byte(bitPattern: IETF.RFC.`3986`.hexDigit(output.bitPattern >> 4)))
            buffer.append(Byte(bitPattern: IETF.RFC.`3986`.hexDigit(output.bitPattern & 0x0F)))
        }
    }

    extension IETF.RFC.`3986`.PercentEncoded.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`3986`.PercentEncoded.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif

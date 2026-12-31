#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`3986`.URI.Scheme {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`3986`.URI.Scheme.Coder {
        public typealias Output = IETF.RFC.`3986`.URI.Scheme

        public typealias Failure = IETF.RFC.`3986`.URI.Scheme.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            guard let first = input.next() else {
                throw .empty
            }
            guard IETF.RFC.`3986`.Grammar.isAlpha(first.bitPattern) else {
                input.seek(to: start)
                throw .invalidStart(String(decoding: [first], as: UTF8.self), byte: first)
            }
            let rest = input.take { IETF.RFC.`3986`.Grammar.isSchemeChar($0.bitPattern) }
            return try IETF.RFC.`3986`.URI.Scheme(ascii: [first] + rest)
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            buffer.append(utf8: output.description)
        }
    }

    extension IETF.RFC.`3986`.URI.Scheme.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`3986`.URI.Scheme.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif

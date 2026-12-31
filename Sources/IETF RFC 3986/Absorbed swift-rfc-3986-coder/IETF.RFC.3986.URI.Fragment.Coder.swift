#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`3986`.URI.Fragment {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`3986`.URI.Fragment.Coder {
        public typealias Output = IETF.RFC.`3986`.URI.Fragment

        public typealias Failure = IETF.RFC.`3986`.URI.Fragment.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let bytes = input.take { IETF.RFC.`3986`.Grammar.isQueryOrFragmentChar($0.bitPattern) }
            do throws(Failure) {
                return try IETF.RFC.`3986`.URI.Fragment(ascii: bytes)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            buffer.append(utf8: output.description)
        }
    }

    extension IETF.RFC.`3986`.URI.Fragment.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`3986`.URI.Fragment.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif

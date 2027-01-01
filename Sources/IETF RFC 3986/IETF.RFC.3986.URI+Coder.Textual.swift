#if Coder
    public import Coder

    extension IETF.RFC.`3986`.URI: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(IETF.RFC.`3986`.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "RFC 3986 URI", text: text, reason: error)
            }
        }

        public var coded: Swift::String { value }
    }
#endif

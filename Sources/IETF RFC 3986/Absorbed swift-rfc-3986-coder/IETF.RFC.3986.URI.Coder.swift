#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`3986`.URI {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`3986`.URI.Coder {
        public typealias Output = IETF.RFC.`3986`.URI

        public typealias Failure = IETF.RFC.`3986`.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            var text = ""

            do throws(IETF.RFC.`3986`.URI.Scheme.Error) {
                text += try IETF.RFC.`3986`.URI.Scheme.Coder<Input, Buffer>().parse(&input).description
            } catch {
                throw .invalidComponent("scheme: \(error)")
            }

            guard let colon = input.next(), colon.bitPattern == 0x3A else {
                input.seek(to: start)
                throw .invalidURI(text)
            }
            text += ":"

            if Self.consume("//", &input) {
                do throws(IETF.RFC.`3986`.URI.Authority.Error) {
                    let authority = try IETF.RFC.`3986`.URI.Authority.Coder<Input, Buffer>().parse(&input)
                    var bytes: [Byte] = []
                    IETF.RFC.`3986`.URI.Authority.serialize(authority, into: &bytes)
                    text += "//" + String(decoding: bytes, as: UTF8.self)
                } catch {
                    input.seek(to: start)
                    throw .invalidComponent("authority: \(error)")
                }
            }

            do throws(IETF.RFC.`3986`.URI.Path.Error) {
                text += try IETF.RFC.`3986`.URI.Path.Coder<Input, Buffer>().parse(&input).description
            } catch {
                input.seek(to: start)
                throw .invalidComponent("path: \(error)")
            }

            if Self.consume("?", &input) {
                do throws(IETF.RFC.`3986`.URI.Query.Error) {
                    text += "?" + (try IETF.RFC.`3986`.URI.Query.Coder<Input, Buffer>().parse(&input)).description
                } catch {
                    input.seek(to: start)
                    throw .invalidComponent("query: \(error)")
                }
            }

            if Self.consume("#", &input) {
                do throws(IETF.RFC.`3986`.URI.Fragment.Error) {
                    text += "#" + (try IETF.RFC.`3986`.URI.Fragment.Coder<Input, Buffer>().parse(&input)).description
                } catch {
                    input.seek(to: start)
                    throw .invalidComponent("fragment: \(error)")
                }
            }

            return try IETF.RFC.`3986`.URI(text)
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            buffer.append(utf8: output.value)
        }

        private static func consume(_ literal: String, _ input: inout Input) -> Bool {
            let mark = input.checkpoint
            for expected in literal.utf8 {
                guard let byte = input.next(), byte.bitPattern == expected else {
                    input.seek(to: mark)
                    return false
                }
            }
            return true
        }
    }

    extension IETF.RFC.`3986`.URI.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`3986`.URI.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif

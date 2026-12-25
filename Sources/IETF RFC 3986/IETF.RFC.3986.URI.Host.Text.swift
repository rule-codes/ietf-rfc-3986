#if Coder
    public import ASCII
    import IETF_RFC_4291
    internal import IETF_RFC_791
    import IETF_RFC_5952
    public import Serializer

    extension IETF.RFC.`3986`.URI.Host {

        @frozen public struct Text: Serializer::Serializing {

            public init() {}
        }
    }

    extension IETF.RFC.`3986`.URI.Host.Text {
        public typealias Output = IETF.RFC.`3986`.URI.Host
        public typealias Buffer = [ASCII.Code]
        public typealias Failure = Never

        public borrowing func serialize(
            _ host: IETF.RFC.`3986`.URI.Host,
            into buffer: inout [ASCII.Code]
        ) {
            Self.write(host) { buffer.append($0) }
        }

        static func write(_ host: IETF.RFC.`3986`.URI.Host, _ append: (ASCII.Code) -> Void) {
            switch host {
            case .ipv4(let address):
                for byte in address.description.utf8 { append(ASCII.Code(byte)) }

            case .ipv6(let address):
                append(.leftBracket)
                IETF.RFC.`5952`.Canonical.write(address, append)
                append(.rightBracket)

            case .ipvFuture(let literal):
                append(.leftBracket)
                for byte in literal.description.utf8 { append(ASCII.Code(byte)) }
                append(.rightBracket)

            case .registeredName(let name):
                for byte in name.utf8 {
                    guard byte >= 0x80 else {
                        append(ASCII.Code(byte))
                        continue
                    }
                    for encoded in IETF.RFC.`3986`.percentEncode(CollectionOfOne(byte)) { append(ASCII.Code(encoded)) }
                }
            }
        }
    }

    extension IETF.RFC.`3986`.URI.Host.Text: Swift.Equatable {}
    extension IETF.RFC.`3986`.URI.Host.Text: Swift.Hashable {}
#endif

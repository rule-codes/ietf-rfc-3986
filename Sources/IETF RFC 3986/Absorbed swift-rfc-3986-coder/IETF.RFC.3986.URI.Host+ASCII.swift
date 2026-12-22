#if Coder
    public import ASCII
    public import Binary
    public import Byte
    import IETF_RFC_4007
    import IETF_RFC_4291
    import IETF_RFC_5952
    import IETF_RFC_791

    extension IETF.RFC.`3986`.URI.Host: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Host: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ host: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            Text.write(host) { buffer.append($0) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ host: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Text.write(host) { buffer.append($0.byte) }
        }
    }
#endif

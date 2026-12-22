#if Coder
    public import ASCII
    public import Binary
    public import Byte

    extension IETF.RFC.`3986`.URI.Authority: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Authority: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ authority: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            if let userinfo = authority.userinfo {
                IETF.RFC.`3986`.URI.Userinfo.serialize(userinfo, into: &buffer)
                buffer.append(ASCII.Code.commercialAt)
            }

            IETF.RFC.`3986`.URI.Host.serialize(authority.host, into: &buffer)

            if let port = authority.port {
                buffer.append(ASCII.Code.colon)
                for byte in String(port.value).utf8 { buffer.append(ASCII.Code(byte)) }
            }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ authority: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            if let userinfo = authority.userinfo {
                IETF.RFC.`3986`.URI.Userinfo.serialize(userinfo, into: &buffer)
                buffer.append(ASCII.Code.commercialAt.byte)
            }

            IETF.RFC.`3986`.URI.Host.serialize(authority.host, into: &buffer)

            if let port = authority.port {
                buffer.append(ASCII.Code.colon.byte)
                IETF.RFC.`3986`.URI.Port.serialize(port, into: &buffer)
            }
        }
    }

    extension IETF.RFC.`3986`.URI.Authority {

        var text: String {
            var text = ""
            if let userinfo {
                text += userinfo.description
                text += "@"
            }
            IETF.RFC.`3986`.URI.Host.Text.write(host) { text.unicodeScalars.append(Unicode.Scalar($0.underlying)) }
            if let port {
                text += ":"
                text += port.description
            }
            return text
        }
    }
#endif

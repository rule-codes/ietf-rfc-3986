import Byte

extension IETF.RFC.`3986`.Grammar {

    enum Defect {

        case notASCII(Byte)

        case percentEncoding(reason: String)

        case refused(Byte)
    }
}

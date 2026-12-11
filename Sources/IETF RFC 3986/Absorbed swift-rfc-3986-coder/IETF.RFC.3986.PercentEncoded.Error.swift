#if Coder
    extension IETF.RFC.`3986`.PercentEncoded {
        @frozen public enum Error: Swift::Error, Equatable {
            case expectedPercent
            case expectedHexDigit
        }
    }
#endif

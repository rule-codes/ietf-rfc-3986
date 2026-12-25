public import Byte

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
#endif

extension IETF.RFC.`3986`.URI {

    @frozen public struct Path: Equatable, Hashable {

        public let segments: [String]

        public let isAbsolute: Bool

        init(
            __unchecked _: Void,
            segments: [String],
            isAbsolute: Bool
        ) {
            self.segments = segments
            self.isAbsolute = isAbsolute
        }
    }
}

extension IETF.RFC.`3986`.URI.Path {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(text: String(decoding: bytes, as: UTF8.self), decodedFrom: bytes)
    }

    private init<Bytes: Swift::Collection>(text: some StringProtocol, decodedFrom bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try Self.validate(text, decodedFrom: bytes)
        self.init(__unchecked: (), text: text)
    }

    static func validate<Bytes: Swift::Collection>(
        _ text: some StringProtocol,
        decodedFrom bytes: Bytes
    ) throws(Error)
    where Bytes.Element == Byte {
        switch IETF.RFC.`3986`.Grammar.defect(
            in: text,
            decodedFrom: bytes,
            allowedRawByte: { IETF.RFC.`3986`.Grammar.isPchar($0) || $0 == 0x2F }
        ) {
        case nil:
            break

        case .notASCII(let byte):
            throw Error.invalidCharacter(String(text), byte: byte, reason: "non-ASCII byte in path")

        case .percentEncoding(let reason):
            throw Error.invalidPercentEncoding(String(text), reason: reason)

        case .refused(let byte):
            throw Error.invalidCharacter(String(text), byte: byte, reason: "byte outside the path rule of RFC 3986 section 3.3")
        }
    }

    private init(__unchecked _: Void, text: some StringProtocol) {
        let units = text.utf8
        let isAbsolute = units.first == 0x2F
        var start = isAbsolute ? units.index(after: units.startIndex) : units.startIndex
        guard start < units.endIndex else {
            self.init(__unchecked: (), segments: [], isAbsolute: isAbsolute)
            return
        }

        var segments: [String] = []
        segments.reserveCapacity(units[start...].count { $0 == 0x2F } + 1)
        while let end = units[start...].firstIndex(of: 0x2F) {
            segments.append(String(text[start..<end]))
            start = units.index(after: end)
        }
        segments.append(String(text[start...]))
        self.init(__unchecked: (), segments: segments, isAbsolute: isAbsolute)
    }
}

extension IETF.RFC.`3986`.URI.Path {

    public init(segments: [String], root: Root = .rooted) throws(Error) {

        for segment in segments {
            if segment.contains("/") {
                throw Error.segmentContainsSeparator(segment)
            }

            switch IETF.RFC.`3986`.Grammar.defect(
                in: segment,
                decodedFrom: segment.utf8.lazy.map(Byte.init(bitPattern:)),
                allowedRawByte: IETF.RFC.`3986`.Grammar.isPchar
            ) {
            case nil:
                break

            case .percentEncoding(let reason):
                throw Error.invalidPercentEncoding(segment, reason: reason)

            case .notASCII(let byte), .refused(let byte):
                throw Error.invalidCharacter(segment, byte: byte, reason: "byte outside pchar")
            }
        }

        self.init(__unchecked: (), segments: segments, isAbsolute: root == .rooted)
    }

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(text: string, decodedFrom: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }
}

extension IETF.RFC.`3986`.URI.Path {

    public static var empty: Self {
        Self(__unchecked: (), segments: [], isAbsolute: false)
    }

    public var isEmpty: Bool {
        segments.isEmpty
    }

    public var count: Int {
        segments.count
    }

    public func appending(_ segment: some StringProtocol) throws(Error) -> Self {
        var newSegments = segments
        newSegments.append(String(segment))
        return try Self(segments: newSegments, root: root)
    }

    public func appending(contentsOf segments: [String]) throws(Error) -> Self {
        var newSegments = self.segments
        newSegments.append(contentsOf: segments)
        return try Self(segments: newSegments, root: root)
    }

    public func deletingLastSegment() -> Self {
        guard !segments.isEmpty else { return self }
        return Self(__unchecked: (), segments: Array(segments.dropLast()), isAbsolute: isAbsolute)
    }

    public var root: Root {
        isAbsolute ? .rooted : .unrooted
    }

    public var lastSegment: String? {
        segments.last
    }

    public var firstSegment: String? {
        segments.first
    }
}

extension IETF.RFC.`3986`.URI.Path: Swift::Collection {
    public typealias Index = Array<String>.Index
    public typealias Element = String

    public var startIndex: Index {
        segments.startIndex
    }

    public var endIndex: Index {
        segments.endIndex
    }

    public subscript(position: Index) -> String {
        segments[position]
    }

    public func index(after i: Index) -> Index {
        segments.index(after: i)
    }
}

extension IETF.RFC.`3986`.URI.Path: ExpressibleByArrayLiteral {

    public init(arrayLiteral elements: String...) {
        do throws(Error) {
            try self.init(segments: elements)
        } catch {
            preconditionFailure(error.description)
        }
    }
}

extension IETF.RFC.`3986`.URI.Path {

    func removingDotSegments() -> Self {
        guard segments.contains(where: { $0.isEmpty || $0 == "." || $0 == ".." || $0.utf8.contains(0x2F) }) else {
            return self
        }
        return Self(__unchecked: (), text: IETF.RFC.`3986`.removeDotSegments(fromText: description))
    }
}

extension IETF.RFC.`3986`.URI.Path: CustomStringConvertible {

    public var description: String {
        var text = isAbsolute ? "/" : ""
        text.reserveCapacity(segments.reduce(1) { $0 + $1.utf8.count + 1 })
        for (index, segment) in segments.enumerated() {
            if index > 0 { text += "/" }
            text += segment
        }
        return text
    }
}

#if Coder
    extension IETF.RFC.`3986`.URI.Path: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Path: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            if value.isAbsolute {
                buffer.append(ASCII.Code.solidus)
            }

            for (index, segment) in value.segments.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.solidus)
                }
                for byte in segment.utf8 { buffer.append(ASCII.Code(byte)) }
            }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            if value.isAbsolute {
                buffer.append(ASCII.Code.solidus.byte)
            }

            for (index, segment) in value.segments.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.solidus.byte)
                }
                buffer.append(contentsOf: segment.utf8.lazy.map(Byte.init(bitPattern:)))
            }
        }
    }
#endif

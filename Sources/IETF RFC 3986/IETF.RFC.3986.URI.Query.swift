public import Byte

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
#endif

extension IETF.RFC.`3986`.URI {

    @frozen public struct Query: Hashable, Equatable {

        public let rawValue: String

        public let parameters: [(key: String, value: String?)]

        init(
            __unchecked _: Void,
            rawValue: String,
            parameters: [(key: String, value: String?)]
        ) {
            self.rawValue = rawValue
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`3986`.URI.Query {

    public typealias RawValue = String
}

extension IETF.RFC.`3986`.URI.Query: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`3986`.URI.Query {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        try self.init(text: text, decodedFrom: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(text: String(decoding: bytes, as: UTF8.self), decodedFrom: bytes)
    }

    private init<Bytes: Swift::Collection>(text: String, decodedFrom bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        switch IETF.RFC.`3986`.Grammar.defect(
            in: text,
            decodedFrom: bytes,
            allowedRawByte: IETF.RFC.`3986`.Grammar.isQueryOrFragmentChar
        ) {
        case nil:
            self.init(__unchecked: (), rawValue: text, parameters: Self.parameters(of: text))

        case .notASCII(let byte):
            throw Error.invalidCharacter(text, byte: byte, reason: "non-ASCII byte in query")

        case .percentEncoding(let reason):
            throw Error.invalidPercentEncoding(text, reason: reason)

        case .refused(let byte):
            throw Error.invalidCharacter(text, byte: byte, reason: "byte outside the query rule of RFC 3986 section 3.4")
        }
    }

    private static func parameters(of text: String) -> [(key: String, value: String?)] {
        guard !text.isEmpty else { return [] }
        let units = text.utf8
        var parameters: [(key: String, value: String?)] = []
        parameters.reserveCapacity(units.count { $0 == 0x26 } + 1)

        var start = units.startIndex
        while true {
            let end = units[start...].firstIndex(of: 0x26) ?? units.endIndex
            if start < end {
                if let equals = units[start..<end].firstIndex(of: 0x3D) {
                    parameters.append(
                        (String(text[start..<equals]), String(text[units.index(after: equals)..<end]))
                    )
                } else {
                    parameters.append((String(text[start..<end]), nil))
                }
            }
            guard end < units.endIndex else { return parameters }
            start = units.index(after: end)
        }
    }

    private static func text(of parameters: [(key: String, value: String?)], spare: Int = 0) -> String {
        var text = ""
        text.reserveCapacity(
            parameters.reduce(spare) { $0 + $1.key.utf8.count + ($1.value.map { $0.utf8.count + 1 } ?? 0) + 1 }
        )
        for (index, parameter) in parameters.enumerated() {
            if index > 0 { text += "&" }
            text += parameter.key
            if let value = parameter.value {
                text += "="
                text += value
            }
        }
        return text
    }
}

extension IETF.RFC.`3986`.URI.Query: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`3986`.URI.Query {

    public init(_ parameters: [(String, String?)] = []) throws(Error) {
        try self.init(Self.text(of: parameters.map { (key: $0.0, value: $0.1) }))
    }

    internal init(unchecked parameters: [(key: String, value: String?)]) {
        self.init(__unchecked: (), rawValue: Self.text(of: parameters), parameters: parameters)
    }

    public var string: String {
        Self.text(of: parameters)
    }

    public var isEmpty: Bool {
        parameters.isEmpty
    }

    public var count: Int {
        parameters.count
    }

    public subscript(key: String) -> [String?] {
        var values: [String?] = []
        for parameter in parameters where parameter.key == key {
            values.append(parameter.value)
        }
        return values
    }

    public func first(for key: some StringProtocol) -> String? {
        parameters.first { $0.key == key }?.value
    }

    public func appending(
        key: some StringProtocol,
        value: (some StringProtocol)?
    ) throws(Error) -> IETF.RFC.`3986`.URI.Query {
        let spare = key.utf8.count + (value.map { $0.utf8.count + 1 } ?? 0) + 1
        var text = Self.text(of: parameters, spare: spare)
        if !parameters.isEmpty { text += "&" }
        text += key
        if let value {
            text += "="
            text += value
        }
        return try IETF.RFC.`3986`.URI.Query(text)
    }

    public func removing(key: some StringProtocol) -> IETF.RFC.`3986`.URI.Query {
        let filtered = parameters.filter { $0.key != key }
        return IETF.RFC.`3986`.URI.Query(unchecked: filtered)
    }

    public var keys: Set<String> {
        Set(parameters.lazy.map { $0.key })
    }
}

extension IETF.RFC.`3986`.URI.Query: Swift::Collection {
    public typealias Index = Array<(key: String, value: String?)>.Index
    public typealias Element = (key: String, value: String?)

    public var startIndex: Index {
        parameters.startIndex
    }

    public var endIndex: Index {
        parameters.endIndex
    }

    public subscript(position: Index) -> Element {
        parameters[position]
    }

    public func index(after i: Index) -> Index {
        parameters.index(after: i)
    }
}

extension IETF.RFC.`3986`.URI.Query: ExpressibleByArrayLiteral {

    public init(arrayLiteral elements: (key: String, value: String?)...) {
        self.init(literal: elements)
    }
}

extension IETF.RFC.`3986`.URI.Query: ExpressibleByDictionaryLiteral {

    public init(dictionaryLiteral elements: (String, String)...) {
        self.init(literal: elements.map { (key: $0, value: $1) })
    }
}

extension IETF.RFC.`3986`.URI.Query {

    private init(literal parameters: [(key: String, value: String?)]) {
        do throws(Error) {
            _ = try Self(Self.text(of: parameters))
        } catch {
            preconditionFailure(error.description)
        }
        self.init(unchecked: parameters)
    }
}

extension IETF.RFC.`3986`.URI.Query {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue == rhs.rawValue
    }

    public static func == (lhs: Self, rhs: String) -> Bool {
        lhs.rawValue == rhs
    }
}

#if Coder
    extension IETF.RFC.`3986`.URI.Query: ASCII.Parseable {}

    extension IETF.RFC.`3986`.URI.Query: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            for byte in value.description.utf8 { buffer.append(ASCII.Code(byte)) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            for byte in value.description.utf8 { buffer.append(Byte(bitPattern: byte)) }
        }
    }
#endif

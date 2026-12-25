#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import Byte
    import IETF_RFC_3986
    import IETF_RFC_791
    import Testing

    extension Allocations {
        typealias URI = IETF.RFC.`3986`.URI

        static let uri = URI(unchecked: "a")

        static let host = URI.Host.ipv4(.any)

        static let authority = URI.Authority(host: host, port: .http)

        static let path: URI.Path = ["a"]

        static let query: URI.Query = [("a", "a")]

        static let absolute = URI(unchecked: "http://0.0.0.0/a")

        static func utf8(_ text: String) -> [Byte] { text.utf8.map(Byte.init(bitPattern:)) }

        @Test
        func `IETF.RFC.3986.CharacterSet.symmetricDifference(_:) builds a new set`() {
            // CEILING: the result is a new set of characters.
            Self.record("IETF.RFC.`3986`.CharacterSet.symmetricDifference(_:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`3986`.CharacterSet.unreserved.symmetricDifference(.unreserved))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(unchecked:) parses the text into its cache`() {
            // CEILING: the URI keeps a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.init(unchecked:)", expected: 2) { Benchmark.consume(URI(unchecked: "a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Absolute.init(_:) parses the text`() {
            // CEILING: parsing builds the cache of the URI it checks.
            Self.record("IETF.RFC.`3986`.URI.Absolute.init(_:)", expected: 2) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try URI.Absolute(Self.uri))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.normalized() builds a new URI`() {
            // CEILING: the URI keeps a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.normalized()", expected: 2) { Benchmark.consume(Self.uri.normalized()) }
        }

        @Test
        func `IETF.RFC.3986.URI.normalizePercentEncoding() builds a new URI`() {
            // CEILING: the URI keeps a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.normalizePercentEncoding()", expected: 2) { Benchmark.consume(Self.uri.normalizePercentEncoding()) }
        }

        @Test
        func `IETF.RFC.3986.URI.resolve(_:) builds the resolved URI`() {
            // CEILING: the URI keeps a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.resolve(_:)", expected: 2) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try Self.uri.resolve(Self.uri))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI./(_:_:) appends a segment and builds a new URI`() {
            // CEILING: the URI keeps a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI./(_:_:)", expected: 2) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try Self.uri / Self.uri)
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.debugDescription writes the text`() {
            // CEILING: the description interpolates the text into a new string.
            Self.record("IETF.RFC.`3986`.URI.debugDescription", expected: 3) { Benchmark.consume(Self.uri.debugDescription) }
        }

        @Test
        func `IETF.RFC.3986.isValidHTTP(_:) parses the text`() {
            Self.record("IETF.RFC.`3986`.isValidHTTP(_:)", expected: 0) { Benchmark.consume(IETF.RFC.`3986`.isValidHTTP("a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Canonicalization.authority(_:) builds the canonical authority`() {
            Self.record("IETF.RFC.`3986`.URI.Canonicalization.authority(_:)", expected: 0) {
                do throws(URI.Canonicalization.Error) {
                    Benchmark.consume(try URI.Canonicalization.authority("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Scheme.init(rawValue:) keeps its text`() {
            Self.record("IETF.RFC.`3986`.URI.Scheme.init(rawValue:)", expected: 0) { Benchmark.consume(URI.Scheme(rawValue: "a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Fragment.init(rawValue:) keeps its text`() {
            Self.record("IETF.RFC.`3986`.URI.Fragment.init(rawValue:)", expected: 0) { Benchmark.consume(URI.Fragment(rawValue: "a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Userinfo.init(rawValue:) keeps its text`() {
            Self.record("IETF.RFC.`3986`.URI.Userinfo.init(rawValue:)", expected: 0) { Benchmark.consume(URI.Userinfo(rawValue: "a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Query.init(rawValue:) keeps its text`() {
            // CEILING: the query keeps the array of its parameters.
            Self.record("IETF.RFC.`3986`.URI.Query.init(rawValue:)", expected: 1) { Benchmark.consume(URI.Query(rawValue: "a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Authority.Error.description interpolates its value`() {
            // CEILING: the message is interpolated and grows once past its first estimate.
            Self.record("IETF.RFC.`3986`.URI.Authority.Error.description", expected: 2) {
                Benchmark.consume(URI.Authority.Error.invalidPort("a").description)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Fragment.Error.description interpolates its value`() {
            // CEILING: the message is interpolated and grows once past its first estimate.
            Self.record("IETF.RFC.`3986`.URI.Fragment.Error.description", expected: 2) {
                Benchmark.consume(URI.Fragment.Error.containsHash("a").description)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Path.Error.description interpolates its value`() {
            // CEILING: the message is interpolated and grows once past its first estimate.
            Self.record("IETF.RFC.`3986`.URI.Path.Error.description", expected: 2) {
                Benchmark.consume(URI.Path.Error.segmentContainsSeparator("a").description)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Query.Error.description interpolates its value`() {
            // CEILING: the message is interpolated and grows twice past its first estimate.
            Self.record("IETF.RFC.`3986`.URI.Query.Error.description", expected: 3) {
                Benchmark.consume(URI.Query.Error.keyContainsNewline("a").description)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Userinfo.Error.description interpolates its values`() {
            // CEILING: the message is interpolated and grows once past its first estimate.
            Self.record("IETF.RFC.`3986`.URI.Userinfo.Error.description", expected: 2) {
                Benchmark.consume(URI.Userinfo.Error.invalidPercentEncoding("a", reason: "a").description)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(scheme:authority:path:query:fragment:) builds the URI`() {
            // CEILING: the URI keeps its text of 16 bytes, a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.init(scheme:authority:path:query:fragment:)", expected: 3) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try URI(scheme: .http, authority: URI.Authority(host: Self.host), path: Self.path))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.canonical(authority:) builds a new URI`() {
            // CEILING: the URI keeps its text of 16 bytes, a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.canonical(authority:)", expected: 3) {
                do throws(URI.Canonicalization.Error) {
                    Benchmark.consume(try Self.absolute.canonical(authority: URI.Authority(host: Self.host)))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.resolve(_:) resolves an absolute reference`() {
            // CEILING: the URI keeps its text of 16 bytes, a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.resolve(_: IETF.RFC.`3986`.URI)", expected: 3) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try Self.absolute.resolve(Self.absolute))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.settingPath(_:) builds a new URI`() {
            // CEILING: the URI keeps its text of 16 bytes, a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.settingPath(_:)", expected: 3) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try Self.absolute.settingPath(Self.path))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.settingQuery(_:) builds a new URI`() {
            // CEILING: the URI keeps its text, a cache object and the arrays of its path segments and query parameters.
            Self.record("IETF.RFC.`3986`.URI.settingQuery(_:)", expected: 4) {
                Benchmark.consume(Self.absolute.settingQuery(Self.query))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.base builds a new URI`() {
            // CEILING: the URI keeps a cache object.
            Self.record("IETF.RFC.`3986`.URI.base", expected: 1) {
                Benchmark.consume(Self.absolute.base)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Authority.init(ascii:) keeps small text inline`() {
            let bytes = Self.utf8("a@b:80")
            Self.record("IETF.RFC.`3986`.URI.Authority.init(ascii:)", expected: 0) {
                do throws(URI.Authority.Error) {
                    Benchmark.consume(try URI.Authority(ascii: bytes))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Path.init(ascii:) keeps its segments`() {
            // CEILING: the path keeps the array of its segments.
            let bytes = Self.utf8("/a/b")
            Self.record("IETF.RFC.`3986`.URI.Path.init(ascii:)", expected: 1) {
                do throws(URI.Path.Error) {
                    Benchmark.consume(try URI.Path(ascii: bytes))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Path.appending(contentsOf:) keeps its segments`() {
            // CEILING: the path keeps the array of its segments.
            let segments = ["a", "b"]
            Self.record("IETF.RFC.`3986`.URI.Path.appending(contentsOf:)", expected: 1) {
                do throws(URI.Path.Error) {
                    Benchmark.consume(try Self.path.appending(contentsOf: segments))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Query.init(ascii:) keeps its parameters`() {
            // CEILING: the query keeps the array of its parameters.
            let bytes = Self.utf8("a=a&b")
            Self.record("IETF.RFC.`3986`.URI.Query.init(ascii:)", expected: 1) {
                do throws(URI.Query.Error) {
                    Benchmark.consume(try URI.Query(ascii: bytes))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Query.init(dictionaryLiteral:) keeps its parameters`() {
            // CEILING: the query keeps the array of its parameters.
            let element = ("a", "a")
            Self.record("IETF.RFC.`3986`.URI.Query.init(dictionaryLiteral:)", expected: 1) {
                Benchmark.consume(URI.Query(dictionaryLiteral: element))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.serialize(_:into:) writes codes into the capacity it is given`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`3986`.URI.serialize(_: IETF.RFC.`3986`.URI, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                URI.serialize(Self.absolute, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.serialize(_:into:) writes bytes into the capacity it is given`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`3986`.URI.serialize(_: IETF.RFC.`3986`.URI, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                URI.serialize(Self.absolute, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Authority.serialize(_:into:) writes codes into the capacity it is given`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`3986`.URI.Authority.serialize(_: IETF.RFC.`3986`.URI.Authority, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                buffer.removeAll(keepingCapacity: true)
                URI.Authority.serialize(Self.authority, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Authority.serialize(_:into:) writes bytes into the capacity it is given`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`3986`.URI.Authority.serialize(_: IETF.RFC.`3986`.URI.Authority, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                URI.Authority.serialize(Self.authority, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Host.serialize(_:into:) writes codes into the capacity it is given`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`3986`.URI.Host.serialize(_: IETF.RFC.`3986`.URI.Host, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                URI.Host.serialize(Self.host, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Host.serialize(_:into:) writes bytes into the capacity it is given`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`3986`.URI.Host.serialize(_: IETF.RFC.`3986`.URI.Host, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                URI.Host.serialize(Self.host, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Scheme.serialize(_:into:) writes codes into the capacity it is given`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`3986`.URI.Scheme.serialize(_: IETF.RFC.`3986`.URI.Scheme, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                URI.Scheme.serialize(.http, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Scheme.serialize(_:into:) writes bytes into the capacity it is given`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`3986`.URI.Scheme.serialize(_: IETF.RFC.`3986`.URI.Scheme, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                URI.Scheme.serialize(.http, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Host.Text.serialize(_:into:) writes into the capacity it is given`() {
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`3986`.URI.Host.Text.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                URI.Host.Text().serialize(Self.host, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(_:) parses the text into its cache`() {
            // CEILING: the URI keeps a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.init(_:)", expected: 2) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try URI("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Absolute.init(_: some StringProtocol) refuses a relative text`() {
            // CEILING: parsing builds the URI's cache and segments, and the error keeps its message.
            Self.record("IETF.RFC.`3986`.URI.Absolute.init(_: some StringProtocol)", expected: 3) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try URI.Absolute("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Path.init(_:) keeps its segments`() {
            // CEILING: the path keeps the array of its segments.
            Self.record("IETF.RFC.`3986`.URI.Path.init(_:)", expected: 1) {
                do throws(URI.Path.Error) {
                    Benchmark.consume(try URI.Path("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Path.appending(_:) keeps its segments`() {
            // CEILING: the path keeps the array of its segments.
            Self.record("IETF.RFC.`3986`.URI.Path.appending(_:)", expected: 1) {
                do throws(URI.Path.Error) {
                    Benchmark.consume(try Self.path.appending("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Query.init(_: some StringProtocol) keeps its parameters`() {
            // CEILING: the query keeps the array of its parameters.
            Self.record("IETF.RFC.`3986`.URI.Query.init(_: some StringProtocol)", expected: 1) {
                do throws(URI.Query.Error) {
                    Benchmark.consume(try URI.Query("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Query.appending(key:value:) keeps its parameters`() {
            // CEILING: the query keeps the array of its parameters.
            Self.record("IETF.RFC.`3986`.URI.Query.appending(key:value:)", expected: 1) {
                do throws(URI.Query.Error) {
                    Benchmark.consume(try Self.query.appending(key: "a", value: "a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.resolve(_: some StringProtocol) builds the resolved URI`() {
            // CEILING: the URI keeps its text, a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.resolve(_: some StringProtocol)", expected: 3) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try Self.absolute.resolve("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.appendingPathComponent(_:) builds a new URI`() {
            // CEILING: the URI keeps its text, a cache object and the array of its path segments.
            Self.record("IETF.RFC.`3986`.URI.appendingPathComponent(_:)", expected: 3) {
                Benchmark.consume(Self.absolute.appendingPathComponent("a"))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.appendingQueryItem(name:value:) builds a new URI`() {
            // CEILING: the URI keeps its text, a cache object and the arrays of its path segments and query parameters.
            Self.record("IETF.RFC.`3986`.URI.appendingQueryItem(name:value:)", expected: 4) {
                Benchmark.consume(Self.absolute.appendingQueryItem(name: "a", value: "a"))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(unchecked:) reads a port without a copy of its digits`() {
            // CEILING: the URI keeps a cache object.
            Self.record("IETF.RFC.`3986`.URI.init(unchecked:)", expected: 1) {
                Benchmark.consume(URI(unchecked: "http://a:1"))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(unchecked:) keeps a long path as its segments only`() {
            // CEILING: the URI keeps a cache object, the array of its path segments and the one long segment.
            Self.record("IETF.RFC.`3986`.URI.init(unchecked:)", expected: 3) {
                Benchmark.consume(URI(unchecked: "a:aaaaaaaaaaaaaaaa/a"))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(unchecked:) reads an address literal without a copy of it`() {
            // CEILING: the URI keeps a cache object.
            Self.record("IETF.RFC.`3986`.URI.init(unchecked:)", expected: 1) {
                Benchmark.consume(URI(unchecked: "http://[::ffff:255.255.255.255]"))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(_:) reads a long host once`() {
            // CEILING: the URI keeps a cache object and the text of its host.
            Self.record("IETF.RFC.`3986`.URI.init(_:)", expected: 2) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try URI("http://aaaaaaaaaaaaaaaa"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif

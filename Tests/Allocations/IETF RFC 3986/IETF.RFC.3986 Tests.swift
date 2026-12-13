#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3986
    import Testing

    extension Allocations {
        typealias URI = IETF.RFC.`3986`.URI

        static let uri = URI(unchecked: "a")

        @Test
        func `IETF.RFC.3986.CharacterSet.symmetricDifference(_:) builds a new set`() {
            // CEILING: the result is a new set of characters.
            Self.record("IETF.RFC.`3986`.CharacterSet.symmetricDifference(_:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`3986`.CharacterSet.unreserved.symmetricDifference(.unreserved))
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(unchecked:) parses the text into its cache`() {
            // CEILING: the URI keeps a cache object; filling it parses the text into its components.
            Self.record("IETF.RFC.`3986`.URI.init(unchecked:)", expected: 5) { Benchmark.consume(URI(unchecked: "a")) }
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
            // CEILING: the result is a new text and the cache of its components.
            Self.record("IETF.RFC.`3986`.URI.normalized()", expected: 5) { Benchmark.consume(Self.uri.normalized()) }
        }

        @Test
        func `IETF.RFC.3986.URI.normalizePercentEncoding() builds a new URI`() {
            // CEILING: the result is a new text and the cache of its components.
            Self.record("IETF.RFC.`3986`.URI.normalizePercentEncoding()", expected: 5) { Benchmark.consume(Self.uri.normalizePercentEncoding()) }
        }

        @Test
        func `IETF.RFC.3986.URI.resolve(_:) builds the resolved URI`() {
            // CEILING: resolution parses the reference, merges the paths and builds a new URI.
            Self.record("IETF.RFC.`3986`.URI.resolve(_:)", expected: 10) {
                do throws(IETF.RFC.`3986`.Error) {
                    Benchmark.consume(try Self.uri.resolve(Self.uri))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI./(_:_:) appends a segment and builds a new URI`() {
            // CEILING: appending resolves the segment against the URI and builds a new URI.
            Self.record("IETF.RFC.`3986`.URI./(_:_:)", expected: 10) {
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
            // CEILING: the check parses the text into a URI to read its scheme.
            Self.record("IETF.RFC.`3986`.isValidHTTP(_:)", expected: 5) { Benchmark.consume(IETF.RFC.`3986`.isValidHTTP("a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Canonicalization.authority(_:) builds the canonical authority`() {
            // CEILING: canonicalization parses and rebuilds the authority's text.
            Self.record("IETF.RFC.`3986`.URI.Canonicalization.authority(_:)", expected: 5) {
                do throws(URI.Canonicalization.Error) {
                    Benchmark.consume(try URI.Canonicalization.authority("a"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.Scheme.init(rawValue:) keeps its text`() {
            // CEILING: the scheme keeps its text, decoded from the checked bytes.
            Self.record("IETF.RFC.`3986`.URI.Scheme.init(rawValue:)", expected: 1) { Benchmark.consume(URI.Scheme(rawValue: "a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Fragment.init(rawValue:) keeps its text`() {
            // CEILING: the fragment keeps its text, decoded from the checked bytes.
            Self.record("IETF.RFC.`3986`.URI.Fragment.init(rawValue:)", expected: 1) { Benchmark.consume(URI.Fragment(rawValue: "a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Userinfo.init(rawValue:) keeps its text`() {
            // CEILING: the userinfo keeps its text, decoded from the checked bytes; the check allocates once more.
            Self.record("IETF.RFC.`3986`.URI.Userinfo.init(rawValue:)", expected: 2) { Benchmark.consume(URI.Userinfo(rawValue: "a")) }
        }

        @Test
        func `IETF.RFC.3986.URI.Query.init(rawValue:) keeps its text`() {
            // CEILING: the query keeps its text, decoded from the checked bytes; the check allocates three times more.
            Self.record("IETF.RFC.`3986`.URI.Query.init(rawValue:)", expected: 4) { Benchmark.consume(URI.Query(rawValue: "a")) }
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
    }
#endif

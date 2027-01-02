#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import IETF_RFC_3986
    import IETF_RFC_3986_Foundation_Integration
    import Testing

    extension Allocations {
        static let converted = IETF.RFC.`3986`.URI(unchecked: "https://example.com/a/b?c=d#e")
        static let url = URL(string: "https://example.com/a/b?c=d#e")!
        static let components = URLComponents(string: "https://example.com/a/b?c=d#e")!

        @Test
        func `URL.init(_:)`() {
            Self.record("URL.init(_:)", expected: 1) {
                do throws(IETF.RFC.`3986`.URI.Conversion.Error) {
                    Benchmark.consume(try URL(Self.converted))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(_:) from a URL`() {
            Self.record("IETF.RFC.`3986`.URI.init(_: URL)", expected: 1) {
                do throws(IETF.RFC.`3986`.URI.Conversion.Error) {
                    Benchmark.consume(try IETF.RFC.`3986`.URI(Self.url))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `IETF.RFC.3986.URI.init(_:) from URL components`() {
            Self.record("IETF.RFC.`3986`.URI.init(_: URLComponents)", expected: 1) {
                do throws(IETF.RFC.`3986`.URI.Conversion.Error) {
                    Benchmark.consume(try IETF.RFC.`3986`.URI(Self.components))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif

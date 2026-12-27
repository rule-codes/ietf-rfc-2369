#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Binary
    import IETF_RFC_2369
    import Testing

    extension Allocations {
        static let header = "List-Help: <mailto:list@host.com?subject=help>\r\nList-Post: NO"

        static let post = "<mailto:list@host.com>"

        static func post(ascii bytes: [Byte]) -> IETF.RFC.`2369`.List.Post? {
            do throws(IETF.RFC.`2369`.List.Post.Error) {
                return try IETF.RFC.`2369`.List.Post(ascii: bytes)
            } catch {
                return nil
            }
        }

        @Test
        func `IETF.RFC.2369.List.Header.init(rawValue:) parses a header`() {
            Self.record("IETF.RFC.`2369`.List.Header.init(rawValue:)", expected: 25) {
                Benchmark.consume(IETF.RFC.`2369`.List.Header(rawValue: Self.header))
            }
        }

        @Test
        func `IETF.RFC.2369.List.Header.init(ascii:) parses a header`() {
            let bytes = Self.header.utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`2369`.List.Header.init(ascii:)", expected: 24) {
                Benchmark.consume(IETF.RFC.`2369`.List.Header(ascii: bytes))
            }
        }

        @Test
        func `IETF.RFC.2369.List.Post.init(rawValue:) parses a post`() {
            Self.record("IETF.RFC.`2369`.List.Post.init(rawValue:)", expected: 7) {
                Benchmark.consume(IETF.RFC.`2369`.List.Post(rawValue: Self.post))
            }
        }

        @Test
        func `IETF.RFC.2369.List.Post.init(ascii:) parses a post`() {
            let bytes = Self.post.utf8.map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`2369`.List.Post.init(ascii:)", expected: 29) {
                Benchmark.consume(Self.post(ascii: bytes))
            }
        }

        static let full = IETF.RFC.`2369`.List.Header(
            help: "https://host.com/help",
            unsubscribe: ["mailto:list@host.com?subject=unsubscribe", "https://host.com/unsubscribe"],
            subscribe: ["mailto:list@host.com?subject=subscribe"],
            post: .uris(["mailto:list@host.com"]),
            owner: ["mailto:listmom@host.com"],
            archive: "https://host.com/archive"
        )

        @Test
        func `IETF.RFC.2369.List.Header.serialize(_:into:) writes every field as bytes`() {
            let header = Self.full
            Self.record("IETF.RFC.`2369`.List.Header.serialize(_:into:) as bytes", expected: 30) {
                var buffer: [Byte] = []
                IETF.RFC.`2369`.List.Header.serialize(header, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `IETF.RFC.2369.List.Header.serialize(_:into:) writes every field as ASCII codes`() {
            let header = Self.full
            Self.record("IETF.RFC.`2369`.List.Header.serialize(_:into:) as ASCII codes", expected: 30) {
                var buffer: [ASCII.Code] = []
                IETF.RFC.`2369`.List.Header.serialize(header, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
    }
#endif

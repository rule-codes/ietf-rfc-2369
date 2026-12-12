#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Binary
    import IETF_RFC_2369
    import Testing

    extension Allocations {
        static let header = "List-Help: <mailto:list@host.com?subject=help>\r\nList-Post: NO"

        static let post = "<mailto:list@host.com>"

        static func header(ascii bytes: [Byte]) -> IETF.RFC.`2369`.List.Header? {
            do throws(IETF.RFC.`2369`.List.Header.Error) {
                return try IETF.RFC.`2369`.List.Header(ascii: bytes)
            } catch {
                return nil
            }
        }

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
                Benchmark.consume(Self.header(ascii: bytes))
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
    }
#endif

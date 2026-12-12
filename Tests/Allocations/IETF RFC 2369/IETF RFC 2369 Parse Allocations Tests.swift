#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_2369
    import Testing

    extension Allocations {
        static let header = "List-Help: <mailto:list@host.com?subject=help>\r\nList-Post: NO"

        static let post = "<mailto:list@host.com>"

        @Test
        func `IETF.RFC.2369.List.Header.init(rawValue:) parses a header`() {
            Self.record("IETF.RFC.`2369`.List.Header.init(rawValue:)", expected: 24) {
                Benchmark.consume(IETF.RFC.`2369`.List.Header(rawValue: Self.header))
            }
        }

        @Test
        func `IETF.RFC.2369.List.Header.init(ascii:) parses a header`() {
            let bytes = Array(Self.header.utf8)
            Self.record("IETF.RFC.`2369`.List.Header.init(ascii:)", expected: 24) {
                do throws(IETF.RFC.`2369`.List.Header.Error) {
                    Benchmark.consume(try IETF.RFC.`2369`.List.Header(ascii: bytes))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.2369.List.Post.init(rawValue:) parses a post`() {
            Self.record("IETF.RFC.`2369`.List.Post.init(rawValue:)", expected: 24) {
                Benchmark.consume(IETF.RFC.`2369`.List.Post(rawValue: Self.post))
            }
        }

        @Test
        func `IETF.RFC.2369.List.Post.init(ascii:) parses a post`() {
            let bytes = Array(Self.post.utf8)
            Self.record("IETF.RFC.`2369`.List.Post.init(ascii:)", expected: 24) {
                do throws(IETF.RFC.`2369`.List.Post.Error) {
                    Benchmark.consume(try IETF.RFC.`2369`.List.Post(ascii: bytes))
                } catch {}
            }
        }
    }
#endif

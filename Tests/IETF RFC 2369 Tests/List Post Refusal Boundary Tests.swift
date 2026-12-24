import IETF_RFC_2369
import IETF_RFC_3987
import Testing

enum `List Post Refusal Boundary Tests` {}

extension `List Post Refusal Boundary Tests` {
    @Suite
    struct `List-Post error boundaries` {
        @Test
        func `an empty value is refused`() {
            #expect(throws: IETF.RFC.`2369`.List.Post.Error.self) { try IETF.RFC.`2369`.List.Post("") }
        }

        @Test(arguments: ["mailto:list@host.com", "(only a comment)", "   "])
        func `a value without an angle-bracketed URI or NO is refused`(_ value: String) {
            #expect(throws: IETF.RFC.`2369`.List.Post.Error.self) { try IETF.RFC.`2369`.List.Post(value) }
        }

        @Test
        func `nested comments are skipped before the URI`() throws {
            let post = try IETF.RFC.`2369`.List.Post("((nested) comment) <mailto:list@host.com>")
            #expect(post == .uris([IETF.RFC.`3987`.IRI("mailto:list@host.com")]))
        }

        @Test
        func `a stray closing bracket does not read the URI before it again`() throws {
            let post = try IETF.RFC.`2369`.List.Post("<mailto:a@host.com> >")
            #expect(post == .uris([IETF.RFC.`3987`.IRI("mailto:a@host.com")]))
        }

        @Test
        func `several URIs keep their order`() throws {
            let post = try IETF.RFC.`2369`.List.Post("<mailto:a@host.com>, <https://host.com/post>")
            #expect(post == .uris([IETF.RFC.`3987`.IRI("mailto:a@host.com"), IETF.RFC.`3987`.IRI("https://host.com/post")]))
        }
    }
}

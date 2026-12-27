import Binary
import IETF_RFC_3987
import Testing

@testable import IETF_RFC_2369

enum `IETF.RFC.2369.List.Post Tests` {}

extension `IETF.RFC.2369.List.Post Tests` {
    @Suite
    struct `Edge Case` {
        @Test
        func `NO with trailing RFC 822 comment parses as noPosting per RFC 2369 section 3.4`()
            throws
        {
            let post = try IETF.RFC.`2369`.List.Post("NO (posting not allowed on this list)")
            #expect(post == .noPosting)
        }

        @Test
        func `URI with trailing RFC 822 comment parses per RFC 2369 section 3.4`() throws {
            let post = try IETF.RFC.`2369`.List.Post(
                "<mailto:moderator@host.com> (Postings are Moderated)"
            )
            #expect(post == .uris([IETF.RFC.`3987`.IRI("mailto:moderator@host.com")]))
        }

        @Test
        func `Bare NO still parses as noPosting`() throws {
            let post = try IETF.RFC.`2369`.List.Post("NO")
            #expect(post == .noPosting)
        }

        @Test
        func `Lowercase no parses as noPosting matching Header entry point case-insensitivity`()
            throws
        {
            let post = try IETF.RFC.`2369`.List.Post("no")
            #expect(post == .noPosting)
        }

        @Test
        func `Parenthesis inside angle brackets is preserved as IRI content`() throws {
            let post = try IETF.RFC.`2369`.List.Post("<mailto:list@host.com?subject=a(b)>")
            #expect(post == .uris([IETF.RFC.`3987`.IRI("mailto:list@host.com?subject=a(b)")]))
        }

        @Test
        func `Description of several IRIs matches the serialized bytes`() {
            let post = IETF.RFC.`2369`.List.Post.uris([
                IETF.RFC.`3987`.IRI("mailto:list@host.com"),
                IETF.RFC.`3987`.IRI("https://host.com/post"),
            ])
            #expect(post.description == "<mailto:list@host.com>, <https://host.com/post>")
            #expect(post.rawValue == String(decoding: post.serialized, as: UTF8.self))
            #expect(IETF.RFC.`2369`.List.Post(rawValue: post.rawValue) == post)
        }

        @Test
        func `A raw value without a URI or NO gives no post`() {
            #expect(IETF.RFC.`2369`.List.Post(rawValue: "mailto:list@host.com") == nil)
        }

        @Test
        func `ASCII bytes read as the URI they bracket`() throws {
            let post = try IETF.RFC.`2369`.List.Post(ascii: [Byte](utf8: "<mailto:list@host.com>"))
            #expect(post == .uris([IETF.RFC.`3987`.IRI("mailto:list@host.com")]))
        }

        @Test
        func `ASCII bytes without a URI or NO are refused with their text`() {
            #expect(throws: IETF.RFC.`2369`.List.Post.Error.noURIs("mailto:list@host.com")) {
                try IETF.RFC.`2369`.List.Post(ascii: [Byte](utf8: " mailto:list@host.com "))
            }
        }

        @Test
        func `A refusal names the value without the comment inside it and the blanks around it`() {
            #expect(throws: IETF.RFC.`2369`.List.Post.Error.noURIs("write  us")) {
                try IETF.RFC.`2369`.List.Post(" \twrite (by mail) us\t ")
            }
        }

        @Test
        func `A post is written as ASCII codes and as bytes`() {
            #expect(IETF.RFC.`2369`.List.Post.noPosting.codes == [.N, .O])
            #expect([Byte](IETF.RFC.`2369`.List.Post.noPosting) == [Byte](utf8: "NO"))
            let post = IETF.RFC.`2369`.List.Post.uris(["https://host.com/é", "mailto:list@host.com"])
            #expect(String(ascii: post.codes) == "<https://host.com/%C3%A9>, <mailto:list@host.com>")
            #expect([Byte](post) == [Byte](utf8: "<https://host.com/é>, <mailto:list@host.com>"))
        }

        @Test(arguments: [
            ("", IETF.RFC.`2369`.List.Post.Error.empty),
            (" \t(only a comment) ", .empty),
            ("<> <a:b", .noURIs("<> <a:b")),
            ("nay", .noURIs("nay")),
            ("a) b", .noURIs("a) b")),
            ("<a> (b) (c", .invalidIRI("a")),
            ("<x (y)> z", .invalidIRI("x (y)")),
        ])
        func `A refusal names what is wrong`(_ value: String, _ error: IETF.RFC.`2369`.List.Post.Error) {
            #expect(throws: error) { try IETF.RFC.`2369`.List.Post(value) }
            #expect(throws: error) { try IETF.RFC.`2369`.List.Post(ascii: [Byte](utf8: value)) }
        }

        @Test
        func `A refusal describes itself with the value in quotes`() {
            #expect(IETF.RFC.`2369`.List.Post.Error.empty.description == "List-Post value cannot be empty")
            #expect(
                IETF.RFC.`2369`.List.Post.Error.invalidIRI("a").description == "Invalid IRI in List-Post: 'a'"
            )
            #expect(
                IETF.RFC.`2369`.List.Post.Error.noURIs("nay").description
                    == "No valid URIs found in List-Post: 'nay'"
            )
        }

        @Test
        func `A comment after an IRI may hold a bracketed one, which is not read`() throws {
            #expect(try IETF.RFC.`2369`.List.Post("<a:b> (not <c:d>) <e:f>") == .uris(["a:b", "e:f"]))
        }

        @Test
        func `A lone parenthesis inside brackets opens no comment`() throws {
            #expect(try IETF.RFC.`2369`.List.Post("<a:b?(> <e:f>") == .uris(["a:b?(", "e:f"]))
        }
    }
}

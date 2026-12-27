import Binary
import IETF_RFC_3987
import Testing

@testable import IETF_RFC_2369

extension `IETF.RFC.2369.List.Header Tests` {
    @Suite
    struct `Edge Case` {
        @Test
        func `List-Post NO with RFC 822 comment survives Header parsing per RFC 2369 section 3.4`()
            throws
        {
            let header = IETF.RFC.`2369`.List.Header(
                "List-Post: NO (posting not allowed on this list)\r\n"
            )
            #expect(header.post == .noPosting)
        }

        @Test
        func
            `List-Post moderator URI with RFC 822 comment survives Header parsing per RFC 2369 section 3.4`()
            throws
        {
            let header = IETF.RFC.`2369`.List.Header(
                "List-Post: <mailto:moderator@host.com> (Postings are Moderated)\r\n"
            )
            #expect(header.post == .uris([IETF.RFC.`3987`.IRI("mailto:moderator@host.com")]))
        }

        @Test
        func `Folded List-Unsubscribe continuation line is unfolded per RFC 822 section 3.1.1`()
            throws
        {
            let header = IETF.RFC.`2369`.List.Header(
                "List-Unsubscribe: <mailto:unsubscribe-a@example.com>,\r\n <mailto:unsubscribe-b@example.com>\r\n"
            )
            #expect(header.unsubscribe?.count == 2)
            #expect(
                header.unsubscribe?.last == IETF.RFC.`3987`.IRI("mailto:unsubscribe-b@example.com")
            )
        }

        @Test
        func `Folded RFC 2369 section 2 List-Help example parses both URIs`() throws {
            let header = IETF.RFC.`2369`.List.Header(
                "List-Help: <ftp://ftp.host.com/list.txt> (FTP),\r\n\t<mailto:list@host.com?subject=help>\r\n"
            )
            #expect(header.help == IETF.RFC.`3987`.IRI("ftp://ftp.host.com/list.txt"))
        }

        @Test
        func `Field value entirely on a continuation line is unfolded`() throws {
            let header = IETF.RFC.`2369`.List.Header(
                "List-Archive:\r\n <https://example.com/archive>\r\n"
            )
            #expect(header.archive == IETF.RFC.`3987`.IRI("https://example.com/archive"))
        }

        @Test
        func `Whitespace-led line after a blank line does not fold into the previous field`() throws {
            let header = IETF.RFC.`2369`.List.Header(
                "List-Help: <https://example.com/help>\r\n\r\n <https://example.com/other>\r\n"
            )
            #expect(header.help == IETF.RFC.`3987`.IRI("https://example.com/help"))
        }

        @Test
        func `Every field is written on its own line, as text and as ASCII codes, and read back`() {
            let header = IETF.RFC.`2369`.List.Header(
                help: "https://host.com/help",
                unsubscribe: ["mailto:list@host.com?subject=unsubscribe", "https://host.com/unsubscribe"],
                subscribe: ["mailto:list@host.com?subject=subscribe", "https://host.com/subscribe"],
                post: .uris(["mailto:list@host.com"]),
                owner: ["mailto:listmom@host.com", "https://host.com/owner"],
                archive: "https://host.com/archive"
            )
            let text = """
                List-Help: <https://host.com/help>\r
                List-Unsubscribe: <mailto:list@host.com?subject=unsubscribe>, <https://host.com/unsubscribe>\r
                List-Subscribe: <mailto:list@host.com?subject=subscribe>, <https://host.com/subscribe>\r
                List-Post: <mailto:list@host.com>\r
                List-Owner: <mailto:listmom@host.com>, <https://host.com/owner>\r
                List-Archive: <https://host.com/archive>\r

                """
            #expect(header.description == text)
            #expect(header.rawValue == text)
            #expect(String(decoding: header.codes.map(\.underlying), as: UTF8.self) == text)
            #expect(IETF.RFC.`2369`.List.Header(rawValue: text) == header)
        }

        @Test
        func `A field without a readable IRI is left out`() {
            #expect(IETF.RFC.`2369`.List.Header("List-Help: <no scheme>\r\n") == IETF.RFC.`2369`.List.Header())
        }

        @Test
        func `ASCII bytes read as their fields, and a refused List-Post is left out`() {
            let header = IETF.RFC.`2369`.List.Header(
                ascii: [Byte](
                    utf8: "List-Help: <https://host.com/help>\r\nList-Post: mailto:list@host.com\r\n"
                )
            )
            #expect(header == IETF.RFC.`2369`.List.Header(help: "https://host.com/help"))
        }

        @Test
        func `Bytes keep an IRI as it is, and ASCII codes percent-encode it`() {
            let header = IETF.RFC.`2369`.List.Header(
                help: "https://host.com/é",
                unsubscribe: ["https://host.com/a", "https://host.com/b"],
                subscribe: ["https://host.com/c", "https://host.com/d"],
                post: .noPosting,
                owner: ["https://host.com/e", "https://host.com/f"],
                archive: "https://host.com/g"
            )
            func text(_ help: String) -> String {
                """
                List-Help: <https://host.com/\(help)>\r
                List-Unsubscribe: <https://host.com/a>, <https://host.com/b>\r
                List-Subscribe: <https://host.com/c>, <https://host.com/d>\r
                List-Post: NO\r
                List-Owner: <https://host.com/e>, <https://host.com/f>\r
                List-Archive: <https://host.com/g>\r

                """
            }
            #expect([Byte](header) == [Byte](utf8: text("é")))
            #expect(String(ascii: header.codes) == text("%C3%A9"))
        }

        @Test
        func `Fields with an empty list are not written`() {
            let header = IETF.RFC.`2369`.List.Header(unsubscribe: [], subscribe: [], owner: [])
            #expect(header.codes.isEmpty)
            #expect([Byte](header).isEmpty)
            #expect([String: String](listHeader: header).isEmpty)
        }

        @Test(arguments: ["\r\n", "\r", "\n"])
        func `Each kind of line end parts the fields, and the last one may be missing`(_ end: String) {
            let header = IETF.RFC.`2369`.List.Header(
                "\(end)List-Help: <a:b>\(end)\(end) <c:d>\(end)List-Owner:\(end)\t<e:f>\(end)\(end)List-Archive: <g:h>"
            )
            #expect(header == IETF.RFC.`2369`.List.Header(help: "a:b", owner: ["e:f"], archive: "g:h"))
        }

        @Test(arguments: ["LIST-HELP", "list-help", " \tList-Help\t "])
        func `A field name is read in any case, with blanks around it`(_ name: String) {
            #expect(
                IETF.RFC.`2369`.List.Header("\(name): <a:b>") == IETF.RFC.`2369`.List.Header(help: "a:b")
            )
        }

        @Test(arguments: ["List-Hel", "List-Helps", "List- Help", "List-Help\u{80}", "\u{80}", "Subject", ""])
        func `Another field name is passed over`(_ name: String) {
            #expect(IETF.RFC.`2369`.List.Header("\(name): <a:b>") == IETF.RFC.`2369`.List.Header())
        }

        @Test
        func `A field name that is not ASCII is passed over`() {
            #expect(
                IETF.RFC.`2369`.List.Header(ascii: [Byte(bitPattern: 0x80)] + [Byte](utf8: ": <a:b>"))
                    == IETF.RFC.`2369`.List.Header()
            )
        }

        @Test
        func `A line without a colon is passed over`() {
            #expect(
                IETF.RFC.`2369`.List.Header("List-Help\r\nList-Archive: <a:b>\r\n")
                    == IETF.RFC.`2369`.List.Header(archive: "a:b")
            )
        }

        @Test
        func `Lists without a readable IRI are left out`() {
            #expect(
                IETF.RFC.`2369`.List.Header(
                    "List-Unsubscribe: <no scheme>\r\nList-Subscribe: <>\r\nList-Owner: <a:b\r\nList-Archive: a:b>"
                ) == IETF.RFC.`2369`.List.Header()
            )
        }

        @Test
        func `An IRI starts at the last opening bracket before its closing one`() {
            #expect(
                IETF.RFC.`2369`.List.Header("List-Owner: <a:b <c:d>> <no scheme>, <e:f>")
                    == IETF.RFC.`2369`.List.Header(owner: ["c:d", "e:f"])
            )
        }
    }
}

import IETF_RFC_3987
import Testing

@testable import IETF_RFC_2369

enum `ReadmeVerification Tests` {}

extension `ReadmeVerification Tests` {
    @Suite
    struct `README Verification` {

        @Test
        func `Example from README: Creating List Headers`() {

            let headers = IETF.RFC.`2369`.List.Header(
                help: IETF.RFC.`3987`.IRI("https://example.com/help"),
                unsubscribe: [
                    IETF.RFC.`3987`.IRI("https://example.com/unsubscribe"),
                    IETF.RFC.`3987`.IRI("mailto:unsubscribe@example.com"),
                ],
                subscribe: [IETF.RFC.`3987`.IRI("https://example.com/subscribe")],
                post: .uris([IETF.RFC.`3987`.IRI("mailto:list@example.com")]),
                owner: [IETF.RFC.`3987`.IRI("mailto:owner@example.com")],
                archive: IETF.RFC.`3987`.IRI("https://example.com/archive")
            )

            #expect(headers.help != nil)
            #expect(headers.unsubscribe?.count == 2)
        }

        @Test
        func `Example from README: Rendering as Email Headers`() {
            let headers = IETF.RFC.`2369`.List.Header(
                help: IETF.RFC.`3987`.IRI("https://example.com/help")
            )

            let emailHeaders = [String: String](listHeader: headers)

            #expect(emailHeaders["List-Help"] == "<https://example.com/help>")
        }

        @Test
        func `Example from README: Announcement-Only Lists`() {

            let headers = IETF.RFC.`2369`.List.Header(
                help: IETF.RFC.`3987`.IRI("https://example.com/help"),
                post: .noPosting
            )

            let emailHeaders = [String: String](listHeader: headers)
            #expect(emailHeaders["List-Post"] == "NO")
        }
    }
}

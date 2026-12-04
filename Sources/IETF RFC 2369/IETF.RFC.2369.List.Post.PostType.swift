import ASCII
import Binary

extension IETF.RFC.`2369`.List.Post: Codable {

    enum PostType: String, Codable {
        case uris
        case noPosting
    }
}

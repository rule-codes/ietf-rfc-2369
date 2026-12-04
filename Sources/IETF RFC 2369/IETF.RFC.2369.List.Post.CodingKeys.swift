import ASCII
import Binary

extension IETF.RFC.`2369`.List.Post: Codable {
    enum CodingKeys: String, CodingKey {
        case type
        case uris
    }
}

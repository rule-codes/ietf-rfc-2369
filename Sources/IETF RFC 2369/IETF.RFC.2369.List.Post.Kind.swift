extension IETF.RFC.`2369`.List.Post {
    /// The kind of value the `type` key holds in the Codable form.
    enum Kind: String, Codable {
        case uris
        case noPosting
    }
}

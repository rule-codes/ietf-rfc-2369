extension IETF.RFC.`2369`.List.Post {

    @frozen public enum Error: Swift::Error, Equatable, CustomStringConvertible {
        case empty
        case invalidIRI(_ value: String)
        case noURIs(_ value: String)
    }
}

extension IETF.RFC.`2369`.List.Post.Error {
    public var description: String {
        switch self {
        case .empty:
            return "List-Post value cannot be empty"

        case .invalidIRI(let value):
            return IETF.RFC.`2369`.List.quoted("Invalid IRI in List-Post: ", value)

        case .noURIs(let value):
            return IETF.RFC.`2369`.List.quoted("No valid URIs found in List-Post: ", value)
        }
    }
}

extension IETF.RFC.`2369`.List.Post.Error: Swift.Hashable {}

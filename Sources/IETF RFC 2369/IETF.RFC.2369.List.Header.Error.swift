extension IETF.RFC.`2369`.List.Header {

    @frozen public enum Error: Swift::Error, Sendable, Equatable, CustomStringConvertible {
        case invalidIRI(_ value: String)
    }
}

extension IETF.RFC.`2369`.List.Header.Error {
    public var description: String {
        switch self {
        case .invalidIRI(let value):
            return IETF.RFC.`2369`.List.quoted("Invalid IRI in list header: ", value)
        }
    }
}

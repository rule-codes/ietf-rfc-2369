import Parser

extension IETF.RFC.`2369`.List.Header.Parse {
    public enum Error: Swift::Error, Sendable, Equatable {
        case expectedOpenAngle
        case unterminatedURI
    }
}

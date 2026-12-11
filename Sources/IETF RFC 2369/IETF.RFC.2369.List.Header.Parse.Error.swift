import Parser

extension IETF.RFC.`2369`.List.Header.Parse {
    @frozen public enum Error: Swift::Error, Sendable, Equatable {
        case expectedOpenAngle
        case unterminatedURI
    }
}

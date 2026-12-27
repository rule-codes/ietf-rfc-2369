public import ASCII
public import ASCII_Grammar
public import Binary

extension IETF.RFC.`2369`.List {

    @frozen public enum Post: Hashable {

        case uris([IETF.RFC.`3987`.IRI])

        case noPosting
    }
}

extension IETF.RFC.`2369`.List.Post: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        value.write(into: &buffer, code: { $0 }, iri: { IETF.RFC.`3987`.IRI.serialize($0, into: &$1) })
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        value.write(into: &buffer, code: { $0.byte }, iri: { IETF.RFC.`3987`.IRI.serialize($0, into: &$1) })
    }

    func write<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        code: (ASCII.Code) -> Buffer.Element,
        iri: (IETF.RFC.`3987`.IRI, inout Buffer) -> Void
    ) {
        switch self {
        case .noPosting:
            buffer.append(code(.N))
            buffer.append(code(.O))

        case .uris(let iris):
            IETF.RFC.`2369`.List.write(iris, into: &buffer, code: code, iri: iri)
        }
    }
}

extension IETF.RFC.`2369`.List.Post: ASCII.Parseable {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        try self.init(parsing: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(parsing: [Byte](bytes))
    }

    init<Bytes: Swift::Collection<Byte>>(parsing bytes: Bytes) throws(Error) {
        let text = IETF.RFC.`2369`.List.Uncommented(bytes)
        var iris: [IETF.RFC.`3987`.IRI] = []
        var reader = text
        while let byte = reader.next() {
            guard byte == ASCII.Code.lessThanSign.byte,
                let iri = IETF.RFC.`2369`.List.bracketed(reader.rest)
            else { continue }
            do throws(IETF.RFC.`3987`.IRI.Error) {
                iris.append(try IETF.RFC.`3987`.IRI(iri))
            } catch {
                throw Error.invalidIRI(iri)
            }
        }

        if !iris.isEmpty {
            self = .uris(iris)
        } else if IETF.RFC.`2369`.List.matches(text, "no") {
            self = .noPosting
        } else {
            let value = IETF.RFC.`2369`.List.trimmed(text)
            throw value.isEmpty ? Error.empty : Error.noURIs(value)
        }
    }
}

extension IETF.RFC.`2369`.List.Post: Swift::RawRepresentable {
    public typealias RawValue = String

    public var rawValue: String { text }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2369`.List.Post: CustomStringConvertible {

    public var description: String { text }
}

extension IETF.RFC.`2369`.List.Post {

    var text: String {
        switch self {
        case .noPosting:
            return "NO"

        case .uris(let iris):
            var text = ""
            text.reserveCapacity(iris.reduce(0) { $0 &+ $1.value.utf8.count &+ 4 })
            for (index, iri) in iris.enumerated() {
                if index > 0 { text += ", " }
                text += "<"
                text += iri.value
                text += ">"
            }
            return text
        }
    }
}

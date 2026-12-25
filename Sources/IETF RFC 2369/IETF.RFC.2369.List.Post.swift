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
        switch value {
        case .noPosting:
            buffer.append(ASCII.Code.N)
            buffer.append(ASCII.Code.O)

        case .uris(let iris):
            for (index, iri) in iris.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma)
                    buffer.append(ASCII.Code.space)
                }
                buffer.append(ASCII.Code.lessThanSign)
                IETF.RFC.`3987`.IRI.serialize(iri, into: &buffer)
                buffer.append(ASCII.Code.greaterThanSign)
            }
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        serializeBytes(value, into: &buffer)
    }

    private static func serializeBytes<Buffer: RangeReplaceableCollection>(
        _ post: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        switch post {
        case .noPosting:
            buffer.append(ASCII.Code.N.byte)
            buffer.append(ASCII.Code.O.byte)

        case .uris(let iris):
            for (index, iri) in iris.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma.byte)
                    buffer.append(ASCII.Code.space.byte)
                }
                buffer.append(ASCII.Code.lessThanSign.byte)
                IETF.RFC.`3987`.IRI.serialize(iri, into: &buffer)
                buffer.append(ASCII.Code.greaterThanSign.byte)
            }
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
        var length = 0
        var trailing = 0
        var first: Byte?
        var last: Byte?
        var head: Bytes.Index?
        var tail = bytes.startIndex
        var opening: Bytes.Index?
        var iris: [IETF.RFC.`3987`.IRI] = []

        try Self.uncommented(bytes) { index, byte throws(Error) in
            if byte == ASCII.Code.space.byte || byte == ASCII.Code.htab.byte {
                if length > 0 { trailing += 1 }
            } else {
                length += trailing + 1
                trailing = 0
                if first == nil {
                    first = byte
                    head = index
                }
                last = byte
                tail = index
            }

            if byte == ASCII.Code.lessThanSign.byte {
                opening = bytes.index(after: index)
            } else if byte == ASCII.Code.greaterThanSign.byte, let start = opening {
                opening = nil
                guard start != index else { return }
                let iriString = String(decoding: bytes[start..<index], as: UTF8.self)
                do throws(IETF.RFC.`3987`.IRI.Error) {
                    iris.append(try IETF.RFC.`3987`.IRI(iriString))
                } catch {
                    throw Error.invalidIRI(iriString)
                }
            }
        }

        guard length > 0 else { throw Error.empty }

        if length == 2, first == ASCII.Code.N.byte || first == ASCII.Code.n.byte,
            last == ASCII.Code.O.byte || last == ASCII.Code.o.byte
        {
            self = .noPosting
            return
        }

        guard !iris.isEmpty else {
            if let head, bytes.distance(from: head, to: tail) + 1 == length {
                throw Error.noURIs(Self.decoded(bytes[head...tail]))
            }
            var kept: [Byte] = []
            try Self.uncommented(bytes) { _, byte throws(Error) in kept.append(byte) }
            let blank: [Byte] = [ASCII.Code.space.byte, ASCII.Code.htab.byte]
            let start = kept.firstIndex { !blank.contains($0) } ?? kept.endIndex
            let end = kept.lastIndex { !blank.contains($0) }.map { $0 + 1 } ?? start
            throw Error.noURIs(String(decoding: kept[start..<end], as: UTF8.self))
        }

        self = .uris(iris)
    }

    private static func decoded(_ bytes: some Swift::Collection<Byte>) -> String {
        String(unsafeUninitializedCapacity: bytes.count) { buffer in
            var count = 0
            for byte in bytes {
                unsafe buffer[count] = byte.bitPattern
                count += 1
            }
            return count
        }
    }

    private static func uncommented<Bytes: Swift::Collection<Byte>>(
        _ bytes: Bytes,
        _ body: (Bytes.Index, Byte) throws(Error) -> Void
    ) throws(Error) {
        var depth = 0
        var inBrackets = false
        var index = bytes.startIndex
        while index != bytes.endIndex {
            let byte = bytes[index]
            if !inBrackets, byte == ASCII.Code.leftParenthesis.byte {
                depth += 1
            } else if !inBrackets, byte == ASCII.Code.rightParenthesis.byte, depth > 0 {
                depth -= 1
            } else if depth == 0 {
                if byte == ASCII.Code.lessThanSign.byte {
                    inBrackets = true
                } else if byte == ASCII.Code.greaterThanSign.byte {
                    inBrackets = false
                }
                try body(index, byte)
            }
            bytes.formIndex(after: &index)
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
            var count = 0
            for iri in iris { count += iri.value.utf8.count + 2 }
            var text = ""
            text.reserveCapacity(count + 2 * iris.dropFirst().count)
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

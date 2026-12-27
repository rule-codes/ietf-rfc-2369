import ASCII
import Binary

extension IETF.RFC.`2369` {

    public enum List {}
}

extension IETF.RFC.`2369`.List {

    static func quoted(_ prefix: String, _ value: String) -> String {
        var text = prefix
        text.reserveCapacity(prefix.utf8.count + value.utf8.count + 2)
        text += "'"
        text += value
        text += "'"
        return text
    }
}

extension IETF.RFC.`2369`.List {

    static func isBlank(_ byte: Byte) -> Bool {
        byte == ASCII.Code.space.byte || byte == ASCII.Code.htab.byte
    }

    static func matches(_ text: some Swift::Sequence<Byte>, _ lowercased: String) -> Bool {
        var rest = text.drop(while: isBlank).makeIterator()
        for expected in lowercased.utf8 {
            guard let unit = rest.next()?.bitPattern, unit < 0x80,
                ASCII.Code(unit).lowercased().underlying == expected
            else { return false }
        }
        while let byte = rest.next() {
            guard isBlank(byte) else { return false }
        }
        return true
    }

    static func bracketed(_ text: some Swift::Collection<Byte>) -> String? {
        guard
            let end = text.firstIndex(where: {
                $0 == ASCII.Code.greaterThanSign.byte || $0 == ASCII.Code.lessThanSign.byte
            }),
            end != text.startIndex, text[end...].first == ASCII.Code.greaterThanSign.byte
        else { return nil }
        return String(decoding: text[..<end], as: UTF8.self)
    }

    static func trimmed(_ text: Uncommented<some Swift::Collection<Byte>>) -> String {
        String(unsafeUninitializedCapacity: text.rest.count) { buffer in
            var count = 0
            var length = 0
            for byte in text.drop(while: isBlank) where count < buffer.count {
                unsafe buffer[count] = byte.bitPattern
                count += 1
                if !isBlank(byte) { length = count }
            }
            return length
        }
    }
}

extension IETF.RFC.`2369`.List {

    static func write<Buffer: RangeReplaceableCollection>(
        _ iris: [IETF.RFC.`3987`.IRI],
        into buffer: inout Buffer,
        code: (ASCII.Code) -> Buffer.Element,
        iri: (IETF.RFC.`3987`.IRI, inout Buffer) -> Void
    ) {
        for (index, value) in iris.enumerated() {
            if index > 0 {
                buffer.append(code(.comma))
                buffer.append(code(.space))
            }
            write(value, into: &buffer, code: code, iri: iri)
        }
    }

    static func write<Buffer: RangeReplaceableCollection>(
        _ value: IETF.RFC.`3987`.IRI,
        into buffer: inout Buffer,
        code: (ASCII.Code) -> Buffer.Element,
        iri: (IETF.RFC.`3987`.IRI, inout Buffer) -> Void
    ) {
        buffer.append(code(.lessThanSign))
        iri(value, &buffer)
        buffer.append(code(.greaterThanSign))
    }
}

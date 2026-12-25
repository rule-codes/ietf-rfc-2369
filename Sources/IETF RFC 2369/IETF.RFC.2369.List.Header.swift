public import ASCII
public import ASCII_Grammar
public import Binary

extension IETF.RFC.`2369`.List {

    @frozen public struct Header: Hashable {

        public let help: IETF.RFC.`3987`.IRI?

        public let unsubscribe: [IETF.RFC.`3987`.IRI]?

        public let subscribe: [IETF.RFC.`3987`.IRI]?

        public let post: Post?

        public let owner: [IETF.RFC.`3987`.IRI]?

        public let archive: IETF.RFC.`3987`.IRI?

        init(
            __unchecked: Void,
            help: IETF.RFC.`3987`.IRI?,
            unsubscribe: [IETF.RFC.`3987`.IRI]?,
            subscribe: [IETF.RFC.`3987`.IRI]?,
            post: Post?,
            owner: [IETF.RFC.`3987`.IRI]?,
            archive: IETF.RFC.`3987`.IRI?
        ) {
            self.help = help
            self.unsubscribe = unsubscribe
            self.subscribe = subscribe
            self.post = post
            self.owner = owner
            self.archive = archive
        }

        public init(
            help: IETF.RFC.`3987`.IRI? = nil,
            unsubscribe: [IETF.RFC.`3987`.IRI]? = nil,
            subscribe: [IETF.RFC.`3987`.IRI]? = nil,
            post: Post? = nil,
            owner: [IETF.RFC.`3987`.IRI]? = nil,
            archive: IETF.RFC.`3987`.IRI? = nil
        ) {
            self.init(
                __unchecked: (),
                help: help,
                unsubscribe: unsubscribe,
                subscribe: subscribe,
                post: post,
                owner: owner,
                archive: archive
            )
        }
    }
}

extension IETF.RFC.`2369`.List.Header: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {

        if let help = value.help {
            buffer.append(contentsOf: "List-Help".utf8.map { ASCII.Code(unchecked: Byte($0)) })
            buffer.append(ASCII.Code.colon)
            buffer.append(ASCII.Code.space)
            buffer.append(ASCII.Code.lessThanSign)
            IETF.RFC.`3987`.IRI.serialize(help, into: &buffer)
            buffer.append(ASCII.Code.greaterThanSign)
            buffer.append(ASCII.Code.cr)
            buffer.append(ASCII.Code.lf)
        }

        if let unsubscribe = value.unsubscribe, !unsubscribe.isEmpty {
            buffer.append(
                contentsOf: "List-Unsubscribe".utf8.map { ASCII.Code(unchecked: Byte($0)) }
            )
            buffer.append(ASCII.Code.colon)
            buffer.append(ASCII.Code.space)
            for (index, iri) in unsubscribe.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma)
                    buffer.append(ASCII.Code.space)
                }
                buffer.append(ASCII.Code.lessThanSign)
                IETF.RFC.`3987`.IRI.serialize(iri, into: &buffer)
                buffer.append(ASCII.Code.greaterThanSign)
            }
            buffer.append(ASCII.Code.cr)
            buffer.append(ASCII.Code.lf)
        }

        if let subscribe = value.subscribe, !subscribe.isEmpty {
            buffer.append(contentsOf: "List-Subscribe".utf8.map { ASCII.Code(unchecked: Byte($0)) })
            buffer.append(ASCII.Code.colon)
            buffer.append(ASCII.Code.space)
            for (index, iri) in subscribe.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma)
                    buffer.append(ASCII.Code.space)
                }
                buffer.append(ASCII.Code.lessThanSign)
                IETF.RFC.`3987`.IRI.serialize(iri, into: &buffer)
                buffer.append(ASCII.Code.greaterThanSign)
            }
            buffer.append(ASCII.Code.cr)
            buffer.append(ASCII.Code.lf)
        }

        if let post = value.post {
            buffer.append(contentsOf: "List-Post".utf8.map { ASCII.Code(unchecked: Byte($0)) })
            buffer.append(ASCII.Code.colon)
            buffer.append(ASCII.Code.space)
            IETF.RFC.`2369`.List.Post.serialize(post, into: &buffer)
            buffer.append(ASCII.Code.cr)
            buffer.append(ASCII.Code.lf)
        }

        if let owner = value.owner, !owner.isEmpty {
            buffer.append(contentsOf: "List-Owner".utf8.map { ASCII.Code(unchecked: Byte($0)) })
            buffer.append(ASCII.Code.colon)
            buffer.append(ASCII.Code.space)
            for (index, iri) in owner.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma)
                    buffer.append(ASCII.Code.space)
                }
                buffer.append(ASCII.Code.lessThanSign)
                IETF.RFC.`3987`.IRI.serialize(iri, into: &buffer)
                buffer.append(ASCII.Code.greaterThanSign)
            }
            buffer.append(ASCII.Code.cr)
            buffer.append(ASCII.Code.lf)
        }

        if let archive = value.archive {
            buffer.append(contentsOf: "List-Archive".utf8.map { ASCII.Code(unchecked: Byte($0)) })
            buffer.append(ASCII.Code.colon)
            buffer.append(ASCII.Code.space)
            buffer.append(ASCII.Code.lessThanSign)
            IETF.RFC.`3987`.IRI.serialize(archive, into: &buffer)
            buffer.append(ASCII.Code.greaterThanSign)
            buffer.append(ASCII.Code.cr)
            buffer.append(ASCII.Code.lf)
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        serializeBytes(value, into: &buffer)
    }

    private static func serializeBytes<Buffer: RangeReplaceableCollection>(
        _ header: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {

        if let help = header.help {
            buffer.append(contentsOf: [Byte](utf8: "List-Help"))
            buffer.append(ASCII.Code.colon.byte)
            buffer.append(ASCII.Code.space.byte)
            buffer.append(ASCII.Code.lessThanSign.byte)
            IETF.RFC.`3987`.IRI.serialize(help, into: &buffer)
            buffer.append(ASCII.Code.greaterThanSign.byte)
            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
        }

        if let unsubscribe = header.unsubscribe, !unsubscribe.isEmpty {
            buffer.append(contentsOf: [Byte](utf8: "List-Unsubscribe"))
            buffer.append(ASCII.Code.colon.byte)
            buffer.append(ASCII.Code.space.byte)
            for (index, iri) in unsubscribe.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma.byte)
                    buffer.append(ASCII.Code.space.byte)
                }
                buffer.append(ASCII.Code.lessThanSign.byte)
                IETF.RFC.`3987`.IRI.serialize(iri, into: &buffer)
                buffer.append(ASCII.Code.greaterThanSign.byte)
            }
            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
        }

        if let subscribe = header.subscribe, !subscribe.isEmpty {
            buffer.append(contentsOf: [Byte](utf8: "List-Subscribe"))
            buffer.append(ASCII.Code.colon.byte)
            buffer.append(ASCII.Code.space.byte)
            for (index, iri) in subscribe.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma.byte)
                    buffer.append(ASCII.Code.space.byte)
                }
                buffer.append(ASCII.Code.lessThanSign.byte)
                IETF.RFC.`3987`.IRI.serialize(iri, into: &buffer)
                buffer.append(ASCII.Code.greaterThanSign.byte)
            }
            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
        }

        if let post = header.post {
            buffer.append(contentsOf: [Byte](utf8: "List-Post"))
            buffer.append(ASCII.Code.colon.byte)
            buffer.append(ASCII.Code.space.byte)
            IETF.RFC.`2369`.List.Post.serialize(post, into: &buffer)
            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
        }

        if let owner = header.owner, !owner.isEmpty {
            buffer.append(contentsOf: [Byte](utf8: "List-Owner"))
            buffer.append(ASCII.Code.colon.byte)
            buffer.append(ASCII.Code.space.byte)
            for (index, iri) in owner.enumerated() {
                if index > 0 {
                    buffer.append(ASCII.Code.comma.byte)
                    buffer.append(ASCII.Code.space.byte)
                }
                buffer.append(ASCII.Code.lessThanSign.byte)
                IETF.RFC.`3987`.IRI.serialize(iri, into: &buffer)
                buffer.append(ASCII.Code.greaterThanSign.byte)
            }
            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
        }

        if let archive = header.archive {
            buffer.append(contentsOf: [Byte](utf8: "List-Archive"))
            buffer.append(ASCII.Code.colon.byte)
            buffer.append(ASCII.Code.space.byte)
            buffer.append(ASCII.Code.lessThanSign.byte)
            IETF.RFC.`3987`.IRI.serialize(archive, into: &buffer)
            buffer.append(ASCII.Code.greaterThanSign.byte)
            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
        }
    }
}

extension IETF.RFC.`2369`.List.Header: ASCII.Parseable {

    public init(_ string: some StringProtocol) {
        let text = String(string)
        self.init(parsing: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes)
    where Bytes.Element == Byte {
        self.init(parsing: [Byte](bytes))
    }

    private init<Bytes: Swift::Collection<Byte>>(parsing bytes: Bytes) {
        var help: IETF.RFC.`3987`.IRI?
        var unsubscribe: [IETF.RFC.`3987`.IRI]?
        var subscribe: [IETF.RFC.`3987`.IRI]?
        var post: IETF.RFC.`2369`.List.Post?
        var owner: [IETF.RFC.`3987`.IRI]?
        var archive: IETF.RFC.`3987`.IRI?

        func isWhitespace(_ byte: Byte) -> Bool {
            byte == ASCII.Code.space.byte || byte == ASCII.Code.htab.byte
        }

        func isBreak(_ byte: Byte) -> Bool {
            byte == ASCII.Code.cr.byte || byte == ASCII.Code.lf.byte
        }

        func trimmed<Text: Swift::Collection<Byte>>(_ text: Text) -> Text.SubSequence {
            var start = text.startIndex
            while start != text.endIndex, isWhitespace(text[start]) {
                text.formIndex(after: &start)
            }
            var end = start
            var index = start
            while index != text.endIndex {
                let next = text.index(after: index)
                if !isWhitespace(text[index]) { end = next }
                index = next
            }
            return text[start..<end]
        }

        func matches(_ name: some Swift::Collection<Byte>, _ lowercased: String) -> Bool {
            name.lazy.map { byte in
                let pattern = byte.bitPattern
                return (0x41...0x5A).contains(pattern) ? pattern | 0x20 : pattern
            }.elementsEqual(lowercased.utf8)
        }

        func parseIRIs(_ value: some Swift::Collection<Byte>) -> [IETF.RFC.`3987`.IRI] {
            var iris: [IETF.RFC.`3987`.IRI] = []
            var opening = value.startIndex
            var index = value.startIndex
            var inBrackets = false

            while index != value.endIndex {
                if value[index] == ASCII.Code.lessThanSign.byte {
                    inBrackets = true
                    opening = value.index(after: index)
                } else if value[index] == ASCII.Code.greaterThanSign.byte, inBrackets {
                    inBrackets = false
                    if opening != index {
                        let iriString = String(decoding: value[opening..<index], as: UTF8.self)
                        do throws(IETF.RFC.`3987`.IRI.Error) {
                            iris.append(try IETF.RFC.`3987`.IRI(iriString))
                        } catch {

                        }
                    }
                }
                value.formIndex(after: &index)
            }
            return iris
        }

        func read(_ line: some Swift::Collection<Byte>) {
            guard let colon = line.firstIndex(of: ASCII.Code.colon.byte) else { return }

            let name = trimmed(line[..<colon])
            let value = trimmed(line[line.index(after: colon)...])

            if matches(name, "list-help") {
                help = parseIRIs(value).first
            } else if matches(name, "list-unsubscribe") {
                let iris = parseIRIs(value)
                unsubscribe = iris.isEmpty ? nil : iris
            } else if matches(name, "list-subscribe") {
                let iris = parseIRIs(value)
                subscribe = iris.isEmpty ? nil : iris
            } else if matches(name, "list-post") {
                do throws(IETF.RFC.`2369`.List.Post.Error) {
                    post = try IETF.RFC.`2369`.List.Post(parsing: value)
                } catch {
                    post = nil
                }
            } else if matches(name, "list-owner") {
                let iris = parseIRIs(value)
                owner = iris.isEmpty ? nil : iris
            } else if matches(name, "list-archive") {
                archive = parseIRIs(value).first
            }
        }

        func read(field range: Range<Bytes.Index>) {
            read(bytes[range].lazy.filter { $0 != ASCII.Code.cr.byte && $0 != ASCII.Code.lf.byte })
        }

        var field: Range<Bytes.Index>?
        var start = bytes.startIndex
        while start != bytes.endIndex {
            let end = bytes[start...].firstIndex(where: isBreak) ?? bytes.endIndex

            if start == end {
                if let field { read(field: field) }
                field = nil
            } else if let open = field, isWhitespace(bytes[start]) {
                field = open.lowerBound..<end
            } else {
                if let field { read(field: field) }
                field = start..<end
            }

            guard end != bytes.endIndex else { break }
            start = bytes.index(after: end)
            if bytes[end] == ASCII.Code.cr.byte, start != bytes.endIndex,
                bytes[start] == ASCII.Code.lf.byte
            {
                bytes.formIndex(after: &start)
            }
        }
        if let field { read(field: field) }

        self.init(
            __unchecked: (),
            help: help,
            unsubscribe: unsubscribe,
            subscribe: subscribe,
            post: post,
            owner: owner,
            archive: archive
        )
    }
}

extension IETF.RFC.`2369`.List.Header: Swift::RawRepresentable {
    public typealias RawValue = String

    public var rawValue: String {
        String(decoding: serialized, as: UTF8.self)
    }

    public init(rawValue: String) {
        self.init(rawValue)
    }
}

extension IETF.RFC.`2369`.List.Header: CustomStringConvertible {
    public var description: String {
        String(self)
    }
}

extension [String: String] {

    public init(listHeader: IETF.RFC.`2369`.List.Header) {
        var headers: [String: String] = [:]

        if let help = listHeader.help {
            headers["List-Help"] = "<\(help.value)>"
        }

        if let unsubscribe = listHeader.unsubscribe, !unsubscribe.isEmpty {
            headers["List-Unsubscribe"] =
                unsubscribe
                .map { "<\($0.value)>" }
                .joined(separator: ", ")
        }

        if let subscribe = listHeader.subscribe, !subscribe.isEmpty {
            headers["List-Subscribe"] =
                subscribe
                .map { "<\($0.value)>" }
                .joined(separator: ", ")
        }

        if let post = listHeader.post {
            headers["List-Post"] = post.description
        }

        if let owner = listHeader.owner, !owner.isEmpty {
            headers["List-Owner"] =
                owner
                .map { "<\($0.value)>" }
                .joined(separator: ", ")
        }

        if let archive = listHeader.archive {
            headers["List-Archive"] = "<\(archive.value)>"
        }

        self = headers
    }
}

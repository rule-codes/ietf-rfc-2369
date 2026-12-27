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
        value.write(
            into: &buffer,
            name: { $1.append(contentsOf: $0.codes) },
            code: { $0 },
            iri: { IETF.RFC.`3987`.IRI.serialize($0, into: &$1) }
        )
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        value.write(
            into: &buffer,
            name: { $1.append(contentsOf: $0.bytes) },
            code: { $0.byte },
            iri: { IETF.RFC.`3987`.IRI.serialize($0, into: &$1) }
        )
    }

    private func write<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer,
        name: (Name, inout Buffer) -> Void,
        code: (ASCII.Code) -> Buffer.Element,
        iri: (IETF.RFC.`3987`.IRI, inout Buffer) -> Void
    ) {
        func write(_ field: Name, _ value: (inout Buffer) -> Void) {
            name(field, &buffer)
            buffer.append(code(.colon))
            buffer.append(code(.space))
            value(&buffer)
            buffer.append(code(.cr))
            buffer.append(code(.lf))
        }

        func write(_ field: Name, _ value: IETF.RFC.`3987`.IRI) {
            write(field) { IETF.RFC.`2369`.List.write(value, into: &$0, code: code, iri: iri) }
        }

        func write(_ field: Name, _ iris: [IETF.RFC.`3987`.IRI]) {
            guard !iris.isEmpty else { return }
            write(field) { IETF.RFC.`2369`.List.write(iris, into: &$0, code: code, iri: iri) }
        }

        if let help { write(.help, help) }
        if let unsubscribe { write(.unsubscribe, unsubscribe) }
        if let subscribe { write(.subscribe, subscribe) }
        if let post {
            write(.post) { post.write(into: &$0, code: code, iri: iri) }
        }
        if let owner { write(.owner, owner) }
        if let archive { write(.archive, archive) }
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

        func iris(in value: some Swift::Collection<Byte>) -> [IETF.RFC.`3987`.IRI] {
            var iris: [IETF.RFC.`3987`.IRI] = []
            var rest = value[...]
            while let opening = rest.firstIndex(of: ASCII.Code.lessThanSign.byte) {
                rest = rest[rest.index(after: opening)...]
                guard let text = IETF.RFC.`2369`.List.bracketed(rest) else { continue }
                do throws(IETF.RFC.`3987`.IRI.Error) {
                    iris.append(try IETF.RFC.`3987`.IRI(text))
                } catch {

                }
            }
            return iris
        }

        func read(_ line: some Swift::Collection<Byte>) {
            guard let colon = line.firstIndex(of: ASCII.Code.colon.byte) else { return }

            let name = line[..<colon]
            let value = line[line.index(after: colon)...]

            if IETF.RFC.`2369`.List.matches(name, "list-help") {
                help = iris(in: value).first
            } else if IETF.RFC.`2369`.List.matches(name, "list-unsubscribe") {
                let iris = iris(in: value)
                unsubscribe = iris.isEmpty ? nil : iris
            } else if IETF.RFC.`2369`.List.matches(name, "list-subscribe") {
                let iris = iris(in: value)
                subscribe = iris.isEmpty ? nil : iris
            } else if IETF.RFC.`2369`.List.matches(name, "list-post") {
                do throws(IETF.RFC.`2369`.List.Post.Error) {
                    post = try IETF.RFC.`2369`.List.Post(parsing: value)
                } catch {
                    post = nil
                }
            } else if IETF.RFC.`2369`.List.matches(name, "list-owner") {
                let iris = iris(in: value)
                owner = iris.isEmpty ? nil : iris
            } else if IETF.RFC.`2369`.List.matches(name, "list-archive") {
                archive = iris(in: value).first
            }
        }

        func isBreak(_ byte: Byte) -> Bool {
            byte == ASCII.Code.cr.byte || byte == ASCII.Code.lf.byte
        }

        var rest = bytes.drop(while: isBreak)
        while !rest.isEmpty {
            var previous = ASCII.Code.space.byte
            let field = rest.prefix { byte in
                defer { previous = byte }
                guard isBreak(previous) else { return true }
                return IETF.RFC.`2369`.List.isBlank(byte)
                    || (previous == ASCII.Code.cr.byte && byte == ASCII.Code.lf.byte)
            }
            read(field.lazy.filter { !isBreak($0) })
            rest = rest.dropFirst(field.count).drop(while: isBreak)
        }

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

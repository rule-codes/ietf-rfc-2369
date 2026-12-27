import ASCII
import Binary

extension IETF.RFC.`2369`.List {

    struct Uncommented<Bytes: Swift::Collection<Byte>> {

        private(set) var rest: Bytes.SubSequence

        private var depth = 0

        private var inBrackets = false

        init(_ bytes: Bytes) {
            self.rest = bytes[...]
        }
    }
}

extension IETF.RFC.`2369`.List.Uncommented: Swift::Sequence, Swift::IteratorProtocol {

    mutating func next() -> Byte? {
        while let byte = rest.popFirst() {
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
                return byte
            }
        }
        return nil
    }
}

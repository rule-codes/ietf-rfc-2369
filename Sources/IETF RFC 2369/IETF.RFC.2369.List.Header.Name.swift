import ASCII
import Binary

extension IETF.RFC.`2369`.List.Header {

    struct Name {

        let codes: [ASCII.Code]

        let bytes: [Byte]

        init(_ codes: [ASCII.Code]) {
            self.codes = codes
            self.bytes = codes.map { $0.byte }
        }
    }
}

extension IETF.RFC.`2369`.List.Header.Name {

    static let help = Self([.L, .i, .s, .t, .hyphen, .H, .e, .l, .p])

    static let unsubscribe = Self([
        .L, .i, .s, .t, .hyphen, .U, .n, .s, .u, .b, .s, .c, .r, .i, .b, .e,
    ])

    static let subscribe = Self([
        .L, .i, .s, .t, .hyphen, .S, .u, .b, .s, .c, .r, .i, .b, .e,
    ])

    static let post = Self([.L, .i, .s, .t, .hyphen, .P, .o, .s, .t])

    static let owner = Self([.L, .i, .s, .t, .hyphen, .O, .w, .n, .e, .r])

    static let archive = Self([
        .L, .i, .s, .t, .hyphen, .A, .r, .c, .h, .i, .v, .e,
    ])
}

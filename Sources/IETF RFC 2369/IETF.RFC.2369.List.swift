extension IETF.RFC.`2369` {

    @frozen public enum List {}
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

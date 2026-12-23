extension IETF.RFC.`7468` {
    @frozen public enum Error: Swift.Error, Hashable {
        case invalidLabel
        case unterminated(IETF.RFC.`7468`.Label)
        case mismatchedLabel(begin: IETF.RFC.`7468`.Label, end: IETF.RFC.`7468`.Label)
        case invalidBase64(IETF.RFC.`7468`.Label)
        case broken(IETF.RFC.`7468`.Error.Rule, in: IETF.RFC.`7468`.Label)
        case noMessage
        case severalMessages
    }
}

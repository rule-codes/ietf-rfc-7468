extension IETF.RFC.`7468`.Error {
    @frozen public enum Rule: Hashable, Sendable {
        case boundary
        case lineLength
        case whitespace
        case padding
        case emptyBody
    }
}

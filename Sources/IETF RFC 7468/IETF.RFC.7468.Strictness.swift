extension IETF.RFC.`7468` {
    @frozen public enum Strictness: Hashable, Sendable {
        case lax
        case strict
    }
}

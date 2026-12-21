public import ASCII

extension IETF.RFC.`7468` {
    @frozen public struct Label: Hashable, Sendable {
        @usableFromInline let characters: [ASCII.Code]

        @usableFromInline init(characters: [ASCII.Code]) {
            self.characters = characters
        }
    }
}

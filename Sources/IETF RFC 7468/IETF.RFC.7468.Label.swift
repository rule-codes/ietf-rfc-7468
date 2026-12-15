public import ASCII

extension IETF.RFC.`7468` {
    @frozen public struct Label: Hashable, Sendable {
        let characters: [ASCII.Code]

        init(characters: [ASCII.Code]) {
            self.characters = characters
        }
    }
}

extension IETF.RFC.`7468` {
    @frozen public struct Message: Hashable, Sendable {
        public var label: IETF.RFC.`7468`.Label

        public var contents: [UInt8]

        public init(label: IETF.RFC.`7468`.Label, contents: [UInt8]) {
            self.label = label
            self.contents = contents
        }
    }
}

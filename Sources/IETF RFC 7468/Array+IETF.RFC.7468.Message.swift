public import Byte

extension Array where Element == IETF.RFC.`7468`.Message {
    public init<Bytes: Swift.Collection>(ascii bytes: Bytes) throws(IETF.RFC.`7468`.Error)
    where Bytes.Element == Byte {
        let text = bytes.map(\.bitPattern)
        var messages: [IETF.RFC.`7468`.Message] = []
        var position = text.startIndex
        while let boundary = IETF.RFC.`7468`.Message.preEncapsulationBoundary(in: text, from: position) {
            let (message, next) = try IETF.RFC.`7468`.Message.message(in: text, after: boundary)
            messages.append(message)
            position = next
        }
        self = messages
    }

    public init(ascii text: some StringProtocol) throws(IETF.RFC.`7468`.Error) {
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }
}

public import Byte

extension Array where Element == IETF.RFC.`7468`.Message {
    @inlinable public init<Bytes: Swift.Collection>(ascii bytes: Bytes) throws(IETF.RFC.`7468`.Error)
    where Bytes.Element == Byte {
        var messages: [IETF.RFC.`7468`.Message] = []
        var position = bytes.startIndex
        while let boundary = IETF.RFC.`7468`.Message.preEncapsulationBoundary(in: bytes, from: position) {
            let (message, next) = try IETF.RFC.`7468`.Message.message(in: bytes, after: boundary)
            messages.append(message)
            position = next
        }
        self = messages
    }

    @inlinable public init(ascii text: some StringProtocol) throws(IETF.RFC.`7468`.Error) {
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }
}

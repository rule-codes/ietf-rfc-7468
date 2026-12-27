public import Byte

extension Array where Element == IETF.RFC.`7468`.Message {
    @inlinable public init<Bytes: Swift.Collection>(
        ascii bytes: Bytes,
        strictness: IETF.RFC.`7468`.Strictness = .lax
    ) throws(IETF.RFC.`7468`.Error) where Bytes.Element == Byte {
        var messages: [IETF.RFC.`7468`.Message] = []
        var rest = bytes[...]
        while let boundary = IETF.RFC.`7468`.Message.preEncapsulationBoundary(in: rest, startsLine: messages.isEmpty) {
            let (message, next) = try IETF.RFC.`7468`.Message.message(
                in: boundary.after,
                startsLine: boundary.startsLine,
                strictness: strictness
            )
            messages.append(message)
            rest = next
        }
        self = messages
    }

    @inlinable public init(
        ascii text: some StringProtocol,
        strictness: IETF.RFC.`7468`.Strictness = .lax
    ) throws(IETF.RFC.`7468`.Error) {
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)), strictness: strictness)
    }
}

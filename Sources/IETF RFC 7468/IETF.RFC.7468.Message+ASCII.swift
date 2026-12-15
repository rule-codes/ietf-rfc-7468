public import ASCII
public import Byte
import IETF_RFC_4648

extension IETF.RFC.`7468`.Message: ASCII.Parseable {
    public init<Bytes: Swift.Collection>(ascii bytes: Bytes) throws(IETF.RFC.`7468`.Error)
    where Bytes.Element == Byte {
        let messages = try [Self](ascii: bytes)
        guard let message = messages.first else { throw .noMessage }
        guard messages.count == 1 else { throw .severalMessages }
        self = message
    }

    public init(ascii text: some StringProtocol) throws(IETF.RFC.`7468`.Error) {
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }
}

extension IETF.RFC.`7468`.Message: ASCII.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ serializable: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        let base64 = IETF.RFC.`4648`.Base64.encode(serializable.contents.lazy.map(Byte.init(bitPattern:)))
        buffer.append(contentsOf: Self.dashes)
        buffer.append(contentsOf: Self.begin)
        IETF.RFC.`7468`.Label.serialize(serializable.label, into: &buffer)
        buffer.append(contentsOf: Self.dashes)
        buffer.append(.lf)
        for start in stride(from: base64.startIndex, to: base64.endIndex, by: Self.lineLength) {
            buffer.append(contentsOf: base64[start..<min(start + Self.lineLength, base64.endIndex)])
            buffer.append(.lf)
        }
        buffer.append(contentsOf: Self.dashes)
        buffer.append(contentsOf: Self.end)
        IETF.RFC.`7468`.Label.serialize(serializable.label, into: &buffer)
        buffer.append(contentsOf: Self.dashes)
        buffer.append(.lf)
    }
}

extension IETF.RFC.`7468`.Message {
    static let lineLength = 64

    static let dashes: [ASCII.Code] = [.hyphen, .hyphen, .hyphen, .hyphen, .hyphen]

    static let begin: [ASCII.Code] = [.B, .E, .G, .I, .N, .space]

    static let end: [ASCII.Code] = [.E, .N, .D, .space]
}

public import ASCII
public import ASCII_Grammar
public import Byte
public import IETF_RFC_4648

extension IETF.RFC.`7468`.Message: ASCII.Parseable {
    @inlinable public init<Bytes: Swift.Collection>(ascii bytes: Bytes) throws(IETF.RFC.`7468`.Error)
    where Bytes.Element == Byte {
        try self.init(ascii: bytes, strictness: .lax)
    }

    @inlinable public init<Bytes: Swift.Collection>(
        ascii bytes: Bytes,
        strictness: IETF.RFC.`7468`.Strictness
    ) throws(IETF.RFC.`7468`.Error) where Bytes.Element == Byte {
        let messages = try [Self](ascii: bytes, strictness: strictness)
        guard let message = messages.first else { throw .noMessage }
        guard messages.count == 1 else { throw .severalMessages }
        self = message
    }

    @inlinable public init(
        ascii text: some StringProtocol,
        strictness: IETF.RFC.`7468`.Strictness = .lax
    ) throws(IETF.RFC.`7468`.Error) {
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)), strictness: strictness)
    }
}

extension IETF.RFC.`7468`.Message: ASCII.Serializable {
    @inlinable public static func serialize<Buffer: RangeReplaceableCollection>(
        _ serializable: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.append(contentsOf: Self.dashes)
        buffer.append(contentsOf: Self.begin)
        IETF.RFC.`7468`.Label.serialize(serializable.label, into: &buffer)
        buffer.append(contentsOf: Self.dashes)
        buffer.append(.lf)
        let contents = serializable.contents
        var start = contents.startIndex
        while start < contents.endIndex {
            let end = min(start + Self.lineBytes, contents.endIndex)
            IETF.RFC.`4648`.Base64.encode(contents[start..<end].lazy.map(Byte.init(bitPattern:)), into: &buffer)
            buffer.append(.lf)
            start = end
        }
        buffer.append(contentsOf: Self.dashes)
        buffer.append(contentsOf: Self.end)
        IETF.RFC.`7468`.Label.serialize(serializable.label, into: &buffer)
        buffer.append(contentsOf: Self.dashes)
        buffer.append(.lf)
    }
}

extension IETF.RFC.`7468`.Message {
    @usableFromInline static let lineBytes = 48

    @usableFromInline static let dashes: [ASCII.Code] = [.hyphen, .hyphen, .hyphen, .hyphen, .hyphen]

    @usableFromInline static let begin: [ASCII.Code] = [.B, .E, .G, .I, .N, .space]

    @usableFromInline static let end: [ASCII.Code] = [.E, .N, .D, .space]
}

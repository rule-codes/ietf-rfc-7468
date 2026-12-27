public import ASCII
public import ASCII_Grammar
public import Byte

extension IETF.RFC.`7468`.Label: ASCII.Parseable {
    @inlinable public init<Bytes: Swift.Collection>(ascii bytes: Bytes) throws(IETF.RFC.`7468`.Error)
    where Bytes.Element == Byte {
        var separated = false
        var isFirst = true
        for byte in bytes {
            guard byte.bitPattern < 0x80 else { throw .invalidLabel }
            let code = ASCII.Code(byte.bitPattern)
            if code == .hyphen || code == .space {
                guard !isFirst, !separated else { throw .invalidLabel }
                separated = true
            } else {
                guard Self.isLabelCharacter(code) else { throw .invalidLabel }
                separated = false
            }
            isFirst = false
        }
        guard !separated else { throw .invalidLabel }
        self.init(characters: bytes.map { ASCII.Code($0.bitPattern & 0x7F) })
    }

    @inlinable public init(_ text: some StringProtocol) throws(IETF.RFC.`7468`.Error) {
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable static func isLabelCharacter(_ code: ASCII.Code) -> Bool {
        (0x21...0x7E).contains(code.underlying) && code != .hyphen
    }
}

extension IETF.RFC.`7468`.Label: ASCII.Serializable {
    @inlinable public static func serialize<Buffer: RangeReplaceableCollection>(
        _ serializable: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.append(contentsOf: serializable.characters)
    }
}

extension IETF.RFC.`7468`.Label: CustomStringConvertible {
    public var description: String {
        characters.withUnsafeBytes { unsafe String(decoding: $0, as: UTF8.self) }
    }
}

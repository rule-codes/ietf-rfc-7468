public import ASCII
public import Byte

extension IETF.RFC.`7468`.Label: ASCII.Parseable {
    public init<Bytes: Swift.Collection>(ascii bytes: Bytes) throws(IETF.RFC.`7468`.Error)
    where Bytes.Element == Byte {
        var characters: [ASCII.Code] = []
        characters.reserveCapacity(bytes.count)
        var separated = false
        for byte in bytes {
            guard byte.bitPattern < 0x80 else { throw .invalidLabel }
            let code = ASCII.Code(byte.bitPattern)
            if code == .hyphen || code == .space {
                guard !characters.isEmpty, !separated else { throw .invalidLabel }
                separated = true
            } else {
                guard Self.isLabelCharacter(code) else { throw .invalidLabel }
                separated = false
            }
            characters.append(code)
        }
        guard !separated else { throw .invalidLabel }
        self.init(characters: characters)
    }

    public init(_ text: some StringProtocol) throws(IETF.RFC.`7468`.Error) {
        try self.init(ascii: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    static func isLabelCharacter(_ code: ASCII.Code) -> Bool {
        (0x21...0x7E).contains(code.underlying) && code != .hyphen
    }
}

extension IETF.RFC.`7468`.Label: ASCII.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ serializable: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.append(contentsOf: serializable.characters)
    }
}

extension IETF.RFC.`7468`.Label: CustomStringConvertible {
    public var description: String {
        String(ascii: self)
    }
}

public import ASCII
public import ASCII_Grammar
public import Byte

extension IETF.RFC.`7468`.Label: ASCII.Parseable {
    @inlinable public init<Bytes: Swift.Collection>(ascii bytes: Bytes) throws(IETF.RFC.`7468`.Error)
    where Bytes.Element == Byte {
        var separated = false
        var count = 0
        for byte in bytes {
            guard byte.bitPattern < 0x80 else { throw .invalidLabel }
            let code = ASCII.Code(byte.bitPattern)
            if code == .hyphen || code == .space {
                guard count > 0, !separated else { throw .invalidLabel }
                separated = true
            } else {
                guard Self.isLabelCharacter(code) else { throw .invalidLabel }
                separated = false
            }
            count += 1
        }
        guard !separated else { throw .invalidLabel }
        var iterator = bytes.makeIterator()
        self.init(
            characters: unsafe [ASCII.Code](unsafeUninitializedCapacity: count) { buffer, initialized in
                while let byte = iterator.next() {
                    unsafe buffer.initializeElement(at: initialized, to: ASCII.Code(byte.bitPattern))
                    initialized += 1
                }
            }
        )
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
        let characters = self.characters
        return String(unsafeUninitializedCapacity: characters.count) { buffer in
            for index in characters.indices {
                unsafe buffer.initializeElement(at: index, to: characters[index].underlying)
            }
            return characters.count
        }
    }
}

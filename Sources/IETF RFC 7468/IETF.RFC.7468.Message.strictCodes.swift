public import ASCII
public import Byte

extension IETF.RFC.`7468`.Message {
    @inlinable static func strictCodes<Bytes: Swift.Collection>(
        of body: Bytes,
        label: IETF.RFC.`7468`.Label
    ) throws(IETF.RFC.`7468`.Error) -> [ASCII.Code] where Bytes.Element == Byte, Bytes.SubSequence == Bytes {
        guard let lines = suffix(ofLineEnding: body) else { throw .broken(.boundary, in: label) }
        guard !lines.isEmpty else { throw .broken(.emptyBody, in: label) }
        var codes: [ASCII.Code] = []
        codes.reserveCapacity(body.count)
        var length = 0
        var isFull = true
        var followsReturn = false
        for byte in lines {
            let octet = byte.bitPattern
            if isWhitespace(octet) {
                guard isLineEnding(octet) else { throw .broken(isFull ? .whitespace : .lineLength, in: label) }
                let endsReturn = followsReturn && octet == ASCII.Code.lf.underlying
                followsReturn = octet == ASCII.Code.cr.underlying
                if endsReturn { continue }
                guard length > 0 else { throw .broken(.whitespace, in: label) }
                isFull = length == Self.lineCharacters
                length = 0
                continue
            }
            followsReturn = false
            guard isFull else { throw .broken(.lineLength, in: label) }
            guard octet < 0x80 else { throw .invalidBase64(label) }
            guard length < Self.lineCharacters else { throw .broken(.lineLength, in: label) }
            codes.append(ASCII.Code(octet))
            length += 1
        }
        guard length == 0 else { throw .broken(.boundary, in: label) }
        guard codes.count % 4 < 2 else { throw .broken(.padding, in: label) }
        return codes
    }

    @inlinable static func suffix<Bytes: Swift.Collection>(
        ofLineEnding text: Bytes
    ) -> Bytes? where Bytes.Element == Byte, Bytes.SubSequence == Bytes {
        let rest = text.dropFirst()
        switch text.first?.bitPattern {
        case ASCII.Code.lf.underlying: return rest

        case ASCII.Code.cr.underlying:
            return rest.first?.bitPattern == ASCII.Code.lf.underlying ? rest.dropFirst() : rest

        default: return nil
        }
    }

    @inlinable static var lineCharacters: Int { 64 }
}

public import ASCII
public import Byte

extension IETF.RFC.`7468`.Message {
    @inlinable static func strictCodes<Bytes: Swift.Collection>(
        of body: Bytes,
        label: IETF.RFC.`7468`.Label
    ) throws(IETF.RFC.`7468`.Error) -> [ASCII.Code] where Bytes.Element == Byte {
        guard var position = afterLineEnd(in: body, at: body.startIndex) else { throw .broken(.boundary, in: label) }
        guard position != body.endIndex else { throw .broken(.emptyBody, in: label) }
        var codes: [ASCII.Code] = []
        codes.reserveCapacity(body.count)
        var length = 0
        while position != body.endIndex {
            if let next = afterLineEnd(in: body, at: position) {
                guard length > 0 else { throw .broken(.whitespace, in: label) }
                guard next == body.endIndex || length == Self.lineCharacters else {
                    throw .broken(afterLineEnd(in: body, at: next) == nil ? .lineLength : .whitespace, in: label)
                }
                position = next
                length = 0
                continue
            }
            let octet = body[position].bitPattern
            guard !isWhitespace(octet) else { throw .broken(.whitespace, in: label) }
            guard octet < 0x80 else { throw .invalidBase64(label) }
            guard length < Self.lineCharacters else { throw .broken(.lineLength, in: label) }
            codes.append(ASCII.Code(octet))
            length += 1
            position = body.index(after: position)
        }
        guard length == 0 else { throw .broken(.boundary, in: label) }
        guard codes.count % 4 < 2 else { throw .broken(.padding, in: label) }
        return codes
    }

    @inlinable static func afterLineEnd<Bytes: Swift.Collection>(
        in text: Bytes,
        at position: Bytes.Index
    ) -> Bytes.Index? where Bytes.Element == Byte {
        guard position != text.endIndex else { return nil }
        let next = text.index(after: position)
        switch text[position].bitPattern {
        case ASCII.Code.lf.underlying: return next

        case ASCII.Code.cr.underlying:
            guard next != text.endIndex, text[next].bitPattern == ASCII.Code.lf.underlying else { return next }
            return text.index(after: next)

        default: return nil
        }
    }

    @usableFromInline static let lineCharacters = 64
}

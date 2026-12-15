import ASCII
import Byte
import IETF_RFC_4648

extension IETF.RFC.`7468`.Message {
    static func preEncapsulationBoundary(in text: [UInt8], from start: Array<UInt8>.Index) -> Array<UInt8>.Index? {
        var position = start
        while let found = occurrence(of: Self.dashes, in: text, from: position) {
            let follows = found == start || text[found - 1] != ASCII.Code.hyphen.underlying
            if follows, starts(text, with: Self.begin, at: found + Self.dashes.count) {
                return found + Self.dashes.count + Self.begin.count
            }
            position = found + 1
        }
        return nil
    }

    static func message(
        in text: [UInt8],
        after start: Array<UInt8>.Index
    ) throws(IETF.RFC.`7468`.Error) -> (Self, Array<UInt8>.Index) {
        guard let labelEnd = occurrence(of: Self.dashes, in: text, from: start) else { throw .invalidLabel }
        let label = try IETF.RFC.`7468`.Label(ascii: text[start..<labelEnd].lazy.map(Byte.init(bitPattern:)))
        let bodyStart = labelEnd + Self.dashes.count
        guard
            let bodyEnd = occurrence(of: Self.dashes, in: text, from: bodyStart),
            starts(text, with: Self.end, at: bodyEnd + Self.dashes.count)
        else { throw .unterminated(label) }
        let endLabelStart = bodyEnd + Self.dashes.count + Self.end.count
        guard let endLabelEnd = occurrence(of: Self.dashes, in: text, from: endLabelStart) else {
            throw .unterminated(label)
        }
        let endLabel = try IETF.RFC.`7468`.Label(ascii: text[endLabelStart..<endLabelEnd].lazy.map(Byte.init(bitPattern:)))
        guard endLabel == label else { throw .mismatchedLabel(begin: label, end: endLabel) }
        let contents = try Self.contents(of: text[bodyStart..<bodyEnd], label: label)
        return (Self(label: label, contents: contents), endLabelEnd + Self.dashes.count)
    }

    static func contents(of body: ArraySlice<UInt8>, label: IETF.RFC.`7468`.Label) throws(IETF.RFC.`7468`.Error) -> [UInt8] {
        var codes: [ASCII.Code] = []
        codes.reserveCapacity(body.count)
        for octet in body where !isWhitespace(octet) {
            guard octet < 0x80 else { throw .invalidBase64(label) }
            codes.append(ASCII.Code(octet))
        }
        if codes.last != .equalsSign {
            while !codes.count.isMultiple(of: 4) { codes.append(.equalsSign) }
        }
        guard let decoded = IETF.RFC.`4648`.Base64.decode(codes, strictness: .lenient) else {
            throw .invalidBase64(label)
        }
        return decoded.map(\.bitPattern)
    }

    static func isWhitespace(_ octet: UInt8) -> Bool {
        octet == 0x20 || (0x09...0x0D).contains(octet)
    }

    static func occurrence(of pattern: [ASCII.Code], in text: [UInt8], from start: Array<UInt8>.Index) -> Array<UInt8>.Index? {
        var position = start
        while position + pattern.count <= text.endIndex {
            if starts(text, with: pattern, at: position) { return position }
            position += 1
        }
        return nil
    }

    static func starts(_ text: [UInt8], with pattern: [ASCII.Code], at position: Array<UInt8>.Index) -> Bool {
        guard position + pattern.count <= text.endIndex else { return false }
        return zip(text[position...], pattern).allSatisfy { $0 == $1.underlying }
    }
}

public import ASCII
public import Byte
public import IETF_RFC_4648

extension IETF.RFC.`7468`.Message {
    @inlinable static func preEncapsulationBoundary<Bytes: Swift.Collection>(
        in text: Bytes,
        from start: Bytes.Index
    ) -> (end: Bytes.Index, startsLine: Bool)? where Bytes.Element == Byte {
        var position = start
        var previousIsHyphen = false
        var startsLine = start == text.startIndex
        while position != text.endIndex {
            let octet = text[position].bitPattern
            let isHyphen = octet == ASCII.Code.hyphen.underlying
            if isHyphen, !previousIsHyphen, starts(text, with: Self.dashes, at: position),
                let afterDashes = advance(text, position, by: Self.dashes.count),
                starts(text, with: Self.begin, at: afterDashes),
                let end = advance(text, afterDashes, by: Self.begin.count)
            {
                return (end, startsLine)
            }
            previousIsHyphen = isHyphen
            startsLine = octet == ASCII.Code.lf.underlying || octet == ASCII.Code.cr.underlying
            position = text.index(after: position)
        }
        return nil
    }

    @inlinable static func message<Bytes: Swift.Collection>(
        in text: Bytes,
        after start: Bytes.Index,
        startsLine: Bool,
        strictness: IETF.RFC.`7468`.Strictness
    ) throws(IETF.RFC.`7468`.Error) -> (Self, Bytes.Index) where Bytes.Element == Byte {
        guard let labelEnd = occurrence(of: Self.dashes, in: text, from: start) else { throw .invalidLabel }
        let label = try IETF.RFC.`7468`.Label(ascii: text[start..<labelEnd])
        guard
            let bodyStart = advance(text, labelEnd, by: Self.dashes.count),
            let bodyEnd = occurrence(of: Self.dashes, in: text, from: bodyStart),
            let afterBodyDashes = advance(text, bodyEnd, by: Self.dashes.count),
            starts(text, with: Self.end, at: afterBodyDashes),
            let endLabelStart = advance(text, afterBodyDashes, by: Self.end.count)
        else { throw .unterminated(label) }
        guard let endLabelEnd = occurrence(of: Self.dashes, in: text, from: endLabelStart) else {
            throw .unterminated(label)
        }
        let endLabel = try IETF.RFC.`7468`.Label(ascii: text[endLabelStart..<endLabelEnd])
        guard endLabel == label else { throw .mismatchedLabel(begin: label, end: endLabel) }
        guard let next = advance(text, endLabelEnd, by: Self.dashes.count) else { throw .unterminated(label) }
        if strictness == .strict {
            guard startsLine, afterLineEnd(in: text, at: next) != nil else { throw .broken(.boundary, in: label) }
        }
        let contents = try Self.contents(of: text[bodyStart..<bodyEnd], label: label, strictness: strictness)
        return (Self(label: label, contents: contents), next)
    }

    @inlinable static func contents<Bytes: Swift.Collection>(
        of body: Bytes,
        label: IETF.RFC.`7468`.Label,
        strictness: IETF.RFC.`7468`.Strictness
    ) throws(IETF.RFC.`7468`.Error) -> [UInt8] where Bytes.Element == Byte {
        let codes =
            switch strictness {
            case .lax: try laxCodes(of: body, label: label)
            case .strict: try strictCodes(of: body, label: label)
            }
        guard let decoded = IETF.RFC.`4648`.Base64.decode(codes, strictness: .lenient) else {
            throw .invalidBase64(label)
        }
        return decoded.map(\.bitPattern)
    }

    @inlinable static func laxCodes<Bytes: Swift.Collection>(
        of body: Bytes,
        label: IETF.RFC.`7468`.Label
    ) throws(IETF.RFC.`7468`.Error) -> [ASCII.Code] where Bytes.Element == Byte {
        var codes: [ASCII.Code] = []
        codes.reserveCapacity(body.count + 3)
        for octet in body where !isWhitespace(octet.bitPattern) {
            guard octet.bitPattern < 0x80 else { throw .invalidBase64(label) }
            codes.append(ASCII.Code(octet.bitPattern))
        }
        if codes.last != .equalsSign {
            while !codes.count.isMultiple(of: 4) { codes.append(.equalsSign) }
        }
        return codes
    }

    @inlinable static func isWhitespace(_ octet: UInt8) -> Bool {
        octet == 0x20 || (0x09...0x0D).contains(octet)
    }

    @inlinable static func advance<Bytes: Swift.Collection>(
        _ text: Bytes,
        _ index: Bytes.Index,
        by distance: Int
    ) -> Bytes.Index? {
        text.index(index, offsetBy: distance, limitedBy: text.endIndex)
    }

    @inlinable static func occurrence<Bytes: Swift.Collection>(
        of pattern: [ASCII.Code],
        in text: Bytes,
        from start: Bytes.Index
    ) -> Bytes.Index? where Bytes.Element == Byte {
        var position = start
        while position != text.endIndex {
            if starts(text, with: pattern, at: position) { return position }
            position = text.index(after: position)
        }
        return nil
    }

    @inlinable static func starts<Bytes: Swift.Collection>(
        _ text: Bytes,
        with pattern: [ASCII.Code],
        at position: Bytes.Index
    ) -> Bool where Bytes.Element == Byte {
        var index = position
        for code in pattern {
            guard index != text.endIndex, text[index].bitPattern == code.underlying else { return false }
            index = text.index(after: index)
        }
        return true
    }
}

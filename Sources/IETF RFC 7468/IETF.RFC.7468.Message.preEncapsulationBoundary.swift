public import ASCII
public import Byte
public import IETF_RFC_4648

extension IETF.RFC.`7468`.Message {
    @inlinable static func preEncapsulationBoundary<Bytes: Swift.Collection>(
        in text: Bytes,
        startsLine: Bool
    ) -> (after: Bytes, startsLine: Bool)? where Bytes.Element == Byte, Bytes.SubSequence == Bytes {
        var rest = text
        while let run = split(atDashes: rest) {
            if let after = suffix(of: run.after, after: Self.begin) {
                return (after, run.before.suffix(1).first.map { isLineEnding($0.bitPattern) } ?? startsLine)
            }
            rest = run.after.drop { $0.bitPattern == ASCII.Code.hyphen.underlying }
        }
        return nil
    }

    @inlinable static func message<Bytes: Swift.Collection>(
        in text: Bytes,
        startsLine: Bool,
        strictness: IETF.RFC.`7468`.Strictness
    ) throws(IETF.RFC.`7468`.Error) -> (Self, Bytes) where Bytes.Element == Byte, Bytes.SubSequence == Bytes {
        guard let begin = split(atDashes: text) else { throw .invalidLabel }
        let label = try IETF.RFC.`7468`.Label(ascii: begin.before)
        guard
            let body = split(atDashes: begin.after),
            let endLabelStart = suffix(of: body.after, after: Self.end),
            let end = split(atDashes: endLabelStart)
        else { throw .unterminated(label) }
        let endLabel = try IETF.RFC.`7468`.Label(ascii: end.before)
        guard endLabel == label else { throw .mismatchedLabel(begin: label, end: endLabel) }
        if strictness == .strict {
            guard startsLine, suffix(ofLineEnding: end.after) != nil else { throw .broken(.boundary, in: label) }
        }
        let contents = try Self.contents(of: body.before, label: label, strictness: strictness)
        return (Self(label: label, contents: contents), end.after)
    }

    @inlinable static func contents<Bytes: Swift.Collection>(
        of body: Bytes,
        label: IETF.RFC.`7468`.Label,
        strictness: IETF.RFC.`7468`.Strictness
    ) throws(IETF.RFC.`7468`.Error) -> [UInt8] where Bytes.Element == Byte, Bytes.SubSequence == Bytes {
        let codes =
            switch strictness {
            case .lax: try laxCodes(of: body, label: label)
            case .strict: try strictCodes(of: body, label: label)
            }
        guard let decoded = IETF.RFC.`4648`.Base64.decode(codes, strictness: .lenient) else {
            throw .invalidBase64(label)
        }
        return decoded.map({ $0.bitPattern })
    }

    @inlinable static func laxCodes<Bytes: Swift.Collection>(
        of body: Bytes,
        label: IETF.RFC.`7468`.Label
    ) throws(IETF.RFC.`7468`.Error) -> [ASCII.Code] where Bytes.Element == Byte {
        var codes: [ASCII.Code] = []
        codes.reserveCapacity(body.count)
        for octet in body where !isWhitespace(octet.bitPattern) {
            guard octet.bitPattern < 0x80 else { throw .invalidBase64(label) }
            codes.append(ASCII.Code(octet.bitPattern))
        }
        if codes.last != .equalsSign {
            while !codes.count.isMultiple(of: 4) { codes.append(.equalsSign) }
        }
        return codes
    }

    @inlinable static func isLineEnding(_ octet: UInt8) -> Bool {
        octet == ASCII.Code.lf.underlying || octet == ASCII.Code.cr.underlying
    }

    @inlinable static func isWhitespace(_ octet: UInt8) -> Bool {
        octet == 0x20 || (0x09...0x0D).contains(octet)
    }

    @inlinable static func split<Bytes: Swift.Collection>(
        atDashes text: Bytes
    ) -> (before: Bytes, after: Bytes)? where Bytes.Element == Byte, Bytes.SubSequence == Bytes {
        let last = Self.dashes.dropFirst().count
        var before = text
        var hyphens = 0
        var count = 0
        for byte in text {
            if byte.bitPattern == ASCII.Code.hyphen.underlying {
                if hyphens == 0 { before = text.prefix(count) }
                count += 1
                guard hyphens < last else { return (before, text.dropFirst(count)) }
                hyphens += 1
            } else {
                hyphens = 0
                count += 1
            }
        }
        return nil
    }

    @inlinable static func suffix<Bytes: Swift.Collection>(
        of text: Bytes,
        after pattern: [ASCII.Code]
    ) -> Bytes? where Bytes.Element == Byte, Bytes.SubSequence == Bytes {
        var rest = text
        for code in pattern {
            guard rest.first?.bitPattern == code.underlying else { return nil }
            rest = rest.dropFirst()
        }
        return rest
    }
}

import ASCII
import Byte
import IETF_RFC_7468

/// Reads PEM text laxly and strictly, as bytes and as a string. What one reader accepts the others agree on: strict
/// text reads the same laxly, and the text written from the messages reads again as the same messages.
@c(LLVMFuzzerTestOneInput)
public func fuzz(_ data: UnsafePointer<UInt8>?, _ size: Int) -> CInt {
    var bytes: [Byte] = []
    bytes.reserveCapacity(size)
    for index in 0..<size {
        // SAFETY: libFuzzer gives `size` bytes at `data`, alive for this call.
        if let byte = unsafe data?[index] { bytes.append(Byte(bitPattern: byte)) }
    }

    let lax = read(bytes, .lax)
    let strict = read(bytes, .strict)
    if let strict {
        precondition(lax == strict, "text read strictly reads otherwise laxly")
    }

    _ = Result { () throws(IETF.RFC.`7468`.Error) in try IETF.RFC.`7468`.Message(ascii: bytes) }

    if bytes.allSatisfy({ $0.bitPattern < 0x80 }) {
        let text = String(decoding: bytes.map(\.bitPattern), as: UTF8.self)
        let fromText = try? [IETF.RFC.`7468`.Message](ascii: text)
        precondition(fromText == lax, "a string reads otherwise than its bytes")
    }

    guard let lax else { return 0 }
    var codes: [ASCII.Code] = []
    for message in lax {
        IETF.RFC.`7468`.Message.serialize(message, into: &codes)
    }
    let written = codes.map { Byte(bitPattern: $0.underlying) }
    precondition(read(written, .lax) == lax, "the written text reads otherwise")
    if lax.allSatisfy({ !$0.contents.isEmpty }) {
        precondition(read(written, .strict) == lax, "the written text is not strict")
    }
    return 0
}

private func read(
    _ bytes: [Byte],
    _ strictness: IETF.RFC.`7468`.Strictness
) -> [IETF.RFC.`7468`.Message]? {
    do throws(IETF.RFC.`7468`.Error) {
        return try [IETF.RFC.`7468`.Message](ascii: bytes, strictness: strictness)
    } catch {
        return nil
    }
}

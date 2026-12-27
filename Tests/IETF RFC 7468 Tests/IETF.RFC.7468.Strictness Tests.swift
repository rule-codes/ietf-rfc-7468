import Byte
import IETF_RFC_7468
import Testing

@Suite struct `IETF.RFC.7468.Strictness Tests` {
    struct Refusal: Sendable {
        let text: String
        let rule: IETF.RFC.`7468`.Error.Rule
    }

    static func text(body: String) -> String {
        "-----BEGIN CMS-----\n" + body + "-----END CMS-----\n"
    }

    static let line = String(repeating: "A", count: 64)

    static let refusals: [Refusal] = [
        Refusal(text: text(body: "AAEC\nAAEC\n"), rule: .lineLength),
        Refusal(text: text(body: line + "AAEC\n"), rule: .lineLength),
        Refusal(text: text(body: String(line.dropLast(4)) + "\n" + line + "\n"), rule: .lineLength),
        Refusal(text: text(body: "AAEC\n AAEC\n"), rule: .lineLength),
        Refusal(text: text(body: "AA EC\n"), rule: .whitespace),
        Refusal(text: text(body: "AAEC \n"), rule: .whitespace),
        Refusal(text: text(body: "\tAAEC\n"), rule: .whitespace),
        Refusal(text: text(body: "AA\u{0B}EC\n"), rule: .whitespace),
        Refusal(text: text(body: "AA\u{0C}EC\n"), rule: .whitespace),
        Refusal(text: text(body: "\nAAEC\n"), rule: .whitespace),
        Refusal(text: text(body: "AAEC\n\n"), rule: .whitespace),
        Refusal(text: text(body: line + "\n\nAAEC\n"), rule: .whitespace),
        Refusal(text: text(body: "\n"), rule: .whitespace),
        Refusal(text: text(body: "AAE\n"), rule: .padding),
        Refusal(text: text(body: "AA\n"), rule: .padding),
        Refusal(text: text(body: ""), rule: .emptyBody),
        Refusal(text: text(body: "AAEC"), rule: .boundary),
        Refusal(text: "-----BEGIN CMS-----AAEC\n-----END CMS-----\n", rule: .boundary),
        Refusal(text: "-----BEGIN CMS----- \nAAEC\n-----END CMS-----\n", rule: .boundary),
        Refusal(text: " -----BEGIN CMS-----\nAAEC\n-----END CMS-----\n", rule: .boundary),
        Refusal(text: "-----BEGIN CMS-----\nAAEC\n-----END CMS-----", rule: .boundary),
        Refusal(text: "-----BEGIN CMS-----\nAAEC\n-----END CMS----- \n", rule: .boundary),
    ]

    @Test(arguments: IETF.RFC.`7468`.Message.Test.examples, ["\n", "\r", "\r\n"])
    func `Each example of the RFC is read strictly with each line end`(
        example: IETF.RFC.`7468`.Message.Test.Example,
        lineEnd: String
    ) throws(IETF.RFC.`7468`.Error) {
        let lines = (example.text + "\n").split(separator: "\n", omittingEmptySubsequences: false)
        let message = try IETF.RFC.`7468`.Message(ascii: lines.joined(separator: lineEnd), strictness: .strict)
        #expect(message == (try IETF.RFC.`7468`.Message(ascii: example.text)))
        #expect(message.label == example.label)
        #expect(message.contents.count == example.count)
    }

    @Test(arguments: `IETF.RFC.7468.Strictness Tests`.refusals)
    func `Lax reading takes what strict reading refuses with the rule that failed`(
        refusal: Refusal
    ) throws(IETF.RFC.`7468`.Error) {
        #expect(try IETF.RFC.`7468`.Message(ascii: refusal.text).label == .cms)
        #expect(throws: IETF.RFC.`7468`.Error.broken(refusal.rule, in: .cms)) {
            try IETF.RFC.`7468`.Message(ascii: refusal.text, strictness: .strict)
        }
        #expect(throws: IETF.RFC.`7468`.Error.broken(refusal.rule, in: .cms)) {
            try [IETF.RFC.`7468`.Message](ascii: refusal.text, strictness: .strict)
        }
    }

    @Test
    func `A last line of 65 characters is refused for its length`() {
        #expect(throws: IETF.RFC.`7468`.Error.broken(.lineLength, in: .cms)) {
            try IETF.RFC.`7468`.Message(ascii: Self.text(body: Self.line + "A\n"), strictness: .strict)
        }
    }

    @Test
    func `Reading is lax where no strictness is given`() throws(IETF.RFC.`7468`.Error) {
        let text = Self.text(body: "AA E\n")
        let octets = text.utf8.map(Byte.init(bitPattern:))
        let expected = IETF.RFC.`7468`.Message(label: .cms, contents: [0x00, 0x01])
        #expect(try IETF.RFC.`7468`.Message(ascii: text) == expected)
        #expect(try IETF.RFC.`7468`.Message(ascii: octets) == expected)
        #expect(try IETF.RFC.`7468`.Message(ascii: octets, strictness: .lax) == expected)
        #expect(try [IETF.RFC.`7468`.Message](ascii: text) == [expected])
        #expect(try [IETF.RFC.`7468`.Message](ascii: octets) == [expected])
    }

    @Test
    func `Several messages with text between are read strictly in order`() throws(IETF.RFC.`7468`.Error) {
        let examples = IETF.RFC.`7468`.Message.Test.examples
        let text = examples.map { "Explanatory text\r\n" + $0.text }.joined(separator: "\r\n\r\n") + "\n"
        let octets = text.utf8.map(Byte.init(bitPattern:))
        let messages = try [IETF.RFC.`7468`.Message](ascii: octets, strictness: .strict)
        #expect(messages.map(\.label) == examples.map(\.label))
        #expect(messages == (try [IETF.RFC.`7468`.Message](ascii: text)))
    }

    @Test(arguments: 1...200)
    func `What is written is read strictly`(count: Int) throws(IETF.RFC.`7468`.Error) {
        let contents = (0..<count).map { UInt8(truncatingIfNeeded: $0 &* 37) }
        let message = IETF.RFC.`7468`.Message(label: .privateKey, contents: contents)
        let text = IETF.RFC.`7468`.Message.Test.text(of: message)
        #expect(try IETF.RFC.`7468`.Message(ascii: text, strictness: .strict) == message)
        #expect(try [IETF.RFC.`7468`.Message](ascii: text + text, strictness: .strict) == [message, message])
    }

    @Test
    func `An empty body is an empty message when read laxly and refused when read strictly`() throws(IETF.RFC.`7468`.Error) {
        let message = IETF.RFC.`7468`.Message(label: .cms, contents: [])
        let text = IETF.RFC.`7468`.Message.Test.text(of: message)
        #expect(try IETF.RFC.`7468`.Message(ascii: text) == message)
        #expect(throws: IETF.RFC.`7468`.Error.broken(.emptyBody, in: .cms)) {
            try IETF.RFC.`7468`.Message(ascii: text, strictness: .strict)
        }
    }

    @Test(arguments: ["AA*C\n", "AAE=C===\n", "A\n", "AAAAA\n", "AAÉC\n", "A===\n", "====\n"])
    func `Text that is not base64 is refused as such`(body: String) {
        #expect(throws: IETF.RFC.`7468`.Error.invalidBase64(.cms)) {
            try IETF.RFC.`7468`.Message(ascii: Self.text(body: body), strictness: .strict)
        }
    }

    @Test
    func `Padding that ends a full line before another is refused`() {
        let body = String(Self.line.dropLast(2)) + "==\nAAEC\n"
        #expect(throws: IETF.RFC.`7468`.Error.invalidBase64(.cms)) {
            try IETF.RFC.`7468`.Message(ascii: Self.text(body: body), strictness: .strict)
        }
    }
}

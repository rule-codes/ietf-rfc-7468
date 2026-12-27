import ASCII
import ASCII_Grammar
import Byte
import Testing

@testable import IETF_RFC_7468

extension IETF.RFC.`7468`.Message {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension IETF.RFC.`7468`.Message.Test {
    struct Example: Sendable {
        let text: String
        let label: IETF.RFC.`7468`.Label
        let count: Int
        let prefix: [UInt8]
        let suffix: [UInt8]
    }

    static let examples: [Example] = [
        Example(text: certificate, label: .certificate, count: 560, prefix: [0x30, 0x82, 0x02, 0x2C], suffix: [0x22, 0x9A]),
        Example(text: crl, label: .x509CRL, count: 504, prefix: [0x30, 0x82, 0x01, 0xF4], suffix: [0x0C, 0x11]),
        Example(
            text: certificateRequest,
            label: .certificateRequest,
            count: 348,
            prefix: [0x30, 0x82, 0x01, 0x58],
            suffix: [0xB7, 0xD4]
        ),
        Example(text: pkcs7, label: .pkcs7, count: 230, prefix: [0x30, 0x81, 0xE3, 0x06], suffix: [0x64, 0x7E]),
        Example(text: cms, label: .cms, count: 134, prefix: [0x30, 0x81, 0x83, 0x06], suffix: [0x17, 0x1D]),
        Example(text: privateKey, label: .privateKey, count: 135, prefix: [0x30, 0x81, 0x84, 0x02], suffix: [0xB9, 0x09]),
        Example(
            text: encryptedPrivateKey,
            label: .encryptedPrivateKey,
            count: 208,
            prefix: [0x30, 0x81, 0xCD, 0x30],
            suffix: [0x8C, 0x6F]
        ),
        Example(
            text: attributeCertificate,
            label: .attributeCertificate,
            count: 559,
            prefix: [0x30, 0x82, 0x02, 0x2B],
            suffix: [0xF3, 0xB5]
        ),
        Example(text: publicKey, label: .publicKey, count: 120, prefix: [0x30, 0x76, 0x30, 0x10], suffix: [0x78, 0x29]),
    ]

    static func text(of message: IETF.RFC.`7468`.Message) -> String {
        String(ascii: message)
    }
}

extension IETF.RFC.`7468`.Message.Test.Unit {
    @Test(arguments: IETF.RFC.`7468`.Message.Test.examples)
    func `Each example of the RFC reads as its label and DER octets`(
        example: IETF.RFC.`7468`.Message.Test.Example
    ) throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: example.text)
        #expect(message.label == example.label)
        #expect(message.contents.count == example.count)
        #expect(Array(message.contents.prefix(4)) == example.prefix)
        #expect(Array(message.contents.suffix(2)) == example.suffix)
    }

    @Test(arguments: IETF.RFC.`7468`.Message.Test.examples)
    func `Each example of the RFC is written back as it stands`(
        example: IETF.RFC.`7468`.Message.Test.Example
    ) throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: example.text)
        #expect(IETF.RFC.`7468`.Message.Test.text(of: message) == example.text + "\n")
    }

    @Test
    func `Explanatory text before the certificate of figure 7 is ignored`() throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.explained)
        #expect(message.label == .certificate)
        #expect(message.contents.count == 413)
        #expect(Array(message.contents.prefix(4)) == [0x30, 0x82, 0x01, 0x99])
        #expect(Array(message.contents.suffix(2)) == [0x07, 0x28])
    }

    @Test
    func `A certificate with CR LF line ends reads as with LF`() throws(IETF.RFC.`7468`.Error) {
        let text = IETF.RFC.`7468`.Message.Test.certificate
        let expected = try IETF.RFC.`7468`.Message(ascii: text)
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        #expect(try IETF.RFC.`7468`.Message(ascii: lines.joined(separator: "\r\n") + "\r\n") == expected)
    }

    @Test
    func `A certificate with CR line ends reads as with LF`() throws(IETF.RFC.`7468`.Error) {
        let text = IETF.RFC.`7468`.Message.Test.certificate
        let expected = try IETF.RFC.`7468`.Message(ascii: text)
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        #expect(try IETF.RFC.`7468`.Message(ascii: lines.joined(separator: "\r") + "\r") == expected)
    }

    @Test
    func `Whitespace of the lax grammar inside the base64 is skipped`() throws(IETF.RFC.`7468`.Error) {
        let text = IETF.RFC.`7468`.Message.Test.certificate
        let expected = try IETF.RFC.`7468`.Message(ascii: text)
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        let body = lines.dropFirst().dropLast().map { line in
            String(line.prefix(10)) + " \t" + String(line.dropFirst(10)) + "\u{0B}\u{0C} "
        }
        let lax = "\n  \t" + lines[0] + "\r\n\r\n \n" + body.joined(separator: "\r\n") + "\n" + (lines.last ?? "") + " \n\n"
        #expect(try IETF.RFC.`7468`.Message(ascii: lax) == expected)
    }

    @Test
    func `Lines of other lengths are read`() throws(IETF.RFC.`7468`.Error) {
        let text = IETF.RFC.`7468`.Message.Test.publicKey
        let expected = try IETF.RFC.`7468`.Message(ascii: text)
        let lines = text.split(separator: "\n")
        let body = lines.dropFirst().dropLast().joined()
        #expect(try IETF.RFC.`7468`.Message(ascii: lines[0] + "\n" + body + "\n" + (lines.last ?? "")) == expected)
    }

    @Test
    func `Base64 without its padding is read`() throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: "-----BEGIN CMS-----\nAAE\n-----END CMS-----\n")
        #expect(message.contents == [0x00, 0x01])
    }
}

extension IETF.RFC.`7468`.Message.Test.`Edge Case` {
    @Test
    func `A post-encapsulation boundary with another label is refused`() throws(IETF.RFC.`7468`.Error) {
        let text = "-----BEGIN CERTIFICATE-----\nAAEC\n-----END PUBLIC KEY-----\n"
        #expect(throws: IETF.RFC.`7468`.Error.mismatchedLabel(begin: .certificate, end: .publicKey)) {
            try IETF.RFC.`7468`.Message(ascii: text)
        }
    }

    @Test
    func `A pre-encapsulation boundary without its post-encapsulation boundary is refused`() {
        #expect(throws: IETF.RFC.`7468`.Error.unterminated(.certificate)) {
            try IETF.RFC.`7468`.Message(ascii: "-----BEGIN CERTIFICATE-----\nAAEC\n")
        }
        #expect(throws: IETF.RFC.`7468`.Error.unterminated(.certificate)) {
            try IETF.RFC.`7468`.Message(ascii: "-----BEGIN CERTIFICATE-----\nAAEC\n-----END CERTIFICATE---")
        }
    }

    @Test(arguments: ["", "-----END CERTIFICATE", "-----END ", "-----END", "-----"])
    func `Text that ends before its post-encapsulation boundary does is refused`(end: String) {
        #expect(throws: IETF.RFC.`7468`.Error.unterminated(.certificate)) {
            try IETF.RFC.`7468`.Message(ascii: "-----BEGIN CERTIFICATE-----\nAAEC\n" + end)
        }
    }

    @Test(arguments: ["", "CERTIFICATE", "CERTIFICATE----", "CERTIFICATE\nAAEC\n"])
    func `A pre-encapsulation boundary that never closes has no label`(rest: String) {
        #expect(throws: IETF.RFC.`7468`.Error.invalidLabel) {
            try IETF.RFC.`7468`.Message(ascii: "-----BEGIN " + rest)
        }
    }

    @Test
    func `A second pre-encapsulation boundary before the end is refused`() {
        let text = "-----BEGIN CERTIFICATE-----\nAAEC\n-----BEGIN CERTIFICATE-----\nAAEC\n-----END CERTIFICATE-----\n"
        #expect(throws: IETF.RFC.`7468`.Error.unterminated(.certificate)) { try IETF.RFC.`7468`.Message(ascii: text) }
    }

    @Test
    func `A boundary with a label outside the grammar is refused`() {
        #expect(throws: IETF.RFC.`7468`.Error.invalidLabel) {
            try IETF.RFC.`7468`.Message(ascii: "-----BEGIN CERT  IFICATE-----\nAAEC\n-----END CERT  IFICATE-----\n")
        }
    }

    @Test(arguments: ["AA*C", "AAE=C===", "A", "AAÉC"])
    func `Contents that are not base64 are refused`(body: String) {
        #expect(throws: IETF.RFC.`7468`.Error.invalidBase64(.cms)) {
            try IETF.RFC.`7468`.Message(ascii: "-----BEGIN CMS-----\n" + body + "\n-----END CMS-----\n")
        }
    }

    @Test
    func `Text without a message holds no message`() throws(IETF.RFC.`7468`.Error) {
        #expect(try [IETF.RFC.`7468`.Message](ascii: "").isEmpty)
        #expect(try [IETF.RFC.`7468`.Message](ascii: "Subject: CN=Atlantis\n-----END CERTIFICATE-----\n").isEmpty)
        #expect(throws: IETF.RFC.`7468`.Error.noMessage) { try IETF.RFC.`7468`.Message(ascii: "no message\n") }
    }

    @Test
    func `One message is not read from text that holds two`() {
        let text = IETF.RFC.`7468`.Message.Test.cms + "\n" + IETF.RFC.`7468`.Message.Test.publicKey
        #expect(throws: IETF.RFC.`7468`.Error.severalMessages) { try IETF.RFC.`7468`.Message(ascii: text) }
    }

    @Test(arguments: [0, 1, 2, 3, 47, 48, 49, 96, 97])
    func `Contents of any length are written in lines of 64 characters`(count: Int) throws(IETF.RFC.`7468`.Error) {
        let contents = (0..<count).map { UInt8(truncatingIfNeeded: $0 &* 37) }
        let message = IETF.RFC.`7468`.Message(label: .privateKey, contents: contents)
        let text = IETF.RFC.`7468`.Message.Test.text(of: message)
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        #expect(lines.first == "-----BEGIN PRIVATE KEY-----")
        #expect(lines.dropLast().last == "-----END PRIVATE KEY-----")
        #expect(lines.last?.isEmpty == true)
        let body = lines.dropFirst().dropLast(2)
        #expect(body.dropLast().allSatisfy { $0.count == 64 })
        #expect(body.allSatisfy { (1...64).contains($0.count) })
        #expect(body.count == (count + 47) / 48)
        #expect(try IETF.RFC.`7468`.Message(ascii: text) == message)
    }

    @Test
    func `The X509 CERTIFICATE example of appendix A keeps its own label`() throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.x509Certificate)
        #expect(message.label == (try IETF.RFC.`7468`.Label("X509 CERTIFICATE")))
        #expect(message.label != .certificate)
        #expect(message.contents.count == 288)
    }

    @Test
    func `The X.509 CERTIFICATE example of appendix A keeps its own label`() throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.dottedCertificate)
        let standard = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.x509Certificate)
        #expect(message.label == (try IETF.RFC.`7468`.Label("X.509 CERTIFICATE")))
        #expect(message.label != .certificate)
        #expect(message.contents == standard.contents)
    }

    @Test
    func `The NEW CERTIFICATE REQUEST example of appendix A keeps its own label`() throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.newCertificateRequest)
        let standard = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.certificateRequest)
        #expect(message.label == (try IETF.RFC.`7468`.Label("NEW CERTIFICATE REQUEST")))
        #expect(message.label != .certificateRequest)
        #expect(message.contents == standard.contents)
    }

    @Test
    func `The CERTIFICATE CHAIN example of appendix A keeps its own label`() throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.certificateChain)
        let standard = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.pkcs7)
        #expect(message.label == (try IETF.RFC.`7468`.Label("CERTIFICATE CHAIN")))
        #expect(message.label != .certificate)
        #expect(message.label != .pkcs7)
        #expect(message.contents == standard.contents)
    }
}

extension IETF.RFC.`7468`.Message.Test.Integration {
    static let bundle = """
        ##
        ## Bundle of CA Root Certificates
        ##
        ## Certificate data from Mozilla as of: Tue Nov 18 2026
        ##

        GnuTLS certificate authority
        ============================
        \(IETF.RFC.`7468`.Message.Test.certificate)

        Atlantis
        ========
        \(IETF.RFC.`7468`.Message.Test.explained)

        NetLock Arany (Class Gold) Főtanúsítvány
        ========================================
        \(IETF.RFC.`7468`.Message.Test.certificate)

        """

    @Test
    func `A bundle like ca-certificates.crt reads as its certificates in order`() throws(IETF.RFC.`7468`.Error) {
        let messages = try [IETF.RFC.`7468`.Message](ascii: Self.bundle)
        let first = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.certificate)
        let second = try IETF.RFC.`7468`.Message(ascii: IETF.RFC.`7468`.Message.Test.explained)
        #expect(messages == [first, second, first])
    }

    @Test
    func `A bundle read from octets reads as from text`() throws(IETF.RFC.`7468`.Error) {
        let octets = Self.bundle.utf8.map(Byte.init(bitPattern:))
        #expect(try [IETF.RFC.`7468`.Message](ascii: octets) == (try [IETF.RFC.`7468`.Message](ascii: Self.bundle)))
    }

    @Test
    func `Several messages of the RFC with text between read in order`() throws(IETF.RFC.`7468`.Error) {
        let examples = IETF.RFC.`7468`.Message.Test.examples
        let text = examples.map { "Explanatory text\r\n" + $0.text }.joined(separator: "\r\n\r\n")
        let messages = try [IETF.RFC.`7468`.Message](ascii: text)
        #expect(messages.map(\.label) == examples.map(\.label))
        #expect(messages.map(\.contents.count) == examples.map(\.count))
    }

    @Test
    func `A bundle cut inside its last certificate is refused`() {
        let bundle = Self.bundle
        let cut = String(bundle.utf8.prefix(bundle.utf8.count - 40)) ?? ""
        #expect(throws: IETF.RFC.`7468`.Error.unterminated(.certificate)) { try [IETF.RFC.`7468`.Message](ascii: cut) }
    }

    @Test
    func `Two messages with no line end between them read as two`() throws(IETF.RFC.`7468`.Error) {
        let text = IETF.RFC.`7468`.Message.Test.cms + IETF.RFC.`7468`.Message.Test.publicKey
        let messages = try [IETF.RFC.`7468`.Message](ascii: text)
        #expect(messages.map(\.label) == [.cms, .publicKey])
    }

    @Test
    func `A message after a byte order mark is read`() throws(IETF.RFC.`7468`.Error) {
        let message = try IETF.RFC.`7468`.Message(ascii: "\u{FEFF}" + IETF.RFC.`7468`.Message.Test.cms)
        #expect(message.label == .cms)
    }

    @Test(arguments: [6, 7, 10, 15])
    func `A boundary of more than five hyphens is no boundary`(count: Int) throws(IETF.RFC.`7468`.Error) {
        let text = String(repeating: "-", count: count) + "BEGIN CMS-----\nAAEC\n-----END CMS-----\n"
        #expect(try [IETF.RFC.`7468`.Message](ascii: text).isEmpty)
    }

    @Test
    func `Messages written one after another read back`() throws(IETF.RFC.`7468`.Error) {
        let messages = try IETF.RFC.`7468`.Message.Test.examples.map { example throws(IETF.RFC.`7468`.Error) in
            try IETF.RFC.`7468`.Message(ascii: example.text)
        }
        let text = messages.map(IETF.RFC.`7468`.Message.Test.text(of:)).joined()
        #expect(try [IETF.RFC.`7468`.Message](ascii: text) == messages)
    }
}

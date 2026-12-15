import Testing

@testable import IETF_RFC_7468

extension IETF.RFC.`7468`.Label {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension IETF.RFC.`7468`.Label.Test.Unit {
    @Test
    func `The labels of sections 5 to 13 read as their text`() {
        #expect(IETF.RFC.`7468`.Label.certificate.description == "CERTIFICATE")
        #expect(IETF.RFC.`7468`.Label.x509CRL.description == "X509 CRL")
        #expect(IETF.RFC.`7468`.Label.certificateRequest.description == "CERTIFICATE REQUEST")
        #expect(IETF.RFC.`7468`.Label.pkcs7.description == "PKCS7")
        #expect(IETF.RFC.`7468`.Label.cms.description == "CMS")
        #expect(IETF.RFC.`7468`.Label.privateKey.description == "PRIVATE KEY")
        #expect(IETF.RFC.`7468`.Label.encryptedPrivateKey.description == "ENCRYPTED PRIVATE KEY")
        #expect(IETF.RFC.`7468`.Label.attributeCertificate.description == "ATTRIBUTE CERTIFICATE")
        #expect(IETF.RFC.`7468`.Label.publicKey.description == "PUBLIC KEY")
    }

    @Test
    func `A label parsed from its text equals the named label`() throws(IETF.RFC.`7468`.Error) {
        #expect(try IETF.RFC.`7468`.Label("ENCRYPTED PRIVATE KEY") == .encryptedPrivateKey)
        #expect(try IETF.RFC.`7468`.Label("X509 CRL") == .x509CRL)
    }

    @Test(arguments: ["", "A", "X.509 CERTIFICATE", "A-B", "A B-C", "lower case", "!~"])
    func `A label of the section 3 grammar is accepted`(text: String) throws(IETF.RFC.`7468`.Error) {
        #expect(try IETF.RFC.`7468`.Label(text).description == text)
    }
}

extension IETF.RFC.`7468`.Label.Test.`Edge Case` {
    @Test(arguments: ["-A", "A-", " A", "A ", "A--B", "A  B", "A -B", "A\tB", "A\nB", "CAFÉ", "\u{7F}"])
    func `A label outside the section 3 grammar is refused`(text: String) {
        #expect(throws: IETF.RFC.`7468`.Error.invalidLabel) { try IETF.RFC.`7468`.Label(text) }
    }

    @Test
    func `X509 CERTIFICATE is not CERTIFICATE`() throws(IETF.RFC.`7468`.Error) {
        #expect(try IETF.RFC.`7468`.Label("X509 CERTIFICATE") != .certificate)
    }
}

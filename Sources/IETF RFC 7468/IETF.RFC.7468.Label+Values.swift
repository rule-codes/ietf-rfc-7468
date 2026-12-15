import ASCII

extension IETF.RFC.`7468`.Label {
    public static let certificate = Self(text: "CERTIFICATE")

    public static let x509CRL = Self(text: "X509 CRL")

    public static let certificateRequest = Self(text: "CERTIFICATE REQUEST")

    public static let pkcs7 = Self(text: "PKCS7")

    public static let cms = Self(text: "CMS")

    public static let privateKey = Self(text: "PRIVATE KEY")

    public static let encryptedPrivateKey = Self(text: "ENCRYPTED PRIVATE KEY")

    public static let attributeCertificate = Self(text: "ATTRIBUTE CERTIFICATE")

    public static let publicKey = Self(text: "PUBLIC KEY")

    init(text: String) {
        self.init(characters: text.utf8.map(ASCII.Code.init))
    }
}

import ASCII

extension IETF.RFC.`7468`.Label {
    public static let certificate = Self(characters: [.C, .E, .R, .T, .I, .F, .I, .C, .A, .T, .E])

    public static let x509CRL = Self(characters: [.X, .`5`, .`0`, .`9`, .space, .C, .R, .L])

    public static let certificateRequest = Self(characters: [.C, .E, .R, .T, .I, .F, .I, .C, .A, .T, .E, .space, .R, .E, .Q, .U, .E, .S, .T])

    public static let pkcs7 = Self(characters: [.P, .K, .C, .S, .`7`])

    public static let cms = Self(characters: [.C, .M, .S])

    public static let privateKey = Self(characters: [.P, .R, .I, .V, .A, .T, .E, .space, .K, .E, .Y])

    public static let encryptedPrivateKey = Self(characters: [.E, .N, .C, .R, .Y, .P, .T, .E, .D, .space, .P, .R, .I, .V, .A, .T, .E, .space, .K, .E, .Y])

    public static let attributeCertificate = Self(characters: [.A, .T, .T, .R, .I, .B, .U, .T, .E, .space, .C, .E, .R, .T, .I, .F, .I, .C, .A, .T, .E])

    public static let publicKey = Self(characters: [.P, .U, .B, .L, .I, .C, .space, .K, .E, .Y])
}

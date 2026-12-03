// swiftlint:disable file_length type_body_length line_length
import XCTest
@testable import PaystackCore

final class PSK2CipherTests: XCTestCase {

    static let publicKey = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA7+MoqXzyeSCJBGoFbrbavN4/C9bjGp0fcWC5j6jT/zlQPLoh5btnsuUsxrKefDaC+87n+9L4tOndJdd+lFRTOySIgvjJyByc4eCVN9kqbFs0BAVvoy5beUh++eVXa0kCia3X1UFGMdR9UcGZ8MEQjJ8MLSNwKvckYuAUDVQVOa06sgE2lsCCCBii4DG4cJmO+U9Er1qQdD66SrCLNaOozw2I5504ZJXzvTcM6vZ9Jr359T2wB/VOwE1AFGC4V/C0TZ0shhFV52HUhCZPhg9FP5FDddG2N24LYSqv2XaJnPv5WpFPRvUZhcb/xZFrPjj5TLjjJb3jPKVhMBJCw0dk9QIDAQAB"

    static let privateKey = "MIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQDv4yipfPJ5IIkEagVuttq83j8L1uManR9xYLmPqNP/OVA8uiHlu2ey5SzGsp58NoL7zuf70vi06d0l136UVFM7JIiC+MnIHJzh4JU32SpsWzQEBW+jLlt5SH755VdrSQKJrdfVQUYx1H1RwZnwwRCMnwwtI3Aq9yRi4BQNVBU5rTqyATaWwIIIGKLgMbhwmY75T0SvWpB0PrpKsIs1o6jPDYjnnThklfO9Nwzq9n0mvfn1PbAH9U7ATUAUYLhX8LRNnSyGEVXnYdSEJk+GD0U/kUN10bY3bgthKq/Zdomc+/lakU9G9RmFxv/FkWs+OPlMuOMlveM8pWEwEkLDR2T1AgMBAAECggEAKn6hkeCl7Woji4oiezneJs3x+i1vXqQN0V5SkM3V/CTRf2hzn8gidxDc7TfwFk3rxyKger4lO5sgB1eUvz7u3Y+7tQPQbugOrH7FwDZyqu4/GSVDYPNR1frPL4J+iW1OC0il7suY3TPonUZ/+COjRF3aYNahxKKyKefK9Y97ERO0gEAlxGOzx0SwNc94YOMlEauK6caxN/M75qNapqrZiV2xjdaqdFldfsY6yhN/ASHrO2pDvJgutDzQcb8zxcaWrfhmsdOChVLZHLMx7LcRyfxFVg8q87aiyQqJ71Z4KaTxolF9HTbIQlQ9eLvEFuCE7GaKuyOyx0qaz9TZje4MsQKBgQD6FGUpjvlNIUTUjAhxDeN65s51aI2d0NLQgVWGK/wcOm1Apdr+nW7CNoCrG3Zd1L6/MrOH1QPb1onKaOjg+1CS1/148zXacEy2tge1z64O40y4OJiu7TUZfJcaAO/fWz6rFPUPN5A+HvS1WWVpLuf5rZ9t8nypU/GJaqB5VYrz+QKBgQD1kP5BFKrmjjHJk6nz52ySmr4Cl9AzT38wYqXX0mUYH/5ohxT3G1B5574TkTNLktmzrgKmnrUtWvYg7UPKJ2ApeUKtExyoOJ17C93Hb9xuxsW2BYtM11MCU/LQDUjxzzoNeDQVT1rbiBAuVIzWZVh6aenWAr6N6YKLuBbOq6y/3QKBgQDCjCtG8VswjbkmQOowSUW2zue+nt/M7i+S1YrbHky7CRkFOgHsIj2QCSZ/9pVW2bKqu56/BRBDbds0A/lnTRuZoT4nYc17afHEEkhdQHuASYPdrOna695rPWmvaRsy/6D5JwyeEfO84AgvLKSf90WwD0oAFqy0bgFxjenZeprmwQKBgQCVIFs3PIzYfGvBxVnFU7n8gdp4CqeWMWXFBXM/UHayIuPFqJrTwZOqpFAq49epwmFQm5DijKjsBTxJHK05O5ZLOWeDYYLaqZ8BFWC2d7j+0NlKQ62nmW/Ajyh6rkapCjZv7Zp7gnhjrwpciF4K6PrFREKMA5ii57aukLnRAjJjRQKBgCDlCdvJp6hM+ILwRbLWYUzLU+sHL8WcO5clZKX6WLqcLP+9K4otK7vqA4cW6alAJB804byYY44zSsoUeW0U8D4X6mg91cRpLXF5PvOOwg13tsV/bC1Gk1XBPwHkZVnq3+fTlosXKs6Q6Ba1B1u75lgRDB6Romz3ciZIAU1q5mBC"

    static let publicKey1024 = "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDDYcCnc4Ke3xUDushax4gkaCaiBbhYt+WaFJumrrI8hTjeWAcC/IEeTgYZSH09wSjPoFVyHBhrgfyOmEJL5rEQQXkGuAsCq3klredJTx0tOtVAx4lGfyaCe/JtKLVQpQU9i+OnPRBQUBYWYJrYG5ek/zcWvmiht7uFWUdcEm+7kQIDAQAB"

    static let opensslCiphertext = "0haZ6gkCkdybaxckTIQf/ezn4Va7JOv7AbwubZB1OcyH+pfHKUAeJ0p33rpMVvZylQGUVTxU1A9GYvNoaEV12ZRzB5eK6QDb7uEd0pzrMR0w+gVUklTE7CecOPqW++poKKdwvxwO4TzJZVHCYn0WEI2z182By1KZ2PlKO/mJ9iVqCTHbsdvS3dCbNmUGPmuVd+6adCE/q5Xxj57d/MpgBS2ubJAeO1uazfCAS1OOK2shev/QmGtbkzpk2RbNe0XmDNcK51forYgejNQ0aobHL3LDHNE2LeUhnGyB3W/1VkSklY66PCK7Z9nnyLelLRaSNj+6uJr0zyAGg/ptVD6VvA=="
    static let opensslCardPlaintext = "{\"number\":\"4084 0840 8408 4081\",\"cvv\":\"408\",\"expiry_month\":\"12\",\"expiry_year\":\"30\"}"

    static let keyId = "6b9a3588"
    static let encryptionKey = EncryptionKey(keyId: keyId, publicKey: publicKey)

    var serviceUnderTest: PSK2Cipher!

    override func setUpWithError() throws {
        try super.setUpWithError()
        serviceUnderTest = try PSK2Cipher(encryptionKey: Self.encryptionKey)
    }

    func testEncryptedValueHasPSK2PrefixKeyIdAnd344CharacterBase64Ciphertext() throws {
        let result = try serviceUnderTest.encrypt(text: "1234")

        let envelope = try XCTUnwrap(PSK2Envelope(result))
        XCTAssertEqual(envelope.scheme, "PSK2")
        XCTAssertEqual(envelope.keyId, Self.keyId)
        XCTAssertEqual(envelope.ciphertext.count, 344)
        XCTAssertEqual(try XCTUnwrap(Data(base64Encoded: envelope.ciphertext)).count, 256)
        XCTAssertNotNil(result.range(of: "^PSK2\\.[^.]+\\.[A-Za-z0-9+/]+={0,2}$", options: .regularExpression))
    }

    func testEncryptingTheSameTextTwiceGivesDifferentCiphertext() throws {
        let first = try serviceUnderTest.encrypt(text: "1234")
        let second = try serviceUnderTest.encrypt(text: "1234")
        XCTAssertNotEqual(first, second)
    }

    func testPinDecryptsWithRSAOAEPSHA256() throws {
        let result = try serviceUnderTest.encrypt(text: "1234")
        XCTAssertEqual(try decrypt(result, algorithm: .rsaEncryptionOAEPSHA256), "1234")
    }

    func testCiphertextDoesNotDecryptWithRSAOAEPSHA1() throws {
        let result = try serviceUnderTest.encrypt(text: "1234")
        XCTAssertThrowsError(try decrypt(result, algorithm: .rsaEncryptionOAEPSHA1))
    }

    func testCardEncryptsTheSameJSONAsTheLegacyScheme() throws {
        let card = CardCharge(number: "4084 0840 8408 4081", cvv: "408", expiryMonth: "12", expiryYear: "30")
        let expectedJSON = try JSONEncoder.encoder.encode(card)

        let result = try serviceUnderTest.encrypt(model: card)
        let decryptedJSON = try decrypt(result, algorithm: .rsaEncryptionOAEPSHA256)

        XCTAssertEqual(try Self.jsonObject(Data(decryptedJSON.utf8)), try Self.jsonObject(expectedJSON))
    }

    func testDecryptsCiphertextProducedByOpenSSLWithSHA256ForOAEPAndMGF1() throws {
        let value = "PSK2.\(Self.keyId).\(Self.opensslCiphertext)"
        XCTAssertEqual(try decrypt(value, algorithm: .rsaEncryptionOAEPSHA256), Self.opensslCardPlaintext)
    }

    func testPlaintextOf190BytesIsEncrypted() throws {
        let text = String(repeating: "a", count: 190)
        XCTAssertEqual(try decrypt(try serviceUnderTest.encrypt(text: text), algorithm: .rsaEncryptionOAEPSHA256), text)
    }

    func testPlaintextOver190BytesThrowsPlaintextTooLong() {
        XCTAssertThrowsError(try serviceUnderTest.encrypt(text: String(repeating: "a", count: 191))) { error in
            XCTAssertEqual(error as? PSK2EncryptionError, .plaintextTooLong)
        }
    }

    func testKeyInTheSameFormatAsPublicEncryptionKeyIsAccepted() throws {
        XCTAssertNoThrow(try Cryptography().createKey(from: Self.publicKey, isPublic: true))
        XCTAssertNoThrow(try PSK2Cipher(encryptionKey: EncryptionKey(keyId: Self.keyId, publicKey: Self.publicKey)))
    }

    func testKeyWithLineBreaksIsAcceptedLikeTheLegacyScheme() throws {
        var wrapped = ""
        for (index, character) in Self.publicKey.enumerated() {
            if index > 0 && index % 64 == 0 { wrapped.append("\n") }
            wrapped.append(character)
        }
        let cipher = try PSK2Cipher(encryptionKey: EncryptionKey(keyId: Self.keyId, publicKey: wrapped))
        XCTAssertEqual(try decrypt(try cipher.encrypt(text: "1234"), algorithm: .rsaEncryptionOAEPSHA256), "1234")
    }

    func testKeyThatIsNotBase64ThrowsInvalidPublicKey() {
        assertInitThrows(publicKey: "ABC", .invalidPublicKey)
    }

    func testBase64ThatIsNotAKeyThrowsInvalidPublicKey() {
        assertInitThrows(publicKey: "SGVsbG8gV29ybGQgMTIz", .invalidPublicKey)
    }

    func testEmptyKeyThrowsInvalidPublicKey() {
        assertInitThrows(publicKey: "", .invalidPublicKey)
    }

    func testPrivateKeyThrowsInvalidPublicKey() {
        assertInitThrows(publicKey: Self.privateKey, .invalidPublicKey)
    }

    func test1024BitKeyThrowsKeyTooSmall() {
        assertInitThrows(publicKey: Self.publicKey1024, .keyTooSmall)
    }

    func testEmptyKeyIdThrowsInvalidKeyId() {
        assertInitThrows(keyId: "", .invalidKeyId)
    }

    func testKeyIdContainingDotThrowsInvalidKeyId() {
        assertInitThrows(keyId: "6b9a.3588", .invalidKeyId)
    }

    func testLongKeyIdIsAcceptedAndSentUnchanged() throws {
        let keyId = String(repeating: "a", count: 512)
        try assertKeyIdIsSentUnchanged(keyId)
    }

    func testKeyIdWithSymbolsIsAcceptedAndSentUnchanged() throws {
        try assertKeyIdIsSentUnchanged("Key_ID-1/2+3:4=5")
    }

}

extension PSK2CipherTests {

    static func jsonObject(_ data: Data) throws -> NSDictionary {
        try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? NSDictionary)
    }

    struct PSK2Envelope {
        let scheme: String
        let keyId: String
        let ciphertext: String

        init?(_ value: String) {
            guard let first = value.firstIndex(of: "."),
                  let last = value.lastIndex(of: "."),
                  first < last else {
                return nil
            }
            scheme = String(value[..<first])
            keyId = String(value[value.index(after: first)..<last])
            ciphertext = String(value[value.index(after: last)...])
        }
    }

    func decrypt(_ value: String, algorithm: SecKeyAlgorithm) throws -> String {
        try Self.decrypt(value, algorithm: algorithm)
    }

    static func decrypt(_ value: String, algorithm: SecKeyAlgorithm) throws -> String {
        let envelope = try XCTUnwrap(PSK2Envelope(value))
        let data = try XCTUnwrap(Data(base64Encoded: envelope.ciphertext))
        let key = try Cryptography().createKey(from: Self.privateKey, isPublic: false)

        var error: Unmanaged<CFError>?
        guard let decrypted = SecKeyCreateDecryptedData(key, algorithm, data as CFData, &error) as Data?,
              let text = String(data: decrypted, encoding: .utf8) else {
            throw CryptographyError.decryptionFailed
        }
        return text
    }

    func assertInitThrows(keyId: String = PSK2CipherTests.keyId,
                          publicKey: String = PSK2CipherTests.publicKey,
                          _ expected: PSK2EncryptionError,
                          file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertThrowsError(try PSK2Cipher(encryptionKey: EncryptionKey(keyId: keyId, publicKey: publicKey)),
                             file: file, line: line) { error in
            XCTAssertEqual(error as? PSK2EncryptionError, expected, file: file, line: line)
        }
    }

    func assertKeyIdIsSentUnchanged(_ keyId: String, file: StaticString = #filePath, line: UInt = #line) throws {
        let cipher = try PSK2Cipher(encryptionKey: EncryptionKey(keyId: keyId, publicKey: Self.publicKey))
        let result = try cipher.encrypt(text: "1234")
        let envelope = try XCTUnwrap(PSK2Envelope(result), file: file, line: line)
        XCTAssertEqual(envelope.keyId, keyId, file: file, line: line)
        XCTAssertEqual(try decrypt(result, algorithm: .rsaEncryptionOAEPSHA256), "1234", file: file, line: line)
    }
}

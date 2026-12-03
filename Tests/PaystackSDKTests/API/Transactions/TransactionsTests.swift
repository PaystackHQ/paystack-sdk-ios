import XCTest
@testable import PaystackCore

class TransactionsTests: PSTestCase {

    let apiKey = "testsk_Example"

    var serviceUnderTest: Paystack!

    override func setUpWithError() throws {
        try super.setUpWithError()
        serviceUnderTest = try PaystackBuilder.newInstance
            .setKey(apiKey)
            .build()
    }

    func testVerifyAccessCode() async throws {
        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/verify_code/access_code_test")
            .expectMethod(.get)
            .expectHeader("Authorization", "Bearer \(apiKey)")
            .andReturn(json: "VerifyAccessCode")

        _ = try await serviceUnderTest.verifyAccessCode("access_code_test").async()
    }

    func testCheckPendingCharge() async throws {
        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/charge/access_code_test")
            .expectMethod(.get)
            .expectHeader("Authorization", "Bearer \(apiKey)")
            .andReturn(json: "ChargeAuthenticationResponse")

        _ = try await serviceUnderTest.checkPendingCharge(forAccessCode: "access_code_test").async()
    }

    func testVerifyAccessCodeDecodesSupportedBanksFromResponse() async throws {
        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/verify_code/access_code_test")
            .expectMethod(.get)
            .expectHeader("Authorization", "Bearer \(apiKey)")
            .andReturn(json: "VerifyAccessCode")

        let result = try await serviceUnderTest
            .verifyAccessCode("access_code_test").async()

        let supportedBanks = try XCTUnwrap(result.data.supportedBanks)
        XCTAssertEqual(supportedBanks.count, 2)
        XCTAssertEqual(supportedBanks[0].id, 870)
        XCTAssertEqual(supportedBanks[0].code, "00zap")
        XCTAssertEqual(supportedBanks[0].name, "Zap by Paystack")
        XCTAssertEqual(supportedBanks[0].slug, "zap")
        XCTAssertEqual(supportedBanks[1].code, "044")
    }

    func testVerifyAccessCodeDecodesEncryptionKey() async throws {
        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/verify_code/access_code_test")
            .expectMethod(.get)
            .andReturn(json: "VerifyAccessCode")

        let result = try await serviceUnderTest
            .verifyAccessCode("access_code_test").async()

        XCTAssertEqual(result.data.encryption.keyId, "6b9a3588")
        XCTAssertEqual(result.data.encryption.publicKey, PSK2CipherTests.publicKey)
        XCTAssertEqual(result.data.publicEncryptionKey, "test_encryption_key")
    }

    func testVerifyAccessCodeFailsToDecodeWithoutEncryption() async {
        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/verify_code/access_code_test")
            .expectMethod(.get)
            .andReturn(json: "VerifyAccessCodeMissingEncryption")

        do {
            _ = try await serviceUnderTest.verifyAccessCode("access_code_test").async()
            XCTFail("Decoding should fail when `encryption` is missing")
        } catch {
        }
    }

    func testChargeCardSendsPSK2EncryptedCard() async throws {
        let card = CardCharge(number: "4084 0840 8408 4081", cvv: "408", expiryMonth: "12", expiryYear: "30")
        let expectedJSON = try JSONEncoder.encoder.encode(card)
        var sentCard: String?

        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/charge")
            .expectMethod(.post)
            .expectHeader("Authorization", "Bearer \(apiKey)")
            .expectRequest { request in
                let body = request.httpBody.flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [String: Any]
                sentCard = body?["card"] as? String
                return body?["access_code"] as? String == "access_code_test"
            }
            .andReturn(json: "ChargeAuthenticationResponse")

        _ = try await serviceUnderTest.chargeCard(card,
                                                  encryption: PSK2CipherTests.encryptionKey,
                                                  accessCode: "access_code_test").async()

        let value = try XCTUnwrap(sentCard)
        XCTAssertTrue(value.hasPrefix("PSK2.6b9a3588."))
        let decryptedJSON = try PSK2CipherTests.decrypt(value, algorithm: .rsaEncryptionOAEPSHA256)
        XCTAssertEqual(try PSK2CipherTests.jsonObject(Data(decryptedJSON.utf8)),
                       try PSK2CipherTests.jsonObject(expectedJSON))
    }

    func testChargeCardWithInvalidEncryptionKeyThrowsAndSendsNothing() {
        var requestSent = false
        mockServiceExecutor
            .expectRequest { _ in
                requestSent = true
                return true
            }
            .andReturn(json: "ChargeAuthenticationResponse")

        let card = CardCharge(number: "4084084084084081", cvv: "408", expiryMonth: "12", expiryYear: "30")
        let invalidKey = EncryptionKey(keyId: "6b9a3588", publicKey: "test_encryption_key")

        XCTAssertThrowsError(try serviceUnderTest.chargeCard(card, encryption: invalidKey,
                                                             accessCode: "access_code_test")) { error in
            XCTAssertEqual(error as? PSK2EncryptionError, .invalidPublicKey)
        }
        XCTAssertFalse(requestSent)
    }

    func testEachTransactionUsesItsOwnKeyId() async throws {
        var sentCards: [String] = []
        mockServiceExecutor
            .expectRequest { request in
                let body = request.httpBody.flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [String: Any]
                if let card = body?["card"] as? String { sentCards.append(card) }
                return true
            }
            .andReturn(json: "ChargeAuthenticationResponse")

        let card = CardCharge(number: "4084084084084081", cvv: "408", expiryMonth: "12", expiryYear: "30")
        let firstKey = EncryptionKey(keyId: "key-one", publicKey: PSK2CipherTests.publicKey)
        let secondKey = EncryptionKey(keyId: "key-two", publicKey: PSK2CipherTests.publicKey)

        _ = try await serviceUnderTest.chargeCard(card, encryption: firstKey, accessCode: "first").async()
        _ = try await serviceUnderTest.chargeCard(card, encryption: secondKey, accessCode: "second").async()

        XCTAssertEqual(sentCards.count, 2)
        XCTAssertTrue(sentCards[0].hasPrefix("PSK2.key-one."))
        XCTAssertTrue(sentCards[1].hasPrefix("PSK2.key-two."))
    }

}

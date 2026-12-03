import XCTest
@testable import PaystackCore

final class ChargePinTests: PSTestCase {

    let apiKey = "testsk_Example"

    var serviceUnderTest: Paystack!

    override func setUpWithError() throws {
        try super.setUpWithError()
        serviceUnderTest = try PaystackBuilder.newInstance
            .setKey(apiKey)
            .build()
    }

    func testAuthenticateChargeWithPinSendsPSK2EncryptedPinOnly() async throws {
        var body: [String: Any]?

        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/charge/submit_pin")
            .expectMethod(.post)
            .expectHeader("Authorization", "Bearer \(apiKey)")
            .expectRequest { request in
                body = request.httpBody.flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [String: Any]
                return true
            }
            .andReturn(json: "ChargeAuthenticationResponse")

        _ = try await serviceUnderTest.authenticateCharge(withPin: "1234",
                                                          encryption: PSK2CipherTests.encryptionKey,
                                                          accessCode: "access_code_test").async()

        let sentBody = try XCTUnwrap(body)
        XCTAssertEqual(Set(sentBody.keys), ["pin", "access_code"])
        XCTAssertEqual(sentBody["access_code"] as? String, "access_code_test")

        let pin = try XCTUnwrap(sentBody["pin"] as? String)
        XCTAssertTrue(pin.hasPrefix("PSK2.6b9a3588."))
        XCTAssertEqual(try PSK2CipherTests.decrypt(pin, algorithm: .rsaEncryptionOAEPSHA256), "1234")
    }

    func testAuthenticateChargeWithPinAndInvalidKeyIdThrowsAndSendsNothing() {
        var requestSent = false
        mockServiceExecutor
            .expectRequest { _ in
                requestSent = true
                return true
            }
            .andReturn(json: "ChargeAuthenticationResponse")

        let invalidKey = EncryptionKey(keyId: "6b9a.3588", publicKey: PSK2CipherTests.publicKey)

        XCTAssertThrowsError(try serviceUnderTest.authenticateCharge(withPin: "1234",
                                                                     encryption: invalidKey,
                                                                     accessCode: "access_code_test")) { error in
            XCTAssertEqual(error as? PSK2EncryptionError, .invalidKeyId)
        }
        XCTAssertFalse(requestSent)
    }

}

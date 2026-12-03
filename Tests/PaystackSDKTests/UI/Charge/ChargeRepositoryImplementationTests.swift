import XCTest
import PaystackCore
@testable import PaystackUI

final class ChargeRepositoryImplementationTests: PSTestCase {

    let apiKey = "testsk_Example"
    var serviceUnderTest: ChargeRepositoryImplementation!
    var paystack: Paystack!

    override func setUpWithError() throws {
        try super.setUpWithError()
        paystack = try PaystackBuilder.newInstance.setKey(apiKey).build()
        PaystackContainer.instance.store(paystack)
        serviceUnderTest = ChargeRepositoryImplementation()
    }

    func testVerifyAccessCodeRetrievesAccessCodeAndMapsToModel() async throws {
        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/verify_code/access_code_test")
            .expectMethod(.get)
            .expectHeader("Authorization", "Bearer \(apiKey)")
            .andReturn(json: "VerifyAccessCode")

        let result = try await serviceUnderTest.verifyAccessCode("access_code_test")
        let phoneNumberRegex = "^\\+254(7([0-2]\\d|4\\d|5(7|8|9)|6(8|9)|9[0-9])|(11\\d))\\d{6}$"
        let expectedChannelOptions = PaystackUI.ChannelOptions(
            mobileMoney: [
                .init(key: "MPESA", value: "M-PESA", isNew: true, phoneNumberRegex: phoneNumberRegex),
                .init(key: "MPESA_OFF", value: "M-PESA", isNew: false, phoneNumberRegex: phoneNumberRegex)
            ],
            bankTransfer: ["wema-bank", "titan-paystack", "paystack-mfb"],
            qrCode: ["visa"])
        let expectedMerchantSettings = MerchantChannelSettings(
            bankTransfer: BankTransferMerchantSettings(fulfilLateNotification: true))
        let expectedResult = VerifyAccessCode(email: "test@email.com",
                                              amount: 10000,
                                              currency: "NGN",
                                              accessCode: "Access_Code_Test",
                                              paymentChannels: [.card, .qr, .ussd, .mobileMoney],
                                              domain: .test,
                                              merchantName: "Test Merchant",
                                              publicEncryptionKey: "test_encryption_key",
                                              encryption: EncryptionKey(keyId: "6b9a3588",
                                                                         publicKey: PSK2CipherTests.publicKey),
                                              reference: "203520101",
                                              channelOptions: expectedChannelOptions,
                                              merchantChannelSettings: expectedMerchantSettings,
                                              supportedBanks: [
                                                SupportedBank(id: 870, code: "00zap",
                                                              name: "Zap by Paystack", slug: "zap"),
                                                SupportedBank(id: 871, code: "044",
                                                              name: "Access Bank", slug: "access-bank")
                                              ])

        XCTAssertEqual(result, expectedResult)
    }

    func testVerifyAccessCodeDecodesBankTransferChannelOptionSlugs() async throws {
        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/verify_code/access_code_test")
            .expectMethod(.get)
            .expectHeader("Authorization", "Bearer \(apiKey)")
            .andReturn(json: "VerifyAccessCode")

        let result = try await serviceUnderTest.verifyAccessCode("access_code_test")

        XCTAssertEqual(result.channelOptions?.bankTransfer,
                       ["wema-bank", "titan-paystack", "paystack-mfb"])
    }

    func testVerifyAccessCodeDecodesMerchantBankTransferFulfilLateNotification() async throws {
        mockServiceExecutor
            .expectURL("https://api.paystack.co/transaction/verify_code/access_code_test")
            .expectMethod(.get)
            .expectHeader("Authorization", "Bearer \(apiKey)")
            .andReturn(json: "VerifyAccessCode")

        let result = try await serviceUnderTest.verifyAccessCode("access_code_test")

        XCTAssertEqual(
            result.merchantChannelSettings?.bankTransfer?.fulfilLateNotification,
            true)
    }

}

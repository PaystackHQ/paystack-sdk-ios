import Foundation
import PaystackCore

struct VerifyAccessCode: Equatable {

    var email: String = ""
    var amount: Decimal
    var currency: String
    var accessCode: String
    var paymentChannels: [Channel]
    var domain: Domain
    var merchantName: String
    var publicEncryptionKey: String
    var encryption: EncryptionKey
    var reference: String
    var transactionId: Int?
    var channelOptions: PaystackUI.ChannelOptions?
    var merchantChannelSettings: MerchantChannelSettings?

    var supportedBanks: [SupportedBank]?

    var amountCurrency: AmountCurrency {
        AmountCurrency(amount: amount, currency: currency)
    }
}

extension VerifyAccessCode {

    static func from(_ response: VerifyAccessCodeResponse) -> Self {
        VerifyAccessCode(email: response.data.email,
                         amount: response.data.amount,
                         currency: response.data.currency,
                         accessCode: response.data.accessCode,
                         paymentChannels: response.data.channels.filter { $0 != .unsupportedChannel },
                         domain: response.data.domain,
                         merchantName: response.data.merchantName,
                         publicEncryptionKey: response.data.publicEncryptionKey,
                         encryption: response.data.encryption,
                         reference: response.data.reference,
                         transactionId: response.data.id,
                         channelOptions: PaystackUI.ChannelOptions.from(response.data.channelOptions),
                         merchantChannelSettings: response.data.merchantChannelSettings,
                         supportedBanks: response.data.supportedBanks)
    }

}

extension EncryptionKey {
    static var example: Self {
        .init(keyId: "example_key_id", publicKey: "example_public_key")
    }
}

extension VerifyAccessCode {
    static var example: Self {
        .init(email: "test@email.com",
              amount: 10000,
              currency: "USD",
              accessCode: "test_access",
              paymentChannels: [.card],
              domain: .test,
              merchantName: "Test Merchant",
              publicEncryptionKey: "test_encryption_key",
              encryption: .example,
              reference: "test_reference",
              channelOptions: PaystackUI.ChannelOptions.example)
    }
}

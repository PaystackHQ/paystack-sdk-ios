import Foundation
import PaystackCore

enum ChargeCardState {
    case loading(message: String? = nil)
    case cardDetails(amount: AmountCurrency, encryption: EncryptionKey)
    case testModeCardSelection(amount: AmountCurrency, encryption: EncryptionKey)
    case pin(encryption: EncryptionKey)
    case phoneNumber(displayMessage: String?)
    case otp(displayMessage: String?)
    case address(states: [String], displayMessage: String?)
    case birthday(displayMessage: String?)
    case error(ChargeError)
    case fatalError(error: ChargeError)
    case failed(displayMessage: String?)
    case redirect(urlString: String, transactionId: Int)
}

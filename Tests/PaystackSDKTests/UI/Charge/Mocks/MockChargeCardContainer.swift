import Foundation
@testable import PaystackUI

class MockChargeCardContainer: ChargeCardContainer {

    var cardPaymentRestarted = false
    var inTestMode = false
    var accessCode: String = "Mock_Access_Code"
    var switchedToTestMode = false
    var transactionResponse: ChargeCardTransaction?
    var transactionError: ChargeError?
    private(set) var processTransactionResponseCallCount = 0

    func restartCardPayment() {
        cardPaymentRestarted = true
    }

    func switchToTestModeCardSelection() {
        switchedToTestMode = true
    }

    func processTransactionResponse(_ response: ChargeCardTransaction) {
        processTransactionResponseCallCount += 1
        transactionResponse = response
    }

    func displayTransactionError(_ error: ChargeError) {
        transactionError = error
    }

}

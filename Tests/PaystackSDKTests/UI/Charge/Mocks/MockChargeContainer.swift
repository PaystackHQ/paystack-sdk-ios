import Foundation
@testable import PaystackUI

class MockChargeContainer: ChargeContainer {
    var transactionSuccessful = false
    private(set) var processSuccessfulTransactionCallCount = 0
    var channelSelectionRestarted = false

    var onProcessSuccessfulTransaction: (() -> Void)?

    func processSuccessfulTransaction(details: VerifyAccessCode) {
        transactionSuccessful = true
        processSuccessfulTransactionCallCount += 1
        onProcessSuccessfulTransaction?()
    }

    func restartFromChannelSelection() {
        channelSelectionRestarted = true
    }

}

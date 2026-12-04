import Foundation
@testable import PaystackUI

class MockChargeMobileMoneyRepository: ChargeMobileMoneyRepository {

    var expectedMobileMoneyTransaction: MobileMoneyTransaction?
    var expectedChargeCardTransaction: ChargeCardTransaction?
    var expectedErrorResponse: Error?

    var chargeMobileMoneySubmitted: (phone: String, transactionId: String,
                                     provider: String) = ("", "", "")
    var listenForMobileMoneyResponseTransactionId: Int?
    var pendingChargeAccessCode: String?
    private(set) var checkPendingChargeCallCount = 0

    var holdCheckPendingCharge = false
    private var heldCheckPendingCharge: CheckedContinuation<ChargeCardTransaction, Error>?
    var isHoldingCheckPendingCharge: Bool { heldCheckPendingCharge != nil }

    func resumeHeldCheckPendingCharge(with result: ChargeCardTransaction) {
        heldCheckPendingCharge?.resume(returning: result)
        heldCheckPendingCharge = nil
    }

    func chargeMobileMoney(phone: String, transactionId: String,
                           provider: String) async throws -> MobileMoneyTransaction {
        chargeMobileMoneySubmitted = (phone, transactionId, provider)
        guard let response = expectedMobileMoneyTransaction else {
            throw expectedErrorResponse ?? MockError.stubNotProvided
        }
        return response
    }

    func listenForMobileMoneyResponse(for transactionId: Int) async throws -> ChargeCardTransaction {
        listenForMobileMoneyResponseTransactionId = transactionId
        guard let response = expectedChargeCardTransaction else {
            throw expectedErrorResponse ?? MockError.stubNotProvided
        }
        return response
    }

    func checkPendingCharge(with accessCode: String) async throws -> ChargeCardTransaction {
        checkPendingChargeCallCount += 1
        pendingChargeAccessCode = accessCode
        if holdCheckPendingCharge {
            return try await withCheckedThrowingContinuation { heldCheckPendingCharge = $0 }
        }
        guard let response = expectedChargeCardTransaction else {
            throw expectedErrorResponse ?? MockError.stubNotProvided
        }
        return response
    }
}

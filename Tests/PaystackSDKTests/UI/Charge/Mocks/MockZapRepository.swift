import Foundation
@testable import PaystackCore
@testable import PaystackUI

class MockZapRepository: ZapRepository {

    var expectedMandateResponse: ZapMandateResponse?
    var expectedErrorResponse: Error?

    var expectedListenForZapResponses: [ChargeCardTransaction] = []
    var expectedListenForZapError: Error?

    var initiateZapMandateSubmitted: (supportedBankId: Int,
                                      transactionId: Int,
                                      walletEmail: String) = (0, 0, "")
    private(set) var initiateZapMandateCallCount = 0

    private(set) var listenForZapResponseCallCount = 0
    private(set) var lastListenedChannel: String?

    var expectedCheckPendingTransaction: ChargeCardTransaction?
    var expectedCheckPendingError: Error?
    private(set) var checkPendingChargeCallCount = 0
    private(set) var lastCheckedAccessCode: String?

    var holdListenForZapResponse = false
    private var heldListen: CheckedContinuation<ChargeCardTransaction, Error>?
    var isHoldingListen: Bool { heldListen != nil }

    func resumeHeldListen(with result: ChargeCardTransaction) {
        heldListen?.resume(returning: result)
        heldListen = nil
    }

    func initiateZapMandate(supportedBankId: Int,
                            transactionId: Int,
                            walletEmail: String) async throws -> ZapMandateResponse {
        initiateZapMandateCallCount += 1
        initiateZapMandateSubmitted = (supportedBankId, transactionId, walletEmail)
        guard let response = expectedMandateResponse else {
            throw expectedErrorResponse ?? MockError.stubNotProvided
        }
        return response
    }

    func listenForZapResponse(onChannel channelName: String)
        async throws -> ChargeCardTransaction {
        listenForZapResponseCallCount += 1
        lastListenedChannel = channelName

        if holdListenForZapResponse {
            return try await withCheckedThrowingContinuation { heldListen = $0 }
        }

        if !expectedListenForZapResponses.isEmpty {
            return expectedListenForZapResponses.removeFirst()
        }
        if let error = expectedListenForZapError {
            expectedListenForZapError = nil
            throw error
        }
        throw expectedErrorResponse ?? MockError.stubNotProvided
    }

    func checkPendingCharge(accessCode: String) async throws -> ChargeCardTransaction {
        checkPendingChargeCallCount += 1
        lastCheckedAccessCode = accessCode
        if let expectedCheckPendingError {
            throw expectedCheckPendingError
        }
        guard let response = expectedCheckPendingTransaction else {
            throw MockError.stubNotProvided
        }
        return response
    }
}

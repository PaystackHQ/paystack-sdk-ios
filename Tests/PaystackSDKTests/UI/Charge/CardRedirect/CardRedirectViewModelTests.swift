import XCTest
import PaystackCore
@testable import PaystackUI

final class CardRedirectViewModelTests: PSTestCase {

    var serviceUnderTest: CardRedirectViewModel!
    var mockChargeCardContainer: MockChargeCardContainer!
    var mockRepository: MockChargeCardRepository!
    var expectedTransactionId = 1234

    override func setUpWithError() throws {
        try super.setUpWithError()
        mockChargeCardContainer = MockChargeCardContainer()
        mockRepository = MockChargeCardRepository()
        serviceUnderTest = CardRedirectViewModel(transactionId: expectedTransactionId,
                                                 chargeCardContainer: mockChargeCardContainer,
                                                 repository: mockRepository)
    }

    func testAwaiting3DSResponseDisplaysWebviewAndSendsResultToContainerWhenReceived() async throws {
        mockRepository.expectedChargeCardTransaction = .example
        await serviceUnderTest.initiateAndAwaitBankAuthentication()

        XCTAssertTrue(serviceUnderTest.displayWebview)
        XCTAssertEqual(mockRepository.redirectTranactionId, expectedTransactionId)
        XCTAssertEqual(mockChargeCardContainer.transactionResponse, .example)
    }

    func testAwaiting3DSResponseWithErrorSendsErrorToContainerWhenReceived() async throws {
        let expectedErrorMessage = "Error Message"
        let expectedError: PaystackError = .response(code: 400, message: expectedErrorMessage)
        mockRepository.expectedErrorResponse = expectedError

        await serviceUnderTest.initiateAndAwaitBankAuthentication()
        XCTAssertEqual(mockChargeCardContainer.transactionError,
                       .init(message: expectedErrorMessage))
    }

    func testCancelTransactionCallsContainerToRestartCardFlow() {
        serviceUnderTest.cancelTransaction()
        XCTAssertTrue(mockChargeCardContainer.cardPaymentRestarted)
    }

    func testClosingWebViewChecksChargeWithContainerAccessCode() async {
        serviceUnderTest.displayWebview = true
        mockRepository.expectedCheckPendingTransaction = ChargeCardTransaction(status: .success)

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertEqual(mockRepository.checkPendingChargeCallCount, 1)
        XCTAssertEqual(mockRepository.pendingChargeAccessCode, mockChargeCardContainer.accessCode)
        XCTAssertFalse(serviceUnderTest.isCheckingStatus)
    }

    func testClosingWebViewWithSuccessForwardsResultToContainer() async {
        serviceUnderTest.displayWebview = true
        let expected = ChargeCardTransaction(status: .success)
        mockRepository.expectedCheckPendingTransaction = expected

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertEqual(mockChargeCardContainer.transactionResponse, expected)
        XCTAssertNil(serviceUnderTest.inlineBanner)
    }

    func testClosingWebViewWithPendingForwardsResultToContainer() async {
        serviceUnderTest.displayWebview = true
        let expected = ChargeCardTransaction(status: .pending)
        mockRepository.expectedCheckPendingTransaction = expected

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertEqual(mockChargeCardContainer.transactionResponse, expected)
    }

    func testClosingWebViewWithFailedForwardsResultToContainer() async {
        serviceUnderTest.displayWebview = true
        let expected = ChargeCardTransaction(status: .failed, message: "Declined")
        mockRepository.expectedCheckPendingTransaction = expected

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertEqual(mockChargeCardContainer.transactionResponse, expected)
        XCTAssertNil(mockChargeCardContainer.transactionError)
    }

    func testClosingWebViewWithNextStepForwardsResultToContainer() async {
        serviceUnderTest.displayWebview = true
        let expected = ChargeCardTransaction(status: .sendOtp, displayText: "Enter OTP")
        mockRepository.expectedCheckPendingTransaction = expected

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertEqual(mockChargeCardContainer.transactionResponse, expected)
    }

    func testClosingWebViewWithOpenUrlReturnsToAuthenticateScreenWithBanner() async {
        serviceUnderTest.displayWebview = true
        mockRepository.expectedCheckPendingTransaction = ChargeCardTransaction(status: .openUrl)

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertFalse(serviceUnderTest.displayWebview)
        XCTAssertEqual(serviceUnderTest.inlineBanner,
                       CardRedirectViewModel.authenticationIncompleteMessage)
        XCTAssertNil(mockChargeCardContainer.transactionResponse)
        XCTAssertNil(mockChargeCardContainer.transactionError)
    }

    func testClosingWebViewWhenCheckFailsReturnsToAuthenticateScreenWithoutEndingPayment() async {
        serviceUnderTest.displayWebview = true
        mockRepository.expectedCheckPendingError = PaystackError.technical

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertFalse(serviceUnderTest.displayWebview)
        XCTAssertEqual(serviceUnderTest.inlineBanner,
                       CardRedirectViewModel.statusCheckFailedMessage)
        XCTAssertNil(mockChargeCardContainer.transactionError)
        XCTAssertNil(mockChargeCardContainer.transactionResponse)
        XCTAssertFalse(serviceUnderTest.isCheckingStatus)
    }

    func testClosingWhenWebViewIsNotShowingDoesNothing() async {
        serviceUnderTest.displayWebview = false

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertEqual(mockRepository.checkPendingChargeCallCount, 0)
    }

    func testSecondCloseTapWhileCheckIsInFlightIsIgnored() async {
        serviceUnderTest.displayWebview = true
        mockRepository.holdCheckPendingCharge = true

        let firstTap = Task { await serviceUnderTest.userTappedCloseWebView() }
        await waitUntil { self.mockRepository.isHoldingCheckPendingCharge }

        await serviceUnderTest.userTappedCloseWebView()
        XCTAssertEqual(mockRepository.checkPendingChargeCallCount, 1)

        mockRepository.resumeHeldCheckPendingCharge(with: ChargeCardTransaction(status: .success))
        await firstTap.value
        XCTAssertEqual(mockChargeCardContainer.processTransactionResponseCallCount, 1)
    }

    func testReopeningWebViewAfterOpenUrlDoesNotStartSecondListener() async {
        mockRepository.holdListenFor3DS = true
        let listening = Task { await serviceUnderTest.initiateAndAwaitBankAuthentication() }
        await waitUntil { self.mockRepository.isHoldingListenFor3DS }

        mockRepository.expectedCheckPendingTransaction = ChargeCardTransaction(status: .openUrl)
        await serviceUnderTest.userTappedCloseWebView()
        XCTAssertFalse(serviceUnderTest.displayWebview)

        await serviceUnderTest.initiateAndAwaitBankAuthentication()
        XCTAssertTrue(serviceUnderTest.displayWebview)
        XCTAssertNil(serviceUnderTest.inlineBanner)
        XCTAssertEqual(mockRepository.listenFor3DSCallCount, 1)

        mockRepository.resumeHeldListenFor3DS(with: .example)
        await listening.value
        XCTAssertEqual(mockChargeCardContainer.transactionResponse, .example)
    }

    func testLatePusherResultAfterManualSuccessIsIgnored() async {
        mockRepository.holdListenFor3DS = true
        let listening = Task { await serviceUnderTest.initiateAndAwaitBankAuthentication() }
        await waitUntil { self.mockRepository.isHoldingListenFor3DS }

        let manualResult = ChargeCardTransaction(status: .success)
        mockRepository.expectedCheckPendingTransaction = manualResult
        await serviceUnderTest.userTappedCloseWebView()

        mockRepository.resumeHeldListenFor3DS(with: ChargeCardTransaction(status: .failed))
        await listening.value

        XCTAssertEqual(mockChargeCardContainer.processTransactionResponseCallCount, 1)
        XCTAssertEqual(mockChargeCardContainer.transactionResponse, manualResult)
    }

    func testClosingAfterPusherResolvedDoesNothing() async {
        mockRepository.expectedChargeCardTransaction = .example
        await serviceUnderTest.initiateAndAwaitBankAuthentication()

        await serviceUnderTest.userTappedCloseWebView()

        XCTAssertEqual(mockRepository.checkPendingChargeCallCount, 0)
        XCTAssertEqual(mockChargeCardContainer.processTransactionResponseCallCount, 1)
    }

}

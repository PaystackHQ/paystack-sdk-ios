import Foundation
import PaystackCore

class CardRedirectViewModel: ObservableObject {

    static var checkingStatusMessage = "Checking transaction status"
    static var authenticationIncompleteMessage =
        "Your bank authentication wasn't completed. Tap Authenticate to try again."
    static var statusCheckFailedMessage =
        "We couldn't check your payment. Tap Authenticate to continue, or Cancel."

    var chargeCardContainer: ChargeCardContainer
    var repository: ChargeCardRepository
    var transactionId: Int

    @Published
    var displayWebview = false

    @Published
    var isCheckingStatus = false

    @Published
    var inlineBanner: String?

    let closeOverrideId = UUID()

    private var hasResolved = false

    private var isListening = false

    init(transactionId: Int,
         chargeCardContainer: ChargeCardContainer,
         repository: ChargeCardRepository = ChargeCardRepositoryImplementation()) {
        self.transactionId = transactionId
        self.chargeCardContainer = chargeCardContainer
        self.repository = repository
    }

    @MainActor
    func initiateAndAwaitBankAuthentication() async {
        inlineBanner = nil
        displayWebview = true
        guard !isListening else { return }
        isListening = true
        do {
            let authenticationResult = try await repository.listenFor3DS(for: transactionId)
            guard !hasResolved else { return }
            hasResolved = true
            await chargeCardContainer.processTransactionResponse(authenticationResult)
        } catch {
            guard !hasResolved else { return }
            hasResolved = true
            let error = ChargeError(error: error)
            chargeCardContainer.displayTransactionError(error)
        }
    }

    @MainActor
    func userTappedCloseWebView() async {
        guard displayWebview, !hasResolved, !isCheckingStatus else { return }
        isCheckingStatus = true
        inlineBanner = nil
        defer { isCheckingStatus = false }

        do {
            let result = try await repository.checkPendingCharge(
                with: chargeCardContainer.accessCode)
            guard !hasResolved else { return }
            if result.status == .openUrl {
                displayWebview = false
                inlineBanner = Self.authenticationIncompleteMessage
                return
            }
            hasResolved = true
            await chargeCardContainer.processTransactionResponse(result)
        } catch {
            Logger.error("3DS status check after closing the web view failed: %@",
                         arguments: error.localizedDescription)
            guard !hasResolved else { return }
            displayWebview = false
            inlineBanner = Self.statusCheckFailedMessage
        }
    }

    func cancelTransaction() {
        chargeCardContainer.restartCardPayment()
    }

}

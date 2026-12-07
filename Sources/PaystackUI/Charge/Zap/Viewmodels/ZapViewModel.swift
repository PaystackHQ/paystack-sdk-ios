import Foundation
import PaystackCore

class ZapViewModel: ObservableObject {

    static var mandateWindowSeconds: Int = 5 * 60

    static var failedFallbackMessage = "Something went wrong"
    static var sessionExpiredCopy =
        "Your Zap payment session has timed out. Tap below to try again."
    static var checkPendingFallbackMessage =
        "We couldn't confirm your payment yet — please try again in a moment"
    static var checkingPaymentMessage = "Checking your payment"

    let chargeContainer: ChargeContainer
    let repository: ZapRepository
    let transactionDetails: VerifyAccessCode
    let config: ZapConfig

    @Published
    var state: ZapState = .loading()
    
    @Published
    var remainingSeconds: Int = ZapViewModel.mandateWindowSeconds

    @Published
    var isCheckingStatus = false

    @Published
    var inlineBanner: String?

    private var mandateTimerTask: Task<Void, Never>?
    private var pusherTask: Task<Void, Never>?

    private var hasResolved = false

    init(chargeContainer: ChargeContainer,
         transactionDetails: VerifyAccessCode,
         config: ZapConfig,
         repository: ZapRepository = ZapRepositoryImplementation()) {
        self.chargeContainer = chargeContainer
        self.transactionDetails = transactionDetails
        self.config = config
        self.repository = repository
    }

    deinit {
        mandateTimerTask?.cancel()
        pusherTask?.cancel()
    }

    @MainActor
    func initiateMandate() async {
        hasResolved = false
        inlineBanner = nil
        state = .loading(message: "Setting up your Zap payment")
        do {
            let response = try await repository.initiateZapMandate(
                supportedBankId: config.supportedBankId,
                transactionId: config.transactionId,
                walletEmail: config.walletEmail)
            guard let details = ZapDetails.from(response,
                                                mandateWindowSeconds: Self.mandateWindowSeconds) else {
                state = .error(ChargeError(
                    message: "Zap mandate response missing or malformed URLs"))
                return
            }
            state = .awaitingPayment(details)
            startMandateCountdown()
            startListeningForPusher(on: details)
        } catch {
            displayTransactionError(ChargeError(error: error))
        }
    }

    @MainActor
    func retryAfterExpiry() async {
        state = .loading(message: Self.checkingPaymentMessage)
        if let result = try? await repository.checkPendingCharge(
            accessCode: transactionDetails.accessCode),
           result.status == .success {
            await resolve(with: result)
            return
        }
        remainingSeconds = Self.mandateWindowSeconds
        await initiateMandate()
    }

    @MainActor
    func userTappedICompletedPayment() async {
        guard case .awaitingPayment = state, !hasResolved, !isCheckingStatus else { return }
        isCheckingStatus = true
        inlineBanner = nil
        defer { isCheckingStatus = false }

        do {
            let result = try await repository.checkPendingCharge(
                accessCode: transactionDetails.accessCode)
            if Self.isTerminal(result.status) {
                await resolve(with: result)
            } else {
                showCheckPendingBannerIfStillWaiting()
            }
        } catch {
            Logger.error("Zap checkPendingCharge failed: %@",
                         arguments: error.localizedDescription)
            showCheckPendingBannerIfStillWaiting()
        }
    }

    @MainActor
    func userTappedChangePaymentMethod() {
        cancelTimers()
        chargeContainer.restartFromChannelSelection()
    }

    private func startMandateCountdown() {
        mandateTimerTask?.cancel()
        let window = Self.mandateWindowSeconds
        remainingSeconds = window
        guard window > 0 else { return }

        mandateTimerTask = Task { [weak self] in
            for _ in 0..<window {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self, !Task.isCancelled else { return }
                await MainActor.run {
                    self.remainingSeconds = max(self.remainingSeconds - 1, 0)
                }
            }
            guard let self, !Task.isCancelled else { return }
            await self.checkStatusBeforeExpiring()
        }
    }

    @MainActor
    private func checkStatusBeforeExpiring() async {
        guard case .awaitingPayment = state, !hasResolved else { return }
        state = .loading(message: Self.checkingPaymentMessage)

        let result = try? await repository.checkPendingCharge(
            accessCode: transactionDetails.accessCode)
        guard !Task.isCancelled, !hasResolved else { return }

        if let result, Self.isTerminal(result.status) {
            await resolve(with: result)
        } else {
            state = .sessionExpired
            cancelTimers()
        }
    }

    // MARK: - Pusher (single-shot)

    private func startListeningForPusher(on details: ZapDetails) {
        pusherTask?.cancel()
        let channel = details.pusherChannel
        pusherTask = Task { [weak self] in
            guard let self else { return }
            do {
                let update = try await self.repository
                    .listenForZapResponse(onChannel: channel)
                await self.handlePusherUpdate(update)
            } catch {
                Logger.error("Zap Pusher await failed: %@",
                             arguments: error.localizedDescription)
            }
        }
    }

    @MainActor
    private func handlePusherUpdate(_ update: ChargeCardTransaction) async {
        guard !hasResolved else {
            Logger.info("Zap: ignoring Pusher update after the payment was resolved")
            return
        }
        if Self.isTerminal(update.status) {
            hasResolved = true
        }
        await processTransactionUpdate(update)
    }

    @MainActor
    private func resolve(with result: ChargeCardTransaction) async {
        guard !hasResolved else { return }
        hasResolved = true
        inlineBanner = nil
        await processTransactionUpdate(result)
    }

    @MainActor
    private func showCheckPendingBannerIfStillWaiting() {
        guard case .awaitingPayment = state, !hasResolved else { return }
        inlineBanner = Self.checkPendingFallbackMessage
    }

    private static func isTerminal(_ status: TransactionStatus) -> Bool {
        status == .success || status == .failed
    }

    @MainActor
    func processTransactionUpdate(_ update: ChargeCardTransaction) async {
        switch update.status {

        case .success:
            cancelTimers()
            chargeContainer.processSuccessfulTransaction(details: transactionDetails)

        case .failed:
            cancelTimers()
            let message = update.message ?? Self.failedFallbackMessage
            state = .error(ChargeError(message: message))

        default:
            Logger.info("Zap: non-terminal transaction status %@",
                        arguments: String(describing: update.status))
        }
    }

    private func cancelTimers() {
        mandateTimerTask?.cancel()
        mandateTimerTask = nil
        pusherTask?.cancel()
        pusherTask = nil
    }

    @MainActor
    func displayTransactionError(_ error: ChargeError) {
        Logger.error("Displaying Zap error: %@", arguments: error.localizedDescription)
        cancelTimers()
        state = .error(error)
    }
}

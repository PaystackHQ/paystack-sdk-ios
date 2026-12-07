import SwiftUI
import PaystackCore

@available(iOS 14.0, *)
struct ChargeView: View {

    @StateObject
    var viewModel: ChargeViewModel

    @EnvironmentObject
    var visibilityContainer: ViewVisibilityContainer

    @State
    private var closeButtonOverride: CloseButtonOverride?

    init(accessCode: String) {
        self._viewModel = StateObject(
            wrappedValue: ChargeViewModel(accessCode: accessCode))
    }

    var body: some View {
        VStack {
            if viewModel.centerView {
                Spacer()
            }

            if viewModel.inTestMode {
                TestModeInidcator()
            }

            switch viewModel.transactionState {
            case .loading(let message):
                LoadingView(message: message)
            case .error(let error):
                ErrorView(message: error.message)
            case .payment(let type):
                paymentFlowView(for: type)
            case .success(let amount, let merchant, let details):
                ChargeSuccessView(amount: amount, merchant: merchant,
                                  completionDetails: details)
            case .channelSelection(let transactionInformation, let supportedChannels):
                ChannelSelectionView(state: $viewModel.transactionState,
                                     supportedChannels: supportedChannels,
                                     information: transactionInformation)
            }

            Spacer()

            Image.paystackSecured
                .aspectRatio(contentMode: .fit)
                .frame(width: 140)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.surfacePrimary.ignoresSafeArea())
        .task(viewModel.verifyAccessCodeAndProceed)
        .onPreferenceChange(CloseButtonOverrideKey.self) { closeButtonOverride = $0 }
        .modalCancelButton(showConfirmation: viewModel.displayCloseButtonConfirmation,
                           overrideAction: closeButtonOverride?.action,
                           onCancelled: chargeCancelled)
    }

    @ViewBuilder
    func paymentFlowView(for type: ChargePaymentType) -> some View {
        switch type {
        case .card(let transactionInformation):
            ChargeCardView(transactionDetails: transactionInformation,
                           chargeContainer: viewModel)
        case .mobileMoney(let transactionInformation, let provider):
            MobileMoneyFlowFactory.view(for: provider,
                                        chargeContainer: viewModel,
                                        transactionDetails: transactionInformation)
        case .bankTransfer(let transactionInformation, let config):
            BankTransferView(chargeContainer: viewModel,
                             transactionDetails: transactionInformation,
                             config: config)
        case .zap(let transactionInformation, let config):
            ZapView(chargeContainer: viewModel,
                    transactionDetails: transactionInformation,
                    config: config)
        case .capitecPay(let transactionInformation, let config):
            CapitecPayView(chargeContainer: viewModel,
                           transactionDetails: transactionInformation,
                           config: config)
        case .qr(let transactionInformation, let config):
            QRView(chargeContainer: viewModel,
                   transactionDetails: transactionInformation,
                   config: config)
        }
    }

    func chargeCancelled() {
        switch viewModel.transactionState {
        case .success:
            guard let reference = viewModel.transactionDetails?.reference else {
                Logger.error("Transaction details could not be found")
                return
            }
            visibilityContainer.completeAndDismiss(with: .completed(.init(reference: reference)))
        default:
            visibilityContainer.cancelAndDismiss()
        }
    }
}

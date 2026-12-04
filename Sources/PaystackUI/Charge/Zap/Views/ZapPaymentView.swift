import SwiftUI
import PaystackCore
#if canImport(UIKit)
import UIKit
#endif

@available(iOS 14.0, *)
struct ZapPaymentView: View {

    let details: ZapDetails
    let remainingSeconds: Int
    let onChangePaymentMethod: () -> Void
    var inlineBanner: String?
    var isCheckingStatus: Bool = false
    var onICompletedPayment: () -> Void = {}

    @Environment(\.displayAudience)
    private var displayAudience

    private var formattedRemaining: String {
        let minutes = max(0, remainingSeconds) / 60
        let seconds = max(0, remainingSeconds) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private var countdownValueColor: Color {
        remainingSeconds <= 60 ? .contentWarning : .accentPrimary
    }

    var body: some View {
        ScrollView {
            VStack(spacing: .triplePadding) {

                zapHeader

                Text(displayAudience.text(.zapInstruction))
                    .font(.body16M)
                    .foregroundColor(.contentPrimary)
                    .multilineTextAlignment(.center)

                qrCodeBlock
                    .visible(for: .zapQRCode)

                expiresInRow

                if let inlineBanner {
                    InlineBannerView(text: inlineBanner)
                }

                actionButtons
            }
            .padding(.doublePadding)
        }
    }

    // MARK: - Subviews

    private var zapHeader: some View {

        Image("zapLogo", bundle: .current)
            .resizable()
            .scaledToFit()
            .frame(height: 32)
    }

    private var qrCodeBlock: some View {
        QRCodeImage(url: details.qrImageURL)
            .frame(width: 220, height: 220)
            .padding(.singlePadding)
            .background(Color.qrPlate)
            .overlay(
                RoundedRectangle(cornerRadius: .cornerRadius)
                    .stroke(Color.borderPrimary, lineWidth: 1))
    }

    private var expiresInRow: some View {
        HStack(spacing: 4) {
            Text("Expires in")
                .font(.body14M)
                .foregroundColor(.contentTertiary)
            Text(formattedRemaining)
                .font(.body14M)
                .foregroundColor(countdownValueColor)
                .animation(.easeInOut(duration: 0.2), value: countdownValueColor)
        }
    }

    private var actionButtons: some View {
        VStack(spacing: .singlePadding) {
            Button("Open Zap", action: openZap)
                .buttonStyle(PrimaryButtonStyle(showLoading: false))
                .visible(for: .zapOpenAppButton)

            Button("I've completed payment", action: onICompletedPayment)
                .buttonStyle(SecondaryButtonStyle(showLoading: isCheckingStatus))
                .disabled(isCheckingStatus)

            Button("Change payment method", action: onChangePaymentMethod)
                .foregroundColor(.contentSecondary)
                .font(.body14M)
                .padding(.top, .singlePadding)
        }
    }

    // MARK: - Actions

    private func openZap() {
        #if canImport(UIKit)
        UIApplication.shared.open(details.paymentURL,
                                  options: [:], completionHandler: nil)
        #endif
    }
}

@available(iOS 14.0, *)
struct ZapPaymentView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ZapPaymentView(details: .example,
                           remainingSeconds: 254,
                           onChangePaymentMethod: {})
                .environment(\.displayAudience, .customerFacing)
                .previewDisplayName("Customer-facing — Open Zap, no QR")

            ZapPaymentView(details: .example,
                           remainingSeconds: 254,
                           onChangePaymentMethod: {})
                .environment(\.displayAudience, .merchantFacing)
                .previewDisplayName("Merchant-facing — QR only")

            ZapPaymentView(details: .example,
                           remainingSeconds: 42,
                           onChangePaymentMethod: {})
                .environment(\.displayAudience, .merchantFacing)
                .previewDisplayName("Final 60s — countdown warning colour")

            ZapPaymentView(details: .example,
                           remainingSeconds: 180,
                           onChangePaymentMethod: {},
                           inlineBanner: ZapViewModel.checkPendingFallbackMessage)
                .environment(\.displayAudience, .customerFacing)
                .previewDisplayName("After a status check that couldn't confirm")
        }
    }
}

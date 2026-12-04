import SwiftUI

@available(iOS 14.0, *)
struct InlineBannerView: View {

    let text: String

    var body: some View {
        Text(text)
            .font(.body14M)
            .foregroundColor(.contentWarning)
            .multilineTextAlignment(.center)
            .padding(.singlePadding)
            .frame(maxWidth: .infinity)
            .background(Color.warningSurface)
            .cornerRadius(.cornerRadius)
    }
}

@available(iOS 14.0, *)
struct InlineBannerView_Previews: PreviewProvider {
    static var previews: some View {
        InlineBannerView(text: "We couldn't confirm your payment yet — please try again in a moment")
            .padding()
    }
}

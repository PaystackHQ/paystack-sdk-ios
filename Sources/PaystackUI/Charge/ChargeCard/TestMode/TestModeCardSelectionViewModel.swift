import Foundation
import PaystackCore

class TestModeCardSelectionViewModel: ObservableObject {

    var amountDetails: AmountCurrency
    var encryption: EncryptionKey
    var chargeCardContainer: ChargeCardContainer
    var repository: ChargeCardRepository

    @Published
    var testCard: TestCard?

    init(amountDetails: AmountCurrency,
         encryption: EncryptionKey,
         chargeCardContainer: ChargeCardContainer,
         repository: ChargeCardRepository = ChargeCardRepositoryImplementation()) {
        self.amountDetails = amountDetails
        self.encryption = encryption
        self.chargeCardContainer = chargeCardContainer
        self.repository = repository
    }

    var buttonTitle: String {
        "Pay \(amountDetails.description)"
    }

    var isValid: Bool {
        testCard != nil
    }

    @MainActor
    func proceedWithTestCard() async {
        do {
            guard let testCard else { return }
            let card = CardCharge(number: testCard.cardNumber,
                                  cvv: testCard.cvv,
                                  expiryMonth: testCard.expiryMonth,
                                  expiryYear: testCard.expiryYear)

            let authenticationResult = try await repository.submitCardDetails(
                card, encryption: encryption, accessCode: chargeCardContainer.accessCode)
            await chargeCardContainer.processTransactionResponse(authenticationResult)
        } catch {
            let error = ChargeError(error: error)
            chargeCardContainer.displayTransactionError(error)
        }
    }

    func displayManualCardDetailsEntry() {
        chargeCardContainer.restartCardPayment()
    }
}

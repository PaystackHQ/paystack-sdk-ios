import Foundation
import PaystackCore

class CardPinViewModel: ObservableObject {

    @Published
    var pinText: String = ""

    @Published
    var showLoading = false

    var encryption: EncryptionKey
    var chargeCardContainer: ChargeCardContainer
    var repository: ChargeCardRepository

    init(encryption: EncryptionKey,
         chargeCardContainer: ChargeCardContainer,
         repository: ChargeCardRepository = ChargeCardRepositoryImplementation()) {
        self.encryption = encryption
        self.chargeCardContainer = chargeCardContainer
        self.repository = repository
    }

    func submitPin() async {
        showLoading = true
        do {
            let authenticationResult = try await repository.submitPin(
                pinText, encryption: encryption, accessCode: chargeCardContainer.accessCode)
            await chargeCardContainer.processTransactionResponse(authenticationResult)
        } catch {
            let error = ChargeError(error: error)
            chargeCardContainer.displayTransactionError(error)
        }
    }

    func cancelTransaction() {
        chargeCardContainer.restartCardPayment()
    }
}

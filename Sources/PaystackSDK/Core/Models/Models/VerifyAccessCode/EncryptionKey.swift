import Foundation

public struct EncryptionKey: Decodable, Equatable {
    
    public let keyId: String

    public let publicKey: String

    public init(keyId: String, publicKey: String) {
        self.keyId = keyId
        self.publicKey = publicKey
    }
}

import Foundation
import Security

struct PSK2Cipher {

    static let scheme = "PSK2"
    static let minimumKeySizeInBits = 2048

    private static let algorithm: SecKeyAlgorithm = .rsaEncryptionOAEPSHA256
    private static let oaepOverheadInBytes = 2 * 32 + 2

    let keyId: String
    private let key: SecKey

    init(encryptionKey: EncryptionKey) throws {
        try Self.validate(keyId: encryptionKey.keyId)

        let key: SecKey
        do {
            key = try Cryptography().createKey(from: encryptionKey.publicKey, isPublic: true)
        } catch {
            throw PSK2EncryptionError.invalidPublicKey
        }

        guard SecKeyGetBlockSize(key) * 8 >= Self.minimumKeySizeInBits else {
            throw PSK2EncryptionError.keyTooSmall
        }
        guard SecKeyIsAlgorithmSupported(key, .encrypt, Self.algorithm) else {
            throw PSK2EncryptionError.algorithmUnsupported
        }

        self.keyId = encryptionKey.keyId
        self.key = key
    }

    func encrypt(text: String) throws -> String {
        let plaintext = Data(text.utf8)
        let blockSize = SecKeyGetBlockSize(key)

        guard plaintext.count <= blockSize - Self.oaepOverheadInBytes else {
            throw PSK2EncryptionError.plaintextTooLong
        }

        var error: Unmanaged<CFError>?
        guard let ciphertext = SecKeyCreateEncryptedData(key, Self.algorithm,
                                                         plaintext as CFData, &error) as Data?,
              ciphertext.count == blockSize else {
            throw PSK2EncryptionError.encryptionFailed
        }

        return "\(Self.scheme).\(keyId).\(ciphertext.base64EncodedString())"
    }

    func encrypt<T: Encodable>(model: T) throws -> String {
        guard let encodedModel = try? JSONEncoder.encoder.encode(model),
              let jsonString = String(data: encodedModel, encoding: .utf8) else {
            throw PSK2EncryptionError.encryptionFailed
        }
        return try encrypt(text: jsonString)
    }
}

extension PSK2Cipher {

    static func validate(keyId: String) throws {
        guard !keyId.isEmpty, !keyId.contains(".") else {
            throw PSK2EncryptionError.invalidKeyId
        }
    }
}

import Foundation

public enum PSK2EncryptionError: Error, Equatable {
    /// The `key_id` is empty or contains `.`
    case invalidKeyId
    /// The public key could not be read as a base64 encoded RSA public key.
    case invalidPublicKey
    /// The RSA key is smaller than 2048 bits.
    case keyTooSmall
    /// The key does not support RSA-OAEP with SHA-256.
    case algorithmUnsupported
    /// The value to encrypt is longer than RSA-OAEP with SHA-256 allows for this key.
    case plaintextTooLong
    /// Encryption failed.
    case encryptionFailed
}

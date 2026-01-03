import 'package:encrypt/encrypt.dart' as encrypt;

/// Encryption service for secure password storage.
class EncryptionService {
  late final encrypt.Encrypter _encrypter;
  late final encrypt.IV _iv;

  EncryptionService() {
    // This key should ideally be derived from a master password or Keychain
    // For now, using a static key for demonstration.
    // In production, use device Keychain/Keystore or user's master password.
    final key = encrypt.Key.fromUtf8('SandiAppSecretK1'); // 16 chars for AES-128
    _iv = encrypt.IV.fromLength(16);
    _encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
  }

  /// Encrypts a plain-text password.
  String encryptPassword(String plainText) {
    final encrypted = _encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  /// Decrypts an encrypted password.
  String decryptPassword(String encryptedText) {
    final encrypted = encrypt.Encrypted.fromBase64(encryptedText);
    return _encrypter.decrypt(encrypted, iv: _iv);
  }
}

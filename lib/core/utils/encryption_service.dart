import 'dart:convert';

/// Simple encryption service for password storage using XOR cipher.
/// For production, use proper encryption with platform Keychain/Keystore.
class EncryptionService {
  static const String _encryptionKey = 'SandiAppSecretKey123'; // Must be 16+ chars

  /// Encrypts a plain-text password using XOR cipher + Base64 encoding.
  String encryptPassword(String plainText) {
    final keyBytes = utf8.encode(_encryptionKey);
    final textBytes = utf8.encode(plainText);

    // XOR each byte with key
    final encryptedBytes = List<int>.generate(
      textBytes.length,
      (i) => textBytes[i] ^ keyBytes[i % keyBytes.length],
    );

    // Encode to Base64 for safe storage
    return base64.encode(encryptedBytes);
  }

  /// Decrypts an encrypted password.
  String decryptPassword(String encryptedText) {
    try {
      final keyBytes = utf8.encode(_encryptionKey);
      final encryptedBytes = base64.decode(encryptedText);

      // XOR each byte with key (same as encryption)
      final decryptedBytes = List<int>.generate(
        encryptedBytes.length,
        (i) => encryptedBytes[i] ^ keyBytes[i % keyBytes.length],
      );

      return utf8.decode(decryptedBytes);
    } catch (e) {
      // If decryption fails, return the original text
      // This handles passwords that were stored without encryption
      return encryptedText;
    }
  }
}

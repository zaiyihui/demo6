import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

class EncryptionService {
  static const int _keyLength = 32;
  static const int _ivLength = 16;

  static String encryptReport(Map<String, dynamic> data, {String? secretKey}) {
    final effectiveKey = _getEffectiveKey(secretKey);
    final jsonString = json.encode(data);
    return _aesEncrypt(jsonString, effectiveKey);
  }

  static Map<String, dynamic>? decryptReport(String encryptedData, {String? secretKey}) {
    try {
      final effectiveKey = _getEffectiveKey(secretKey);
      final decrypted = _aesDecrypt(encryptedData, effectiveKey);
      if (decrypted == null) return null;
      return json.decode(decrypted);
    } catch (e) {
      return null;
    }
  }

  static String encryptString(String plaintext, {String? secretKey}) {
    final effectiveKey = _getEffectiveKey(secretKey);
    return _aesEncrypt(plaintext, effectiveKey);
  }

  static String? decryptString(String encryptedData, {String? secretKey}) {
    try {
      final effectiveKey = _getEffectiveKey(secretKey);
      return _aesDecrypt(encryptedData, effectiveKey);
    } catch (e) {
      return null;
    }
  }

  static String generateSecureToken(int length) {
    final random = Random.secure();
    final bytes = List<int>.generate(length, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static bool verifyDataIntegrity(Map<String, dynamic> data, String hash) {
    final jsonString = json.encode(data);
    final computedHash = sha256.convert(utf8.encode(jsonString)).toString();
    return computedHash == hash;
  }

  static String computeDataHash(Map<String, dynamic> data) {
    final jsonString = json.encode(data);
    return sha256.convert(utf8.encode(jsonString)).toString();
  }

  static String computeStringHash(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  static String generateHmacSignature(String data, {String? secretKey}) {
    final effectiveKey = _getEffectiveKey(secretKey);
    final keyBytes = utf8.encode(effectiveKey);
    final dataBytes = utf8.encode(data);
    final hmac = Hmac(sha256, keyBytes);
    return hmac.convert(dataBytes).toString();
  }

  static bool verifyHmacSignature(String data, String signature, {String? secretKey}) {
    final computed = generateHmacSignature(data, secretKey: secretKey);
    return _secureCompare(computed, signature);
  }

  static String _aesEncrypt(String plaintext, String password) {
    final key = _deriveAesKey(password);
    final iv = IV.fromSecureRandom(_ivLength);
    final encrypter = Encrypter(AES(key, mode: AESMode.gcm));
    final encrypted = encrypter.encrypt(plaintext, iv: iv);
    final combined = Uint8List.fromList([...iv.bytes, ...encrypted.bytes]);
    return base64Encode(combined);
  }

  static String? _aesDecrypt(String encryptedData, String password) {
    try {
      final decoded = base64Decode(encryptedData);
      if (decoded.length < _ivLength) {
        return null;
      }
      final iv = IV(Uint8List.fromList(decoded.sublist(0, _ivLength)));
      final encryptedContent = Uint8List.fromList(decoded.sublist(_ivLength));
      final key = _deriveAesKey(password);
      final encrypter = Encrypter(AES(key, mode: AESMode.gcm));
      return encrypter.decrypt(Encrypted(encryptedContent), iv: iv);
    } catch (e) {
      return null;
    }
  }

  static Key _deriveAesKey(String password) {
    Uint8List keyBytes = Uint8List.fromList(utf8.encode(password));
    for (var i = 0; i < 1000; i++) {
      keyBytes = Uint8List.fromList(sha256.convert(keyBytes).bytes);
    }
    final digest = sha256.convert(keyBytes);
    final result = Uint8List(_keyLength);
    for (var i = 0; i < _keyLength; i++) {
      result[i] = digest.bytes[i % digest.bytes.length];
    }
    return Key(result);
  }

  static bool _secureCompare(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }

  static String _getEffectiveKey(String? secretKey) {
    if (secretKey != null && secretKey.isNotEmpty) {
      return secretKey;
    }
    return _generateDefaultKey();
  }

  static String _generateDefaultKey() {
    return 'medical_report_default_key_2024_secure';
  }
}
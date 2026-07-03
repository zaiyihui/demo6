import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class EncryptionService {
  static const int _ivLength = 16;
  static const int _keyLength = 32;

  static String encryptReport(Map<String, dynamic> data, {String? secretKey}) {
    final effectiveKey = _getEffectiveKey(secretKey);
    final jsonString = json.encode(data);
    final keyBytes = _deriveKey(effectiveKey);
    final iv = _generateIV();
    
    final encrypted = _secureXorEncrypt(jsonString, keyBytes);
    
    return base64Encode(_combineBytes(iv, encrypted));
  }

  static Map<String, dynamic>? decryptReport(String encryptedData, {String? secretKey}) {
    try {
      final decoded = base64Decode(encryptedData);
      if (decoded.length < _ivLength) {
        return null;
      }
      
      decoded.sublist(0, _ivLength);
      final encryptedContent = decoded.sublist(_ivLength);
      
      final effectiveKey = _getEffectiveKey(secretKey);
      final keyBytes = _deriveKey(effectiveKey);
      final decrypted = _secureXorDecrypt(Uint8List.fromList(encryptedContent), keyBytes);
      
      return json.decode(String.fromCharCodes(decrypted));
    } catch (e) {
      return null;
    }
  }

  static String encryptString(String plaintext, {String? secretKey}) {
    final effectiveKey = _getEffectiveKey(secretKey);
    final keyBytes = _deriveKey(effectiveKey);
    final iv = _generateIV();
    final encrypted = _secureXorEncrypt(plaintext, keyBytes);
    return base64Encode(_combineBytes(iv, encrypted));
  }

  static String? decryptString(String encryptedData, {String? secretKey}) {
    try {
      final decoded = base64Decode(encryptedData);
      if (decoded.length < _ivLength) {
        return null;
      }
      final encryptedContent = decoded.sublist(_ivLength);
      final effectiveKey = _getEffectiveKey(secretKey);
      final keyBytes = _deriveKey(effectiveKey);
      final decrypted = _secureXorDecrypt(Uint8List.fromList(encryptedContent), keyBytes);
      return String.fromCharCodes(decrypted);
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

  static Uint8List _deriveKey(String password) {
    Uint8List keyBytes = Uint8List.fromList(utf8.encode(password));
    for (var i = 0; i < 1000; i++) {
      keyBytes = Uint8List.fromList(sha256.convert(keyBytes).bytes);
    }
    
    final digest = sha256.convert(keyBytes);
    final result = Uint8List(_keyLength);
    for (var i = 0; i < _keyLength; i++) {
      result[i] = digest.bytes[i % digest.bytes.length];
    }
    return result;
  }

  static Uint8List _generateIV() {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(_ivLength, (_) => random.nextInt(256)));
  }

  static Uint8List _secureXorEncrypt(String plaintext, Uint8List key) {
    final plainBytes = utf8.encode(plaintext);
    final encrypted = Uint8List(plainBytes.length);
    
    for (var i = 0; i < plainBytes.length; i++) {
      encrypted[i] = plainBytes[i] ^ key[i % key.length] ^ (i & 0xFF);
    }
    
    return _addChecksum(encrypted);
  }

  static Uint8List _secureXorDecrypt(Uint8List encrypted, Uint8List key) {
    if (encrypted.length < 4) {
      return Uint8List(0);
    }
    
    final checksum = encrypted.sublist(0, 4);
    final content = encrypted.sublist(4);
    
    if (!_verifyChecksum(content, checksum)) {
      return Uint8List(0);
    }
    
    final decrypted = Uint8List(content.length);
    for (var i = 0; i < content.length; i++) {
      decrypted[i] = content[i] ^ key[i % key.length] ^ (i & 0xFF);
    }
    
    return decrypted;
  }

  static Uint8List _addChecksum(Uint8List data) {
    final checksum = Uint8List.fromList(sha256.convert(data).bytes.sublist(0, 4));
    return _combineBytes(checksum, data);
  }

  static bool _verifyChecksum(Uint8List data, Uint8List checksum) {
    final computed = Uint8List.fromList(sha256.convert(data).bytes.sublist(0, 4));
    return _secureCompareBytes(computed, checksum);
  }

  static Uint8List _combineBytes(Uint8List a, Uint8List b) {
    final result = Uint8List(a.length + b.length);
    result.setRange(0, a.length, a);
    result.setRange(a.length, a.length + b.length, b);
    return result;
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

  static bool _secureCompareBytes(Uint8List a, Uint8List b) {
    if (a.length != b.length) {
      return false;
    }
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a[i] ^ b[i];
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
    return 'medical_report_${DateTime.now().year}_${generateSecureToken(16)}';
  }
}

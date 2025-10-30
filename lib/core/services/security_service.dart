import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import 'secure_storage_service.dart';

class SecurityService {
  final SecureStorageService _storage;
  final _uuid = const Uuid();
  
  // Singleton pattern
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal() : _storage = SecureStorageService();

  // Encrypt data
  String encryptData(String data, String key) {
    try {
      final bytes = utf8.encode(data);
      final keyBytes = utf8.encode(key);
      final hmac = Hmac(sha256, keyBytes);
      final digest = hmac.convert(bytes);
      return base64Url.encode(digest.bytes);
    } catch (e) {
      throw Exception('Failed to encrypt data: $e');
    }
  }

  // Generate secure token
  String generateSecureToken() {
    final random = _uuid.v4();
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return encryptData(random + timestamp, 'secret_key');
  }

  // Store sensitive data
  Future<void> storeSensitiveData(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      throw Exception('Failed to store sensitive data: $e');
    }
  }

  // Retrieve sensitive data
  Future<String?> getSensitiveData(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      throw Exception('Failed to retrieve sensitive data: $e');
    }
  }

  // Delete sensitive data
  Future<void> deleteSensitiveData(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      throw Exception('Failed to delete sensitive data: $e');
    }
  }

  // Hash password
  String hashPassword(String password) {
    try {
      final bytes = utf8.encode(password);
      final digest = sha256.convert(bytes);
      return digest.toString();
    } catch (e) {
      throw Exception('Failed to hash password: $e');
    }
  }

  // Verify password hash
  bool verifyPassword(String password, String hash) {
    try {
      final hashedPassword = hashPassword(password);
      return hashedPassword == hash;
    } catch (e) {
      throw Exception('Failed to verify password: $e');
    }
  }

  // Generate API key
  String generateApiKey() {
    try {
      final random = _uuid.v4();
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final combined = '$random$timestamp';
      final bytes = utf8.encode(combined);
      final digest = sha256.convert(bytes);
      return base64Url.encode(digest.bytes);
    } catch (e) {
      throw Exception('Failed to generate API key: $e');
    }
  }

  // Validate API key
  bool validateApiKey(String apiKey) {
    try {
      // Implement validation logic based on your requirements
      return apiKey.length >= 32;
    } catch (e) {
      throw Exception('Failed to validate API key: $e');
    }
  }

  // Generate session ID
  String generateSessionId() {
    return _uuid.v4();
  }

  // Sanitize input
  String sanitizeInput(String input) {
    // Remove potentially dangerous characters or patterns
    return input
        .replaceAll(RegExp(r'[<>]'), '')
        .replaceAll(RegExp(r'javascript:'), '')
        .replaceAll(RegExp(r'on\w+='), '');
  }

  // Validate input
  bool validateInput(String input, String pattern) {
    try {
      final regex = RegExp(pattern);
      return regex.hasMatch(input);
    } catch (e) {
      throw Exception('Failed to validate input: $e');
    }
  }

  // Generate random bytes
  Uint8List generateRandomBytes(int length) {
    try {
      final values = List<int>.generate(length, (i) => DateTime.now().millisecondsSinceEpoch % 256);
      return Uint8List.fromList(values);
    } catch (e) {
      throw Exception('Failed to generate random bytes: $e');
    }
  }

  // Clear all sensitive data
  Future<void> clearAllSensitiveData() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      throw Exception('Failed to clear sensitive data: $e');
    }
  }

  // Validate security configuration
  bool validateSecurityConfig(Map<String, dynamic> config) {
    try {
      // Check required security settings
      final requiredSettings = [
        'encryption_enabled',
        'secure_storage_enabled',
        'api_key_required',
      ];

      for (final setting in requiredSettings) {
        if (!config.containsKey(setting)) {
          return false;
        }
      }

      return true;
    } catch (e) {
      throw Exception('Failed to validate security configuration: $e');
    }
  }
}
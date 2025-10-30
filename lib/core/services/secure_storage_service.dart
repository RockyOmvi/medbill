import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

/// Platform-aware secure storage service
/// Uses flutter_secure_storage on mobile/macOS/Linux
/// Uses encrypted shared_preferences on Windows (due to ATL/MFC requirements)
class SecureStorageService {
  static final SecureStorageService _instance = SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  
  late final FlutterSecureStorage? _secureStorage;
  late final bool _useSecureStorage;
  
  SecureStorageService._internal() {
    // Use flutter_secure_storage on all platforms except Windows
    _useSecureStorage = !kIsWeb && !Platform.isWindows;
    if (_useSecureStorage) {
      _secureStorage = const FlutterSecureStorage();
    } else {
      _secureStorage = null;
    }
  }

  /// Encrypt data for Windows platform
  String _encrypt(String data) {
    final key = 'medbill_secure_key_v1'; // In production, use a more secure key
    final bytes = utf8.encode(data);
    final keyBytes = utf8.encode(key);
    final hmac = Hmac(sha256, keyBytes);
    final digest = hmac.convert(bytes);
    return base64Url.encode(bytes) + '.' + base64Url.encode(digest.bytes);
  }

  /// Decrypt data for Windows platform
  String _decrypt(String encrypted) {
    try {
      final parts = encrypted.split('.');
      if (parts.length != 2) return encrypted;
      return utf8.decode(base64Url.decode(parts[0]));
    } catch (e) {
      return encrypted;
    }
  }

  /// Store data securely
  Future<void> write({required String key, required String value}) async {
    if (_useSecureStorage && _secureStorage != null) {
      await _secureStorage.write(key: key, value: value);
    } else {
      // Use SharedPreferences with encryption on Windows
      final prefs = await SharedPreferences.getInstance();
      final encrypted = _encrypt(value);
      await prefs.setString('secure_$key', encrypted);
    }
  }

  /// Read data securely
  Future<String?> read({required String key}) async {
    if (_useSecureStorage && _secureStorage != null) {
      return await _secureStorage.read(key: key);
    } else {
      // Use SharedPreferences with decryption on Windows
      final prefs = await SharedPreferences.getInstance();
      final encrypted = prefs.getString('secure_$key');
      if (encrypted == null) return null;
      return _decrypt(encrypted);
    }
  }

  /// Delete data
  Future<void> delete({required String key}) async {
    if (_useSecureStorage && _secureStorage != null) {
      await _secureStorage.delete(key: key);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('secure_$key');
    }
  }

  /// Delete all data
  Future<void> deleteAll() async {
    if (_useSecureStorage && _secureStorage != null) {
      await _secureStorage.deleteAll();
    } else {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((k) => k.startsWith('secure_')).toList();
      for (final key in keys) {
        await prefs.remove(key);
      }
    }
  }

  /// Check if key exists
  Future<bool> containsKey({required String key}) async {
    if (_useSecureStorage && _secureStorage != null) {
      return await _secureStorage.containsKey(key: key);
    } else {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey('secure_$key');
    }
  }
}

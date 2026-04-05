import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();
  static const String _keyOfEncryptionKey = 'hive_encryption_key';
  static const String _authPinKey = 'auth_pin';
  static const String _biometricEnableKey = 'biometric_enabled';
  static const String _darkModeEnableKey = 'dark_mode_enabled';

  /// Get or create the Hive encryption key.
  static Future<List<int>> getHiveKey() async {
    String? key = await _storage.read(key: _keyOfEncryptionKey);
    if (key == null) {
      final generatedKey = Hive.generateSecureKey();
      await _storage.write(
        key: _keyOfEncryptionKey,
        value: base64UrlEncode(generatedKey),
      );
      return generatedKey;
    }
    return base64Url.decode(key);
  }

  static Future<void> saveAuthPin(String pin) async {
    await _storage.write(key: _authPinKey, value: pin);
  }

  static Future<String?> getAuthPin() async {
    return _storage.read(key: _authPinKey);
  }

  static Future<void> setBiometricsEnabled(bool enabled) async {
    await _storage.write(key: _biometricEnableKey, value: enabled.toString());
  }

  static Future<bool> isBiometricsEnabled() async {
    String? val = await _storage.read(key: _biometricEnableKey);
    return val == 'true';
  }

  static Future<void> setDarkModeEnabled(bool enabled) async {
    await _storage.write(key: _darkModeEnableKey, value: enabled.toString());
  }

  static Future<bool> isDarkModeEnabled() async {
    String? val = await _storage.read(key: _darkModeEnableKey);
    return val == 'true';
  }
}

import 'package:hive_flutter/hive_flutter.dart';
import '../models/password_entry.dart';
import 'secure_storage_service.dart';

class HiveService {
  static const String passwordsBoxName = 'passwords_box';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(PasswordEntryAdapter());

    // Acquire the encryption key securely
    final encryptionKey = await SecureStorageService.getHiveKey();

    await Hive.openBox<PasswordEntry>(
      passwordsBoxName,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  static Box<PasswordEntry> get passwordsBox =>
      Hive.box<PasswordEntry>(passwordsBoxName);

  static Future<void> savePassword(PasswordEntry entry) async {
    await passwordsBox.put(entry.id, entry);
  }

  static Future<void> deletePassword(String id) async {
    await passwordsBox.delete(id);
  }

  static List<PasswordEntry> getAllPasswords() {
    return passwordsBox.values.toList();
  }
}

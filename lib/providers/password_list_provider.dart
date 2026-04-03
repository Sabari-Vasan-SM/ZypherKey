import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/password_entry.dart';
import '../data/local/hive_service.dart';

final passwordListProvider =
    StateNotifierProvider<PasswordListProvider, List<PasswordEntry>>((ref) {
      return PasswordListProvider();
    });

class PasswordListProvider extends StateNotifier<List<PasswordEntry>> {
  PasswordListProvider() : super([]) {
    _loadPasswords();
  }

  void _loadPasswords() {
    state = HiveService.getAllPasswords();
  }

  Future<void> addPassword(PasswordEntry entry) async {
    await HiveService.savePassword(entry);
    _loadPasswords();
  }

  Future<void> deletePassword(String id) async {
    await HiveService.deletePassword(id);
    _loadPasswords();
  }

  Future<void> updatePassword(PasswordEntry entry) async {
    await HiveService.savePassword(entry);
    _loadPasswords();
  }

  List<PasswordEntry> searchPasswords(String query) {
    if (query.isEmpty) return state;
    return state
        .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

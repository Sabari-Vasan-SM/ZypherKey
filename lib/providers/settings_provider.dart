import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/secure_storage_service.dart';

final settingsProvider = StateNotifierProvider<SettingsProvider, SettingsState>(
  (ref) {
    return SettingsProvider();
  },
);

class SettingsState {
  final bool isDarkMode;
  final bool isBiometricsEnabled;

  SettingsState({this.isDarkMode = false, this.isBiometricsEnabled = false});

  SettingsState copyWith({bool? isDarkMode, bool? isBiometricsEnabled}) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isBiometricsEnabled: isBiometricsEnabled ?? this.isBiometricsEnabled,
    );
  }
}

class SettingsProvider extends StateNotifier<SettingsState> {
  SettingsProvider() : super(SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final bioEnabled = await SecureStorageService.isBiometricsEnabled();
    state = state.copyWith(isBiometricsEnabled: bioEnabled);
    // Dark mode could be saved in SharedPreferences or Hive. For simplicity we default to false or system.
  }

  void toggleDarkMode(bool isDark) {
    state = state.copyWith(isDarkMode: isDark);
  }

  Future<void> toggleBiometrics(bool enabled) async {
    await SecureStorageService.setBiometricsEnabled(enabled);
    state = state.copyWith(isBiometricsEnabled: enabled);
  }
}

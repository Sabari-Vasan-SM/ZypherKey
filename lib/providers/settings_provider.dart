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
    final darkEnabled = await SecureStorageService.isDarkModeEnabled();
    state = state.copyWith(
      isBiometricsEnabled: bioEnabled,
      isDarkMode: darkEnabled,
    );
  }

  Future<void> toggleDarkMode(bool isDark) async {
    await SecureStorageService.setDarkModeEnabled(isDark);
    state = state.copyWith(isDarkMode: isDark);
  }

  Future<void> toggleBiometrics(bool enabled) async {
    await SecureStorageService.setBiometricsEnabled(enabled);
    state = state.copyWith(isBiometricsEnabled: enabled);
  }
}

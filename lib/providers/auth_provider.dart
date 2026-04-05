import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/secure_storage_service.dart';
import '../data/local/hive_service.dart';
import 'package:local_auth/local_auth.dart';

final authProvider = StateNotifierProvider<AuthProvider, AuthState>((ref) {
  return AuthProvider();
});

enum AuthStatus { initializing, setupRequired, locked, authenticated }

class AuthState {
  final AuthStatus status;
  final bool isBiometricAvailable;

  AuthState({
    this.status = AuthStatus.initializing,
    this.isBiometricAvailable = false,
  });

  AuthState copyWith({AuthStatus? status, bool? isBiometricAvailable}) {
    return AuthState(
      status: status ?? this.status,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
    );
  }
}

class AuthProvider extends StateNotifier<AuthState> {
  final LocalAuthentication _localAuth = LocalAuthentication();

  AuthProvider() : super(AuthState()) {
    _initAuth();
  }

  Future<void> _initAuth() async {
    // Initialize expensive DB and secure storage reads in the background
    // instead of blocking the app main() execution
    await HiveService.init();

    final pin = await SecureStorageService.getAuthPin();
    bool canCheckBiometrics = await _localAuth.canCheckBiometrics;

    if (pin == null || pin.isEmpty) {
      state = state.copyWith(
        status: AuthStatus.setupRequired,
        isBiometricAvailable: canCheckBiometrics,
      );
    } else {
      state = state.copyWith(
        status: AuthStatus.locked,
        isBiometricAvailable: canCheckBiometrics,
      );
    }
  }

  Future<bool> setupPin(String pin) async {
    if (pin.length < 4) return false;
    await SecureStorageService.saveAuthPin(pin);
    state = state.copyWith(status: AuthStatus.authenticated);
    return true;
  }

  Future<bool> authenticateWithPin(String pin) async {
    final savedPin = await SecureStorageService.getAuthPin();
    if (savedPin == pin) {
      state = state.copyWith(status: AuthStatus.authenticated);
      return true;
    }
    return false;
  }

  Future<bool> changePin(String currentPin, String newPin) async {
    final savedPin = await SecureStorageService.getAuthPin();
    if (savedPin == currentPin && newPin.length >= 4) {
      await SecureStorageService.saveAuthPin(newPin);
      return true;
    }
    return false;
  }

  Future<bool> authenticateWithBiometrics() async {
    final isEnabled = await SecureStorageService.isBiometricsEnabled();
    if (!isEnabled) return false;

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Unlock ZypherKey to access your passwords',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      if (authenticated) {
        state = state.copyWith(status: AuthStatus.authenticated);
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  void lockApp() {
    if (state.status == AuthStatus.authenticated) {
      state = state.copyWith(status: AuthStatus.locked);
    }
  }
}

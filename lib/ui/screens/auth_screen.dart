import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../widgets/face_id_view.dart';
import 'home_screen.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;
  bool _showAnimation = false;

  void _submit() async {
    final status = ref.read(authProvider).status;
    final pin = _pinController.text.trim();

    if (pin.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN must be at least 4 digits.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    if (status == AuthStatus.setupRequired) {
      setState(() => _showAnimation = true);
      await ref.read(authProvider.notifier).setupPin(pin);
    } else if (status == AuthStatus.locked) {
      setState(() => _showAnimation = true);
      final success = await ref
          .read(authProvider.notifier)
          .authenticateWithPin(pin);
      if (!success) {
        setState(() => _showAnimation = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Incorrect PIN')));
      }
    }

    setState(() => _isLoading = false);
  }

  void _tryBiometric() async {
    setState(() => _showAnimation = true);
    final success = await ref
        .read(authProvider.notifier)
        .authenticateWithBiometrics();
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Authenticated with Biometrics')),
      );
    } else if (mounted) {
      setState(() => _showAnimation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    if (authState.status == AuthStatus.authenticated) {
      if (_showAnimation) {
        return Scaffold(
          body: Center(
            child: FaceIDView(
              onAnimationComplete: () {
                if (mounted) {
                  setState(() {
                    _showAnimation = false;
                  });
                }
              },
            ),
          ),
        );
      }
      return const HomeScreen(); // Or we can route, but using Consumer Widget directly works cleanly.
    }

    if (authState.status == AuthStatus.initializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isSetup = authState.status == AuthStatus.setupRequired;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                isSetup ? 'Set up a 4-digit PIN' : 'Enter your PIN to unlock',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: const TextStyle(letterSpacing: 24, fontSize: 24),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: Text(isSetup ? 'Confirm PIN' : 'Unlock'),
                ),
              const SizedBox(height: 16),
              if (!isSetup && authState.isBiometricAvailable) ...[
                TextButton.icon(
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Use Biometrics'),
                  onPressed: _tryBiometric,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

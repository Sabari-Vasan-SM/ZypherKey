import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: settings.isDarkMode,
            onChanged: (val) {
              ref.read(settingsProvider.notifier).toggleDarkMode(val);
            },
          ),
          SwitchListTile(
            title: const Text('Biometric Authentication'),
            value: settings.isBiometricsEnabled,
            onChanged: (val) async {
              await ref.read(settingsProvider.notifier).toggleBiometrics(val);
            },
          ),
          ListTile(
            title: const Text('Change PIN'),
            onTap: () {
              // Dialog to change PIN
            },
          ),
          const Divider(),
          const ListTile(
            title: Text('Developer Contact'),
            subtitle: Text('support@zypherkey.com'),
          ),
        ],
      ),
    );
  }
}

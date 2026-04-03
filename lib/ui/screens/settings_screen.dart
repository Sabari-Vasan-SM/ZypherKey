import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _launchUrl() async {
    final Uri _url = Uri.parse('https://portfolio.vasan.tech/');
    if (!await launchUrl(_url)) {
      throw Exception('Could not launch $_url');
    }
  }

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
          ListTile(
            title: const Text('Developer Contact'),
            subtitle: const Text('https://portfolio.vasan.tech/'),
            trailing: const Icon(Icons.open_in_new),
            onTap: _launchUrl,
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'App Version: 1.1',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

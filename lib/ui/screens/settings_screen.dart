import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/settings_provider.dart';
import '../../providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _launchUrl() async {
    final Uri url = Uri.parse('https://portfolio.vasan.tech/');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  void _showChangePinDialog(BuildContext context, WidgetRef ref) {
    final currentPinCtrl = TextEditingController();
    final newPinCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Change PIN'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPinCtrl,
                decoration: const InputDecoration(labelText: 'Current PIN'),
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
              ),
              TextField(
                controller: newPinCtrl,
                decoration: const InputDecoration(labelText: 'New PIN'),
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final success = await ref
                    .read(authProvider.notifier)
                    .changePin(currentPinCtrl.text, newPinCtrl.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'PIN changed successfully.'
                          : 'Failed to change PIN. Verify your current PIN.',
                    ),
                  ),
                );
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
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
            onTap: () => _showChangePinDialog(context, ref),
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
              'App Version: 1.2',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

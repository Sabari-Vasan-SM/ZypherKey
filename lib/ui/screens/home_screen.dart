import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/password_list_provider.dart';
import '../../providers/auth_provider.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  void _addPassword() {
    // Show dialog or bottom sheet to add password
  }

  @override
  Widget build(BuildContext context) {
    final passwords = ref.watch(passwordListProvider);
    final isLocked = ref.watch(authProvider).status == AuthStatus.locked;

    if (isLocked) {
      return const Scaffold(body: Center(child: Text("App is Locked")));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ZypherKey'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: passwords.length,
        itemBuilder: (context, index) {
          final p = passwords[index];
          return ListTile(
            title: Text(p.title),
            subtitle: Text(p.username),
            trailing: const Icon(Icons.copy),
            onTap: () {},
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPassword,
        child: const Icon(Icons.add),
      ),
    );
  }
}

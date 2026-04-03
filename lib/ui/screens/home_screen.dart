import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/password_list_provider.dart';
import '../../providers/auth_provider.dart';
import '../../data/models/password_entry.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  void _showPasswordDialog({PasswordEntry? existingEntry}) {
    final titleCtrl = TextEditingController(text: existingEntry?.title ?? '');
    final userCtrl = TextEditingController(text: existingEntry?.username ?? '');
    final passCtrl = TextEditingController(text: existingEntry?.password ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                existingEntry == null ? 'Add Password' : 'Edit Password',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title (e.g., Google)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: userCtrl,
                decoration: const InputDecoration(labelText: 'Username/Email'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passCtrl,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: false, // Better UX for editing directly
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  final entry = PasswordEntry(
                    id:
                        existingEntry?.id ??
                        DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleCtrl.text,
                    username: userCtrl.text,
                    password: passCtrl.text,
                    createdAt: existingEntry?.createdAt ?? DateTime.now(),
                    updatedAt: DateTime.now(),
                  );

                  if (existingEntry == null) {
                    ref.read(passwordListProvider.notifier).addPassword(entry);
                  } else {
                    ref
                        .read(passwordListProvider.notifier)
                        .updatePassword(entry);
                  }

                  Navigator.pop(context);
                },
                child: Text(existingEntry == null ? 'Save' : 'Update'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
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
        padding: const EdgeInsets.all(8.0),
        itemCount: passwords.length,
        itemBuilder: (context, index) {
          final p = passwords[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  p.title.isNotEmpty ? p.title[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                p.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(p.username),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showPasswordDialog(existingEntry: p),
              ),
              onTap: () {
                // Copy to clipboard or show details
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPasswordDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

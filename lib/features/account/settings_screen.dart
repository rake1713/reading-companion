import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/avatar_section.dart';
import 'package:reading_tracker/features/account/settings_model.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthModel>().logout();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const AvatarSection(),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ReadingStatus?>(
            initialValue: settings.status,
            decoration: const InputDecoration(labelText: 'Shelf shows'),
            items: [
              const DropdownMenuItem(value: null, child: Text('All books')),
              for (final s in ReadingStatus.values)
                DropdownMenuItem(value: s, child: Text(s.label)),
            ],
            onChanged: settings.setStatus,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/account/settings_model.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 32),
                Icon(
                  Icons.menu_book,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Reading companion',
                  style: text.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const ListTile(
                  leading: Icon(Icons.search),
                  title: Text('Find any book in Open Library'),
                ),
                const ListTile(
                  leading: Icon(Icons.bookmarks),
                  title: Text('Put it on your shelf and track the pages'),
                ),
                const ListTile(
                  leading: Icon(Icons.cloud_off),
                  title: Text('Your last search works without internet'),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () =>
                      context.read<SettingsModel>().setWelcomeSeen(),
                  child: const Text('Get started'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

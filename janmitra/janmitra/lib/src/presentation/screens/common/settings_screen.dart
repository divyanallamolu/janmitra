import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/presentation/providers/settings_providers.dart';
import 'package:janmitra_ai/src/presentation/providers/theme_provider.dart';
import 'package:janmitra_ai/src/presentation/providers/locale_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDemoMode = ref.watch(demoModeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Demo Mode (Hackathon)'),
            subtitle: const Text('Preloads static datasets and bypasses backend'),
            value: isDemoMode,
            activeThumbColor: Theme.of(context).colorScheme.primary,
            onChanged: (val) => ref.read(demoModeProvider.notifier).state = val,
          ),
          const Divider(),
          ListTile(
            title: const Text('Theme'),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              onChanged: (ThemeMode? newValue) {
                if (newValue != null) {
                  ref.read(themeModeProvider.notifier).state = newValue;
                }
              },
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Language'),
            trailing: DropdownButton<Locale>(
              value: locale,
              onChanged: (Locale? newValue) {
                if (newValue != null) {
                  ref.read(localeProvider.notifier).state = newValue;
                }
              },
              items: const [
                DropdownMenuItem(value: Locale('en'), child: Text('English')),
                DropdownMenuItem(value: Locale('hi'), child: Text('Hindi')),
                DropdownMenuItem(value: Locale('te'), child: Text('Telugu')),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('AI Configuration'),
            subtitle: const Text('Using Gemini 1.5 Pro'),
            trailing: const Icon(Icons.info_outline),
            onTap: () {},
          ),
          const Divider(),
          const AboutListTile(
            applicationName: 'JanMitra AI',
            applicationVersion: '1.0.0 (Hackathon Build)',
            applicationLegalese: '© 2026 Google Build with AI',
          ),
        ],
      ),
    );
  }
}

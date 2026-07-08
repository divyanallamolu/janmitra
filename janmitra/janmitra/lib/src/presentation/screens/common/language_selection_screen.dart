import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:janmitra_ai/src/core/constants/supported_languages.dart';
import 'package:janmitra_ai/src/presentation/providers/locale_provider.dart';
import 'package:janmitra_ai/src/presentation/screens/common/base_screen_scaffold.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/primary_button.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Locale current = ref.watch(localeProvider);
    return BaseScreenScaffold(
      title: l10n.chooseLanguage,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Select your preferred app language',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: current.languageCode,
              items: SupportedLanguages.all.entries
                  .map(
                    (MapEntry<String, String> e) => DropdownMenuItem<String>(
                      value: e.key,
                      child: Text(e.value),
                    ),
                  )
                  .toList(),
              onChanged: (String? code) {
                if (code == null) return;
                ref.read(localeProvider.notifier).state = Locale(code);
              },
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: l10n.continueLabel,
              onPressed: () => context.go('/auth'),
            ),
          ],
        ),
      ),
    );
  }
}

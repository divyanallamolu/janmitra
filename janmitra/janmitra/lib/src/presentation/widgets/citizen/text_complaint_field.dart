import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/core/constants/supported_languages.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/complaint_submission_provider.dart';
import 'package:janmitra_ai/src/presentation/providers/locale_provider.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';

class TextComplaintField extends ConsumerWidget {
  const TextComplaintField({super.key});

  static const int maxCharacters = 1000;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ComplaintSubmissionState state = ref.watch(complaintSubmissionProvider);
    final String languageCode = ref.watch(localeProvider).languageCode;
    final String languageName =
        SupportedLanguages.all[languageCode] ?? languageCode;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.issueDescription,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.language}: $languageName',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: ValueKey<String>(languageCode),
            initialValue: state.description,
            maxLines: 8,
            maxLength: maxCharacters,
            onChanged: ref.read(complaintSubmissionProvider.notifier).updateDescription,
            decoration: InputDecoration(
              hintText: l10n.issueDescriptionHint,
              counterText: l10n.characterCounter(
                state.description.length,
                maxCharacters,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/submission_type.dart';

class SubmissionTypeSelector extends StatelessWidget {
  const SubmissionTypeSelector({
    required this.selectedType,
    required this.onChanged,
    super.key,
  });

  final SubmissionType selectedType;
  final ValueChanged<SubmissionType> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return SegmentedButton<SubmissionType>(
      segments: <ButtonSegment<SubmissionType>>[
        ButtonSegment<SubmissionType>(
          value: SubmissionType.voice,
          label: Text(l10n.voiceInput),
          icon: const Icon(Icons.mic_rounded),
        ),
        ButtonSegment<SubmissionType>(
          value: SubmissionType.text,
          label: Text(l10n.textInput),
          icon: const Icon(Icons.text_fields_rounded),
        ),
        ButtonSegment<SubmissionType>(
          value: SubmissionType.image,
          label: Text(l10n.imageInput),
          icon: const Icon(Icons.image_rounded),
        ),
      ],
      selected: <SubmissionType>{selectedType},
      onSelectionChanged: (Set<SubmissionType> selection) {
        onChanged(selection.first);
      },
    );
  }
}

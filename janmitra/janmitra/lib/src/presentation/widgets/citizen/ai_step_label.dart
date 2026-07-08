import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/ai_processing_step.dart';

class AiStepLabel {
  AiStepLabel._();

  static String localized(BuildContext context, AiProcessingStepType type) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return switch (type) {
      AiProcessingStepType.detectingLanguage => l10n.detectingLanguage,
      AiProcessingStepType.transcribingVoice => l10n.transcribingVoice,
      AiProcessingStepType.analyzingImage => l10n.analyzingImage,
      AiProcessingStepType.findingDuplicates => l10n.findingDuplicates,
      AiProcessingStepType.calculatingSeverity => l10n.calculatingSeverity,
      AiProcessingStepType.preparingSummary => l10n.preparingSummary,
      AiProcessingStepType.uploadingToFirebase => l10n.uploadingToFirebase,
    };
  }
}

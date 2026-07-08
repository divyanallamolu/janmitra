import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_status.dart';

class ComplaintStatusLabel {
  ComplaintStatusLabel._();

  static String localized(BuildContext context, ComplaintStatus status) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return switch (status) {
      ComplaintStatus.draft => l10n.statusDraft,
      ComplaintStatus.submitted => l10n.statusSubmitted,
      ComplaintStatus.processing => l10n.statusProcessing,
      ComplaintStatus.underReview => l10n.statusUnderReview,
      ComplaintStatus.inProgress => l10n.statusInProgress,
      ComplaintStatus.resolved => l10n.statusResolved,
    };
  }
}

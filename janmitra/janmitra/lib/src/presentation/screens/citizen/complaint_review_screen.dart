import 'dart:io';

import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:janmitra_ai/src/core/constants/supported_languages.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_status.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/ai_processing_provider.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/complaint_submission_provider.dart';
import 'package:janmitra_ai/src/presentation/screens/common/base_screen_scaffold.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/animated_section.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/review_detail_section.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/primary_button.dart';
import 'package:uuid/uuid.dart';

class ComplaintReviewScreen extends ConsumerWidget {
  const ComplaintReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ComplaintSubmissionState state = ref.watch(complaintSubmissionProvider);
    final String languageCode =
        ref.read(complaintSubmissionProvider.notifier).currentLanguageCode();
    final String languageName =
        SupportedLanguages.all[languageCode] ?? languageCode;

    final String description = state.effectiveDescription;
    final String locationSummary = <String>[
      state.location.village,
      state.location.district,
      state.location.state,
    ].where((String part) => part.isNotEmpty).join(', ');

    return BaseScreenScaffold(
      title: l10n.reviewComplaint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (state.imagePath != null)
            AnimatedSection(
              child: ReviewDetailSection(
                title: l10n.imagePreview,
                value: '',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(state.imagePath!),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          if (state.imagePath != null) const SizedBox(height: 12),
          if (state.transcript.isNotEmpty)
            AnimatedSection(
              delayMs: 60,
              child: ReviewDetailSection(
                title: l10n.transcriptPreview,
                value: state.transcript,
              ),
            ),
          if (state.transcript.isNotEmpty) const SizedBox(height: 12),
          AnimatedSection(
            delayMs: 120,
            child: ReviewDetailSection(
              title: l10n.issueDescription,
              value: description,
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSection(
            delayMs: 180,
            child: ReviewDetailSection(
              title: l10n.detectedLocation,
              value: state.location.address.isNotEmpty
                  ? state.location.address
                  : locationSummary,
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSection(
            delayMs: 240,
            child: ReviewDetailSection(
              title: l10n.language,
              value: languageName,
            ),
          ),
          const SizedBox(height: 24),
          AnimatedSection(
            delayMs: 300,
            child: PrimaryButton(
              label: l10n.submit,
              icon: Icons.cloud_upload_rounded,
              onPressed: () {
                final Complaint complaint = Complaint(
                  id: const Uuid().v4(),
                  title: description.length > 48
                      ? '${description.substring(0, 48)}...'
                      : description,
                  description: description,
                  languageCode: languageCode,
                  submissionType: state.selectedType,
                  status: ComplaintStatus.submitted,
                  createdAt: DateTime.now(),
                  transcript: state.transcript,
                  imagePath: state.imagePath,
                  audioPath: state.audioPath,
                  location: state.location,
                );
                ref.read(pendingComplaintProvider.notifier).state = complaint;
                context.go('/ai-processing');
              },
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSection(
            delayMs: 340,
            child: OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.edit_rounded),
              label: Text(l10n.edit),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

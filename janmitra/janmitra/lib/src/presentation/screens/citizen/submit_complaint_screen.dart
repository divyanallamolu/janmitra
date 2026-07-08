import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/submission_type.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/complaint_submission_provider.dart';
import 'package:janmitra_ai/src/presentation/screens/common/base_screen_scaffold.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/animated_section.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/image_picker_panel.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/location_form.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/submission_type_selector.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/text_complaint_field.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/voice_recorder_panel.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/primary_button.dart';

class SubmitComplaintScreen extends ConsumerStatefulWidget {
  const SubmitComplaintScreen({super.key});

  @override
  ConsumerState<SubmitComplaintScreen> createState() =>
      _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState extends ConsumerState<SubmitComplaintScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ComplaintSubmissionState state = ref.read(complaintSubmissionProvider);
      if (!state.hasFetchedLocation) {
        ref.read(complaintSubmissionProvider.notifier).fetchLocation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ComplaintSubmissionState state = ref.watch(complaintSubmissionProvider);
    final ComplaintSubmissionNotifier notifier =
        ref.read(complaintSubmissionProvider.notifier);

    return BaseScreenScaffold(
      title: l10n.submitComplaint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AnimatedSection(
            child: Text(
              l10n.selectSubmissionType,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSection(
            delayMs: 60,
            child: SubmissionTypeSelector(
              selectedType: state.selectedType,
              onChanged: notifier.selectType,
            ),
          ),
          const SizedBox(height: 24),
          AnimatedSection(
            delayMs: 120,
            child: _buildInputPanel(state.selectedType),
          ),
          const SizedBox(height: 24),
          const AnimatedSection(
            delayMs: 180,
            child: LocationForm(),
          ),
          const SizedBox(height: 24),
          AnimatedSection(
            delayMs: 240,
            child: PrimaryButton(
              label: l10n.continueToReview,
              onPressed: state.canProceedToReview
                  ? () => context.go('/citizen/review')
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputPanel(SubmissionType type) {
    return switch (type) {
      SubmissionType.voice => const VoiceRecorderPanel(),
      SubmissionType.text => const TextComplaintField(),
      SubmissionType.image => const ImagePickerPanel(),
    };
  }
}

import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/ai_processing_step.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_status.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/ai_processing_provider.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/citizen_providers.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/complaint_submission_provider.dart';
import 'package:janmitra_ai/src/presentation/screens/common/base_screen_scaffold.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/ai_step_tile.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';

class AiProcessingScreen extends ConsumerStatefulWidget {
  const AiProcessingScreen({super.key});

  @override
  ConsumerState<AiProcessingScreen> createState() => _AiProcessingScreenState();
}

class _AiProcessingScreenState extends ConsumerState<AiProcessingScreen>
    with SingleTickerProviderStateMixin {
  bool _hasSubmitted = false;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _submitIfComplete(List<AiProcessingStep> steps) async {
    if (_hasSubmitted) return;

    final bool allCompleted = steps.isNotEmpty &&
        steps.every((AiProcessingStep step) => step.status == AiStepStatus.completed);

    if (!allCompleted) return;

    _hasSubmitted = true;
    final Complaint? complaint = ref.read(pendingComplaintProvider);
    if (complaint == null) return;

    final intelligence = ref.read(aiProcessingRepositoryProvider).lastIntelligenceResult;

    final Complaint processed = Complaint(
      id: complaint.id,
      title: complaint.title,
      description: complaint.description,
      languageCode: complaint.languageCode,
      submissionType: complaint.submissionType,
      status: ComplaintStatus.processing,
      createdAt: complaint.createdAt,
      transcript: complaint.transcript,
      imagePath: complaint.imagePath,
      imageUrl: intelligence?.imageUrl ?? complaint.imageUrl,
      audioPath: complaint.audioPath,
      audioUrl: intelligence?.audioUrl ?? complaint.audioUrl,
      location: complaint.location,
      severity: intelligence?.severity ?? complaint.severity,
      aiSummary: intelligence?.summaryShort ?? complaint.aiSummary,
      intelligence: intelligence,
    );

    await ref.read(submitComplaintProvider).call(processed);
    ref.read(complaintSubmissionProvider.notifier).reset();
    ref.read(pendingComplaintProvider.notifier).state = null;

    if (!mounted) return;
    context.go('/citizen');
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Complaint? complaint = ref.watch(pendingComplaintProvider);

    if (complaint == null) {
      return BaseScreenScaffold(
        title: l10n.aiProcessingTitle,
        child: Center(child: Text(l10n.noComplaintToProcess)),
      );
    }

    final AsyncValue<List<AiProcessingStep>> stepsAsync =
        ref.watch(aiProcessingStepsProvider(complaint));

    ref.listen<AsyncValue<List<AiProcessingStep>>>(
      aiProcessingStepsProvider(complaint),
      (AsyncValue<List<AiProcessingStep>>? previous,
          AsyncValue<List<AiProcessingStep>> next) {
        next.whenData(_submitIfComplete);
      },
    );

    return BaseScreenScaffold(
      title: l10n.aiProcessingTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GlassCard(
            child: Column(
              children: <Widget>[
                ScaleTransition(
                  scale: Tween<double>(begin: 0.96, end: 1.04).animate(
                    CurvedAnimation(
                      parent: _pulseController,
                      curve: Curves.easeInOut,
                    ),
                  ),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: <Color>[
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.tertiary,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.aiProcessingHeadline,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.aiProcessingSubtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          stepsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (Object error, StackTrace _) => Text(error.toString()),
            data: (List<AiProcessingStep> steps) {
              return Column(
                children: List<Widget>.generate(steps.length, (int index) {
                  return AiStepTile(step: steps[index], index: index);
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

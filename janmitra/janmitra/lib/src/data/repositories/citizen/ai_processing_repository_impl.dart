import 'dart:async';
import 'dart:math';

import 'package:janmitra_ai/src/core/utilities/app_logger.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_analysis_input.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_intelligence.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/ai_processing_step.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/ai/ai_pipeline_failure.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/complaint_intelligence_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/complaint_media_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/ai_processing_repository.dart';

class AiProcessingRepositoryImpl implements AiProcessingRepository {
  AiProcessingRepositoryImpl(
    this._mediaRepository,
    this._intelligenceRepository,
  );

  final ComplaintMediaRepository _mediaRepository;
  final ComplaintIntelligenceRepository _intelligenceRepository;

  ComplaintIntelligence? _lastIntelligenceResult;

  @override
  ComplaintIntelligence? get lastIntelligenceResult => _lastIntelligenceResult;

  @override
  Stream<List<AiProcessingStep>> processComplaint(Complaint complaint) async* {
    _lastIntelligenceResult = null;

    final List<AiProcessingStepType> stepTypes = _resolveSteps(complaint);
    List<AiProcessingStep> steps = stepTypes
        .map(
          (AiProcessingStepType type) => AiProcessingStep(
            type: type,
            status: AiStepStatus.pending,
          ),
        )
        .toList();

    yield List<AiProcessingStep>.from(steps);

    try {
      String? imageUrl = complaint.imageUrl;
      String? audioUrl = complaint.audioUrl;

      steps = await _runStep(
        steps,
        AiProcessingStepType.uploadingToFirebase,
        () async {
          if (complaint.imagePath != null && complaint.imagePath!.isNotEmpty) {
            imageUrl = await _mediaRepository.uploadImage(
              complaintId: complaint.id,
              localPath: complaint.imagePath!,
            );
          }
          if (complaint.audioPath != null && complaint.audioPath!.isNotEmpty) {
            audioUrl = await _mediaRepository.uploadAudio(
              complaintId: complaint.id,
              localPath: complaint.audioPath!,
            );
          }
        },
      );
      yield List<AiProcessingStep>.from(steps);

      ComplaintIntelligence? intelligence;
      int retries = 2;
      
      while (retries >= 0) {
        try {
          // Set all remaining steps to active since backend handles them all at once
          steps = steps.map((s) => s.status == AiStepStatus.pending ? s.copyWith(status: AiStepStatus.active) : s).toList();
          yield List<AiProcessingStep>.from(steps);

          intelligence = await _intelligenceRepository.analyzeComplaint(
            ComplaintAnalysisInput(
              complaintId: complaint.id,
              languageCode: complaint.languageCode,
              text: complaint.hasTextInput ? complaint.description : null,
              transcript: complaint.hasVoiceInput ? complaint.transcript : null,
              imageUrl: imageUrl,
              audioUrl: audioUrl,
              location: complaint.location,
            ),
          );
          break; // success
        } catch (e) {
          if (retries == 0) rethrow;
          final int attempt = 2 - retries;
          retries--;
          appLogger.w('AI pipeline attempt failed, retrying in 2^$attempt sec. Error: $e');
          await Future<void>.delayed(Duration(milliseconds: (pow(2, attempt) * 1000).toInt()));
        }
      }

      if (intelligence != null) {
        // Mark remaining steps as completed sequentially for UX, or all at once.
        for (final AiProcessingStepType type in stepTypes) {
          if (type == AiProcessingStepType.uploadingToFirebase) continue;
          
          final int index = steps.indexWhere((AiProcessingStep step) => step.type == type);
          if (index != -1) {
            final List<AiProcessingStep> activeSteps = List<AiProcessingStep>.from(steps);
            activeSteps[index] = activeSteps[index].copyWith(status: AiStepStatus.completed);
            steps = activeSteps;
            yield List<AiProcessingStep>.from(steps);
            await Future<void>.delayed(const Duration(milliseconds: 200)); // slight UX delay
          }
        }

        _lastIntelligenceResult = ComplaintIntelligence(
          language: intelligence.language,
          detectedLanguageCode: intelligence.detectedLanguageCode,
          originalText: intelligence.originalText,
          translatedText: intelligence.translatedText,
          category: intelligence.category,
          subcategory: intelligence.subcategory,
          severity: intelligence.severity,
          priorityScore: intelligence.priorityScore,
          sentiment: intelligence.sentiment,
          summaryShort: intelligence.summaryShort,
          summaryMedium: intelligence.summaryMedium,
          recommendation: intelligence.recommendation,
          confidence: intelligence.confidence,
          analyzedAt: intelligence.analyzedAt,
          duplicateCluster: intelligence.duplicateCluster,
          similarityScore: intelligence.similarityScore,
          priorityExplanation: intelligence.priorityExplanation,
          imageAnalysis: intelligence.imageAnalysis,
          imageUrl: imageUrl,
          audioUrl: audioUrl,
        );

        await _intelligenceRepository.saveIntelligence(
          complaintId: complaint.id,
          intelligence: _lastIntelligenceResult!,
        );
      }
    } on NetworkAiFailure catch (error, stackTrace) {
      appLogger.e('Network issue in AI pipeline', error: error, stackTrace: stackTrace);
      steps = steps.map((s) => s.status == AiStepStatus.active ? s.copyWith(status: AiStepStatus.failed) : s).toList();
      yield List<AiProcessingStep>.from(steps);
      throw Exception('Network issue detected. Please check your connection and try again.');
    } on SpeechAiFailure catch (error, stackTrace) {
      appLogger.e('Speech processing failed', error: error, stackTrace: stackTrace);
      steps = steps.map((s) => s.status == AiStepStatus.active ? s.copyWith(status: AiStepStatus.failed) : s).toList();
      yield List<AiProcessingStep>.from(steps);
      throw Exception('Failed to process audio. Please try again or type your complaint.');
    } catch (error, stackTrace) {
      appLogger.e('AI pipeline failed', error: error, stackTrace: stackTrace);
      steps = steps.map((s) => s.status == AiStepStatus.active ? s.copyWith(status: AiStepStatus.failed) : s).toList();
      yield List<AiProcessingStep>.from(steps);
      throw Exception('An unexpected error occurred during processing. Please try again.');
    }
  }

  List<AiProcessingStepType> _resolveSteps(Complaint complaint) {
    return <AiProcessingStepType>[
      AiProcessingStepType.uploadingToFirebase,
      AiProcessingStepType.detectingLanguage,
      if (complaint.hasVoiceInput) AiProcessingStepType.transcribingVoice,
      if (complaint.hasImageInput) AiProcessingStepType.analyzingImage,
      AiProcessingStepType.findingDuplicates,
      AiProcessingStepType.calculatingSeverity,
      AiProcessingStepType.preparingSummary,
    ];
  }

  Future<List<AiProcessingStep>> _runStep(
    List<AiProcessingStep> steps,
    AiProcessingStepType type,
    Future<void> Function() action,
  ) async {
    final int index = steps.indexWhere((AiProcessingStep step) => step.type == type);
    if (index == -1) return steps;

    final List<AiProcessingStep> activeSteps = List<AiProcessingStep>.from(steps);
    activeSteps[index] = activeSteps[index].copyWith(status: AiStepStatus.active);
    steps = activeSteps;

    await action();

    activeSteps[index] = activeSteps[index].copyWith(status: AiStepStatus.completed);
    return List<AiProcessingStep>.from(activeSteps);
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/citizen_providers.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/complaint_submission_provider.dart';

class VoiceRecordingState {
  const VoiceRecordingState({
    this.isRecording = false,
    this.elapsed = Duration.zero,
    this.amplitude = 0.1,
    this.audioPath,
    this.isTranscribing = false,
  });

  final bool isRecording;
  final Duration elapsed;
  final double amplitude;
  final String? audioPath;
  final bool isTranscribing;

  VoiceRecordingState copyWith({
    bool? isRecording,
    Duration? elapsed,
    double? amplitude,
    String? audioPath,
    bool? isTranscribing,
  }) {
    return VoiceRecordingState(
      isRecording: isRecording ?? this.isRecording,
      elapsed: elapsed ?? this.elapsed,
      amplitude: amplitude ?? this.amplitude,
      audioPath: audioPath ?? this.audioPath,
      isTranscribing: isTranscribing ?? this.isTranscribing,
    );
  }
}

class VoiceRecordingNotifier extends StateNotifier<VoiceRecordingState> {
  VoiceRecordingNotifier(this._ref) : super(const VoiceRecordingState()) {
    _amplitudeSubscription = _ref
        .read(voiceRecordingRepositoryProvider)
        .amplitudeStream()
        .listen((double value) {
      if (mounted) {
        state = state.copyWith(amplitude: value);
      }
    });
  }

  final Ref _ref;
  Timer? _timer;
  StreamSubscription<double>? _amplitudeSubscription;

  Future<void> startRecording() async {
    await _ref.read(voiceRecordingRepositoryProvider).startRecording();
    state = const VoiceRecordingState(isRecording: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(elapsed: state.elapsed + const Duration(seconds: 1));
    });
  }

  Future<void> stopRecording() async {
    _timer?.cancel();
    final String path =
        await _ref.read(voiceRecordingRepositoryProvider).stopRecording();
    state = state.copyWith(
      isRecording: false,
      audioPath: path,
      isTranscribing: true,
    );

    final String transcript = await _ref
        .read(voiceRecordingRepositoryProvider)
        .transcribeAudio(path);

    _ref.read(complaintSubmissionProvider.notifier).updateTranscript(transcript);
    _ref.read(complaintSubmissionProvider.notifier).updateAudioPath(path);

    state = state.copyWith(isTranscribing: false);
  }

  Future<void> cancelRecording() async {
    _timer?.cancel();
    await _ref.read(voiceRecordingRepositoryProvider).cancelRecording();
    state = const VoiceRecordingState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeSubscription?.cancel();
    super.dispose();
  }
}

final StateNotifierProvider<VoiceRecordingNotifier, VoiceRecordingState>
    voiceRecordingProvider =
    StateNotifierProvider<VoiceRecordingNotifier, VoiceRecordingState>(
  (Ref ref) {
    return VoiceRecordingNotifier(ref);
  },
);


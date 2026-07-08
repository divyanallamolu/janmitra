import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/complaint_submission_provider.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/voice_recording_provider.dart';
import 'package:janmitra_ai/src/presentation/widgets/citizen/waveform_animation.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';

class VoiceRecorderPanel extends ConsumerWidget {
  const VoiceRecorderPanel({super.key});

  String _formatDuration(Duration duration) {
    final String minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final String seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final VoiceRecordingState voiceState = ref.watch(voiceRecordingProvider);
    final ComplaintSubmissionState submission =
        ref.watch(complaintSubmissionProvider);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return GlassCard(
      child: Column(
        children: <Widget>[
          WaveformAnimation(
            amplitude: voiceState.amplitude,
            isActive: voiceState.isRecording,
          ),
          const SizedBox(height: 16),
          Text(
            '${l10n.recordingTimer}: ${_formatDuration(voiceState.elapsed)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () async {
              if (voiceState.isRecording) {
                await ref.read(voiceRecordingProvider.notifier).stopRecording();
              } else {
                await ref.read(voiceRecordingProvider.notifier).startRecording();
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: voiceState.isRecording ? 88 : 76,
              height: voiceState.isRecording ? 88 : 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: <Color>[
                    scheme.primary,
                    scheme.tertiary,
                  ],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.35),
                    blurRadius: voiceState.isRecording ? 24 : 12,
                    spreadRadius: voiceState.isRecording ? 2 : 0,
                  ),
                ],
              ),
              child: Icon(
                voiceState.isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            voiceState.isRecording ? l10n.stopRecording : l10n.startRecording,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          if (voiceState.isTranscribing) ...<Widget>[
            const SizedBox(height: 20),
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(l10n.transcribingVoice),
          ],
          if (submission.transcript.isNotEmpty) ...<Widget>[
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.transcriptPreview,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(submission.transcript),
            ),
          ],
        ],
      ),
    );
  }
}

import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class VoiceRecordingDataSource {
  VoiceRecordingDataSource(this._recorder);

  final AudioRecorder _recorder;
  final StreamController<double> _amplitudeController =
      StreamController<double>.broadcast();
  Timer? _amplitudeTimer;
  String? _currentPath;

  Stream<double> amplitudeStream() => _amplitudeController.stream;

  Future<void> startRecording() async {
    final Directory directory = await getTemporaryDirectory();
    _currentPath =
        '${directory.path}/janmitra_voice_${DateTime.now().millisecondsSinceEpoch}.amr';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.amrWb,
        sampleRate: 16000,
      ),
      path: _currentPath!,
    );

    _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 80), (_) async {
      final Amplitude amplitude = await _recorder.getAmplitude();
      final double normalized =
          ((amplitude.current + 50) / 50).clamp(0.08, 1.0);
      _amplitudeController.add(normalized);
    });
  }

  Future<String> stopRecording() async {
    _amplitudeTimer?.cancel();
    final String? path = await _recorder.stop();
    _amplitudeController.add(0.08);
    return path ?? _currentPath ?? '';
  }

  Future<void> cancelRecording() async {
    _amplitudeTimer?.cancel();
    await _recorder.stop();
    _amplitudeController.add(0.08);
    _currentPath = null;
  }

  Future<String> transcribeAudio(String audioPath) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return 'Transcript preview: Citizen reported road damage and water logging '
        'near the local market. Immediate repair is requested.';
  }

  void dispose() {
    _amplitudeTimer?.cancel();
    _amplitudeController.close();
  }
}

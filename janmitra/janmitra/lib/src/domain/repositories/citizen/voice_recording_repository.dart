abstract class VoiceRecordingRepository {
  Future<void> startRecording();
  Future<String> stopRecording();
  Future<void> cancelRecording();
  Stream<double> amplitudeStream();
  Future<String> transcribeAudio(String audioPath);
}

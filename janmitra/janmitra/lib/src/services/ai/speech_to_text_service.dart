/// Server-side Google Cloud Speech-to-Text integration.
/// Speech recognition runs in Firebase Cloud Functions during [analyzeComplaint].
class SpeechToTextService {
  const SpeechToTextService();

  Future<String> transcribeAudio(String audioPath) async {
    throw UnsupportedError(
      'Speech-to-Text is processed server-side via analyzeComplaint Cloud Function.',
    );
  }
}

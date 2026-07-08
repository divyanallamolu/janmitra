/// Server-side Google Cloud Translation integration.
/// Translation runs in Firebase Cloud Functions during [analyzeComplaint].
class TranslationService {
  const TranslationService();

  Future<String> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    throw UnsupportedError(
      'Translation is processed server-side via analyzeComplaint Cloud Function.',
    );
  }
}

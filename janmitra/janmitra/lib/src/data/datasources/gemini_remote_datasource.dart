import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:janmitra_ai/src/core/utilities/app_logger.dart';

class GeminiRemoteDataSource {
  late GenerativeModel _model;

  GeminiRemoteDataSource() {
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    _model = GenerativeModel(model: 'gemini-1.5-pro', apiKey: apiKey);
  }

  Future<String> generateContent(String prompt) async {
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No recommendation available.';
    } catch (e) {
      appLogger.e('Gemini API Error: $e');
      return 'Error generating AI content.';
    }
  }
}

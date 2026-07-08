import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:janmitra_ai/src/core/utilities/app_logger.dart';
import 'package:janmitra_ai/src/data/models/ai/complaint_intelligence_model.dart';
import 'package:janmitra_ai/src/domain/entities/ai/ai_pipeline_failure.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_analysis_input.dart';

class CloudFunctionsDataSource {
  CloudFunctionsDataSource(this._functions);

  final FirebaseFunctions _functions;

  Future<ComplaintIntelligenceModel> analyzeComplaint(
    ComplaintAnalysisInput input,
  ) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable(
        'analyzeComplaint',
        options: HttpsCallableOptions(
          timeout: const Duration(minutes: 3),
        ),
      );

      final HttpsCallableResult<Map<String, dynamic>> result =
          await callable.call<Map<String, dynamic>>(_buildPayload(input));

      final Map<String, dynamic> data = result.data;
      if (data.isEmpty) {
        throw const InvalidJsonAiFailure('Empty response from analyzeComplaint.');
      }

      return ComplaintIntelligenceModel.fromJson(data);
    } on FirebaseFunctionsException catch (error, stackTrace) {
      appLogger.e('analyzeComplaint failed', error: error, stackTrace: stackTrace);
      throw _mapFunctionsError(error);
    } on SocketException catch (error) {
      throw NetworkAiFailure(error.message);
    } catch (error) {
      if (error is AiPipelineFailure) rethrow;
      throw UnknownAiFailure(error.toString());
    }
  }

  Map<String, dynamic> _buildPayload(ComplaintAnalysisInput input) {
    return <String, dynamic>{
      'complaintId': input.complaintId,
      'languageCode': input.languageCode,
      'text': input.text,
      'transcript': input.transcript,
      'imageUrl': input.imageUrl,
      'audioUrl': input.audioUrl,
      'hasVoice': input.hasVoice,
      'hasText': input.hasText,
      'hasImage': input.hasImage,
      'location': <String, dynamic>{
        'latitude': input.location.latitude,
        'longitude': input.location.longitude,
        'address': input.location.address,
        'village': input.location.village,
        'district': input.location.district,
        'state': input.location.state,
      },
      if (input.contextualDatasets != null && input.contextualDatasets!.hasAny)
        'contextualDatasets': <String, dynamic>{
          if (input.contextualDatasets!.population != null)
            'population': input.contextualDatasets!.population,
          if (input.contextualDatasets!.hospitals != null)
            'hospitals': input.contextualDatasets!.hospitals,
          if (input.contextualDatasets!.schools != null)
            'schools': input.contextualDatasets!.schools,
          if (input.contextualDatasets!.roads != null)
            'roads': input.contextualDatasets!.roads,
          if (input.contextualDatasets!.demographics != null)
            'demographics': input.contextualDatasets!.demographics,
          if (input.contextualDatasets!.publicInfrastructure != null)
            'publicInfrastructure': input.contextualDatasets!.publicInfrastructure,
          if (input.contextualDatasets!.historicalComplaints != null)
            'historicalComplaints': input.contextualDatasets!.historicalComplaints,
        },
    };
  }

  AiPipelineFailure _mapFunctionsError(FirebaseFunctionsException error) {
    final String code = error.code;
    final String message = error.message ?? 'Cloud Function failed.';

    return switch (code) {
      'unavailable' || 'deadline-exceeded' => NetworkAiFailure(message),
      'invalid-argument' => InvalidJsonAiFailure(message),
      'internal' when message.toLowerCase().contains('gemini') =>
        GeminiAiFailure(message),
      'internal' when message.toLowerCase().contains('speech') =>
        SpeechAiFailure(message),
      'internal' when message.toLowerCase().contains('translation') =>
        TranslationAiFailure(message),
      'internal' when message.toLowerCase().contains('vision') =>
        VisionAiFailure(message),
      'internal' when message.toLowerCase().contains('storage') =>
        StorageAiFailure(message),
      _ => UnknownAiFailure(message),
    };
  }
}

sealed class AiPipelineFailure implements Exception {
  const AiPipelineFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class NetworkAiFailure extends AiPipelineFailure {
  const NetworkAiFailure(super.message);
}

class GeminiAiFailure extends AiPipelineFailure {
  const GeminiAiFailure(super.message);
}

class InvalidJsonAiFailure extends AiPipelineFailure {
  const InvalidJsonAiFailure(super.message);
}

class TranslationAiFailure extends AiPipelineFailure {
  const TranslationAiFailure(super.message);
}

class SpeechAiFailure extends AiPipelineFailure {
  const SpeechAiFailure(super.message);
}

class VisionAiFailure extends AiPipelineFailure {
  const VisionAiFailure(super.message);
}

class StorageAiFailure extends AiPipelineFailure {
  const StorageAiFailure(super.message);
}

class UnknownAiFailure extends AiPipelineFailure {
  const UnknownAiFailure(super.message);
}

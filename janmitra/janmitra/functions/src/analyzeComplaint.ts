import * as logger from "firebase-functions/logger";
import {onCall, HttpsError} from "firebase-functions/v2/https";
import {AnalyzeComplaintRequest} from "./types/complaintIntelligence";
import {transcribeAudioFromUrl} from "./services/speechService";
import {detectAndTranslate} from "./services/translationService";
import {analyzeImageWithGemini} from "./services/visionService";
import {analyzeWithGemini} from "./services/geminiService";

function composeOriginalText(request: AnalyzeComplaintRequest, transcript: string): string {
  const chunks = [request.text, request.transcript, transcript]
    .filter((value) => value && value.trim().length > 0)
    .map((value) => value!.trim());

  return chunks.join("\n");
}

export const analyzeComplaint = onCall(
  {
    timeoutSeconds: 300,
    memory: "1GiB",
    secrets: ["GEMINI_API_KEY"],
    enforceAppCheck: false,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "User must be authenticated.");
    }

    const payload = request.data as AnalyzeComplaintRequest;

    if (!payload?.complaintId) {
      throw new HttpsError("invalid-argument", "complaintId is required.");
    }

    logger.info("analyzeComplaint started", {
      complaintId: payload.complaintId,
      hasVoice: payload.hasVoice,
      hasText: payload.hasText,
      hasImage: payload.hasImage,
    });

    try {
      let transcript = payload.transcript ?? "";
      let detectedLanguageCode = payload.languageCode ?? "en";

      if (payload.hasVoice && payload.audioUrl) {
        try {
          const speech = await transcribeAudioFromUrl(payload.audioUrl, payload.languageCode);
          transcript = speech.transcript;
          detectedLanguageCode = speech.detectedLanguageCode;
        } catch (speechError) {
          logger.warn("Speech-to-Text failed, falling back to client transcript", {
            complaintId: payload.complaintId,
            error: String(speechError),
          });
          if (!payload.transcript) {
            throw new HttpsError("internal", `Speech processing failed: ${String(speechError)}`);
          }
        }
      }

      const originalText = composeOriginalText(payload, transcript);
      if (!originalText && !payload.hasImage) {
        throw new HttpsError("invalid-argument", "No analyzable complaint content provided.");
      }

      const translation = originalText
        ? await detectAndTranslate(originalText, detectedLanguageCode)
        : {
          detectedLanguage: "English",
          detectedLanguageCode,
          translatedText: "",
        };

      let imageAnalysis;
      if (payload.hasImage && payload.imageUrl) {
        imageAnalysis = await analyzeImageWithGemini(payload.imageUrl);
      }

      const intelligence = await analyzeWithGemini({
        request: payload,
        originalText: originalText || imageAnalysis?.description || "",
        translatedText: translation.translatedText || originalText,
        language: translation.detectedLanguage,
        detectedLanguageCode: translation.detectedLanguageCode,
        imageAnalysis,
      });

      logger.info("analyzeComplaint completed", {
        complaintId: payload.complaintId,
        category: intelligence.category,
        severity: intelligence.severity,
        priorityScore: intelligence.priorityScore,
      });

      return intelligence;
    } catch (error) {
      logger.error("analyzeComplaint failed", {
        complaintId: payload.complaintId,
        error: String(error),
      });

      const message = error instanceof Error ? error.message : "Unknown AI failure";

      if (message.toLowerCase().includes("gemini")) {
        throw new HttpsError("internal", `Gemini processing failed: ${message}`);
      }
      if (message.toLowerCase().includes("speech")) {
        throw new HttpsError("internal", `Speech processing failed: ${message}`);
      }
      if (message.toLowerCase().includes("translation")) {
        throw new HttpsError("internal", `Translation failed: ${message}`);
      }
      if (message.toLowerCase().includes("vision") || message.toLowerCase().includes("image")) {
        throw new HttpsError("internal", `Vision processing failed: ${message}`);
      }
      if (message.toLowerCase().includes("json")) {
        throw new HttpsError("invalid-argument", message);
      }

      throw new HttpsError("internal", message);
    }
  },
);

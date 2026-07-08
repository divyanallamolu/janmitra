import {SpeechClient} from "@google-cloud/speech";
import fetch from "node-fetch";

const speechClient = new SpeechClient();

const INDIAN_LANGUAGE_CODES = new Set([
  "en-IN", "hi-IN", "te-IN", "ta-IN", "kn-IN", "ml-IN", "mr-IN", "gu-IN",
  "pa-IN", "bn-IN", "or-IN", "ur-IN", "as-IN", "kok-IN", "mni-IN", "ne-IN",
  "brx-IN", "doi-IN", "ks-IN", "sat-IN", "mai-IN", "sd-IN",
]);

function mapLanguageCode(code?: string): string {
  if (!code) return "en-IN";
  const normalized = code.length === 2 ? `${code}-IN` : code;
  return INDIAN_LANGUAGE_CODES.has(normalized) ? normalized : "en-IN";
}

export async function transcribeAudioFromUrl(
  audioUrl: string,
  languageCode?: string,
): Promise<{transcript: string; detectedLanguageCode: string}> {
  const response = await fetch(audioUrl);
  if (!response.ok) {
    throw new Error(`Failed to download audio for Speech-to-Text: ${response.statusText}`);
  }

  const audioBytes = Buffer.from(await response.arrayBuffer()).toString("base64");
  const primaryLanguage = mapLanguageCode(languageCode);

  const [result] = await speechClient.recognize({
    audio: {content: audioBytes},
    config: {
      encoding: "AMR_WB" as const,
      sampleRateHertz: 16000,
      languageCode: primaryLanguage,
      alternativeLanguageCodes: Array.from(INDIAN_LANGUAGE_CODES).slice(0, 4),
      enableAutomaticPunctuation: true,
      model: "default",
    },
  });

  const transcript = result.results
    ?.map((item) => item.alternatives?.[0]?.transcript ?? "")
    .join(" ")
    .trim();

  if (!transcript) {
    throw new Error("Speech-to-Text returned an empty transcript.");
  }

  return {
    transcript,
    detectedLanguageCode: primaryLanguage.split("-")[0],
  };
}

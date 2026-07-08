import {v2} from "@google-cloud/translate";

const translateClient = new v2.Translate();

export async function detectAndTranslate(
  text: string,
  hintLanguageCode?: string,
): Promise<{
  detectedLanguage: string;
  detectedLanguageCode: string;
  translatedText: string;
}> {
  const [detections] = await translateClient.detect(text);
  const detection = Array.isArray(detections) ? detections[0] : detections;
  const detectedLanguageCode = (detection.language as string | undefined) ?? hintLanguageCode ?? "en";

  if (detectedLanguageCode === "en") {
    return {
      detectedLanguage: "English",
      detectedLanguageCode,
      translatedText: text,
    };
  }

  const [translation] = await translateClient.translate(text, "en");
  const translatedText = Array.isArray(translation) ? translation[0] : translation;

  const languageNames: Record<string, string> = {
    hi: "Hindi", te: "Telugu", ta: "Tamil", kn: "Kannada", ml: "Malayalam",
    mr: "Marathi", gu: "Gujarati", pa: "Punjabi", bn: "Bengali", or: "Odia",
    ur: "Urdu", as: "Assamese", kok: "Konkani", mni: "Manipuri", ne: "Nepali",
    brx: "Bodo", doi: "Dogri", ks: "Kashmiri", sat: "Santali", mai: "Maithili",
    sd: "Sindhi", en: "English",
  };

  return {
    detectedLanguage: languageNames[detectedLanguageCode] ?? detectedLanguageCode,
    detectedLanguageCode,
    translatedText,
  };
}

import {google} from "@google-cloud/speech/build/protos/protos";

type AudioEncoding = google.cloud.speech.v1.RecognitionConfig.AudioEncoding;

export interface AudioFormatConfig {
  encoding?: AudioEncoding;
  sampleRateHertz?: number;
}

/**
 * Resolves Speech-to-Text config from URL and content-type.
 * Flutter `record` package writes AAC-LC in .m4a containers — these must not
 * use a fixed MP3 encoding.
 */
export function resolveAudioFormat(
  audioUrl: string,
  contentType: string | null,
): AudioFormatConfig {
  const lowerUrl = audioUrl.toLowerCase();
  const mime = (contentType ?? "").toLowerCase();

  if (
    lowerUrl.endsWith(".m4a") ||
    lowerUrl.endsWith(".aac") ||
    lowerUrl.endsWith(".mp4") ||
    mime.includes("mp4") ||
    mime.includes("aac") ||
    mime.includes("m4a")
  ) {
    return {};
  }

  if (lowerUrl.endsWith(".mp3") || mime.includes("mpeg") || mime.includes("mp3")) {
    return {
      encoding: google.cloud.speech.v1.RecognitionConfig.AudioEncoding.MP3,
      sampleRateHertz: 16000,
    };
  }

  if (lowerUrl.endsWith(".wav") || mime.includes("wav")) {
    return {
      encoding: google.cloud.speech.v1.RecognitionConfig.AudioEncoding.LINEAR16,
      sampleRateHertz: 16000,
    };
  }

  if (lowerUrl.endsWith(".flac") || mime.includes("flac")) {
    return {
      encoding: google.cloud.speech.v1.RecognitionConfig.AudioEncoding.FLAC,
      sampleRateHertz: 16000,
    };
  }

  if (lowerUrl.endsWith(".ogg") || mime.includes("ogg")) {
    return {
      encoding: google.cloud.speech.v1.RecognitionConfig.AudioEncoding.OGG_OPUS,
      sampleRateHertz: 48000,
    };
  }

  if (lowerUrl.endsWith(".webm") || mime.includes("webm")) {
    return {
      encoding: google.cloud.speech.v1.RecognitionConfig.AudioEncoding.WEBM_OPUS,
      sampleRateHertz: 48000,
    };
  }

  return {};
}

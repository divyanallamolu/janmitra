import {GoogleGenerativeAI} from "@google/generative-ai";
import {AnalyzeComplaintRequest, ComplaintIntelligence} from "../types/complaintIntelligence";
import {extractJsonObject, parseComplaintIntelligence} from "./jsonValidator";

const CATEGORIES = [
  "Road Infrastructure", "Healthcare", "Education", "Water Supply", "Drainage",
  "Electricity", "Garbage", "Agriculture", "Public Safety", "Transport",
  "Government Services", "Other",
];

function buildPrompt(input: {
  originalText: string;
  translatedText: string;
  language: string;
  location?: AnalyzeComplaintRequest["location"];
  imageAnalysis?: Record<string, unknown>;
  contextualDatasets?: Record<string, unknown>;
}): string {
  return `You are JanMitra AI, a constituency decision support intelligence engine for Indian MPs.

Analyze the citizen complaint and return STRICT JSON only. Never return markdown or prose.

Categories: ${CATEGORIES.join(", ")}
Severity: Low, Medium, High, Critical
Sentiment: Positive, Neutral, Negative, Urgent
Priority score: 0-100 considering severity, urgency, citizen wording, public risk, infrastructure impact.

Original language: ${input.language}
Original text: ${input.originalText}
Translated text (processing language): ${input.translatedText}
Location: ${JSON.stringify(input.location ?? {})}
Image analysis: ${JSON.stringify(input.imageAnalysis ?? null)}
Optional contextual datasets (may be null): ${JSON.stringify(input.contextualDatasets ?? null)}

Perform:
- issue classification and sub-category
- sentiment analysis
- severity detection
- duplicate cluster id using semantic similarity (format: category_cluster_##)
- similarityScore between 0 and 1
- short summary, medium summary, one-line recommendation
- priorityExplanation
- confidence percentage for the overall analysis

Return JSON schema:
{
  "language": "string",
  "detectedLanguageCode": "string",
  "originalText": "string",
  "translatedText": "string",
  "category": "string",
  "subcategory": "string",
  "severity": "Low|Medium|High|Critical",
  "priorityScore": 0,
  "sentiment": "Positive|Neutral|Negative|Urgent",
  "summaryShort": "string",
  "summaryMedium": "string",
  "recommendation": "string",
  "confidence": 0,
  "duplicateCluster": "string",
  "similarityScore": 0,
  "priorityExplanation": "string"
}`;
}

async function callGeminiWithRetry(prompt: string, retries = 2): Promise<string> {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    throw new Error("GEMINI_API_KEY is not configured.");
  }

  const genAI = new GoogleGenerativeAI(apiKey);
  const model = genAI.getGenerativeModel({
    model: "gemini-2.5-flash",
    generationConfig: {
      temperature: 0.2,
      responseMimeType: "application/json",
    },
  });

  let lastError: unknown;
  for (let attempt = 0; attempt <= retries; attempt++) {
    try {
      const result = await model.generateContent(prompt);
      return result.response.text();
    } catch (error) {
      lastError = error;
      if (attempt < retries) {
        await new Promise((resolve) => setTimeout(resolve, 800 * (attempt + 1)));
      }
    }
  }

  throw new Error(`Gemini request failed: ${String(lastError)}`);
}

export async function analyzeWithGemini(params: {
  request: AnalyzeComplaintRequest;
  originalText: string;
  translatedText: string;
  language: string;
  detectedLanguageCode: string;
  imageAnalysis?: Record<string, unknown>;
}): Promise<ComplaintIntelligence> {
  const prompt = buildPrompt({
    originalText: params.originalText,
    translatedText: params.translatedText,
    language: params.language,
    location: params.request.location,
    imageAnalysis: params.imageAnalysis,
    contextualDatasets: params.request.contextualDatasets,
  });

  const raw = await callGeminiWithRetry(prompt);
  const jsonText = extractJsonObject(raw);
  const parsed = parseComplaintIntelligence(JSON.parse(jsonText));

  return {
    ...parsed,
    language: params.language,
    detectedLanguageCode: params.detectedLanguageCode,
    originalText: params.originalText,
    translatedText: params.translatedText,
    summary: parsed.summaryShort,
    imageUrl: params.request.imageUrl,
    audioUrl: params.request.audioUrl,
    imageAnalysis: params.imageAnalysis
      ? {
        issueType: String(params.imageAnalysis.issueType ?? "Other"),
        severity: String(params.imageAnalysis.severity ?? "Medium"),
        description: String(params.imageAnalysis.description ?? ""),
        confidence: Number(params.imageAnalysis.confidence ?? 0),
        detectedIssues: Array.isArray(params.imageAnalysis.detectedIssues)
          ? params.imageAnalysis.detectedIssues.map(String)
          : [],
      }
      : parsed.imageAnalysis,
    analyzedAt: new Date().toISOString(),
  };
}

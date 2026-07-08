import {GoogleGenerativeAI} from "@google/generative-ai";
import fetch from "node-fetch";

const VISION_ISSUE_TYPES = [
  "Broken Roads", "Garbage", "Water Leakage", "Flooding", "Damaged Schools",
  "Hospitals", "Street Lights", "Electricity Problems", "Drainage",
  "Public Buildings", "Trees", "Pollution", "Construction Damage", "Illegal Dumping",
];

export async function analyzeImageWithGemini(
  imageUrl: string,
): Promise<{
  issueType: string;
  severity: string;
  description: string;
  confidence: number;
  detectedIssues: string[];
}> {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    throw new Error("GEMINI_API_KEY is not configured.");
  }

  const response = await fetch(imageUrl);
  if (!response.ok) {
    throw new Error(`Failed to download image for Vision analysis: ${response.statusText}`);
  }

  const mimeType = response.headers.get("content-type") ?? "image/jpeg";
  const imageBase64 = Buffer.from(await response.arrayBuffer()).toString("base64");

  const genAI = new GoogleGenerativeAI(apiKey);
  const model = genAI.getGenerativeModel({model: "gemini-2.5-flash"});

  const prompt = `Analyze this civic infrastructure image for an Indian constituency complaint.
Detect among: ${VISION_ISSUE_TYPES.join(", ")}.
Return STRICT JSON only:
{
  "issueType": "string",
  "severity": "Low|Medium|High|Critical",
  "description": "string",
  "confidence": 0-100,
  "detectedIssues": ["string"]
}`;

  const result = await model.generateContent([
    {text: prompt},
    {inlineData: {mimeType, data: imageBase64}},
  ]);

  const raw = result.response.text();
  const jsonStart = raw.indexOf("{");
  const jsonEnd = raw.lastIndexOf("}");
  const json = JSON.parse(raw.slice(jsonStart, jsonEnd + 1));

  return {
    issueType: json.issueType ?? "Other",
    severity: json.severity ?? "Medium",
    description: json.description ?? "",
    confidence: Number(json.confidence ?? 0),
    detectedIssues: Array.isArray(json.detectedIssues) ? json.detectedIssues : [],
  };
}

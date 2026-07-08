import {ComplaintIntelligence, ComplaintIntelligenceSchema} from "../types/complaintIntelligence";

export function parseComplaintIntelligence(payload: unknown): ComplaintIntelligence {
  const parsed = ComplaintIntelligenceSchema.safeParse(payload);
  if (!parsed.success) {
    throw new Error(`Invalid Gemini JSON: ${parsed.error.message}`);
  }
  return parsed.data;
}

export function extractJsonObject(raw: string): string {
  const fenced = raw.match(/```json\s*([\s\S]*?)```/i);
  if (fenced?.[1]) {
    return fenced[1].trim();
  }

  const start = raw.indexOf("{");
  const end = raw.lastIndexOf("}");
  if (start >= 0 && end > start) {
    return raw.slice(start, end + 1);
  }

  throw new Error("Gemini response did not contain JSON.");
}

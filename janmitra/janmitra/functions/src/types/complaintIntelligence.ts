import {z} from "zod";

export const ComplaintIntelligenceSchema = z.object({
  language: z.string(),
  detectedLanguageCode: z.string(),
  originalText: z.string(),
  translatedText: z.string(),
  category: z.string(),
  subcategory: z.string(),
  severity: z.enum(["Low", "Medium", "High", "Critical"]),
  priorityScore: z.number().min(0).max(100),
  sentiment: z.enum(["Positive", "Neutral", "Negative", "Urgent"]),
  summaryShort: z.string(),
  summaryMedium: z.string(),
  summary: z.string().optional(),
  recommendation: z.string(),
  confidence: z.number().min(0).max(100),
  duplicateCluster: z.string().optional(),
  similarityScore: z.number().min(0).max(1).optional(),
  priorityExplanation: z.string().optional(),
  imageAnalysis: z
    .object({
      issueType: z.string(),
      severity: z.string(),
      description: z.string(),
      confidence: z.number(),
      detectedIssues: z.array(z.string()).optional(),
    })
    .optional(),
  imageUrl: z.string().optional(),
  audioUrl: z.string().optional(),
  analyzedAt: z.string(),
});

export type ComplaintIntelligence = z.infer<typeof ComplaintIntelligenceSchema>;

const LocationSchema = z.object({
  latitude: z.number().optional(),
  longitude: z.number().optional(),
  address: z.string().optional(),
  village: z.string().optional(),
  district: z.string().optional(),
  state: z.string().optional(),
}).optional();

export const AnalyzeComplaintRequestSchema = z.object({
  complaintId: z.string().min(1),
  languageCode: z.string().optional(),
  text: z.string().optional(),
  transcript: z.string().optional(),
  imageUrl: z.string().url().optional(),
  audioUrl: z.string().url().optional(),
  hasVoice: z.boolean().optional(),
  hasText: z.boolean().optional(),
  hasImage: z.boolean().optional(),
  location: LocationSchema,
  contextualDatasets: z.record(z.unknown()).optional(),
});

export type AnalyzeComplaintRequest = z.infer<typeof AnalyzeComplaintRequestSchema>;

import {HttpsError} from "firebase-functions/v2/https";
import {getFirestore} from "firebase-admin/firestore";
import {AnalyzeComplaintRequestSchema, AnalyzeComplaintRequest} from "../types/complaintIntelligence";

export function parseAnalyzeComplaintRequest(data: unknown): AnalyzeComplaintRequest {
  const parsed = AnalyzeComplaintRequestSchema.safeParse(data);
  if (!parsed.success) {
    throw new HttpsError("invalid-argument", `Invalid request: ${parsed.error.message}`);
  }
  return parsed.data;
}

export function assertMediaUrlBelongsToComplaint(
  url: string | undefined,
  complaintId: string,
): void {
  if (!url) {
    return;
  }

  const encodedPath = encodeURIComponent(`complaints/${complaintId}/`);
  const plainPath = `complaints/${complaintId}/`;

  if (!url.includes(encodedPath) && !url.includes(plainPath)) {
    throw new HttpsError(
      "permission-denied",
      "Media URL does not belong to this complaint.",
    );
  }
}

export async function assertComplaintAccess(
  complaintId: string,
  uid: string,
): Promise<void> {
  const snapshot = await getFirestore().collection("complaints").doc(complaintId).get();
  if (!snapshot.exists) {
    return;
  }

  const userId = snapshot.data()?.userId as string | undefined;
  if (userId != null && userId !== uid) {
    throw new HttpsError("permission-denied", "Not authorized for this complaint.");
  }
}

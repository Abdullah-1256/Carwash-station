import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import {
  corsHeaders,
  getAccessToken,
  getFirebaseCredentials,
  isRecord,
  jsonResponse,
  readJsonSafely,
  readRequiredString,
  stringifyDataPayload,
} from "./send_notification_helpers.ts";

interface SendNotificationPayload {
  token: string;
  title: string;
  body: string;
  data?: Record<string, unknown>;
}

class HttpError extends Error {
  constructor(message: string, readonly status: number) {
    super(message);
  }
}

serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed." }, 405);
  }

  try {
    const payload = await parsePayload(req);
    const credentials = getFirebaseCredentials();
    const accessToken = await getAccessToken(credentials);
    const response = await fetch(
      `https://fcm.googleapis.com/v1/projects/${credentials.projectId}/messages:send`,
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${accessToken}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          message: {
            token: payload.token,
            notification: { title: payload.title, body: payload.body },
            ...(payload.data == null || Object.keys(payload.data).length === 0
              ? {}
              : { data: stringifyDataPayload(payload.data) }),
          },
        }),
      },
    );

    const details = await readJsonSafely(response);
    return response.ok
      ? jsonResponse({ success: true, details }, 200)
      : jsonResponse(
        { error: "Firebase notification request failed.", details },
        response.status,
      );
  } catch (error) {
    const status = error instanceof HttpError ? error.status : 500;
    const message = error instanceof Error
      ? error.message
      : "Unknown notification error.";
    return jsonResponse({ error: message }, status);
  }
});

async function parsePayload(req: Request): Promise<SendNotificationPayload> {
  let rawBody: unknown;
  try {
    rawBody = await req.json();
  } catch (_) {
    throw new HttpError("Request body must be valid JSON.", 400);
  }

  if (!isRecord(rawBody)) {
    throw new HttpError("Request body must be a JSON object.", 400);
  }

  const data = rawBody.data;
  if (data != null && !isRecord(data)) {
    throw new HttpError("The optional data field must be a JSON object.", 400);
  }

  return {
    token: readRequiredRequestField(rawBody, "token"),
    title: readRequiredRequestField(rawBody, "title"),
    body: readRequiredRequestField(rawBody, "body"),
    data: data == null ? undefined : data,
  };
}

function readRequiredRequestField(
  record: Record<string, unknown>,
  key: string,
): string {
  try {
    return readRequiredString(record, key);
  } catch (error) {
    const message = error instanceof Error
      ? error.message
      : `Missing required string field: ${key}.`;
    throw new HttpError(message, 400);
  }
}

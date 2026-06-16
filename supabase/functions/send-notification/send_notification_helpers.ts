export interface FirebaseCredentials {
  projectId: string;
  clientEmail: string;
  privateKey: string;
}

export interface AccessTokenResponse {
  access_token?: string;
  expires_in?: number;
  error?: string;
  error_description?: string;
}

export const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

let cachedAccessToken = "";
let cachedAccessTokenExpiry = 0;
let cachedSigningKey: CryptoKey | null = null;

export function getFirebaseCredentials(): FirebaseCredentials {
  const rawServiceAccount = Deno.env.get("FIREBASE_SERVICE_ACCOUNT_JSON")
    ?.trim();
  if (rawServiceAccount != null && rawServiceAccount.length > 0) {
    const parsed = JSON.parse(rawServiceAccount) as Record<string, unknown>;
    return {
      projectId: readRequiredString(parsed, "project_id"),
      clientEmail: readRequiredString(parsed, "client_email"),
      privateKey: normalizePrivateKey(readRequiredString(parsed, "private_key")),
    };
  }

  const projectId = Deno.env.get("FIREBASE_PROJECT_ID")?.trim() ?? "";
  const clientEmail = Deno.env.get("FIREBASE_CLIENT_EMAIL")?.trim() ?? "";
  const privateKey = normalizePrivateKey(
    Deno.env.get("FIREBASE_PRIVATE_KEY")?.trim() ?? "",
  );
  if (
    projectId.length === 0 || clientEmail.length === 0 ||
    privateKey.length === 0
  ) {
    throw new Error(
      "Missing Firebase credentials. Set FIREBASE_SERVICE_ACCOUNT_JSON or the FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, and FIREBASE_PRIVATE_KEY secrets.",
    );
  }

  return { projectId, clientEmail, privateKey };
}

export async function getAccessToken(
  credentials: FirebaseCredentials,
): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  if (cachedAccessToken.length > 0 && cachedAccessTokenExpiry > now + 60) {
    return cachedAccessToken;
  }

  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: await createServiceAccountAssertion(credentials),
    }),
  });

  const payload = await readJsonSafely(response) as AccessTokenResponse;
  if (!response.ok || payload.access_token == null) {
    throw new Error(
      `Unable to create Firebase access token: ${
        payload.error_description ?? payload.error ?? "unknown error"
      }`,
    );
  }

  cachedAccessToken = payload.access_token;
  cachedAccessTokenExpiry = now + (payload.expires_in ?? 3600);
  return cachedAccessToken;
}

export function stringifyDataPayload(
  data: Record<string, unknown>,
): Record<string, string> {
  return Object.fromEntries(
    Object.entries(data).map(([key, value]) => [key, stringifyValue(value)]),
  );
}

export function readRequiredString(
  record: Record<string, unknown>,
  key: string,
): string {
  const value = record[key];
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new Error(`Missing required string field: ${key}.`);
  }
  return value.trim();
}

export function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value != null && !Array.isArray(value);
}

export async function readJsonSafely(response: Response): Promise<unknown> {
  const text = await response.text();
  if (text.length === 0) {
    return {};
  }

  try {
    return JSON.parse(text);
  } catch (_) {
    return { raw: text };
  }
}

export function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), { status, headers: corsHeaders });
}

async function createServiceAccountAssertion(
  credentials: FirebaseCredentials,
): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = base64UrlEncode(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const payload = base64UrlEncode(
    JSON.stringify({
      iss: credentials.clientEmail,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: "https://oauth2.googleapis.com/token",
      iat: now,
      exp: now + 3600,
    }),
  );
  const unsignedToken = `${header}.${payload}`;
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    await getSigningKey(credentials.privateKey),
    new TextEncoder().encode(unsignedToken),
  );

  return `${unsignedToken}.${base64UrlEncodeBytes(new Uint8Array(signature))}`;
}

async function getSigningKey(privateKeyPem: string): Promise<CryptoKey> {
  if (cachedSigningKey != null) {
    return cachedSigningKey;
  }

  const pemContents = privateKeyPem
    .replace("-----BEGIN PRIVATE KEY-----", "")
    .replace("-----END PRIVATE KEY-----", "")
    .replace(/\s+/g, "");
  const binaryDer = Uint8Array.from(atob(pemContents), (char) =>
    char.charCodeAt(0)
  );

  cachedSigningKey = await crypto.subtle.importKey(
    "pkcs8",
    binaryDer.buffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  return cachedSigningKey;
}

function normalizePrivateKey(value: string): string {
  return value.replaceAll("\\n", "\n").trim();
}

function stringifyValue(value: unknown): string {
  if (value == null) {
    return "";
  }
  if (
    typeof value === "string" || typeof value === "number" ||
    typeof value === "boolean" || typeof value === "bigint"
  ) {
    return String(value);
  }
  return JSON.stringify(value);
}

function base64UrlEncode(value: string): string {
  return base64UrlEncodeBytes(new TextEncoder().encode(value));
}

function base64UrlEncodeBytes(value: Uint8Array): string {
  return btoa(String.fromCharCode(...value))
    .replaceAll("+", "-")
    .replaceAll("/", "_")
    .replace(/=+$/g, "");
}

/** Service-account OAuth with WebCrypto, so the Worker has no dependencies. */

const TOKEN_URL = "https://oauth2.googleapis.com/token";
const SCOPE = "https://www.googleapis.com/auth/playintegrity";
const EXPIRY_MARGIN_MS = 60_000;

interface ServiceAccount {
  client_email: string;
  private_key: string;
}

// Lives as long as the isolate, so most requests skip signing.
let cached: { token: string; expiresAt: number } | undefined;

export function dropAccessToken(): void {
  cached = undefined;
}

export async function accessToken(serviceAccountJson: string): Promise<string> {
  const now = Date.now();
  if (cached && now < cached.expiresAt) {
    return cached.token;
  }
  const account = parseServiceAccount(serviceAccountJson);

  const response = await fetch(TOKEN_URL, {
    method: "POST",
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: await signedJwt(account, now),
    }),
  });
  if (!response.ok) throw new Error(`Google token endpoint answered ${response.status}`);

  const reply = await response.json<{ access_token?: string; expires_in?: number }>();
  if (!reply.access_token || !reply.expires_in) {
    throw new Error("Google token reply is incomplete");
  }
  cached = {
    token: reply.access_token,
    expiresAt: now + reply.expires_in * 1000 - EXPIRY_MARGIN_MS,
  };
  return cached.token;
}

function parseServiceAccount(json: string): ServiceAccount {
  let account: Partial<ServiceAccount> | null;
  try {
    account = JSON.parse(json) as Partial<ServiceAccount> | null;
  } catch {
    // The parser's message could quote the private key.
    throw new Error("GOOGLE_SERVICE_ACCOUNT is not valid JSON");
  }
  if (typeof account?.client_email !== "string" || typeof account.private_key !== "string") {
    throw new Error("GOOGLE_SERVICE_ACCOUNT lacks client_email or private_key");
  }
  return account as ServiceAccount;
}

async function signedJwt(account: ServiceAccount, nowMs: number): Promise<string> {
  const issuedAt = Math.floor(nowMs / 1000);
  const encode = (value: object) => base64Url(new TextEncoder().encode(JSON.stringify(value)));
  const unsigned = `${encode({ alg: "RS256", typ: "JWT" })}.${encode({
    iss: account.client_email,
    scope: SCOPE,
    aud: TOKEN_URL,
    iat: issuedAt,
    exp: issuedAt + 3600,
  })}`;

  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToBytes(account.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(unsigned),
  );
  return `${unsigned}.${base64Url(new Uint8Array(signature))}`;
}

function pemToBytes(pem: string): Uint8Array {
  const base64 = pem.replace(/-----[^-]+-----/g, "").replace(/\s/g, "");
  return Uint8Array.from(atob(base64), (char) => char.charCodeAt(0));
}

function base64Url(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

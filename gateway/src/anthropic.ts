const MESSAGES_URL = "https://api.anthropic.com/v1/messages";
// Below the app's 180 s timeout minus the integrity check, and below PENDING_TTL_MS.
const TIMEOUT_MS = 160_000;
const FORWARDED_HEADERS = ["content-type", "anthropic-version", "anthropic-beta"];
const RETURNED_HEADERS = ["content-type", "request-id", "retry-after"];

export interface AnthropicReply {
  status: number;
  headers: Headers;
  body: ArrayBuffer;
}

// Buffers the whole reply, so a connection lost halfway throws and is not counted.
export async function sendMessage(
  apiKey: string,
  clientHeaders: Headers,
  body: Uint8Array,
): Promise<AnthropicReply> {
  const headers = pickHeaders(clientHeaders, FORWARDED_HEADERS);
  headers.set("x-api-key", apiKey);

  const response = await fetch(MESSAGES_URL, {
    method: "POST",
    headers,
    body,
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });

  return {
    status: response.status,
    headers: pickHeaders(response.headers, RETURNED_HEADERS),
    body: await response.arrayBuffer(),
  };
}

function pickHeaders(from: Headers, names: readonly string[]): Headers {
  const picked = new Headers();
  for (const name of names) {
    const value = from.get(name);
    if (value !== null) picked.set(name, value);
  }
  return picked;
}

/**
 * A failure the operator must fix. Requests passed validation, so a 400 is a
 * spend limit set on the shared key (it has no error code) or config drift.
 */
export function isOperatorFailure({ status, body }: AnthropicReply): boolean {
  if ([400, 401, 402, 403, 404].includes(status)) return true;
  if (status !== 429) return false;
  try {
    const json = JSON.parse(new TextDecoder().decode(body)) as {
      error?: { details?: { error_code?: unknown } };
    } | null;
    const code = json?.error?.details?.error_code;
    return typeof code === "string" && code.endsWith("spend_limit_reached");
  } catch {
    return false;
  }
}

import { PACKAGE_NAME } from "../config";
import { errorMessage, gatewayUnavailable, integrityFailed } from "../errors";
import type { Caller } from "../request";
import { accessToken, dropAccessToken } from "./google_auth";

const MAX_AGE_MS = 10 * 60_000;
const MAX_SKEW_MS = 60_000;
const TIMEOUT_MS = 15_000;

interface TokenPayload {
  requestDetails?: {
    requestPackageName?: string;
    requestHash?: string;
    timestampMillis?: string | number;
  };
  appIntegrity?: { appRecognitionVerdict?: string };
  deviceIntegrity?: { deviceRecognitionVerdict?: string[] };
}

/** Throws unless the token proves the genuine app sent exactly this body. */
export async function requireIntegrity(
  caller: Caller,
  body: Uint8Array,
  serviceAccountJson: string,
): Promise<void> {
  const unavailable = (reason: string) => {
    console.error(`Integrity unavailable: ${reason}`);
    return gatewayUnavailable();
  };
  const rejected = (reason: string) => {
    console.warn(`Integrity rejected: ${reason}`);
    return integrityFailed();
  };

  let response: Response;
  try {
    response = await fetch(
      `https://playintegrity.googleapis.com/v1/${PACKAGE_NAME}:decodeIntegrityToken`,
      {
        method: "POST",
        headers: {
          authorization: `Bearer ${await accessToken(serviceAccountJson)}`,
          "content-type": "application/json",
        },
        body: JSON.stringify({ integrity_token: caller.integrityToken }),
        signal: AbortSignal.timeout(TIMEOUT_MS),
      },
    );
  } catch (error) {
    throw unavailable(errorMessage(error));
  }
  if (response.status === 400) throw rejected("token undecodable");
  if (!response.ok) {
    if (response.status === 401) dropAccessToken();
    throw unavailable(`decode answered ${response.status}`);
  }

  let payload: TokenPayload | undefined;
  try {
    ({ tokenPayloadExternal: payload } = await response.json<{
      tokenPayloadExternal?: TokenPayload;
    }>());
  } catch (error) {
    throw unavailable(errorMessage(error));
  }
  const reason = rejection(payload, await requestHash(caller.deviceId, body));
  if (reason) throw rejected(reason);
}

/** hex(sha256(deviceId ++ "\n" ++ body)), the token's requestHash. */
async function requestHash(deviceId: string, body: Uint8Array): Promise<string> {
  const stream = new crypto.DigestStream("SHA-256");
  const writer = stream.getWriter();
  await writer.write(new TextEncoder().encode(`${deviceId}\n`));
  await writer.write(body);
  await writer.close();
  const digest = await stream.digest;
  return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
}

/** Why the verdict fails our checks; null if it passes. */
function rejection(payload: TokenPayload | undefined, expectedHash: string): string | null {
  const request = payload?.requestDetails;
  if (request?.requestPackageName !== PACKAGE_NAME) return "wrong package";
  if (request.requestHash !== expectedHash) return "requestHash mismatch";

  const age = Date.now() - Number(request.timestampMillis);
  // A missing timestamp gives NaN, which fails.
  if (!(age <= MAX_AGE_MS && age >= -MAX_SKEW_MS)) return "token not fresh";

  const appVerdict = payload?.appIntegrity?.appRecognitionVerdict;
  if (appVerdict !== "PLAY_RECOGNIZED") return `app verdict ${appVerdict}`;
  if (!payload?.deviceIntegrity?.deviceRecognitionVerdict?.includes("MEETS_DEVICE_INTEGRITY")) {
    return "device integrity not met";
  }
  return null;
}

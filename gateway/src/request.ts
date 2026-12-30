import { integrityFailed, invalidRequest } from "./errors";

const MAX_BODY_BYTES = 8 * 1024 * 1024;
const DEVICE_ID = /^[0-9a-f]{64}$/;

export interface Caller {
  deviceId: string;
  integrityToken: string;
}

export function readCaller(headers: Headers): Caller {
  const deviceId = headers.get("x-device-id");
  if (!deviceId || !DEVICE_ID.test(deviceId)) {
    throw invalidRequest("Missing or malformed x-device-id header.");
  }
  const integrityToken = headers.get("x-integrity-token");
  if (!integrityToken) throw integrityFailed();
  return { deviceId, integrityToken };
}

/** Reads the body once, so the hashed bytes are the forwarded ones. */
export async function readBody(request: Request): Promise<Uint8Array> {
  const tooLarge = () => invalidRequest("Request body is larger than 8 MiB.");
  if (Number(request.headers.get("content-length")) > MAX_BODY_BYTES) throw tooLarge();
  if (!request.body) return new Uint8Array();

  const chunks: Uint8Array[] = [];
  let length = 0;
  for await (const chunk of request.body as ReadableStream<Uint8Array>) {
    length += chunk.byteLength;
    if (length > MAX_BODY_BYTES) throw tooLarge();
    chunks.push(chunk);
  }

  const body = new Uint8Array(length);
  let offset = 0;
  for (const chunk of chunks) {
    body.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return body;
}

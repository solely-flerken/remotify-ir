import { isOperatorFailure, sendMessage } from "./anthropic";
import { errorMessage, freeQuotaExhausted, type GatewayError, gatewayUnavailable } from "./errors";
import { requireIntegrity } from "./integrity/verify";
import { validateMessagesRequest } from "./policy";
import { quotaFor, quotaHeaders, type Settlement } from "./quota";
import { readBody, readCaller } from "./request";

export async function generate(request: Request, env: Env): Promise<Response> {
  if (!env.GOOGLE_SERVICE_ACCOUNT) throw misconfigured("GOOGLE_SERVICE_ACCOUNT is not set");
  if (!env.ANTHROPIC_API_KEY) throw misconfigured("ANTHROPIC_API_KEY is not set");

  const caller = readCaller(request.headers);
  const body = await readBody(request);
  validateMessagesRequest(request.headers, body);
  await requireIntegrity(caller, body, env.GOOGLE_SERVICE_ACCOUNT);

  const quota = quotaFor(caller.deviceId);
  const reservation = await quota.reserve();
  if (!reservation.ok) {
    throw freeQuotaExhausted(quotaHeaders(reservation));
  }

  let counted = false;
  let settled: Settlement = reservation;
  let reply;
  try {
    reply = await sendMessage(env.ANTHROPIC_API_KEY, request.headers, body);
    counted = reply.status >= 200 && reply.status < 300;
  } finally {
    // Frees the slot if the call threw. A failure here must not lose a paid reply.
    try {
      settled = await quota.settle(reservation.reservationId, counted);
    } catch (error) {
      console.error("Settling failed:", errorMessage(error));
    }
  }

  if (isOperatorFailure(reply)) {
    console.error(
      `Anthropic refused the request: status ${reply.status}, request-id ${reply.headers.get("request-id")}`,
    );
    throw gatewayUnavailable();
  }

  for (const [name, value] of Object.entries(quotaHeaders(settled))) {
    reply.headers.set(name, value);
  }
  return new Response(reply.body, { status: reply.status, headers: reply.headers });
}

function misconfigured(reason: string): GatewayError {
  console.error(`Misconfigured: ${reason}`);
  return gatewayUnavailable();
}

/** The Gateway's own errors, in Anthropic's error shape. */
export class GatewayError extends Error {
  constructor(
    readonly status: number,
    readonly type: string,
    message: string,
    readonly headers: Record<string, string> = {},
  ) {
    super(message);
  }

  toResponse(): Response {
    return Response.json(
      { type: "error", error: { type: this.type, message: this.message } },
      { status: this.status, headers: this.headers },
    );
  }
}

export function errorMessage(error: unknown): string {
  return error instanceof Error ? error.message : "unknown";
}

export const invalidRequest = (message: string) =>
  new GatewayError(400, "invalid_request_error", message);

// Vague on purpose: the reason is only logged.
export const integrityFailed = () =>
  new GatewayError(403, "integrity_failed", "The app could not be verified.");

export const notFound = () => new GatewayError(404, "not_found_error", "Not found.");

export const methodNotAllowed = (allowed: string) =>
  new GatewayError(405, "invalid_request_error", "Method not allowed.", { allow: allowed });

export const freeQuotaExhausted = (headers: Record<string, string>) =>
  new GatewayError(429, "free_quota_exhausted", "No free generations left this month.", headers);

export const gatewayUnavailable = () =>
  new GatewayError(503, "gateway_unavailable", "Free generation is unavailable right now.");

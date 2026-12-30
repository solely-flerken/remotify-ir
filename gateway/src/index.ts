// Never log keys, tokens, device ids or bodies.
import { errorMessage, GatewayError, gatewayUnavailable, methodNotAllowed, notFound } from "./errors";
import { generate } from "./generate";

export { FreeQuota } from "./quota";

export default {
  async fetch(request, env): Promise<Response> {
    try {
      return await route(request, env);
    } catch (error) {
      if (error instanceof GatewayError) return error.toResponse();
      console.error("Unhandled error:", errorMessage(error));
      return gatewayUnavailable().toResponse();
    }
  },
} satisfies ExportedHandler<Env>;

async function route(request: Request, env: Env): Promise<Response> {
  if (new URL(request.url).pathname !== "/v1/messages") throw notFound();
  if (request.method !== "POST") throw methodNotAllowed("POST");
  return generate(request, env);
}

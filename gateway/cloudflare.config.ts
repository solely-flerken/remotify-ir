import { bindings, defineConfig, exports } from "cf/config";
import * as entrypoint from "./src/index.ts" with { type: "cf-worker" };

export default defineConfig({
  worker: {
    name: "remotify-gateway",
    compatibilityDate: "2026-12-17",
    entrypoint,
    observability: { enabled: true },
    env: {
      ANTHROPIC_API_KEY: bindings.secret(),
      GOOGLE_SERVICE_ACCOUNT: bindings.secret(),
    },
    exports: {
      FreeQuota: exports.durableObject({ storage: "sqlite" }),
    },
  },
});

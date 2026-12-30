import { invalidRequest } from "./errors";

// Mirrors anthropicModel in anthropic_config.dart. Deploy a change before the app release.
const ALLOWED_MODEL = "claude-sonnet-5-5";
const MAX_TOKENS = 16000;
const MAX_PROMPT_CHARS = 50_000;
const MAX_OUTPUT_CONFIG_CHARS = 20_000;
const ALLOWED_KEYS = new Set(["model", "max_tokens", "fallbacks", "output_config", "messages"]);

/** Only a single generation, as the app sends it, may use the shared key. */
export function validateMessagesRequest(headers: Headers, body: Uint8Array): void {
  const contentType = headers.get("content-type")?.split(";")[0]?.trim().toLowerCase();
  if (contentType !== "application/json") {
    throw invalidRequest("content-type must be application/json.");
  }

  const json = parseJson(body);
  if (!isObject(json)) throw invalidRequest("Body must be a JSON object.");
  if (Object.keys(json).some((key) => !ALLOWED_KEYS.has(key))) {
    throw invalidRequest("Body has a key that is not allowed.");
  }

  const {
    model,
    max_tokens: maxTokens,
    fallbacks,
    output_config: outputConfig,
    messages,
  } = json;
  if (model !== ALLOWED_MODEL) {
    throw invalidRequest("Model is not allowed.");
  }
  if (
    typeof maxTokens !== "number" ||
    !Number.isInteger(maxTokens) ||
    maxTokens < 1 ||
    maxTokens > MAX_TOKENS
  ) {
    throw invalidRequest(`max_tokens must be a whole number from 1 to ${MAX_TOKENS}.`);
  }
  // A fallback list could name any model and bypass the checks above.
  if (fallbacks !== undefined && fallbacks !== "default") {
    throw invalidRequest('fallbacks must be "default".');
  }
  if (!Array.isArray(messages) || messages.length !== 1) {
    throw invalidRequest("Exactly one message is required.");
  }
  const message: unknown = messages[0];
  if (!isObject(message) || message.role !== "user") {
    throw invalidRequest("The message must have the role user.");
  }
  validateContent(message.content);
  validateOutputConfig(outputConfig);
}

function validateContent(content: unknown): void {
  if (!Array.isArray(content) || content.length !== 2) {
    throw invalidRequest("The message must hold one image and one text block.");
  }
  const [image, text]: unknown[] = content;
  if (!isObject(image) || image.type !== "image" || !isObject(image.source)) {
    throw invalidRequest("The first block must be an image.");
  }
  const { type, media_type: mediaType, data } = image.source;
  if (type !== "base64" || mediaType !== "image/jpeg" || typeof data !== "string") {
    throw invalidRequest("The image must be a base64 JPEG.");
  }
  if (!isObject(text) || text.type !== "text" || typeof text.text !== "string") {
    throw invalidRequest("The second block must be text.");
  }
  if (text.text.length > MAX_PROMPT_CHARS) {
    throw invalidRequest(`The text must be at most ${MAX_PROMPT_CHARS} characters.`);
  }
  if (Object.keys(image).length !== 2 || Object.keys(text).length !== 2) {
    throw invalidRequest("Content blocks must not carry other fields.");
  }
}

function validateOutputConfig(outputConfig: unknown): void {
  if (outputConfig === undefined) return;
  const allowed = new Set(["effort", "format"]);
  if (!isObject(outputConfig) || Object.keys(outputConfig).some((key) => !allowed.has(key))) {
    throw invalidRequest("output_config may only hold effort and format.");
  }
  const { format } = outputConfig;
  if (format !== undefined && (!isObject(format) || format.type !== "json_schema")) {
    throw invalidRequest("output_config.format must be a JSON schema.");
  }
  if (JSON.stringify(outputConfig).length > MAX_OUTPUT_CONFIG_CHARS) {
    throw invalidRequest("output_config is too large.");
  }
}

function parseJson(body: Uint8Array): unknown {
  try {
    return JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(body));
  } catch {
    throw invalidRequest("Body is not valid JSON.");
  }
}

function isObject(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

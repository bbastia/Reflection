import { createHmac } from "node:crypto";

import {
  COMPASS_SCHEMA_VERSION,
  type CompassRequest,
  type CompassResponse,
  validateCompassResponse,
} from "../../src/contracts/compass";
import {
  CompassGenerationError,
  createOpenAIClient,
  generateCompass,
} from "../../src/openai/generateCompass";
import {
  MAX_REQUEST_BYTES,
  RequestGuardError,
  requestByteLength,
  validateCompassRequest,
} from "../../src/security/requestGuards";

type HeaderValue = string | string[] | undefined;

export interface MinimalRequest {
  method?: string | undefined;
  headers: Record<string, HeaderValue>;
  body?: unknown;
  rawBody?: string;
}

export interface MinimalResponse {
  status(code: number): MinimalResponse;
  json(body: unknown): MinimalResponse;
  setHeader(name: string, value: string): void;
  end(): MinimalResponse;
}

export interface CompassHandlerDependencies {
  generate(
    request: CompassRequest,
    safetyIdentifier: string,
  ): Promise<CompassResponse>;
  enabled: boolean;
  hmacSecret: string;
}

function header(request: MinimalRequest, name: string): string | undefined {
  const value =
    request.headers[name] ??
    request.headers[name.toLowerCase()] ??
    request.headers[name.toUpperCase()];
  return Array.isArray(value) ? value[0] : value;
}

function applicationError(
  response: MinimalResponse,
  status: number,
  code: string,
): MinimalResponse {
  response.setHeader("Cache-Control", "no-store");
  return response.status(status).json({ code });
}

function parseBody(body: unknown): unknown {
  if (typeof body !== "string") {
    return body;
  }
  try {
    return JSON.parse(body);
  } catch {
    throw new RequestGuardError("invalid_json");
  }
}

class RawBodyTooLargeError extends Error {}

async function readBoundedRawBody(
  request: Request,
  maximumBytes: number,
): Promise<string> {
  if (!request.body) {
    return "";
  }

  const reader = request.body.getReader();
  const decoder = new TextDecoder("utf-8", { fatal: true });
  let totalBytes = 0;
  let text = "";

  while (true) {
    const { done, value } = await reader.read();
    if (done) {
      break;
    }
    totalBytes += value.byteLength;
    if (totalBytes > maximumBytes) {
      await reader.cancel();
      throw new RawBodyTooLargeError();
    }
    text += decoder.decode(value, { stream: true });
  }

  return text + decoder.decode();
}

class WebResponseAdapter implements MinimalResponse {
  private statusCode = 200;
  private body: unknown;
  private readonly headers = new Headers();

  status(code: number): MinimalResponse {
    this.statusCode = code;
    return this;
  }

  json(body: unknown): MinimalResponse {
    this.body = body;
    this.headers.set("Content-Type", "application/json; charset=utf-8");
    return this;
  }

  setHeader(name: string, value: string): void {
    this.headers.set(name, value);
  }

  end(): MinimalResponse {
    return this;
  }

  webResponse(): Response {
    return new Response(
      this.body === undefined ? null : JSON.stringify(this.body),
      {
        status: this.statusCode,
        headers: this.headers,
      },
    );
  }
}

function safetyIdentifier(installId: string, secret: string): string {
  return createHmac("sha256", secret).update(installId).digest("hex");
}

function mappedGenerationError(
  response: MinimalResponse,
  error: unknown,
): MinimalResponse {
  const code =
    typeof error === "object" &&
    error !== null &&
    "code" in error &&
    typeof (error as { code?: unknown }).code === "string"
      ? (error as { code: string }).code
      : "ai_unavailable";

  const statusByCode: Record<string, number> = {
    rate_limited: 429,
    ai_timeout: 504,
    ai_unavailable: 502,
    invalid_model_output: 502,
    ai_not_configured: 503,
  };
  return applicationError(
    response,
    statusByCode[code] ?? 502,
    statusByCode[code] ? code : "ai_unavailable",
  );
}

export function createCompassHandler(dependencies: CompassHandlerDependencies) {
  return async (
    request: MinimalRequest,
    response: MinimalResponse,
  ): Promise<MinimalResponse> => {
    if (request.method !== "POST") {
      response.setHeader("Allow", "POST");
      return applicationError(response, 405, "method_not_allowed");
    }

    const contentType = header(request, "content-type")?.toLowerCase() ?? "";
    if (!contentType.startsWith("application/json")) {
      return applicationError(response, 415, "unsupported_media_type");
    }
    const bodySource = request.rawBody ?? request.body;
    if (requestByteLength(bodySource) > MAX_REQUEST_BYTES) {
      return applicationError(response, 413, "request_too_large");
    }
    if (!dependencies.enabled) {
      return applicationError(response, 503, "ai_disabled");
    }
    if (!dependencies.hmacSecret) {
      return applicationError(response, 503, "ai_not_configured");
    }

    const installId = header(request, "x-lifecompass-install-id");
    if (!installId || installId.length > 128) {
      return applicationError(response, 400, "invalid_install_identifier");
    }

    let validatedRequest: CompassRequest;
    try {
      validatedRequest = validateCompassRequest(parseBody(bodySource));
    } catch (error) {
      if (error instanceof RequestGuardError) {
        return applicationError(response, error.status, error.code);
      }
      return applicationError(response, 400, "invalid_request");
    }

    if (validatedRequest.candidates.length === 0) {
      response.setHeader("Cache-Control", "no-store");
      return response.status(200).json({
        schemaVersion: COMPASS_SCHEMA_VERSION,
        requestId: validatedRequest.requestId,
        kind: "insufficient_data",
        messageCode: "more_observations_needed",
      });
    }

    try {
      const generated = await dependencies.generate(
        validatedRequest,
        safetyIdentifier(installId, dependencies.hmacSecret),
      );
      const finalResponse =
        generated.kind === "compass"
          ? validateCompassResponse(generated, validatedRequest)
          : generated;
      response.setHeader("Cache-Control", "no-store");
      return response.status(200).json(finalResponse);
    } catch (error) {
      return mappedGenerationError(response, error);
    }
  };
}

async function liveGenerate(
  request: CompassRequest,
  hashedInstallId: string,
): Promise<CompassResponse> {
  const apiKey = process.env.OPENAI_API_KEY;
  if (!apiKey) {
    throw new CompassGenerationError("ai_not_configured");
  }
  return generateCompass({
    client: createOpenAIClient(apiKey),
    request,
    safetyIdentifier: hashedInstallId,
    model: process.env.OPENAI_MODEL || "gpt-5.6-sol",
  });
}

const handler = createCompassHandler({
  generate: liveGenerate,
  enabled: process.env.AI_ENABLED !== "false",
  hmacSecret: process.env.SAFETY_HMAC_SECRET || "",
});

const compassEndpoint = {
  async fetch(request: Request): Promise<Response> {
    const contentLength = Number(request.headers.get("content-length"));
    if (Number.isFinite(contentLength) && contentLength > MAX_REQUEST_BYTES) {
      return Response.json(
        { code: "request_too_large" },
        {
          status: 413,
          headers: { "Cache-Control": "no-store" },
        },
      );
    }

    let rawBody: string;
    try {
      rawBody = await readBoundedRawBody(request, MAX_REQUEST_BYTES);
    } catch (error) {
      const code =
        error instanceof RawBodyTooLargeError
          ? "request_too_large"
          : "invalid_json";
      return Response.json(
        { code },
        {
          status: code === "request_too_large" ? 413 : 400,
          headers: { "Cache-Control": "no-store" },
        },
      );
    }

    const headers: Record<string, string> = {};
    request.headers.forEach((value, key) => {
      headers[key] = value;
    });
    const response = new WebResponseAdapter();
    await handler(
      {
        method: request.method,
        headers,
        rawBody,
      },
      response,
    );
    return response.webResponse();
  },
};

export default compassEndpoint;

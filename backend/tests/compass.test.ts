import { describe, expect, it, vi } from "vitest";

import compassEndpoint, { createCompassHandler } from "../api/v1/compass";
import {
  RequestGuardError,
  validateCompassRequest,
} from "../src/security/requestGuards";
import type {
  CompassRequest,
  CompassResponse,
} from "../src/contracts/compass";

function validRequest(): CompassRequest {
  return {
    schemaVersion: "1",
    requestId: "8d398b6e-d199-4c2e-880e-a3885c2c4b46",
    mode: "live",
    window: {
      start: "2026-06-25",
      end: "2026-07-16",
      observedDays: 21,
    },
    consent: {
      reflectionTextIncluded: true,
    },
    metrics: [
      {
        id: "m1",
        kind: "stress_average",
        value: 5.4,
        unit: "score_1_10",
        sampleCount: 12,
      },
    ],
    evidence: [
      {
        id: "e1",
        date: "2026-07-10",
        kind: "outdoor_time_with_stress",
        summary: "Outdoor time logged; stress was 4 out of 10.",
      },
      {
        id: "e2",
        date: "2026-07-11",
        kind: "comparison_day",
        summary: "No outdoor time logged; stress was 7 out of 10.",
      },
    ],
    candidates: [
      {
        id: "c1",
        kind: "outdoor_time_and_stress",
        hypothesisSeed:
          "Outdoor time may be associated with lower same-day stress.",
        supportingEvidenceIds: ["e1"],
        counterEvidenceIds: ["e2"],
        metricIds: ["m1"],
        coverage: {
          observedDays: 12,
          eligibleDays: 21,
        },
      },
    ],
    reflection: {
      wentWell: "Lunch breaks felt calmer on days I went outside.",
      blockers: "I often stayed at my desk after lunch.",
      nextFocus: "Protect a short midday reset.",
    },
  };
}

function validCompassResponse(): CompassResponse {
  return {
    schemaVersion: "1",
    requestId: "8d398b6e-d199-4c2e-880e-a3885c2c4b46",
    kind: "compass",
    compass: {
      selectedCandidateId: "c1",
      hypothesis:
        "Your outdoor-time days often align with lower same-day stress.",
      confidence: "medium",
      caveat: "This is an association, not proof of cause.",
      alternativeExplanation:
        "Lighter-workload days may also make outdoor time easier.",
      supportingEvidenceIds: ["e1"],
      counterEvidenceIds: ["e2"],
      experiment: {
        title: "Test a short outdoor reset",
        ifCue: "After lunch",
        thenAction: "Walk outside for ten minutes",
        fallbackAction: "Stand outside for two minutes",
        durationDays: 7,
        opportunityCount: 5,
        successMetricId: "m1",
        followUpQuestion: "Was stress lower during the experiment week?",
      },
    },
    meta: {
      source: "live",
      generatedAt: "2026-07-16T12:00:00.000Z",
    },
  };
}

function mockResponse() {
  const state = {
    statusCode: 200,
    jsonBody: undefined as unknown,
    headers: {} as Record<string, string>,
  };

  const response = {
    status(code: number) {
      state.statusCode = code;
      return response;
    },
    json(body: unknown) {
      state.jsonBody = body;
      return response;
    },
    setHeader(name: string, value: string) {
      state.headers[name] = value;
    },
    end() {
      return response;
    },
  };

  return { response, state };
}

describe("validateCompassRequest", () => {
  it("accepts a valid minimized request", () => {
    expect(validateCompassRequest(validRequest())).toEqual(validRequest());
  });

  it("rejects extra fields and unsupported schema versions", () => {
    for (const forbidden of ["prompt", "model", "tools", "outputSchema"]) {
      expect(() =>
        validateCompassRequest({
          ...validRequest(),
          [forbidden]: "client-controlled",
        }),
      ).toThrow(RequestGuardError);
    }
    expect(() =>
      validateCompassRequest({ ...validRequest(), schemaVersion: "2" }),
    ).toThrowError(/unsupported_schema_version/);
  });

  it("rejects oversized arrays and reflection strings", () => {
    const tooManyEvidence = Array.from({ length: 25 }, (_, index) => ({
      id: `e${index + 1}`,
      date: "2026-07-10",
      kind: "comparison_day",
      summary: "A bounded summary.",
    }));

    expect(() =>
      validateCompassRequest({
        ...validRequest(),
        evidence: tooManyEvidence,
      }),
    ).toThrowError(/too_many_evidence_items/);

    expect(() =>
      validateCompassRequest({
        ...validRequest(),
        reflection: {
          ...validRequest().reflection!,
          blockers: "x".repeat(501),
        },
      }),
    ).toThrowError(/reflection_field_too_long/);
  });

  it("rejects request identifiers that do not resolve inside the packet", () => {
    const request = validRequest();
    request.candidates[0]!.supportingEvidenceIds = ["e99"];

    expect(() => validateCompassRequest(request)).toThrowError(
      /unknown_evidence_id/,
    );
  });

  it("rejects evidence used as both support and counter-evidence", () => {
    const request = validRequest();
    request.candidates[0]!.counterEvidenceIds = ["e1"];

    expect(() => validateCompassRequest(request)).toThrowError(
      /overlapping_evidence_id/,
    );
  });

  it("rejects invalid calendar dates and impossible coverage", () => {
    const badDate = validRequest();
    badDate.evidence[0]!.date = "2026-02-31";
    expect(() => validateCompassRequest(badDate)).toThrowError(
      /invalid_evidence_date/,
    );

    const badCoverage = validRequest();
    badCoverage.candidates[0]!.coverage = {
      observedDays: 22,
      eligibleDays: 21,
    };
    expect(() => validateCompassRequest(badCoverage)).toThrowError(
      /invalid_coverage/,
    );
  });
});

describe("POST /api/v1/compass", () => {
  it("rejects non-POST and non-JSON requests", async () => {
    const handler = createCompassHandler({
      generate: vi.fn(),
      enabled: true,
      hmacSecret: "test-secret",
    });

    const methodResponse = mockResponse();
    await handler(
      {
        method: "GET",
        headers: {},
        body: undefined,
      },
      methodResponse.response,
    );
    expect(methodResponse.state.statusCode).toBe(405);
    expect(methodResponse.state.jsonBody).toMatchObject({
      code: "method_not_allowed",
    });

    const typeResponse = mockResponse();
    await handler(
      {
        method: "POST",
        headers: { "content-type": "text/plain" },
        body: validRequest(),
      },
      typeResponse.response,
    );
    expect(typeResponse.state.statusCode).toBe(415);
    expect(typeResponse.state.jsonBody).toMatchObject({
      code: "unsupported_media_type",
    });
  });

  it("rejects missing and oversized JSON bodies without calling OpenAI", async () => {
    const generate = vi.fn();
    const handler = createCompassHandler({
      generate,
      enabled: true,
      hmacSecret: "test-secret",
    });

    const missing = mockResponse();
    await handler(
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-lifecompass-install-id": "random-install-id",
        },
        body: undefined,
      },
      missing.response,
    );
    expect(missing.state.statusCode).toBe(400);
    expect(missing.state.jsonBody).toMatchObject({ code: "invalid_request" });

    const oversized = mockResponse();
    await handler(
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-lifecompass-install-id": "random-install-id",
        },
        body: JSON.stringify({
          ...validRequest(),
          padding: "x".repeat(65 * 1024),
        }),
      },
      oversized.response,
    );
    expect(oversized.state.statusCode).toBe(413);
    expect(oversized.state.jsonBody).toMatchObject({
      code: "request_too_large",
    });
    expect(generate).not.toHaveBeenCalled();
  });

  it("enforces the 64 KB limit on production raw wire bytes", async () => {
    const wireBody = `${JSON.stringify(validRequest())}${" ".repeat(64 * 1024)}`;
    const response = await compassEndpoint.fetch(
      new Request("https://example.com/api/v1/compass", {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-lifecompass-install-id": "random-install-id",
        },
        body: wireBody,
      }),
    );

    expect(response.status).toBe(413);
    await expect(response.json()).resolves.toEqual({
      code: "request_too_large",
    });
  });

  it("returns insufficient data without calling OpenAI", async () => {
    const generate = vi.fn();
    const handler = createCompassHandler({
      generate,
      enabled: true,
      hmacSecret: "test-secret",
    });
    const request = validRequest();
    request.candidates = [];
    const result = mockResponse();

    await handler(
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-lifecompass-install-id": "random-install-id",
        },
        body: request,
      },
      result.response,
    );

    expect(result.state.statusCode).toBe(200);
    expect(result.state.jsonBody).toEqual({
      schemaVersion: "1",
      requestId: request.requestId,
      kind: "insufficient_data",
      messageCode: "more_observations_needed",
    });
    expect(generate).not.toHaveBeenCalled();
  });

  it("returns a validated model response", async () => {
    const response = validCompassResponse();
    const generate = vi.fn().mockResolvedValue(response);
    const handler = createCompassHandler({
      generate,
      enabled: true,
      hmacSecret: "test-secret",
    });
    const request = validRequest();
    const result = mockResponse();

    await handler(
      {
        method: "POST",
        headers: {
          "content-type": "application/json; charset=utf-8",
          "x-lifecompass-install-id": "random-install-id",
        },
        body: request,
      },
      result.response,
    );

    expect(result.state.statusCode).toBe(200);
    expect(result.state.jsonBody).toEqual(response);
    expect(generate).toHaveBeenCalledWith(
      request,
      expect.stringMatching(/^[a-f0-9]{64}$/),
    );
  });

  it("rejects model output that cites identifiers absent from the request", async () => {
    const response = validCompassResponse();
    if (response.kind !== "compass") {
      throw new Error("fixture must be a compass response");
    }
    response.compass.supportingEvidenceIds = ["e99"];
    const handler = createCompassHandler({
      generate: vi.fn().mockResolvedValue(response),
      enabled: true,
      hmacSecret: "test-secret",
    });
    const result = mockResponse();

    await handler(
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-lifecompass-install-id": "random-install-id",
        },
        body: validRequest(),
      },
      result.response,
    );

    expect(result.state.statusCode).toBe(502);
    expect(result.state.jsonBody).toMatchObject({
      code: "invalid_model_output",
    });
  });

  it("rejects causal, clinical, and duplicate model claims", async () => {
    const unsafe = validCompassResponse();
    if (unsafe.kind !== "compass") {
      throw new Error("fixture must be a compass response");
    }
    unsafe.compass.hypothesis =
      "Outdoor time causes anxiety treatment outcomes and guarantees improvement.";
    unsafe.compass.supportingEvidenceIds = ["e1", "e1"];
    const handler = createCompassHandler({
      generate: vi.fn().mockResolvedValue(unsafe),
      enabled: true,
      hmacSecret: "test-secret",
    });
    const result = mockResponse();

    await handler(
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-lifecompass-install-id": "random-install-id",
        },
        body: validRequest(),
      },
      result.response,
    );

    expect(result.state.statusCode).toBe(502);
    expect(result.state.jsonBody).toMatchObject({
      code: "invalid_model_output",
    });
  });

  it.each([
    ["rate_limited", 429],
    ["ai_timeout", 504],
    ["ai_unavailable", 502],
    ["invalid_model_output", 502],
  ] as const)("maps %s to a stable application response", async (code, status) => {
    const handler = createCompassHandler({
      generate: vi.fn().mockRejectedValue(
        Object.assign(new Error(code), {
          code,
        }),
      ),
      enabled: true,
      hmacSecret: "test-secret",
    });
    const result = mockResponse();

    await handler(
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-lifecompass-install-id": "random-install-id",
        },
        body: validRequest(),
      },
      result.response,
    );

    expect(result.state.statusCode).toBe(status);
    expect(result.state.jsonBody).toMatchObject({ code });
  });

  it("does not log request bodies, reflection text, install IDs, or secrets", async () => {
    const consoleSpies = [
      vi.spyOn(console, "log").mockImplementation(() => undefined),
      vi.spyOn(console, "info").mockImplementation(() => undefined),
      vi.spyOn(console, "warn").mockImplementation(() => undefined),
      vi.spyOn(console, "error").mockImplementation(() => undefined),
    ];
    const handler = createCompassHandler({
      generate: vi.fn().mockResolvedValue(validCompassResponse()),
      enabled: true,
      hmacSecret: "super-secret-value",
    });
    const result = mockResponse();

    await handler(
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "x-lifecompass-install-id": "private-install-id",
        },
        body: validRequest(),
      },
      result.response,
    );

    for (const spy of consoleSpies) {
      expect(spy).not.toHaveBeenCalled();
      spy.mockRestore();
    }
  });
});

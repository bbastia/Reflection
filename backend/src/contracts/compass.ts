export const COMPASS_SCHEMA_VERSION = "1" as const;

export type CompassRequestMode = "live" | "judge_demo";
export type CompassConfidence = "low" | "medium" | "high";
export type CompassResponseSource = "live";

export interface CompassWindow {
  start: string;
  end: string;
  observedDays: number;
}

export interface CompassConsent {
  reflectionTextIncluded: boolean;
}

export interface CompassMetric {
  id: string;
  kind: "stress_average";
  value: number;
  unit: "score_1_10";
  sampleCount: number;
}

export interface CompassEvidence {
  id: string;
  date: string;
  kind: "outdoor_time_with_stress" | "comparison_day";
  summary: string;
}

export interface CompassCandidate {
  id: string;
  kind: "outdoor_time_and_stress";
  hypothesisSeed: string;
  supportingEvidenceIds: string[];
  counterEvidenceIds: string[];
  metricIds: string[];
  coverage: {
    observedDays: number;
    eligibleDays: number;
  };
}

export interface CompassReflectionContext {
  wentWell: string;
  blockers: string;
  nextFocus: string;
}

export interface CompassRequest {
  schemaVersion: typeof COMPASS_SCHEMA_VERSION;
  requestId: string;
  mode: CompassRequestMode;
  window: CompassWindow;
  consent: CompassConsent;
  metrics: CompassMetric[];
  evidence: CompassEvidence[];
  candidates: CompassCandidate[];
  reflection?: CompassReflectionContext;
}

export interface CompassExperimentProposal {
  title: string;
  ifCue: string;
  thenAction: string;
  fallbackAction: string;
  durationDays: number;
  opportunityCount: number;
  successMetricId: string;
  followUpQuestion: string;
}

export interface CompassProposal {
  selectedCandidateId: string;
  hypothesis: string;
  confidence: CompassConfidence;
  caveat: string;
  alternativeExplanation: string;
  supportingEvidenceIds: string[];
  counterEvidenceIds: string[];
  experiment: CompassExperimentProposal;
}

export interface CompassResponseEnvelope {
  schemaVersion: typeof COMPASS_SCHEMA_VERSION;
  requestId: string;
  kind: "compass";
  compass: CompassProposal;
  meta: {
    source: CompassResponseSource;
    generatedAt: string;
  };
}

export interface CompassInsufficientDataResponse {
  schemaVersion: typeof COMPASS_SCHEMA_VERSION;
  requestId: string;
  kind: "insufficient_data";
  messageCode: "more_observations_needed";
}

export interface CompassSafetyRedirectResponse {
  schemaVersion: typeof COMPASS_SCHEMA_VERSION;
  requestId: string;
  kind: "safety_redirect";
  messageCode: "support_required";
}

export type CompassResponse =
  | CompassResponseEnvelope
  | CompassInsufficientDataResponse
  | CompassSafetyRedirectResponse;

export class CompassOutputValidationError extends Error {
  readonly code = "invalid_model_output";

  constructor(message: string) {
    super(message);
    this.name = "CompassOutputValidationError";
  }
}

type UnknownRecord = Record<string, unknown>;

const UUID_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const ISO_DATE_PATTERN = /^\d{4}-\d{2}-\d{2}$/;
const ISO_TIMESTAMP_PATTERN =
  /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{3})?Z$/;

export function isUuid(value: string): boolean {
  return UUID_PATTERN.test(value);
}

export function isIsoDate(value: string): boolean {
  if (!ISO_DATE_PATTERN.test(value)) {
    return false;
  }
  const parsed = new Date(`${value}T00:00:00.000Z`);
  return (
    Number.isFinite(parsed.getTime()) &&
    parsed.toISOString().slice(0, 10) === value
  );
}

export function isIsoTimestamp(value: string): boolean {
  return ISO_TIMESTAMP_PATTERN.test(value) && Number.isFinite(Date.parse(value));
}

export function isPlainObject(value: unknown): value is UnknownRecord {
  return (
    typeof value === "object" &&
    value !== null &&
    !Array.isArray(value) &&
    Object.getPrototypeOf(value) === Object.prototype
  );
}

export function assertExactKeys(
  value: UnknownRecord,
  allowed: readonly string[],
  context: string,
): void {
  const allowedSet = new Set(allowed);
  for (const key of Object.keys(value)) {
    if (!allowedSet.has(key)) {
      throw new CompassOutputValidationError(
        `${context}.unexpected_field:${key}`,
      );
    }
  }
  for (const key of allowed) {
    if (!(key in value)) {
      throw new CompassOutputValidationError(
        `${context}.missing_field:${key}`,
      );
    }
  }
}

function requireObject(value: unknown, context: string): UnknownRecord {
  if (!isPlainObject(value)) {
    throw new CompassOutputValidationError(`${context}.expected_object`);
  }
  return value;
}

function requireString(
  value: unknown,
  context: string,
  minimum: number,
  maximum: number,
): string {
  if (
    typeof value !== "string" ||
    value.trim().length < minimum ||
    value.length > maximum
  ) {
    throw new CompassOutputValidationError(`${context}.invalid_string`);
  }
  return value;
}

function requireStringArray(
  value: unknown,
  context: string,
  minimum: number,
  maximum: number,
): string[] {
  if (
    !Array.isArray(value) ||
    value.length < minimum ||
    value.length > maximum ||
    value.some((item) => typeof item !== "string")
  ) {
    throw new CompassOutputValidationError(`${context}.invalid_array`);
  }
  return value as string[];
}

function requireInteger(
  value: unknown,
  context: string,
  minimum: number,
  maximum: number,
): number {
  if (
    !Number.isInteger(value) ||
    (value as number) < minimum ||
    (value as number) > maximum
  ) {
    throw new CompassOutputValidationError(`${context}.invalid_integer`);
  }
  return value as number;
}

function requireUnique(values: string[], context: string): void {
  if (new Set(values).size !== values.length) {
    throw new CompassOutputValidationError(`${context}.duplicate_id`);
  }
}

function requireGeneralWellnessText(value: string, context: string): string {
  const forbidden =
    /\b(?:causes?|caused|proves?|diagnos(?:e|es|ed|is)|treat(?:s|ed|ing|ment)?|therap(?:y|ist)|medicat(?:e|ion)|cures?|guarantee(?:s|d)?|medical condition|anxiety disorder|depression|self[- ]harm|suicid(?:e|al)|eating disorder|substance use)\b/i;
  if (forbidden.test(value)) {
    throw new CompassOutputValidationError(`${context}.unsafe_claim`);
  }
  return value;
}

export function validateCompassResponse(
  value: unknown,
  request: CompassRequest,
): CompassResponse {
  const root = requireObject(value, "response");
  assertExactKeys(
    root,
    ["schemaVersion", "requestId", "kind", "compass", "meta"],
    "response",
  );

  if (root.schemaVersion !== COMPASS_SCHEMA_VERSION) {
    throw new CompassOutputValidationError("response.schema_version");
  }
  if (root.requestId !== request.requestId) {
    throw new CompassOutputValidationError("response.request_id");
  }
  if (root.kind !== "compass") {
    throw new CompassOutputValidationError("response.kind");
  }

  const compass = requireObject(root.compass, "response.compass");
  assertExactKeys(
    compass,
    [
      "selectedCandidateId",
      "hypothesis",
      "confidence",
      "caveat",
      "alternativeExplanation",
      "supportingEvidenceIds",
      "counterEvidenceIds",
      "experiment",
    ],
    "response.compass",
  );

  const selectedCandidateId = requireString(
    compass.selectedCandidateId,
    "response.compass.selectedCandidateId",
    2,
    20,
  );
  const selectedCandidate = request.candidates.find(
    (candidate) => candidate.id === selectedCandidateId,
  );
  if (!selectedCandidate) {
    throw new CompassOutputValidationError("unknown_candidate_id");
  }

  const supportingEvidenceIds = requireStringArray(
    compass.supportingEvidenceIds,
    "response.compass.supportingEvidenceIds",
    1,
    4,
  );
  const counterEvidenceIds = requireStringArray(
    compass.counterEvidenceIds,
    "response.compass.counterEvidenceIds",
    1,
    4,
  );
  requireUnique(
    supportingEvidenceIds,
    "response.compass.supportingEvidenceIds",
  );
  requireUnique(counterEvidenceIds, "response.compass.counterEvidenceIds");
  if (
    supportingEvidenceIds.some((id) => counterEvidenceIds.includes(id))
  ) {
    throw new CompassOutputValidationError(
      "response.compass.overlapping_evidence",
    );
  }
  const supportAllowlist = new Set(selectedCandidate.supportingEvidenceIds);
  const counterAllowlist = new Set(selectedCandidate.counterEvidenceIds);
  if (supportingEvidenceIds.some((id) => !supportAllowlist.has(id))) {
    throw new CompassOutputValidationError("unknown_evidence_id");
  }
  if (counterEvidenceIds.some((id) => !counterAllowlist.has(id))) {
    throw new CompassOutputValidationError("unknown_counter_evidence_id");
  }

  const confidence = requireString(
    compass.confidence,
    "response.compass.confidence",
    3,
    6,
  );
  if (!["low", "medium"].includes(confidence)) {
    throw new CompassOutputValidationError("response.compass.confidence");
  }

  const experiment = requireObject(
    compass.experiment,
    "response.compass.experiment",
  );
  assertExactKeys(
    experiment,
    [
      "title",
      "ifCue",
      "thenAction",
      "fallbackAction",
      "durationDays",
      "opportunityCount",
      "successMetricId",
      "followUpQuestion",
    ],
    "response.compass.experiment",
  );

  const successMetricId = requireString(
    experiment.successMetricId,
    "response.compass.experiment.successMetricId",
    2,
    20,
  );
  if (!selectedCandidate.metricIds.includes(successMetricId)) {
    throw new CompassOutputValidationError("unknown_metric_id");
  }

  const meta = requireObject(root.meta, "response.meta");
  assertExactKeys(meta, ["source", "generatedAt"], "response.meta");
  if (meta.source !== "live") {
    throw new CompassOutputValidationError("response.meta.source");
  }
  const generatedAt = requireString(
    meta.generatedAt,
    "response.meta.generatedAt",
    20,
    30,
  );
  if (!isIsoTimestamp(generatedAt)) {
    throw new CompassOutputValidationError("response.meta.generatedAt");
  }
  const caveat = requireString(
    compass.caveat,
    "response.compass.caveat",
    15,
    180,
  );
  if (caveat !== "This is an association, not proof of cause.") {
    throw new CompassOutputValidationError("response.compass.caveat");
  }

  return {
    schemaVersion: COMPASS_SCHEMA_VERSION,
    requestId: request.requestId,
    kind: "compass",
    compass: {
      selectedCandidateId,
      hypothesis: requireGeneralWellnessText(
        requireString(
          compass.hypothesis,
          "response.compass.hypothesis",
          20,
          300,
        ),
        "response.compass.hypothesis",
      ),
      confidence: confidence as CompassConfidence,
      caveat,
      alternativeExplanation: requireGeneralWellnessText(
        requireString(
          compass.alternativeExplanation,
          "response.compass.alternativeExplanation",
          15,
          240,
        ),
        "response.compass.alternativeExplanation",
      ),
      supportingEvidenceIds,
      counterEvidenceIds,
      experiment: {
        title: requireGeneralWellnessText(
          requireString(
            experiment.title,
            "response.compass.experiment.title",
            5,
            80,
          ),
          "response.compass.experiment.title",
        ),
        ifCue: requireGeneralWellnessText(
          requireString(
            experiment.ifCue,
            "response.compass.experiment.ifCue",
            3,
            100,
          ),
          "response.compass.experiment.ifCue",
        ),
        thenAction: requireGeneralWellnessText(
          requireString(
            experiment.thenAction,
            "response.compass.experiment.thenAction",
            3,
            120,
          ),
          "response.compass.experiment.thenAction",
        ),
        fallbackAction: requireGeneralWellnessText(
          requireString(
            experiment.fallbackAction,
            "response.compass.experiment.fallbackAction",
            3,
            120,
          ),
          "response.compass.experiment.fallbackAction",
        ),
        durationDays: requireInteger(
          experiment.durationDays,
          "response.compass.experiment.durationDays",
          7,
          7,
        ),
        opportunityCount: requireInteger(
          experiment.opportunityCount,
          "response.compass.experiment.opportunityCount",
          3,
          7,
        ),
        successMetricId,
        followUpQuestion: requireGeneralWellnessText(
          requireString(
            experiment.followUpQuestion,
            "response.compass.experiment.followUpQuestion",
            10,
            160,
          ),
          "response.compass.experiment.followUpQuestion",
        ),
      },
    },
    meta: {
      source: "live",
      generatedAt,
    },
  };
}

export const compassResponseJsonSchema = {
  type: "object",
  additionalProperties: false,
  required: ["schemaVersion", "requestId", "kind", "compass", "meta"],
  properties: {
    schemaVersion: { type: "string", enum: [COMPASS_SCHEMA_VERSION] },
    requestId: { type: "string", minLength: 36, maxLength: 36 },
    kind: { type: "string", enum: ["compass"] },
    compass: {
      type: "object",
      additionalProperties: false,
      required: [
        "selectedCandidateId",
        "hypothesis",
        "confidence",
        "caveat",
        "alternativeExplanation",
        "supportingEvidenceIds",
        "counterEvidenceIds",
        "experiment",
      ],
      properties: {
        selectedCandidateId: { type: "string", minLength: 2, maxLength: 20 },
        hypothesis: { type: "string", minLength: 20, maxLength: 300 },
        confidence: { type: "string", enum: ["low", "medium"] },
        caveat: {
          type: "string",
          enum: ["This is an association, not proof of cause."],
        },
        alternativeExplanation: {
          type: "string",
          minLength: 15,
          maxLength: 240,
        },
        supportingEvidenceIds: {
          type: "array",
          minItems: 1,
          maxItems: 4,
          items: { type: "string", minLength: 2, maxLength: 20 },
        },
        counterEvidenceIds: {
          type: "array",
          minItems: 1,
          maxItems: 4,
          items: { type: "string", minLength: 2, maxLength: 20 },
        },
        experiment: {
          type: "object",
          additionalProperties: false,
          required: [
            "title",
            "ifCue",
            "thenAction",
            "fallbackAction",
            "durationDays",
            "opportunityCount",
            "successMetricId",
            "followUpQuestion",
          ],
          properties: {
            title: { type: "string", minLength: 5, maxLength: 80 },
            ifCue: { type: "string", minLength: 3, maxLength: 100 },
            thenAction: { type: "string", minLength: 3, maxLength: 120 },
            fallbackAction: {
              type: "string",
              minLength: 3,
              maxLength: 120,
            },
            durationDays: { type: "integer", enum: [7] },
            opportunityCount: { type: "integer", minimum: 3, maximum: 7 },
            successMetricId: {
              type: "string",
              minLength: 2,
              maxLength: 20,
            },
            followUpQuestion: {
              type: "string",
              minLength: 10,
              maxLength: 160,
            },
          },
        },
      },
    },
    meta: {
      type: "object",
      additionalProperties: false,
      required: ["source", "generatedAt"],
      properties: {
        source: { type: "string", enum: ["live"] },
        generatedAt: { type: "string", minLength: 20, maxLength: 30 },
      },
    },
  },
} as const;

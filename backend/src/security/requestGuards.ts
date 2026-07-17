import {
  COMPASS_SCHEMA_VERSION,
  type CompassCandidate,
  type CompassEvidence,
  type CompassMetric,
  type CompassReflectionContext,
  type CompassRequest,
  assertExactKeys,
  isIsoDate,
  isPlainObject,
  isUuid,
} from "../contracts/compass";

export const MAX_REQUEST_BYTES = 64 * 1024;
export const MAX_METRICS = 12;
export const MAX_EVIDENCE = 24;
export const MAX_CANDIDATES = 5;
export const MAX_REFLECTION_FIELD_LENGTH = 500;

export class RequestGuardError extends Error {
  readonly status: number;
  readonly code: string;

  constructor(code: string, status = 400) {
    super(code);
    this.name = "RequestGuardError";
    this.code = code;
    this.status = status;
  }
}

type UnknownRecord = Record<string, unknown>;

const RAW_UUID_PATTERN =
  /[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}/i;

function guard<T>(operation: () => T): T {
  try {
    return operation();
  } catch (error) {
    if (error instanceof RequestGuardError) {
      throw error;
    }
    const message =
      error instanceof Error ? error.message.split(":").at(-1) : undefined;
    throw new RequestGuardError(message || "invalid_request");
  }
}

function object(value: unknown, code: string): UnknownRecord {
  if (!isPlainObject(value)) {
    throw new RequestGuardError(code);
  }
  return value;
}

function exact(
  value: UnknownRecord,
  keys: readonly string[],
  code: string,
): void {
  try {
    assertExactKeys(value, keys, code);
  } catch {
    throw new RequestGuardError("unexpected_or_missing_field");
  }
}

function string(
  value: unknown,
  code: string,
  minimum: number,
  maximum: number,
): string {
  if (
    typeof value !== "string" ||
    value.trim().length < minimum ||
    value.length > maximum
  ) {
    throw new RequestGuardError(code);
  }
  return value;
}

function integer(
  value: unknown,
  code: string,
  minimum: number,
  maximum: number,
): number {
  if (
    !Number.isInteger(value) ||
    (value as number) < minimum ||
    (value as number) > maximum
  ) {
    throw new RequestGuardError(code);
  }
  return value as number;
}

function finite(
  value: unknown,
  code: string,
  minimum: number,
  maximum: number,
): number {
  if (
    typeof value !== "number" ||
    !Number.isFinite(value) ||
    value < minimum ||
    value > maximum
  ) {
    throw new RequestGuardError(code);
  }
  return value;
}

function stringArray(
  value: unknown,
  code: string,
  minimum: number,
  maximum: number,
): string[] {
  if (
    !Array.isArray(value) ||
    value.length < minimum ||
    value.length > maximum ||
    value.some((item) => typeof item !== "string")
  ) {
    throw new RequestGuardError(code);
  }
  return value as string[];
}

function ensureUnique(values: string[], code: string): void {
  if (new Set(values).size !== values.length) {
    throw new RequestGuardError(code);
  }
}

function metric(value: unknown): CompassMetric {
  const item = object(value, "invalid_metric");
  exact(item, ["id", "kind", "value", "unit", "sampleCount"], "metric");
  const id = string(item.id, "invalid_metric_id", 2, 20);
  if (!/^m[1-9]\d*$/.test(id)) {
    throw new RequestGuardError("invalid_metric_id");
  }
  if (item.kind !== "stress_average" || item.unit !== "score_1_10") {
    throw new RequestGuardError("unsupported_metric");
  }
  return {
    id,
    kind: "stress_average",
    value: finite(item.value, "invalid_metric_value", 1, 10),
    unit: "score_1_10",
    sampleCount: integer(item.sampleCount, "invalid_metric_sample_count", 1, 31),
  };
}

function evidence(value: unknown): CompassEvidence {
  const item = object(value, "invalid_evidence");
  exact(item, ["id", "date", "kind", "summary"], "evidence");
  const id = string(item.id, "invalid_evidence_id", 2, 20);
  if (!/^e[1-9]\d*$/.test(id)) {
    throw new RequestGuardError("invalid_evidence_id");
  }
  const date = string(item.date, "invalid_evidence_date", 10, 10);
  if (!isIsoDate(date)) {
    throw new RequestGuardError("invalid_evidence_date");
  }
  if (
    item.kind !== "outdoor_time_with_stress" &&
    item.kind !== "comparison_day"
  ) {
    throw new RequestGuardError("unsupported_evidence_kind");
  }
  const summary = string(item.summary, "invalid_evidence_summary", 1, 200);
  if (RAW_UUID_PATTERN.test(summary)) {
    throw new RequestGuardError("raw_identifier_not_allowed");
  }
  return {
    id,
    date,
    kind: item.kind,
    summary,
  };
}

function candidate(value: unknown): CompassCandidate {
  const item = object(value, "invalid_candidate");
  exact(
    item,
    [
      "id",
      "kind",
      "hypothesisSeed",
      "supportingEvidenceIds",
      "counterEvidenceIds",
      "metricIds",
      "coverage",
    ],
    "candidate",
  );
  const id = string(item.id, "invalid_candidate_id", 2, 20);
  if (!/^c[1-9]\d*$/.test(id)) {
    throw new RequestGuardError("invalid_candidate_id");
  }
  if (item.kind !== "outdoor_time_and_stress") {
    throw new RequestGuardError("unsupported_candidate_kind");
  }
  const hypothesisSeed = string(
    item.hypothesisSeed,
    "invalid_hypothesis_seed",
    10,
    240,
  );
  if (RAW_UUID_PATTERN.test(hypothesisSeed)) {
    throw new RequestGuardError("raw_identifier_not_allowed");
  }
  const supportingEvidenceIds = stringArray(
    item.supportingEvidenceIds,
    "invalid_supporting_evidence_ids",
    1,
    4,
  );
  const counterEvidenceIds = stringArray(
    item.counterEvidenceIds,
    "invalid_counter_evidence_ids",
    1,
    4,
  );
  const metricIds = stringArray(item.metricIds, "invalid_metric_ids", 1, 3);
  ensureUnique(supportingEvidenceIds, "duplicate_evidence_id");
  ensureUnique(counterEvidenceIds, "duplicate_counter_evidence_id");
  ensureUnique(metricIds, "duplicate_metric_id");
  if (
    supportingEvidenceIds.some((id) => counterEvidenceIds.includes(id))
  ) {
    throw new RequestGuardError("overlapping_evidence_id");
  }

  const coverage = object(item.coverage, "invalid_coverage");
  exact(coverage, ["observedDays", "eligibleDays"], "coverage");
  const observedDays = integer(
    coverage.observedDays,
    "invalid_observed_days",
    1,
    31,
  );
  const eligibleDays = integer(
    coverage.eligibleDays,
    "invalid_eligible_days",
    1,
    31,
  );
  if (observedDays > eligibleDays) {
    throw new RequestGuardError("invalid_coverage");
  }

  return {
    id,
    kind: "outdoor_time_and_stress",
    hypothesisSeed,
    supportingEvidenceIds,
    counterEvidenceIds,
    metricIds,
    coverage: {
      observedDays,
      eligibleDays,
    },
  };
}

function reflection(value: unknown): CompassReflectionContext {
  const item = object(value, "invalid_reflection");
  exact(item, ["wentWell", "blockers", "nextFocus"], "reflection");
  return {
    wentWell: string(
      item.wentWell,
      "reflection_field_too_long",
      0,
      MAX_REFLECTION_FIELD_LENGTH,
    ),
    blockers: string(
      item.blockers,
      "reflection_field_too_long",
      0,
      MAX_REFLECTION_FIELD_LENGTH,
    ),
    nextFocus: string(
      item.nextFocus,
      "reflection_field_too_long",
      0,
      MAX_REFLECTION_FIELD_LENGTH,
    ),
  };
}

export function requestByteLength(value: unknown): number {
  if (typeof value === "string") {
    return Buffer.byteLength(value, "utf8");
  }
  const encoded = JSON.stringify(value);
  return encoded === undefined ? 0 : Buffer.byteLength(encoded, "utf8");
}

export function validateCompassRequest(value: unknown): CompassRequest {
  return guard(() => {
    const root = object(value, "invalid_request");
    const allowedKeys = [
      "schemaVersion",
      "requestId",
      "mode",
      "window",
      "consent",
      "metrics",
      "evidence",
      "candidates",
      ...(Object.hasOwn(root, "reflection") ? ["reflection"] : []),
    ];
    exact(root, allowedKeys, "request");

    if (root.schemaVersion !== COMPASS_SCHEMA_VERSION) {
      throw new RequestGuardError("unsupported_schema_version");
    }
    const requestId = string(root.requestId, "invalid_request_id", 36, 36);
    if (!isUuid(requestId)) {
      throw new RequestGuardError("invalid_request_id");
    }
    if (root.mode !== "live" && root.mode !== "judge_demo") {
      throw new RequestGuardError("unsupported_mode");
    }

    const window = object(root.window, "invalid_window");
    exact(window, ["start", "end", "observedDays"], "window");
    const windowStart = string(window.start, "invalid_window_start", 10, 10);
    const windowEnd = string(window.end, "invalid_window_end", 10, 10);
    if (
      !isIsoDate(windowStart) ||
      !isIsoDate(windowEnd) ||
      windowStart >= windowEnd
    ) {
      throw new RequestGuardError("invalid_window");
    }

    const consent = object(root.consent, "invalid_consent");
    exact(consent, ["reflectionTextIncluded"], "consent");
    if (typeof consent.reflectionTextIncluded !== "boolean") {
      throw new RequestGuardError("invalid_consent");
    }

    if (!Array.isArray(root.metrics) || root.metrics.length > MAX_METRICS) {
      throw new RequestGuardError("too_many_metrics");
    }
    if (!Array.isArray(root.evidence) || root.evidence.length > MAX_EVIDENCE) {
      throw new RequestGuardError("too_many_evidence_items");
    }
    if (
      !Array.isArray(root.candidates) ||
      root.candidates.length > MAX_CANDIDATES
    ) {
      throw new RequestGuardError("too_many_candidates");
    }

    const metrics = root.metrics.map(metric);
    const evidenceItems = root.evidence.map(evidence);
    const candidates = root.candidates.map(candidate);
    ensureUnique(
      metrics.map((item) => item.id),
      "duplicate_metric_id",
    );
    ensureUnique(
      evidenceItems.map((item) => item.id),
      "duplicate_evidence_id",
    );
    ensureUnique(
      candidates.map((item) => item.id),
      "duplicate_candidate_id",
    );

    const metricIds = new Set(metrics.map((item) => item.id));
    const evidenceIds = new Set(evidenceItems.map((item) => item.id));
    for (const item of candidates) {
      if (
        item.supportingEvidenceIds.some((id) => !evidenceIds.has(id)) ||
        item.counterEvidenceIds.some((id) => !evidenceIds.has(id))
      ) {
        throw new RequestGuardError("unknown_evidence_id");
      }
      if (item.metricIds.some((id) => !metricIds.has(id))) {
        throw new RequestGuardError("unknown_metric_id");
      }
    }

    let reflectionContext: CompassReflectionContext | undefined;
    if (Object.hasOwn(root, "reflection")) {
      if (!consent.reflectionTextIncluded) {
        throw new RequestGuardError("reflection_without_consent");
      }
      reflectionContext = reflection(root.reflection);
    }

    return {
      schemaVersion: COMPASS_SCHEMA_VERSION,
      requestId,
      mode: root.mode,
      window: {
        start: windowStart,
        end: windowEnd,
        observedDays: integer(
          window.observedDays,
          "invalid_observed_days",
          1,
          31,
        ),
      },
      consent: {
        reflectionTextIncluded: consent.reflectionTextIncluded,
      },
      metrics,
      evidence: evidenceItems,
      candidates,
      ...(reflectionContext ? { reflection: reflectionContext } : {}),
    };
  });
}

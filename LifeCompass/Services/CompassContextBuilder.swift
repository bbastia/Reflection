import Foundation

enum CompassContextBuilderError: Error, Equatable {
    case ineligibleEvidence
    case missingEvidence
    case requestTooLarge
}

enum CompassContextBuilder {
    static let maximumRequestBytes = 64 * 1_024
    static let maximumReflectionFieldLength = 500

    static func prepare(
        candidate: PatternCandidate,
        logs: [DailyLog],
        reflection: Reflection?,
        includeReflection: Bool,
        mode: CompassRequestMode = .live,
        requestID: UUID = UUID(),
        calendar: Calendar = .current
    ) throws -> CompassPreparation {
        guard CompassLoopEngine.validateEvidence(for: candidate).isEligible else {
            throw CompassContextBuilderError.ineligibleEvidence
        }
        guard
            let exposedMean = candidate.exposedOutcome.mean,
            exposedMean.isFinite,
            let comparisonMean = candidate.comparisonOutcome.mean,
            comparisonMean.isFinite
        else {
            throw CompassContextBuilderError.missingEvidence
        }

        let rows = evidenceRows(candidate: candidate, logs: logs, calendar: calendar)
        guard !rows.supporting.isEmpty, !rows.counter.isEmpty else {
            throw CompassContextBuilderError.missingEvidence
        }

        var aliasToLogID: [String: UUID] = [:]
        var evidence: [CompassEvidence] = []

        for row in rows.supporting.prefix(4) {
            let alias = "e\(evidence.count + 1)"
            evidence.append(
                CompassEvidence(
                    id: alias,
                    date: isoDate(row.date, calendar: calendar),
                    kind: .outdoorTimeWithStress,
                    summary: "Outdoor time logged; same-day stress \(formatted(row.stress.value))/10."
                )
            )
            aliasToLogID[alias] = row.stress.id
        }

        let supportingAliases = evidence.map(\.id)

        for row in rows.counter.prefix(4) {
            let alias = "e\(evidence.count + 1)"
            evidence.append(
                CompassEvidence(
                    id: alias,
                    date: isoDate(row.date, calendar: calendar),
                    kind: .comparisonDay,
                    summary: "No outdoor time logged; stress \(formatted(row.stress.value))/10."
                )
            )
            aliasToLogID[alias] = row.stress.id
        }

        let counterAliases = evidence.dropFirst(supportingAliases.count).map(\.id)
        let observedDays = candidate.exposedOutcome.sampleCount + candidate.comparisonOutcome.sampleCount
        let eligibleDays = min(
            31,
            max(observedDays, calendar.dateComponents([.day], from: candidate.window.start, to: candidate.window.end).day ?? observedDays)
        )
        let metric = CompassMetric(
            id: "m1",
            kind: .stressAverage,
            value: exposedMean,
            unit: .scoreOneToTen,
            sampleCount: candidate.exposedOutcome.sampleCount
        )
        let compassCandidate = CompassCandidate(
            id: "c1",
            kind: .outdoorTimeAndStress,
            hypothesisSeed: "Outdoor time was associated with lower same-day stress: \(formatted(exposedMean)) across \(candidate.exposedOutcome.sampleCount) outdoor days versus \(formatted(comparisonMean)) across \(candidate.comparisonOutcome.sampleCount) comparison days.",
            supportingEvidenceIds: supportingAliases,
            counterEvidenceIds: counterAliases,
            metricIds: [metric.id],
            coverage: CompassCoverage(observedDays: observedDays, eligibleDays: eligibleDays)
        )

        let reflectionContext = reflectionContext(
            from: reflection,
            includeReflection: includeReflection
        )
        let request = CompassRequest(
            schemaVersion: compassSchemaVersion,
            requestId: requestID,
            mode: mode,
            window: CompassWindow(
                start: isoDate(candidate.window.start, calendar: calendar),
                end: isoDate(candidate.window.end, calendar: calendar),
                observedDays: observedDays
            ),
            consent: CompassConsent(reflectionTextIncluded: reflectionContext != nil),
            metrics: [metric],
            evidence: evidence,
            candidates: [compassCandidate],
            reflection: reflectionContext
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let encoded = try? encoder.encode(request), encoded.count <= maximumRequestBytes else {
            throw CompassContextBuilderError.requestTooLarge
        }

        return CompassPreparation(
            request: request,
            aliasToLogID: aliasToLogID,
            patternKind: candidate.patternKind,
            outcomeLogType: candidate.outcomeLogType,
            exposedOutcome: candidate.exposedOutcome,
            comparisonOutcome: candidate.comparisonOutcome,
            reflectionIncluded: reflectionContext != nil
        )
    }
}

private extension CompassContextBuilder {
    struct SupportingRow {
        let date: Date
        let stress: DailyLog
    }

    struct CounterRow {
        let date: Date
        let stress: DailyLog
    }

    static func evidenceRows(
        candidate: PatternCandidate,
        logs: [DailyLog],
        calendar: Calendar
    ) -> (supporting: [SupportingRow], counter: [CounterRow]) {
        let logsByID = logs.reduce(into: [UUID: DailyLog]()) { partialResult, log in
            partialResult[log.id] = log
        }
        let supportLogs = candidate.supportingEvidenceLogIDs.compactMap { logsByID[$0] }
        let supportByDay = Dictionary(
            grouping: supportLogs,
            by: { calendar.startOfDay(for: $0.date) }
        )
        let supporting = supportByDay.compactMap { day, dayLogs -> SupportingRow? in
            guard
                dayLogs.contains(where: { $0.logType == .outdoorTime && $0.value.isFinite && $0.value > 0 }),
                let stress = latestValidStress(in: dayLogs)
            else {
                return nil
            }
            return SupportingRow(date: day, stress: stress)
        }
        .sorted { $0.date < $1.date }

        let counter = candidate.counterEvidenceLogIDs
            .compactMap { logsByID[$0] }
            .filter { $0.logType == .stress && $0.value.isFinite && (1...10).contains($0.value) }
            .map { CounterRow(date: calendar.startOfDay(for: $0.date), stress: $0) }
            .sorted {
                if $0.date != $1.date { return $0.date < $1.date }
                return $0.stress.id.uuidString < $1.stress.id.uuidString
            }

        return (supporting, counter)
    }

    static func latestValidStress(in logs: [DailyLog]) -> DailyLog? {
        logs
            .filter { $0.logType == .stress && $0.value.isFinite && (1...10).contains($0.value) }
            .max {
                if $0.date != $1.date { return $0.date < $1.date }
                if $0.createdAt != $1.createdAt { return $0.createdAt < $1.createdAt }
                return $0.id.uuidString < $1.id.uuidString
            }
    }

    static func reflectionContext(
        from reflection: Reflection?,
        includeReflection: Bool
    ) -> CompassReflectionContext? {
        guard includeReflection, let reflection else { return nil }

        let context = CompassReflectionContext(
            wentWell: bounded(reflection.wentWell),
            blockers: bounded(reflection.blockers),
            nextFocus: bounded(reflection.nextFocus)
        )
        guard !context.wentWell.isEmpty || !context.blockers.isEmpty || !context.nextFocus.isEmpty else {
            return nil
        }
        return context
    }

    static func bounded(_ value: String) -> String {
        var result = ""
        result.reserveCapacity(min(value.count, maximumReflectionFieldLength))
        var utf16Count = 0

        for character in value {
            let nextCount = String(character).utf16.count
            guard utf16Count + nextCount <= maximumReflectionFieldLength else { break }
            result.append(character)
            utf16Count += nextCount
        }
        return result
    }

    static func isoDate(_ date: Date, calendar: Calendar) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(
            format: "%04d-%02d-%02d",
            components.year ?? 0,
            components.month ?? 0,
            components.day ?? 0
        )
    }

    static func formatted(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }
}

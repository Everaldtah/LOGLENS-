import Foundation

/// What the user can do to an alert. Each returns a changed copy, so the caller decides when to save it.
extension SecurityAlert {
    public var allStepsDone: Bool { !steps.isEmpty && completedStepCount == steps.count }

    public func settingStep(_ stepID: String, done: Bool) -> SecurityAlert {
        var copy = self
        guard let index = copy.steps.firstIndex(where: { $0.id == stepID }) else { return self }
        copy.steps[index].isDone = done
        return copy
    }

    public func resolved() -> SecurityAlert {
        var copy = self
        copy.status = .resolved
        copy.snoozedUntil = nil
        return copy
    }

    public func snoozed(until date: Date) -> SecurityAlert {
        var copy = self
        copy.status = .snoozed
        copy.snoozedUntil = date
        return copy
    }

    public func reopened() -> SecurityAlert {
        var copy = self
        copy.status = .open
        copy.snoozedUntil = nil
        return copy
    }
}

/// How long "Remind me later" hides an alert for.
public enum SnoozeOption: String, CaseIterable, Sendable, Identifiable {
    case oneHour, tomorrowMorning, oneWeek

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .oneHour: "In 1 hour"
        case .tomorrowMorning: "Tomorrow at 09:00"
        case .oneWeek: "In 1 week"
        }
    }

    /// The moment the alert comes back, worked out in UK time.
    public func until(from now: Date) -> Date {
        switch self {
        case .oneHour:
            return now.addingTimeInterval(3600)
        case .oneWeek:
            return now.addingTimeInterval(7 * 86_400)
        case .tomorrowMorning:
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = UKFormat.london
            let today = calendar.dateComponents([.year, .month, .day], from: now)
            var morning = DateComponents()
            morning.year = today.year
            morning.month = today.month
            morning.day = (today.day ?? 1) + 1
            morning.hour = 9
            return calendar.date(from: morning) ?? now.addingTimeInterval(86_400)
        }
    }
}

/// Which alerts the feed shows. Empty severities means every severity; nil status means every status.
public struct AlertFilter: Sendable, Equatable {
    public var severities: Set<Severity>
    public var status: AlertStatus?

    public init(severities: Set<Severity> = [], status: AlertStatus? = nil) {
        self.severities = severities
        self.status = status
    }

    public var isActive: Bool { !severities.isEmpty || status != nil }

    public func matches(_ alert: SecurityAlert) -> Bool {
        (severities.isEmpty || severities.contains(alert.severity)) && (status == nil || status == alert.status)
    }

    public func apply(_ alerts: [SecurityAlert]) -> [SecurityAlert] {
        alerts.filter(matches)
    }
}

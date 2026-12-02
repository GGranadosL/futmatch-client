import Foundation

// MARK: - MatchTemplate

/// A saved match configuration an admin can reuse ("Partidos guardados").
/// The backend saves one on every scheduled match an admin creates; publishing
/// with its `id` as `templateId` creates a new match and refreshes the same template.
public struct MatchTemplate: Identifiable, Equatable, Hashable {
    public let id: String
    public let fieldName: String
    public let settings: MatchTemplateSettings

    public init(id: String, fieldName: String, settings: MatchTemplateSettings) {
        self.id = id
        self.fieldName = fieldName
        self.settings = settings
    }
}

/// Mirrors the `POST /match/admin/create` fields stored with a template.
public struct MatchTemplateSettings: Equatable, Hashable {
    public let fieldId: String
    public let supervisorId: String?
    public let start: Date
    public let end: Date
    public let maxPlayers: Int
    public let minPlayersRequired: Int
    public let priceInCents: Int
    public let discountIds: [String]
    public let gender: MatchGender
    public let playerLevel: MatchPlayerLevel
    public let teamAId: String?
    public let teamBId: String?

    public init(
        fieldId: String,
        supervisorId: String?,
        start: Date,
        end: Date,
        maxPlayers: Int,
        minPlayersRequired: Int,
        priceInCents: Int,
        discountIds: [String] = [],
        gender: MatchGender = .mixed,
        playerLevel: MatchPlayerLevel = .any,
        teamAId: String? = nil,
        teamBId: String? = nil
    ) {
        self.fieldId = fieldId
        self.supervisorId = supervisorId
        self.start = start
        self.end = end
        self.maxPlayers = maxPlayers
        self.minPlayersRequired = minPlayersRequired
        self.priceInCents = priceInCents
        self.discountIds = discountIds
        self.gender = gender
        self.playerLevel = playerLevel
        self.teamAId = teamAId
        self.teamBId = teamBId
    }
}

// MARK: - Grouping

/// Templates of one field, shown as a collapsible section.
public struct MatchTemplateFieldGroup: Identifiable, Equatable {
    public let fieldId: String
    public let fieldName: String
    public let templates: [MatchTemplate]

    public var id: String { fieldId }
}

public enum MatchTemplateGrouping {
    /// Groups templates by field. The server returns templates most recently
    /// updated first, so keeping first-appearance order sorts each group by its
    /// most recent template and keeps that order inside the group.
    public static func groups(_ templates: [MatchTemplate]) -> [MatchTemplateFieldGroup] {
        var order: [String] = []
        var byField: [String: [MatchTemplate]] = [:]
        for template in templates {
            let fieldId = template.settings.fieldId
            if byField[fieldId] == nil { order.append(fieldId) }
            byField[fieldId, default: []].append(template)
        }
        return order.compactMap { fieldId in
            guard let items = byField[fieldId], let first = items.first else { return nil }
            return MatchTemplateFieldGroup(fieldId: fieldId, fieldName: first.fieldName, templates: items)
        }
    }
}

// MARK: - Schedule

public enum MatchTemplateSchedule {
    /// The calendar day to suggest when reusing a template: the next date on the
    /// template's weekday that is after the template's own date and whose start
    /// time (template hour/minute) is still in the future.
    /// Returns the start of that day; the form keeps hour and minute separately.
    public static func nextOccurrence(of start: Date, now: Date, calendar: Calendar = .current) -> Date {
        let templateDay = calendar.startOfDay(for: start)
        let today = calendar.startOfDay(for: now)
        let dayAfterTemplate = calendar.date(byAdding: .day, value: 1, to: templateDay) ?? templateDay
        let base = max(today, dayAfterTemplate)

        let weekday = calendar.component(.weekday, from: start)
        let baseWeekday = calendar.component(.weekday, from: base)
        let offset = (weekday - baseWeekday + 7) % 7
        var candidate = calendar.date(byAdding: .day, value: offset, to: base) ?? base

        let time = calendar.dateComponents([.hour, .minute], from: start)
        let candidateStart = calendar.date(
            bySettingHour: time.hour ?? 0, minute: time.minute ?? 0, second: 0, of: candidate
        ) ?? candidate
        if candidateStart <= now {
            candidate = calendar.date(byAdding: .day, value: 7, to: candidate) ?? candidate
        }
        return candidate
    }
}

// MARK: - Row formatting

public enum MatchTemplateFormatter {
    /// Capitalized localized weekday of the template, e.g. "Martes".
    public static func weekday(_ date: Date, locale: Locale = .current, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "EEEE"
        let day = formatter.string(from: date)
        return day.prefix(1).uppercased(with: locale) + day.dropFirst()
    }

    /// 24-hour "HH:mm" in the device's zone.
    public static func time(_ date: Date, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    /// "$21.00" from cents.
    public static func price(cents: Int) -> String {
        String(format: "$%.2f", Double(cents) / 100.0)
    }
}

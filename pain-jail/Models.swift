import Foundation

enum PainSeverity: Int, CaseIterable, Identifiable {
    case mild = 1
    case pain = 2
    case severe = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .mild: return "微疼"
        case .pain: return "疼痛"
        case .severe: return "剧烈疼痛"
        }
    }
}

enum TimeRange: String, CaseIterable, Identifiable {
    case days7
    case days30
    case days90
    case custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .days7: return "7天"
        case .days30: return "30天"
        case .days90: return "90天"
        case .custom: return "自定义"
        }
    }

    func interval(now: Date, customInterval: DateInterval?) -> DateInterval {
        let calendar = Calendar.current
        switch self {
        case .days7:
            let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) ?? now
            let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
            return DateInterval(start: start, end: end)
        case .days30:
            let start = calendar.date(byAdding: .day, value: -29, to: calendar.startOfDay(for: now)) ?? now
            let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
            return DateInterval(start: start, end: end)
        case .days90:
            let start = calendar.date(byAdding: .day, value: -89, to: calendar.startOfDay(for: now)) ?? now
            let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
            return DateInterval(start: start, end: end)
        case .custom:
            return customInterval ?? DateInterval(start: now, end: now)
        }
    }
}

struct PainType: Identifiable, Equatable, Hashable {
    let id: Int64
    let name: String
    let isBuiltin: Bool
    let createdAt: Date
}

struct DailyPainStat: Identifiable, Equatable {
    let date: Date
    let averageSeverity: Double
    let count: Int

    var id: Date { date }
}

struct TodaySeverityStat: Identifiable {
    let severity: PainSeverity
    let count: Int
    var id: Int { severity.id }
}

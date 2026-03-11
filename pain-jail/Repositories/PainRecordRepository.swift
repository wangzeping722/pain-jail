import Foundation
import GRDB

final class PainRecordRepository {
    private let dbQueue: DatabaseQueue

    init(dbQueue: DatabaseQueue) {
        self.dbQueue = dbQueue
    }

    func addRecord(typeId: Int64, severity: PainSeverity, occurredAt: Date = Date()) throws {
        let ts = Int64(occurredAt.timeIntervalSince1970)
        let now = Int64(Date().timeIntervalSince1970)
        try dbQueue.write { db in
            try db.execute(
                sql: """
                INSERT INTO pain_records (occurred_at, pain_type_id, severity, created_at)
                VALUES (?, ?, ?, ?)
                """,
                arguments: [ts, typeId, severity.rawValue, now]
            )
        }
    }

    func fetchTodaySeverityStats(typeId: Int64) throws -> [TodaySeverityStat] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        let startOfTomorrow = calendar.date(byAdding: .day, value: 1, to: startOfToday) ?? startOfToday
        let start = Int64(startOfToday.timeIntervalSince1970)
        let end = Int64(startOfTomorrow.timeIntervalSince1970)

        return try dbQueue.read { db in
            let rows = try Row.fetchAll(
                db,
                sql: """
                SELECT severity, COUNT(*) AS total
                FROM pain_records
                WHERE pain_type_id = ?
                  AND occurred_at >= ?
                  AND occurred_at < ?
                GROUP BY severity
                ORDER BY severity ASC
                """,
                arguments: [typeId, start, end]
            )

            return rows.compactMap { row in
                let severityRaw: Int = row["severity"]
                let count: Int = row["total"]
                guard let severity = PainSeverity(rawValue: severityRaw) else { return nil }
                return TodaySeverityStat(severity: severity, count: count)
            }
        }
    }

    func fetchDailyStats(range: DateInterval, typeId: Int64) throws -> [DailyPainStat] {
        let calendar = Calendar.current
        let start = Int64(range.start.timeIntervalSince1970)
        let end = Int64(range.end.timeIntervalSince1970)

        return try dbQueue.read { db in
            let rows = try Row.fetchAll(
                db,
                sql: """
                SELECT
                    date(occurred_at, 'unixepoch', 'localtime') AS day,
                    AVG(severity) AS avg_severity,
                    COUNT(*) AS total
                FROM pain_records
                WHERE pain_type_id = ?
                  AND occurred_at >= ?
                  AND occurred_at < ?
                GROUP BY day
                ORDER BY day ASC
                """,
                arguments: [typeId, start, end]
            )

            return rows.compactMap { row in
                guard let dayString: String = row["day"] else { return nil }
                let parts = dayString.split(separator: "-").compactMap { Int($0) }
                guard parts.count == 3 else { return nil }
                let date = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
                guard let date else { return nil }
                let avg: Double = row["avg_severity"]
                let count: Int = row["total"]
                return DailyPainStat(date: date, averageSeverity: avg, count: count)
            }
        }
    }
}

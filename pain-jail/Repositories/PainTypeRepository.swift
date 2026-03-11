import Foundation
import GRDB

final class PainTypeRepository {
    private let dbQueue: DatabaseQueue

    init(dbQueue: DatabaseQueue) {
        self.dbQueue = dbQueue
    }

    func fetchAllTypes() throws -> [PainType] {
        try dbQueue.read { db in
            let rows = try Row.fetchAll(
                db,
                sql: """
                SELECT id, name, is_builtin, created_at
                FROM pain_types
                ORDER BY is_builtin DESC, created_at ASC, id ASC
                """
            )
            return rows.map { row in
                PainType(
                    id: row["id"],
                    name: row["name"],
                    isBuiltin: (row["is_builtin"] as Int64) == 1,
                    createdAt: Date(timeIntervalSince1970: TimeInterval(row["created_at"] as Int64))
                )
            }
        }
    }

    func addCustomType(name: String) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let now = Int64(Date().timeIntervalSince1970)
        try dbQueue.write { db in
            try db.execute(
                sql: """
                INSERT INTO pain_types (name, is_builtin, created_at)
                VALUES (?, 0, ?)
                ON CONFLICT(name) DO NOTHING
                """,
                arguments: [trimmed, now]
            )
        }
    }

    func deleteCustomType(id: Int64) throws {
        try dbQueue.write { db in
            let isBuiltin: Int64? = try Int64.fetchOne(db, sql: "SELECT is_builtin FROM pain_types WHERE id = ?", arguments: [id])
            guard isBuiltin == 0 else { return }

            let hasRecords: Int64 = try Int64.fetchOne(
                db,
                sql: "SELECT COUNT(*) FROM pain_records WHERE pain_type_id = ?",
                arguments: [id]
            ) ?? 0
            guard hasRecords == 0 else { return }

            try db.execute(sql: "DELETE FROM pain_types WHERE id = ?", arguments: [id])
        }
    }
}

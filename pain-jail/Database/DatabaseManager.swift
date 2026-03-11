import Foundation
import GRDB

final class DatabaseManager {
    static let shared = DatabaseManager()

    let dbQueue: DatabaseQueue

    private init() {
        do {
            let fileManager = FileManager.default
            let supportURL = try fileManager.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let appFolder = supportURL.appendingPathComponent("PainJail", isDirectory: true)
            if !fileManager.fileExists(atPath: appFolder.path) {
                try fileManager.createDirectory(at: appFolder, withIntermediateDirectories: true)
            }
            let dbURL = appFolder.appendingPathComponent("pain_jail.sqlite")
            dbQueue = try DatabaseQueue(path: dbURL.path)

            try Migrations.migrator.migrate(dbQueue)
            try seedBuiltinPainTypesIfNeeded()
        } catch {
            fatalError("Database initialization failed: \(error)")
        }
    }

    private func seedBuiltinPainTypesIfNeeded() throws {
        let names = ["胃", "肠", "膝盖"]
        let now = Int64(Date().timeIntervalSince1970)
        try dbQueue.write { db in
            for name in names {
                try db.execute(
                    sql: """
                    INSERT INTO pain_types (name, is_builtin, created_at)
                    VALUES (?, 1, ?)
                    ON CONFLICT(name) DO NOTHING
                    """,
                    arguments: [name, now]
                )
            }
        }
    }
}

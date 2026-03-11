import Foundation
import GRDB

enum Migrations {
    static var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()

        migrator.registerMigration("v1_create_tables") { db in
            try db.create(table: "pain_types") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("name", .text).notNull().unique()
                t.column("is_builtin", .boolean).notNull().defaults(to: false)
                t.column("created_at", .integer).notNull()
            }

            try db.create(table: "pain_records") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("occurred_at", .integer).notNull()
                t.column("pain_type_id", .integer)
                    .notNull()
                    .indexed()
                    .references("pain_types", onDelete: .restrict)
                t.column("severity", .integer).notNull()
                t.column("created_at", .integer).notNull()
            }

            try db.create(index: "idx_records_occurred_at", on: "pain_records", columns: ["occurred_at"])
            try db.create(index: "idx_records_type_time", on: "pain_records", columns: ["pain_type_id", "occurred_at"])
        }

        return migrator
    }
}

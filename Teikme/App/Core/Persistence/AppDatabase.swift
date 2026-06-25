import Foundation
import GRDB

@MainActor
final class AppDatabase {
    static let shared = AppDatabase()

    let writer: any DatabaseWriter

    private init() {
        do {
            let databaseURL = try Self.makeDatabaseURL()
            writer = try DatabaseQueue(path: databaseURL.path)
            try Self.makeMigrator().migrate(writer)
        } catch {
            fatalError("Unable to open Teikme database: \(error)")
        }
    }

    private static func makeDatabaseURL() throws -> URL {
        let supportURL = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let folderURL = supportURL.appendingPathComponent("Teikme", isDirectory: true)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
        return folderURL.appendingPathComponent("teikme.sqlite")
    }

    private static func makeMigrator() -> DatabaseMigrator {
        var migrator = DatabaseMigrator()

        migrator.registerMigration("create account core tables") { db in
            try db.create(table: "rider_account") { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("account_token", .text).notNull().unique()
                table.column("login_kind", .text).notNull()
                table.column("email_address", .text)
                table.column("email_hash", .text).unique()
                table.column("password_hash", .text)
                table.column("display_alias", .text).notNull()
                table.column("avatar_asset", .text)
                table.column("bio_text", .text)
                table.column("background_asset", .text)
                table.column("status", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
                table.column("deleted_at", .datetime)
            }

            try db.create(index: "idx_rider_account_status", on: "rider_account", columns: ["status"])

            try db.create(table: "rider_connection") { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("source_account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("target_account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
                table.uniqueKey(["source_account_token", "target_account_token"])
            }

            try db.create(index: "idx_rider_connection_source", on: "rider_connection", columns: ["source_account_token", "state"])
            try db.create(index: "idx_rider_connection_target", on: "rider_connection", columns: ["target_account_token", "state"])

            try db.create(table: "rider_account_stats") { table in
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("outbound_connection_count", .integer).notNull().defaults(to: 0)
                table.column("inbound_connection_count", .integer).notNull().defaults(to: 0)
                table.column("entry_count", .integer).notNull().defaults(to: 0)
                table.column("acclaim_count", .integer).notNull().defaults(to: 0)
                table.column("updated_at", .datetime).notNull()
                table.primaryKey(["account_token"])
            }

            try db.create(table: "local_session") { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("account_token", .text)
                    .references("rider_account", column: "account_token", onDelete: .setNull)
                table.column("is_active", .boolean).notNull().defaults(to: false)
                table.column("started_at", .datetime)
                table.column("ended_at", .datetime)
                table.column("updated_at", .datetime).notNull()
            }
        }

        return migrator
    }
}

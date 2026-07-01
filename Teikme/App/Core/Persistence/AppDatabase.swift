import CryptoKit
import Foundation
import GRDB

private let fixedEmailRiderToken = "fixed-email-rider-tekme"
private let fixedEmailRiderAddress = "tekme@gmail.com"
private let fixedEmailRiderAddressDigest = "9c7cda7ea4d5e6f350e4debcc5eccc1b38b3d1f49605697d61dc65824a1c24ca"
private let fixedEmailRiderSecretDigest = "e316e06760ae82b27cc7a017da9517c4ccfdf60f2b3fab9da921933c8a3c4c57"
private let fixedEmailRiderAlias = "Tekme Rider"
private let fixedEmailRiderBio = "Dedicated to turning stock rides into\nhigh-performance, custom creations."

struct RiderIdentitySnapshot {
    let displayAlias: String
    let bioText: String
    let avatarAsset: String?
    let backgroundAsset: String?
}

struct RiderStatsSnapshot {
    let outboundConnectionCount: Int
    let inboundConnectionCount: Int
}

struct RiderProfileSnapshot {
    let accountToken: String
    let displayAlias: String
    let bioText: String
    let avatarAsset: String?
    let backgroundAsset: String?
    let outboundConnectionCount: Int
    let inboundConnectionCount: Int
}

struct RiderCreationSnapshot {
    let accountToken: String
    let imageResource: String
    let displayAlias: String
    let avatarAsset: String?
    let copyText: String
    let acclaimCount: Int
}

struct RiderEntrySnapshot {
    let entryToken: String
    let accountToken: String
    let imageResource: String
    let movieResource: String?
    let mediaKind: String
    let displayAlias: String
    let avatarAsset: String?
    let copyText: String
    let typeKey: String
    let acclaimCount: Int
}

struct RiderEntryRemarkSnapshot {
    let remarkToken: String
    let entryToken: String
    let accountToken: String
    let displayAlias: String
    let avatarAsset: String?
    let bodyText: String
    let createdAt: Date
}

struct RiderRoomSnapshot {
    let roomToken: String
    let accountToken: String
    let coverResource: String
    let descriptionText: String
    let displayAlias: String
    let memberCount: Int
    let createdAt: Date
}

struct RiderRoomRosterSnapshot {
    let accountToken: String
    let avatarAsset: String?
    let joinedAt: Date
}

struct RiderRoomDialogSnapshot {
    let dialogToken: String
    let roomToken: String
    let accountToken: String
    let displayAlias: String
    let avatarAsset: String?
    let lineKind: String
    let bodyText: String
    let durationText: String?
    let audioResource: String?
    let createdAt: Date
}

struct RiderDirectorySnapshot {
    let accountToken: String
    let displayAlias: String
    let avatarAsset: String?
}

struct RiderDialogThreadSnapshot {
    let dialogToken: String
    let peerAccountToken: String
    let displayAlias: String
    let avatarAsset: String?
    let previewText: String
    let unreadCount: Int
    let updatedAt: Date
}

struct RiderPrivateDialogLineSnapshot {
    let lineToken: String
    let dialogToken: String
    let accountToken: String
    let displayAlias: String
    let avatarAsset: String?
    let lineKind: String
    let bodyText: String
    let durationText: String?
    let audioResource: String?
    let createdAt: Date
}

@MainActor
final class AppDatabase {
    static let shared = AppDatabase()

    let writer: any DatabaseWriter
    private let defaults = UserDefaults.standard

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
                table.column("device_token", .text)
                table.column("visitor_token", .text).unique()
                table.column("merged_account_token", .text)
                    .references("rider_account", column: "account_token", onDelete: .setNull)
                table.column("bind_email_at", .datetime)
                table.column("display_alias", .text).notNull().unique()
                table.column("avatar_asset", .text)
                table.column("bio_text", .text)
                table.column("background_asset", .text)
                table.column("wallet_balance", .integer).notNull().defaults(to: 0)
                table.column("status", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
                table.column("deleted_at", .datetime)
            }

            try db.create(index: "idx_rider_account_status", on: "rider_account", columns: ["status"])
            try db.create(index: "idx_rider_account_device", on: "rider_account", columns: ["device_token"])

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

        migrator.registerMigration("add stable account identity fields") { db in
            let columns = Set(try String.fetchAll(db, sql: "SELECT name FROM pragma_table_info('rider_account')"))

            if !columns.contains("device_token") {
                try db.alter(table: "rider_account") { table in
                    table.add(column: "device_token", .text)
                }
            }

            if !columns.contains("visitor_token") {
                try db.alter(table: "rider_account") { table in
                    table.add(column: "visitor_token", .text)
                }
            }

            if !columns.contains("merged_account_token") {
                try db.alter(table: "rider_account") { table in
                    table.add(column: "merged_account_token", .text)
                }
            }

            if !columns.contains("bind_email_at") {
                try db.alter(table: "rider_account") { table in
                    table.add(column: "bind_email_at", .datetime)
                }
            }

            try db.execute(sql: "CREATE INDEX IF NOT EXISTS idx_rider_account_device ON rider_account(device_token)")
            try db.execute(sql: "CREATE UNIQUE INDEX IF NOT EXISTS idx_rider_account_visitor_token ON rider_account(visitor_token) WHERE visitor_token IS NOT NULL")
            try db.execute(sql: "CREATE UNIQUE INDEX IF NOT EXISTS idx_rider_account_display_alias ON rider_account(display_alias)")
        }

        migrator.registerMigration("seed rider directory profiles") { db in
            let columns = Set(try String.fetchAll(db, sql: "SELECT name FROM pragma_table_info('rider_account')"))
            if !columns.contains("wallet_balance") {
                try db.alter(table: "rider_account") { table in
                    table.add(column: "wallet_balance", .integer).notNull().defaults(to: 0)
                }
            }

            let now = Date()
            let existingAccountCount = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM rider_account") ?? 0
            if existingAccountCount == 0 {
                try db.execute(sql: "INSERT OR REPLACE INTO sqlite_sequence (name, seq) VALUES ('rider_account', 9999)")
            }

            let directoryProfiles: [(String, String)] = [
                ("Avery Stone", "Cafe racer builder focused on clean lines and quiet detail."),
                ("Mason Reed", "Weekend tuner chasing smoother rides and better corner exits."),
                ("Lena Brooks", "Paint, trim, and stance ideas for luxury street builds."),
                ("Caleb Turner", "Garage regular testing small upgrades with big visual impact."),
                ("Mila Hayes", "Interior texture fan with a soft spot for night drives."),
                ("Ethan Cross", "Carbon accents, exhaust notes, and subtle performance tweaks."),
                ("Nora Bennett", "Classic silhouettes with modern lighting and tidy fitment."),
                ("Owen Parker", "Daily rider collecting practical mod notes from every route."),
                ("Ivy Morgan", "Luxury wrap concepts and detail-first visual direction."),
                ("Logan Pierce", "Track-inspired upgrades for polished road builds."),
                ("Aria Collins", "Color matching, wheel choices, and low-key custom style."),
                ("Noah Blake", "Suspension setup notes for confident city cruising."),
                ("Sofia Lane", "Lightweight parts, refined interiors, and clean dashboards."),
                ("Lucas Grant", "Turbo dreams, careful planning, and weekend garage tests."),
                ("Emma Wells", "Premium leather details and warm cabin lighting ideas."),
                ("Liam Foster", "Balanced builds that keep comfort and presence together."),
                ("Chloe Hart", "Minimal body kits and sharp detail photography."),
                ("Henry Vaughn", "Wheel fitment notes from long highway runs."),
                ("Grace Miller", "Elegant trim upgrades with a practical daily mindset."),
                ("Jack Rivera", "Street performance concepts with a clean luxury finish.")
            ]

            let tokens = directoryProfiles.indices.map { String(format: "seed-rider-%03d", $0 + 1) }

            for (index, profile) in directoryProfiles.enumerated() {
                let token = tokens[index]
                let createdAt = now.addingTimeInterval(TimeInterval(-index * 3_600))
                let entryCount = (index % 7) + 1
                let acclaimCount = 18 + ((index * 37) % 480)

                try db.execute(
                    sql: """
                    INSERT OR IGNORE INTO rider_account (
                        account_token,
                        login_kind,
                        display_alias,
                        bio_text,
                        wallet_balance,
                        status,
                        created_at,
                        updated_at
                    ) VALUES (?, 'seeded', ?, ?, 0, 'active', ?, ?)
                    """,
                    arguments: [token, profile.0, profile.1, createdAt, now]
                )

                try db.execute(
                    sql: """
                    INSERT OR IGNORE INTO rider_account_stats (
                        account_token,
                        outbound_connection_count,
                        inbound_connection_count,
                        entry_count,
                        acclaim_count,
                        updated_at
                    ) VALUES (?, 3, 3, ?, ?, ?)
                    """,
                    arguments: [token, entryCount, acclaimCount, now]
                )
            }

            for index in tokens.indices {
                for offset in 1...3 {
                    let sourceToken = tokens[index]
                    let targetToken = tokens[(index + offset) % tokens.count]
                    let connectedAt = now.addingTimeInterval(TimeInterval(-(index * 180 + offset * 30)))

                    try db.execute(
                        sql: """
                        INSERT OR IGNORE INTO rider_connection (
                            source_account_token,
                            target_account_token,
                            state,
                            created_at,
                            updated_at
                        ) VALUES (?, ?, 'active', ?, ?)
                        """,
                        arguments: [sourceToken, targetToken, connectedAt, now]
                    )
                }
            }

            try db.execute(sql: "UPDATE rider_account SET wallet_balance = 0 WHERE login_kind = 'seeded'")
        }

        migrator.registerMigration("assign seeded rider visual resources") { db in
            let visualResources: [(String, String, String)] = [
                ("seed-rider-001", "hs/anime_cat_girl.png", "bg/bikesquad_fistbump.png"),
                ("seed-rider-002", "hs/anime_couple_angel.png", "bg/bmw_s1000rr_blue_sky.png"),
                ("seed-rider-003", "hs/anime_couple_boy_tshirt.png", "bg/bmw_s1000rr_white_showroom.png"),
                ("seed-rider-004", "hs/anime_couple_dark_profile.png", "bg/ducati_panigale_autumn.png"),
                ("seed-rider-005", "hs/anime_couple_profile_blue.png", "bg/ducati_red_car_sunset.png"),
                ("seed-rider-006", "hs/anime_couple_school.png", "bg/ducati_yellow_garage.png"),
                ("seed-rider-007", "hs/anime_girl_brown_bun.png", "bg/harley_sportster_beach_sunset.png"),
                ("seed-rider-008", "hs/anime_girl_school_blackhair.png", "bg/harley_sportster_cloudy.png"),
                ("seed-rider-009", "hs/anime_girl_surprised.png", "bg/honda_cbr_sunset.png"),
                ("seed-rider-010", "hs/anime_girl_wine_darkhair.png", "bg/honda_dirt_dust.png"),
                ("seed-rider-011", "hs/anime_winter_coffee.png", "bg/honda_vfr_blue_mountain.png"),
                ("seed-rider-012", "hs/boy_cap_bench_street.png", "bg/kawasaki_ninja_stormy.png"),
                ("seed-rider-013", "hs/boy_dog_park_bench.png", "bg/naked_bike_rain_dark.png"),
                ("seed-rider-014", "hs/cartoon_couple_orange.png", "bg/ninja_waterfront_dusk.png"),
                ("seed-rider-015", "hs/cat_fish_sunglasses.png", "bg/royal_enfield_classic_forest.png"),
                ("seed-rider-016", "hs/couple_beach_seagulls.png", "bg/sportbike_desert_lean.png"),
                ("seed-rider-017", "hs/girl_cat_beanie_selfie.png", "bg/sportbike_wheelie_red.png"),
                ("seed-rider-018", "hs/girl_cat_ears_subway.png", "bg/triumph_cruiser_brick.png"),
                ("seed-rider-019", "hs/girl_tulip_meadow.png", "bg/yamaha_mt09_mountain_road.png"),
                ("seed-rider-020", "hs/girl_white_shirt_tie.png", "bg/yamaha_mt09_volcanic_road.png")
            ]

            for resource in visualResources {
                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET avatar_asset = ?,
                        background_asset = ?,
                        updated_at = ?
                    WHERE account_token = ?
                        AND login_kind = 'seeded'
                    """,
                    arguments: [resource.1, resource.2, Date(), resource.0]
                )
            }
        }

        migrator.registerMigration("move rider account ids to public range") { db in
            let minimumId = try Int.fetchOne(db, sql: "SELECT MIN(id) FROM rider_account")

            guard let minimumId, minimumId < 10_000 else {
                let maximumId = try Int.fetchOne(db, sql: "SELECT MAX(id) FROM rider_account") ?? 9_999
                try db.execute(
                    sql: "INSERT OR REPLACE INTO sqlite_sequence (name, seq) VALUES ('rider_account', ?)",
                    arguments: [max(maximumId, 9_999)]
                )
                return
            }

            try db.execute(sql: "UPDATE rider_account SET id = id + 9999 WHERE id < 10000")

            let maximumId = try Int.fetchOne(db, sql: "SELECT MAX(id) FROM rider_account") ?? 9_999
            try db.execute(
                sql: "INSERT OR REPLACE INTO sqlite_sequence (name, seq) VALUES ('rider_account', ?)",
                arguments: [max(maximumId, 9_999)]
            )
        }

        migrator.registerMigration("create rider creation catalog") { db in
            try db.create(table: "rider_creation", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("creation_token", .text).notNull().unique()
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("image_resource", .text).notNull()
                table.column("model_text", .text).notNull()
                table.column("body_kit", .text).notNull()
                table.column("style_text", .text).notNull()
                table.column("copy_text", .text).notNull()
                table.column("acclaim_count", .integer).notNull().defaults(to: 0)
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
            }

            try db.create(index: "idx_rider_creation_account", on: "rider_creation", columns: ["account_token", "created_at"])

            let carImages = [
                "bimota_silver_gold.png",
                "bmw_s1000rr_red_sunset.png",
                "cruiser_city_sunset.png",
                "cruiser_classic_cloudy.png",
                "cruiser_dark_rain.png",
                "cruiser_desert_red.png",
                "ducati_streetfighter_dark.png",
                "ducati_v4_italian.png",
                "cfmoto_sr_purple_bamboo.png",
                "benelli_752s_dark_studio.png",
                "streetfighter_night_city.png",
                "yamaha_cruiser_teal.png",
                "yamaha_cruiser_white.png",
                "yamaha_naked_night.png",
                "yamaha_r1_blue.png",
                "yamaha_r1_garage.png",
                "yamaha_r1_purple_neon.png",
                "yamaha_r1_rain_red.png",
                "yamaha_r1_silver.png",
                "yamaha_r1_white_waterfront.png"
            ]
            let models = [
                "BMW S1000RR", "Ducati V4", "Yamaha R1", "Benelli 752S",
                "CFMoto SR", "Bimota Tesi", "Classic Cruiser", "Night Streetfighter"
            ]
            let bodyKits = ["Sporty", "Classic", "Aggressive", "Elegant"]
            let styles = [
                "forged rims, sharp lighting and a clean carbon body kit",
                "wide stance, smoked lamps and refined touring details",
                "neon accents, gloss trim and a track-ready lower fairing",
                "classic chrome touches, warm lighting and polished panels",
                "dark rain finish, compact aero pieces and low city glow",
                "desert red paint, sculpted side panels and bold wheel trim"
            ]
            let copyLines = [
                "When performance meets luxury – the ultimate car upgrade. 🔧✨",
                "A sharper stance with premium details for every night ride.",
                "Clean body lines, bright lighting, and a more confident road presence.",
                "Luxury tuning with just enough aggression to feel alive.",
                "A refined custom build shaped for speed, comfort, and style.",
                "Modern upgrades wrapped around a timeless riding silhouette."
            ]
            let creationCounts = [3, 5, 2, 7, 1, 4, 6, 8, 2, 5, 3, 7, 1, 4, 6, 8, 2, 5, 3, 4]
            let now = Date()

            for accountIndex in 0..<20 {
                let accountToken = String(format: "seed-rider-%03d", accountIndex + 1)
                let count = creationCounts[accountIndex]

                for itemIndex in 0..<count {
                    let imageIndex = (accountIndex * 3 + itemIndex) % carImages.count
                    let model = models[(accountIndex + itemIndex) % models.count]
                    let bodyKit = bodyKits[(accountIndex + itemIndex) % bodyKits.count]
                    let style = styles[(accountIndex * 2 + itemIndex) % styles.count]
                    let copy = copyLines[(accountIndex + itemIndex * 2) % copyLines.count]
                    let createdAt = now.addingTimeInterval(TimeInterval(-(accountIndex * 7_200 + itemIndex * 1_800)))

                    try db.execute(
                        sql: """
                        INSERT OR IGNORE INTO rider_creation (
                            creation_token,
                            account_token,
                            image_resource,
                            model_text,
                            body_kit,
                            style_text,
                            copy_text,
                            acclaim_count,
                            created_at,
                            updated_at
                        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                        """,
                        arguments: [
                            "seed-creation-\(accountToken)-\(itemIndex + 1)",
                            accountToken,
                            carImages[imageIndex],
                            model,
                            bodyKit,
                            style,
                            copy,
                            12 + ((accountIndex + 1) * (itemIndex + 3) * 7) % 520,
                            createdAt,
                            now
                        ]
                    )
                }

                try db.execute(
                    sql: "UPDATE rider_account_stats SET entry_count = ?, updated_at = ? WHERE account_token = ?",
                    arguments: [count, now, accountToken]
                )
            }
        }

        migrator.registerMigration("create rider room catalog") { db in
            try db.create(table: "rider_room", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("room_token", .text).notNull().unique()
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("cover_resource", .text).notNull()
                table.column("description_text", .text).notNull()
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
            }

            try db.create(index: "idx_rider_room_state_created", on: "rider_room", columns: ["state", "created_at"])
        }

        migrator.registerMigration("seed rider rooms and rosters") { db in
            try db.create(table: "rider_room_roster", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("room_token", .text).notNull()
                    .references("rider_room", column: "room_token", onDelete: .cascade)
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("role_text", .text).notNull().defaults(to: "participant")
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
                table.uniqueKey(["room_token", "account_token"])
            }

            try db.create(index: "idx_rider_room_roster_room", on: "rider_room_roster", columns: ["room_token", "state"])

            let now = Date()
            let seededRooms: [(String, String, String, String, [String])] = [
                (
                    "seed-room-luxury-ride-modders",
                    "seed-rider-006",
                    "room_modders_background",
                    "Luxury Ride Modders",
                    [
                        "seed-rider-006", "seed-rider-001", "seed-rider-002", "seed-rider-003",
                        "seed-rider-004", "seed-rider-005", "seed-rider-007", "seed-rider-008",
                        "seed-rider-009", "seed-rider-010", "seed-rider-011", "seed-rider-012",
                        "seed-rider-013", "seed-rider-014", "seed-rider-015", "seed-rider-016"
                    ]
                ),
                (
                    "seed-room-luxury-riders",
                    "seed-rider-014",
                    "room_riders_background",
                    "Luxury Riders",
                    [
                        "seed-rider-014", "seed-rider-017", "seed-rider-018", "seed-rider-019",
                        "seed-rider-020", "seed-rider-001", "seed-rider-004", "seed-rider-009"
                    ]
                )
            ]

            for (index, room) in seededRooms.enumerated() {
                let createdAt = now.addingTimeInterval(TimeInterval(-(index + 1) * 3_600))
                try db.execute(
                    sql: """
                    INSERT OR IGNORE INTO rider_room (
                        room_token,
                        account_token,
                        cover_resource,
                        description_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, 'active', ?, ?)
                    """,
                    arguments: [room.0, room.1, room.2, room.3, createdAt, now]
                )

                for (memberIndex, accountToken) in room.4.enumerated() {
                    try db.execute(
                        sql: """
                        INSERT OR IGNORE INTO rider_room_roster (
                            room_token,
                            account_token,
                            role_text,
                            state,
                            created_at,
                            updated_at
                        ) VALUES (?, ?, ?, 'active', ?, ?)
                        """,
                        arguments: [
                            room.0,
                            accountToken,
                            accountToken == room.1 ? "owner" : "participant",
                            createdAt.addingTimeInterval(TimeInterval(memberIndex * 45)),
                            now
                        ]
                    )
                }
            }
        }

        migrator.registerMigration("create rider restriction ledger") { db in
            try db.create(table: "rider_restriction", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("source_account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("target_account_token", .text)
                    .references("rider_account", column: "account_token", onDelete: .setNull)
                table.column("target_alias", .text).notNull()
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
                table.uniqueKey(["source_account_token", "target_alias"])
            }

            try db.create(index: "idx_rider_restriction_source", on: "rider_restriction", columns: ["source_account_token", "state"])
            try db.create(index: "idx_rider_restriction_target", on: "rider_restriction", columns: ["target_account_token", "state"])
        }

        migrator.registerMigration("create public rider entry stream") { db in
            try db.create(table: "rider_entry", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("entry_token", .text).notNull().unique()
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("image_resource", .text).notNull()
                table.column("type_key", .text).notNull()
                table.column("copy_text", .text).notNull()
                table.column("acclaim_count", .integer).notNull().defaults(to: 0)
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
            }

            try db.create(index: "idx_rider_entry_type", on: "rider_entry", columns: ["type_key", "state", "created_at"])
            try db.create(index: "idx_rider_entry_account", on: "rider_entry", columns: ["account_token", "created_at"])

            let imageResources = [
                "bmw_s1000rr_red_sunset.png",
                "ducati_v4_italian.png",
                "yamaha_r1_blue.png",
                "streetfighter_night_city.png",
                "cruiser_dark_rain.png",
                "cfmoto_sr_purple_bamboo.png",
                "yamaha_cruiser_white.png",
                "benelli_752s_dark_studio.png",
                "bimota_silver_gold.png",
                "ducati_streetfighter_dark.png",
                "yamaha_r1_garage.png",
                "cruiser_desert_red.png"
            ]
            let copies = [
                "Track-focused tuning with sharper throttle response, lighter wheels, and cleaner braking confidence.",
                "A sculpted body kit, deep paint tone, and refined stance bring the whole build together.",
                "Soft ambient lighting, premium trim, and a cleaner cockpit turn every ride into a luxury cabin.",
                "Forged rims, carbon accents, and a tighter setup make this machine feel ready for the next sprint.",
                "Gloss black details, smoked lights, and a low aggressive profile without losing the premium feel.",
                "Warm interior accents and smoother surfaces make the build feel calm, expensive, and road-ready.",
                "Sharper aero pieces and performance tires give the bike a more planted, high-speed personality.",
                "A bold color balance with subtle chrome touches keeps the custom look elegant instead of loud.",
                "Cabin-inspired detailing, stitched texture, and cleaner controls make the rider space feel upgraded.",
                "A stronger road presence with tuned suspension, lighter parts, and a confident exhaust note.",
                "Fresh side panels, precise lighting, and a luxury finish that still feels fast.",
                "Premium seat texture, tidy dashboard details, and soft glow lighting for night rides."
            ]
            let types = ["Performance", "Appearance", "Interior"]
            let counts = [3, 2, 1, 3, 2, 1, 2, 3]
            let now = Date()
            var runningIndex = 0

            for accountIndex in 0..<8 {
                let accountToken = String(format: "seed-rider-%03d", accountIndex + 1)
                for itemIndex in 0..<counts[accountIndex] {
                    let typeKey = types[(accountIndex + itemIndex) % types.count]
                    let createdAt = now.addingTimeInterval(TimeInterval(-(accountIndex * 9_600 + itemIndex * 2_400)))
                    try db.execute(
                        sql: """
                        INSERT OR IGNORE INTO rider_entry (
                            entry_token,
                            account_token,
                            image_resource,
                            type_key,
                            copy_text,
                            acclaim_count,
                            state,
                            created_at,
                            updated_at
                        ) VALUES (?, ?, ?, ?, ?, ?, 'active', ?, ?)
                        """,
                        arguments: [
                            "seed-entry-\(accountToken)-\(itemIndex + 1)",
                            accountToken,
                            imageResources[runningIndex % imageResources.count],
                            typeKey,
                            copies[runningIndex % copies.count],
                            24 + ((accountIndex + 2) * (itemIndex + 5) * 9) % 460,
                            createdAt,
                            now
                        ]
                    )
                    runningIndex += 1
                }
            }
        }

        migrator.registerMigration("create rider entry acclaim ledger") { db in
            try db.create(table: "rider_entry_acclaim", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("entry_token", .text).notNull()
                    .references("rider_entry", column: "entry_token", onDelete: .cascade)
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
                table.uniqueKey(["entry_token", "account_token"])
            }

            try db.create(index: "idx_rider_entry_acclaim_entry", on: "rider_entry_acclaim", columns: ["entry_token", "state"])
            try db.create(index: "idx_rider_entry_acclaim_account", on: "rider_entry_acclaim", columns: ["account_token", "state"])
        }

        migrator.registerMigration("create rider entry remark ledger") { db in
            try db.create(table: "rider_entry_remark", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("remark_token", .text).notNull().unique()
                table.column("entry_token", .text).notNull()
                    .references("rider_entry", column: "entry_token", onDelete: .cascade)
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("body_text", .text).notNull()
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
            }

            try db.create(index: "idx_rider_entry_remark_entry", on: "rider_entry_remark", columns: ["entry_token", "state", "created_at"])
            try db.create(index: "idx_rider_entry_remark_account", on: "rider_entry_remark", columns: ["account_token", "state"])

            let entryToken = "seed-entry-seed-rider-001-1"
            let exists = try Bool.fetchOne(
                db,
                sql: "SELECT EXISTS(SELECT 1 FROM rider_entry WHERE entry_token = ?)",
                arguments: [entryToken]
            ) ?? false
            guard exists else { return }

            let now = Date()
            let seededRemarks: [(String, String, String, TimeInterval)] = [
                ("seed-entry-remark-001", "seed-rider-003", "That setup feels seriously premium. The rim choice is perfect.", -120),
                ("seed-entry-remark-002", "seed-rider-005", "Clean luxury energy — I’d love to see this with warmer cabin lighting.", -60)
            ]
            for item in seededRemarks {
                let createdAt = now.addingTimeInterval(item.3)
                try db.execute(
                    sql: """
                    INSERT OR IGNORE INTO rider_entry_remark (
                        remark_token,
                        entry_token,
                        account_token,
                        body_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, 'active', ?, ?)
                    """,
                    arguments: [item.0, entryToken, item.1, item.2, createdAt, now]
                )
            }
        }

        migrator.registerMigration("add public rider entry media kind") { db in
            let columns = Set(try String.fetchAll(db, sql: "SELECT name FROM pragma_table_info('rider_entry')"))
            if !columns.contains("media_kind") {
                try db.alter(table: "rider_entry") { table in
                    table.add(column: "media_kind", .text).notNull().defaults(to: "image")
                }
            }
            try db.execute(sql: "UPDATE rider_entry SET media_kind = 'image' WHERE media_kind IS NULL OR media_kind = ''")
        }

        migrator.registerMigration("add public rider entry movie resource") { db in
            let columns = Set(try String.fetchAll(db, sql: "SELECT name FROM pragma_table_info('rider_entry')"))
            if !columns.contains("movie_resource") {
                try db.alter(table: "rider_entry") { table in
                    table.add(column: "movie_resource", .text)
                }
            }
        }

        migrator.registerMigration("create rider room dialog ledger") { db in
            try db.create(table: "rider_room_dialog", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("dialog_token", .text).notNull().unique()
                table.column("room_token", .text).notNull()
                    .references("rider_room", column: "room_token", onDelete: .cascade)
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("line_kind", .text).notNull()
                table.column("body_text", .text).notNull().defaults(to: "")
                table.column("duration_text", .text)
                table.column("audio_resource", .text)
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
            }

            try db.create(index: "idx_rider_room_dialog_room", on: "rider_room_dialog", columns: ["room_token", "state", "created_at"])

            let now = Date()
            let seededLines: [(String, String, String, TimeInterval)] = [
                ("seed-room-luxury-ride-modders", "seed-rider-007", "Thinking about swapping out my stock exhaust for something louder.", -180),
                ("seed-room-luxury-ride-modders", "seed-rider-014", "Definitely go for a titanium exhaust. Lightweight and sounds amazing!", -60)
            ]

            for (index, line) in seededLines.enumerated() {
                let createdAt = now.addingTimeInterval(line.3 + TimeInterval(index))
                try db.execute(
                    sql: """
                    INSERT OR IGNORE INTO rider_room_dialog (
                        dialog_token,
                        room_token,
                        account_token,
                        line_kind,
                        body_text,
                        duration_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, ?, ?, 'active', ?, ?)
                    """,
                    arguments: [
                        "seed-room-dialog-\(index + 1)",
                        line.0,
                        line.1,
                        "text",
                        line.2,
                        nil,
                        createdAt,
                        now
                    ]
                )
            }
        }

        migrator.registerMigration("normalize rider room default dialogs") { db in
            let now = Date()
            try db.execute(
                sql: """
                DELETE FROM rider_room_dialog
                WHERE dialog_token LIKE 'seed-room-dialog-%'
                """
            )

            let seededLines: [(String, String, String, TimeInterval)] = [
                ("seed-room-luxury-ride-modders", "seed-rider-007", "Thinking about swapping out my stock exhaust for something louder.", -180),
                ("seed-room-luxury-ride-modders", "seed-rider-014", "Definitely go for a titanium exhaust. Lightweight and sounds amazing!", -60)
            ]

            for (index, line) in seededLines.enumerated() {
                let createdAt = now.addingTimeInterval(line.3 + TimeInterval(index))
                try db.execute(
                    sql: """
                    INSERT OR IGNORE INTO rider_room_dialog (
                        dialog_token,
                        room_token,
                        account_token,
                        line_kind,
                        body_text,
                        duration_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, 'text', ?, NULL, 'active', ?, ?)
                    """,
                    arguments: [
                        "seed-room-dialog-\(index + 1)",
                        line.0,
                        line.1,
                        line.2,
                        createdAt,
                        now
                    ]
                )
            }
        }

        migrator.registerMigration("add rider room dialog audio resource") { db in
            let columns = Set(try String.fetchAll(db, sql: "SELECT name FROM pragma_table_info('rider_room_dialog')"))
            if !columns.contains("audio_resource") {
                try db.alter(table: "rider_room_dialog") { table in
                    table.add(column: "audio_resource", .text)
                }
            }
        }

        migrator.registerMigration("create private rider dialog roster") { db in
            try db.create(table: "rider_private_dialog", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("dialog_token", .text).notNull().unique()
                table.column("first_account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("second_account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("preview_text", .text).notNull().defaults(to: "")
                table.column("unread_count", .integer).notNull().defaults(to: 0)
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
                table.uniqueKey(["first_account_token", "second_account_token"])
            }

            try db.create(index: "idx_rider_private_dialog_first", on: "rider_private_dialog", columns: ["first_account_token", "state", "updated_at"])
            try db.create(index: "idx_rider_private_dialog_second", on: "rider_private_dialog", columns: ["second_account_token", "state", "updated_at"])
        }

        migrator.registerMigration("create private rider dialog lines") { db in
            try db.create(table: "rider_private_dialog_line", ifNotExists: true) { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("line_token", .text).notNull().unique()
                table.column("dialog_token", .text).notNull()
                    .references("rider_private_dialog", column: "dialog_token", onDelete: .cascade)
                table.column("account_token", .text).notNull()
                    .references("rider_account", column: "account_token", onDelete: .cascade)
                table.column("line_kind", .text).notNull()
                table.column("body_text", .text).notNull().defaults(to: "")
                table.column("duration_text", .text)
                table.column("audio_resource", .text)
                table.column("state", .text).notNull().defaults(to: "active")
                table.column("created_at", .datetime).notNull()
                table.column("updated_at", .datetime).notNull()
            }

            try db.create(index: "idx_rider_private_dialog_line_dialog", on: "rider_private_dialog_line", columns: ["dialog_token", "state", "created_at"])
            try db.create(index: "idx_rider_private_dialog_line_account", on: "rider_private_dialog_line", columns: ["account_token", "state"])
        }

        migrator.registerMigration("seed fixed email rider credential") { db in
            let now = Date()

            let existingToken = try String.fetchOne(
                db,
                sql: """
                SELECT account_token
                FROM rider_account
                WHERE account_token = ? OR email_hash = ?
                ORDER BY CASE WHEN account_token = ? THEN 0 ELSE 1 END
                LIMIT 1
                """,
                arguments: [fixedEmailRiderToken, fixedEmailRiderAddressDigest, fixedEmailRiderToken]
            )
            let targetToken = existingToken ?? fixedEmailRiderToken

            if existingToken == nil {
                try db.execute(
                    sql: """
                    INSERT INTO rider_account (
                        account_token,
                        login_kind,
                        email_address,
                        email_hash,
                        password_hash,
                        display_alias,
                        avatar_asset,
                        bio_text,
                        background_asset,
                        wallet_balance,
                        status,
                        created_at,
                        updated_at
                    ) VALUES (?, 'email', ?, ?, ?, ?, 'nolly_avatar', ?, 'profile_header_background', 0, 'active', ?, ?)
                    """,
                    arguments: [
                        targetToken,
                        fixedEmailRiderAddress,
                        fixedEmailRiderAddressDigest,
                        fixedEmailRiderSecretDigest,
                        fixedEmailRiderAlias,
                        fixedEmailRiderBio,
                        now,
                        now
                    ]
                )
            } else {
                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET login_kind = 'email',
                        email_address = ?,
                        email_hash = ?,
                        password_hash = ?,
                        status = 'active',
                        deleted_at = NULL,
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: [fixedEmailRiderAddress, fixedEmailRiderAddressDigest, fixedEmailRiderSecretDigest, now, targetToken]
                )
            }

            try db.execute(
                sql: "INSERT OR IGNORE INTO rider_account_stats (account_token, updated_at) VALUES (?, ?)",
                arguments: [targetToken, now]
            )
        }

        migrator.registerMigration("restore fixed email rider credential") { db in
            try restoreFixedEmailRiderCredential(db, now: Date())
        }

        migrator.registerMigration("install feishu sheet seed content") { db in
            let now = Date()
            let memberRows: [(String, String, String, String, String)] = [
                (
                    "sheet-rider-phillips",
                    "Phillips",
                    "Just a regular rider documenting\nmountain roads & city cruises.",
                    "FeishuSeed/rider_phillips_avatar.png",
                    "FeishuSeed/rider_phillips_background.png"
                ),
                (
                    "sheet-rider-willis",
                    "Willis",
                    "Moto content creator | Chasing\nsunsets on two wheels, sharing\nevery ride moment.",
                    "FeishuSeed/rider_willis_avatar.png",
                    "FeishuSeed/rider_willis_background.png"
                ),
                (
                    "sheet-rider-mason",
                    "Mason",
                    "Lover of engine roars, posting ride\nclips, gear tips & sunset rides.",
                    "FeishuSeed/rider_mason_avatar.png",
                    "FeishuSeed/rider_mason_background.png"
                ),
                (
                    "sheet-rider-laura",
                    "Laura",
                    "Slow rider, exploring hidden\nscenery far from busy crowds.",
                    "FeishuSeed/rider_laura_avatar.png",
                    "FeishuSeed/rider_laura_background.png"
                ),
                (
                    "sheet-rider-viola",
                    "Viola",
                    "Motor enthusiast & photographer |\nCapture every mile with camera &\nthrottle.",
                    "FeishuSeed/rider_viola_avatar.png",
                    "FeishuSeed/rider_viola_background.png"
                ),
                (
                    "sheet-rider-cameron",
                    "Cameron",
                    "Girl rider chasing wind, posting\nfeminine motorcycle vlogs & outfit\nshots.",
                    "FeishuSeed/rider_cameron_avatar.png",
                    "FeishuSeed/rider_cameron_background.png"
                )
            ]

            for (index, row) in memberRows.enumerated() {
                let createdAt = now.addingTimeInterval(TimeInterval(-(index + 1) * 1_800))
                try db.execute(
                    sql: """
                    INSERT INTO rider_account (
                        account_token,
                        login_kind,
                        display_alias,
                        avatar_asset,
                        bio_text,
                        background_asset,
                        wallet_balance,
                        status,
                        created_at,
                        updated_at
                    ) VALUES (?, 'seeded', ?, ?, ?, ?, 0, 'active', ?, ?)
                    ON CONFLICT(account_token) DO UPDATE SET
                        login_kind = 'seeded',
                        display_alias = excluded.display_alias,
                        avatar_asset = excluded.avatar_asset,
                        bio_text = excluded.bio_text,
                        background_asset = excluded.background_asset,
                        wallet_balance = 0,
                        status = 'active',
                        deleted_at = NULL,
                        updated_at = excluded.updated_at
                    """,
                    arguments: [row.0, row.1, row.3, row.2, row.4, createdAt, now]
                )
                try db.execute(
                    sql: """
                    INSERT INTO rider_account_stats (
                        account_token,
                        outbound_connection_count,
                        inbound_connection_count,
                        entry_count,
                        acclaim_count,
                        updated_at
                    ) VALUES (?, 0, 0, 1, 0, ?)
                    ON CONFLICT(account_token) DO UPDATE SET
                        entry_count = 1,
                        updated_at = excluded.updated_at
                    """,
                    arguments: [row.0, now]
                )
            }

            try db.execute(
                sql: """
                UPDATE rider_entry
                SET state = 'inactive',
                    updated_at = ?
                WHERE entry_token LIKE 'seed-entry-%'
                   OR entry_token LIKE 'sheet-entry-%'
                """,
                arguments: [now]
            )
            try db.execute(
                sql: """
                UPDATE rider_entry_remark
                SET state = 'inactive',
                    updated_at = ?
                WHERE remark_token LIKE 'seed-entry-remark-%'
                   OR remark_token LIKE 'sheet-entry-remark-%'
                """,
                arguments: [now]
            )

            let entryRows: [(String, String, String, String, String, String, String, String)] = [
                (
                    "sheet-entry-phillips",
                    "sheet-rider-phillips",
                    "FeishuSeed/entry_phillips_cover.png",
                    "FeishuVideos/entry_phillips_video.mp4",
                    "Performance",
                    "Loving the feeling of the wind\nblowing across the cheeks",
                    "Me too.",
                    "sheet-rider-willis"
                ),
                (
                    "sheet-entry-willis",
                    "sheet-rider-willis",
                    "FeishuSeed/entry_willis_cover.png",
                    "FeishuVideos/entry_willis_video.mp4",
                    "Appearance",
                    "Tall windscreen, rugged crash bars\nand thick off-road tires. Tough boxy\nbuild ready for any wild terrain.",
                    "Boxy tough appearance built for\nmountain and dirt roads.",
                    "sheet-rider-mason"
                ),
                (
                    "sheet-entry-mason",
                    "sheet-rider-mason",
                    "FeishuSeed/entry_mason_cover.png",
                    "FeishuVideos/entry_mason_video.mp4",
                    "Appearance",
                    "Crossed mountains and wild roads\non my ADV. The best views only\ntwo wheels can reach.",
                    "This scenery is unbelievable, off-\nroad riding hits different",
                    "sheet-rider-laura"
                ),
                (
                    "sheet-entry-laura",
                    "sheet-rider-laura",
                    "FeishuSeed/entry_laura_cover.png",
                    "FeishuVideos/entry_laura_video.mp4",
                    "Performance",
                    "Nothing hits harder than midnight\nrides with the exhaust screaming.\nTwo wheels fix every bad mood.",
                    "That bike sound is insane, what\nmodel is it?",
                    "sheet-rider-viola"
                ),
                (
                    "sheet-entry-viola",
                    "sheet-rider-viola",
                    "FeishuSeed/entry_viola_cover.png",
                    "FeishuVideos/entry_viola_video.mp4",
                    "Appearance",
                    "Sleek full fairing, sharp headlight and",
                    "The body lines look so\naerodynamic, pure eye candy.",
                    "sheet-rider-cameron"
                ),
                (
                    "sheet-entry-cameron",
                    "sheet-rider-cameron",
                    "FeishuSeed/entry_cameron_cover.png",
                    "FeishuVideos/entry_cameron_video.mp4",
                    "Interior",
                    "Pretty rider, perfect internal machine.",
                    "Ride safe, beautiful biker girl.",
                    "sheet-rider-phillips"
                )
            ]

            for (index, row) in entryRows.enumerated() {
                let createdAt = now.addingTimeInterval(TimeInterval(-(index + 1) * 1_200))
                try db.execute(
                    sql: """
                    INSERT INTO rider_entry (
                        entry_token,
                        account_token,
                        image_resource,
                        movie_resource,
                        media_kind,
                        type_key,
                        copy_text,
                        acclaim_count,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, 'video', ?, ?, 0, 'active', ?, ?)
                    ON CONFLICT(entry_token) DO UPDATE SET
                        account_token = excluded.account_token,
                        image_resource = excluded.image_resource,
                        movie_resource = excluded.movie_resource,
                        media_kind = excluded.media_kind,
                        type_key = excluded.type_key,
                        copy_text = excluded.copy_text,
                        state = 'active',
                        updated_at = excluded.updated_at
                    """,
                    arguments: [row.0, row.1, row.2, row.3, row.4, row.5, createdAt, now]
                )
                try db.execute(
                    sql: """
                    INSERT INTO rider_entry_remark (
                        remark_token,
                        entry_token,
                        account_token,
                        body_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, 'active', ?, ?)
                    ON CONFLICT(remark_token) DO UPDATE SET
                        entry_token = excluded.entry_token,
                        account_token = excluded.account_token,
                        body_text = excluded.body_text,
                        state = 'active',
                        updated_at = excluded.updated_at
                    """,
                    arguments: [
                        "sheet-entry-remark-\(index + 1)",
                        row.0,
                        row.7,
                        row.6,
                        createdAt.addingTimeInterval(300),
                        now
                    ]
                )
            }

            try db.execute(sql: "DELETE FROM rider_room_dialog WHERE room_token LIKE 'seed-room-%' OR room_token LIKE 'sheet-room-%'")
            try db.execute(sql: "DELETE FROM rider_room_roster WHERE room_token LIKE 'seed-room-%' OR room_token LIKE 'sheet-room-%'")
            try db.execute(sql: "DELETE FROM rider_room WHERE room_token LIKE 'seed-room-%' OR room_token LIKE 'sheet-room-%'")

            let roomRows: [(String, String, String, String, [String])] = [
                (
                    "sheet-room-ride-union",
                    "sheet-rider-phillips",
                    "FeishuSeed/room_ride_union_cover.png",
                    "Ride Union",
                    ["sheet-rider-phillips", "sheet-rider-willis", "sheet-rider-mason", "sheet-rider-laura", "sheet-rider-viola", "sheet-rider-cameron"]
                ),
                (
                    "sheet-room-nitro-squad",
                    "sheet-rider-willis",
                    "FeishuSeed/room_nitro_squad_cover.png",
                    "Nitro Squad",
                    ["sheet-rider-willis", "sheet-rider-mason", "sheet-rider-viola", "sheet-rider-cameron"]
                ),
                (
                    "sheet-room-road-wanderers",
                    "sheet-rider-mason",
                    "FeishuSeed/room_road_wanderers_cover.png",
                    "Road Wanderers",
                    ["sheet-rider-mason", "sheet-rider-laura", "sheet-rider-cameron"]
                )
            ]

            for (index, row) in roomRows.enumerated() {
                let createdAt = now.addingTimeInterval(TimeInterval(-(index + 1) * 2_400))
                try db.execute(
                    sql: """
                    INSERT INTO rider_room (
                        room_token,
                        account_token,
                        cover_resource,
                        description_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, 'active', ?, ?)
                    """,
                    arguments: [row.0, row.1, row.2, row.3, createdAt, now]
                )
                for (memberIndex, accountToken) in row.4.enumerated() {
                    try db.execute(
                        sql: """
                        INSERT INTO rider_room_roster (
                            room_token,
                            account_token,
                            role_text,
                            state,
                            created_at,
                            updated_at
                        ) VALUES (?, ?, ?, 'active', ?, ?)
                        """,
                        arguments: [
                            row.0,
                            accountToken,
                            accountToken == row.1 ? "owner" : "participant",
                            createdAt.addingTimeInterval(TimeInterval(memberIndex * 60)),
                            now
                        ]
                    )
                }
            }
        }

        return migrator
    }

    func isSessionActive() -> Bool {
        (try? writer.read { db in
            try Bool.fetchOne(
                db,
                sql: "SELECT is_active FROM local_session ORDER BY id DESC LIMIT 1"
            )
        }) ?? false
    }

    func activeSessionAccountToken() -> String? {
        try? writer.read { db in
            try activeAccountToken(db)
        }
    }

    func activeSessionKind() -> String? {
        try? writer.read { db in
            try String.fetchOne(
                db,
                sql: """
                SELECT a.login_kind
                FROM rider_account a
                JOIN local_session s ON s.account_token = a.account_token
                WHERE s.is_active = 1 AND a.status = 'active'
                ORDER BY s.id DESC
                LIMIT 1
                """
            )
        }
    }

    func currentDisplayAlias() -> String {
        currentRiderIdentity().displayAlias
    }

    func currentRiderIdentity() -> RiderIdentitySnapshot {
        (try? writer.read { db in
            try Row.fetchOne(
                db,
                sql: """
                SELECT a.display_alias,
                       a.bio_text,
                       a.avatar_asset,
                       a.background_asset
                FROM rider_account a
                JOIN local_session s ON s.account_token = a.account_token
                WHERE s.is_active = 1 AND a.status = 'active'
                ORDER BY s.id DESC
                LIMIT 1
                """
            ).map {
                RiderIdentitySnapshot(
                    displayAlias: $0["display_alias"] ?? "Rider",
                    bioText: $0["bio_text"] ?? "Dedicated to turning stock rides into\nhigh-performance, custom creations.",
                    avatarAsset: $0["avatar_asset"],
                    backgroundAsset: $0["background_asset"]
                )
            }
        }) ?? RiderIdentitySnapshot(
            displayAlias: "Rider",
            bioText: "Dedicated to turning stock rides into\nhigh-performance, custom creations.",
            avatarAsset: nil,
            backgroundAsset: nil
        )
    }

    @discardableResult
    func updateCurrentRiderIdentity(
        displayAlias: String,
        bioText: String,
        avatarAsset: String?,
        backgroundAsset: String?
    ) -> Bool {
        do {
            try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return }
                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET display_alias = ?,
                        bio_text = ?,
                        avatar_asset = ?,
                        background_asset = ?,
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: [displayAlias, bioText, avatarAsset, backgroundAsset, Date(), accountToken]
                )
            }
            return true
        } catch {
            assertionFailure("Unable to update rider identity: \(error)")
            return false
        }
    }

    func currentWalletBalance() -> Int {
        (try? writer.read { db in
            try Int.fetchOne(
                db,
                sql: """
                SELECT a.wallet_balance
                FROM rider_account a
                JOIN local_session s ON s.account_token = a.account_token
                WHERE s.is_active = 1 AND a.status = 'active'
                ORDER BY s.id DESC
                LIMIT 1
                """
            )
        }) ?? 0
    }

    func setCurrentWalletBalance(_ amount: Int) {
        do {
            try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return }
                try db.execute(
                    sql: "UPDATE rider_account SET wallet_balance = ?, updated_at = ? WHERE account_token = ?",
                    arguments: [max(amount, 0), Date(), accountToken]
                )
            }
        } catch {
            assertionFailure("Unable to update wallet balance: \(error)")
        }
    }

    func addCurrentWalletBalance(_ amount: Int) {
        do {
            try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return }
                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET wallet_balance = MAX(wallet_balance + ?, 0),
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: [amount, Date(), accountToken]
                )
            }
        } catch {
            assertionFailure("Unable to add wallet balance: \(error)")
        }
    }

    func currentWalletHasAtLeast(_ amount: Int) -> Bool {
        currentWalletBalance() >= amount
    }

    @discardableResult
    func addCurrentRiderCreation(
        imageResource: String,
        modelText: String,
        bodyKit: String,
        styleText: String,
        copyText: String,
        spendingAmount: Int
    ) -> RiderCreationSnapshot? {
        do {
            return try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return nil }
                let balance = try Int.fetchOne(
                    db,
                    sql: "SELECT wallet_balance FROM rider_account WHERE account_token = ? AND status = 'active' LIMIT 1",
                    arguments: [accountToken]
                ) ?? 0
                guard balance >= spendingAmount else { return nil }

                let now = Date()
                let creationToken = UUID().uuidString
                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET wallet_balance = wallet_balance - ?,
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: [spendingAmount, now, accountToken]
                )
                try db.execute(
                    sql: """
                    INSERT INTO rider_creation (
                        creation_token,
                        account_token,
                        image_resource,
                        model_text,
                        body_kit,
                        style_text,
                        copy_text,
                        acclaim_count,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, 0, ?, ?)
                    """,
                    arguments: [
                        creationToken,
                        accountToken,
                        imageResource,
                        modelText,
                        bodyKit,
                        styleText,
                        copyText,
                        now,
                        now
                    ]
                )
                try db.execute(
                    sql: """
                    UPDATE rider_account_stats
                    SET entry_count = entry_count + 1,
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: [now, accountToken]
                )
                return try riderCreation(db, creationToken: creationToken)
            }
        } catch {
            assertionFailure("Unable to add rider creation with spending: \(error)")
            return nil
        }
    }

    func currentRiderStats() -> RiderStatsSnapshot {
        (try? writer.read { db in
            try Row.fetchOne(
                db,
                sql: """
                SELECT st.outbound_connection_count,
                       st.inbound_connection_count
                FROM rider_account_stats st
                JOIN local_session s ON s.account_token = st.account_token
                JOIN rider_account a ON a.account_token = st.account_token
                WHERE s.is_active = 1 AND a.status = 'active'
                ORDER BY s.id DESC
                LIMIT 1
                """
            ).map {
                RiderStatsSnapshot(
                    outboundConnectionCount: $0["outbound_connection_count"] ?? 0,
                    inboundConnectionCount: $0["inbound_connection_count"] ?? 0
                )
            }
        }) ?? RiderStatsSnapshot(outboundConnectionCount: 0, inboundConnectionCount: 0)
    }

    func currentOutboundConnectionAliases() -> [String] {
        currentConnectionAliases(
            sql: """
            SELECT target.display_alias
            FROM rider_connection c
            JOIN local_session s ON s.account_token = c.source_account_token
            JOIN rider_account target ON target.account_token = c.target_account_token
            WHERE s.is_active = 1
              AND c.state = 'active'
              AND target.status = 'active'
            ORDER BY c.created_at DESC
            """
        )
    }

    func currentInboundConnectionAliases() -> [String] {
        currentConnectionAliases(
            sql: """
            SELECT source.display_alias
            FROM rider_connection c
            JOIN local_session s ON s.account_token = c.target_account_token
            JOIN rider_account source ON source.account_token = c.source_account_token
            WHERE s.is_active = 1
              AND c.state = 'active'
              AND source.status = 'active'
            ORDER BY c.created_at DESC
            """
        )
    }

    func releaseOutboundPeer(_ alias: String) {
        let trimmedAlias = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAlias.isEmpty else { return }

        do {
            try writer.write { db in
                guard let sourceToken = try activeAccountToken(db),
                      let targetToken = try accountToken(db, displayAlias: trimmedAlias) else {
                    return
                }

                let activeCount = try Int.fetchOne(
                    db,
                    sql: """
                    SELECT COUNT(*)
                    FROM rider_connection
                    WHERE source_account_token = ?
                      AND target_account_token = ?
                      AND state = 'active'
                    """,
                    arguments: [sourceToken, targetToken]
                ) ?? 0
                guard activeCount > 0 else { return }

                let now = Date()
                try db.execute(
                    sql: """
                    UPDATE rider_connection
                    SET state = 'revoked',
                        updated_at = ?
                    WHERE source_account_token = ?
                      AND target_account_token = ?
                      AND state = 'active'
                    """,
                    arguments: [now, sourceToken, targetToken]
                )
                try adjustConnectionStats(db, sourceToken: sourceToken, targetToken: targetToken, delta: -1, now: now)
            }
        } catch {
            assertionFailure("Unable to release rider link: \(error)")
        }
    }

    func currentHasOutboundPeer(accountToken targetToken: String) -> Bool {
        (try? writer.read { db in
            guard let sourceToken = try activeAccountToken(db) else { return false }
            return try Bool.fetchOne(
                db,
                sql: """
                SELECT EXISTS(
                    SELECT 1
                    FROM rider_connection
                    WHERE source_account_token = ?
                      AND target_account_token = ?
                      AND state = 'active'
                )
                """,
                arguments: [sourceToken, targetToken]
            ) ?? false
        }) ?? false
    }

    @discardableResult
    func toggleOutboundPeer(accountToken targetToken: String) -> Bool {
        do {
            return try writer.write { db in
                guard let sourceToken = try activeAccountToken(db), sourceToken != targetToken else {
                    return false
                }

                let isActive = try Bool.fetchOne(
                    db,
                    sql: """
                    SELECT EXISTS(
                        SELECT 1
                        FROM rider_connection
                        WHERE source_account_token = ?
                          AND target_account_token = ?
                          AND state = 'active'
                    )
                    """,
                    arguments: [sourceToken, targetToken]
                ) ?? false

                let now = Date()
                if isActive {
                    try db.execute(
                        sql: """
                        UPDATE rider_connection
                        SET state = 'revoked',
                            updated_at = ?
                        WHERE source_account_token = ?
                          AND target_account_token = ?
                        """,
                        arguments: [now, sourceToken, targetToken]
                    )
                    try adjustConnectionStats(db, sourceToken: sourceToken, targetToken: targetToken, delta: -1, now: now)
                    return false
                }

                try db.execute(
                    sql: """
                    INSERT INTO rider_connection (
                        source_account_token,
                        target_account_token,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, 'active', ?, ?)
                    ON CONFLICT(source_account_token, target_account_token) DO UPDATE SET
                        state = 'active',
                        updated_at = excluded.updated_at
                    """,
                    arguments: [sourceToken, targetToken, now, now]
                )
                try adjustConnectionStats(db, sourceToken: sourceToken, targetToken: targetToken, delta: 1, now: now)
                return true
            }
        } catch {
            assertionFailure("Unable to toggle rider link: \(error)")
            return false
        }
    }

    func currentRestrictedAliases() -> [String] {
        (try? writer.read { db in
            guard let accountToken = try activeAccountToken(db) else { return [] }
            return try String.fetchAll(
                db,
                sql: """
                SELECT target_alias
                FROM rider_restriction
                WHERE source_account_token = ?
                  AND state = 'active'
                ORDER BY updated_at DESC
                """,
                arguments: [accountToken]
            )
        }) ?? []
    }

    func restrictAlias(_ alias: String) {
        let trimmedAlias = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAlias.isEmpty else { return }

        do {
            try writer.write { db in
                guard let sourceToken = try activeAccountToken(db) else { return }
                let targetToken = try accountToken(db, displayAlias: trimmedAlias)
                let now = Date()
                try db.execute(
                    sql: """
                    INSERT INTO rider_restriction (
                        source_account_token,
                        target_account_token,
                        target_alias,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, 'active', ?, ?)
                    ON CONFLICT(source_account_token, target_alias) DO UPDATE SET
                        target_account_token = excluded.target_account_token,
                        state = 'active',
                        updated_at = excluded.updated_at
                    """,
                    arguments: [sourceToken, targetToken, trimmedAlias, now, now]
                )
            }
        } catch {
            assertionFailure("Unable to add rider restriction: \(error)")
        }
    }

    func releaseRestrictedAlias(_ alias: String) {
        let trimmedAlias = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAlias.isEmpty else { return }

        do {
            try writer.write { db in
                guard let sourceToken = try activeAccountToken(db) else { return }
                try db.execute(
                    sql: """
                    UPDATE rider_restriction
                    SET state = 'revoked',
                        updated_at = ?
                    WHERE source_account_token = ?
                      AND lower(target_alias) = lower(?)
                    """,
                    arguments: [Date(), sourceToken, trimmedAlias]
                )
            }
        } catch {
            assertionFailure("Unable to release rider restriction: \(error)")
        }
    }

    func restrictAccount(accountToken targetToken: String, alias: String) {
        let trimmedAlias = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetToken.isEmpty, !trimmedAlias.isEmpty else { return }

        do {
            try writer.write { db in
                guard let sourceToken = try activeAccountToken(db), sourceToken != targetToken else { return }
                let now = Date()
                try db.execute(
                    sql: """
                    INSERT INTO rider_restriction (
                        source_account_token,
                        target_account_token,
                        target_alias,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, 'active', ?, ?)
                    ON CONFLICT(source_account_token, target_alias) DO UPDATE SET
                        target_account_token = excluded.target_account_token,
                        state = 'active',
                        updated_at = excluded.updated_at
                    """,
                    arguments: [sourceToken, targetToken, trimmedAlias, now, now]
                )
            }
        } catch {
            assertionFailure("Unable to add rider restriction: \(error)")
        }
    }

    func releaseRestrictedAccount(accountToken targetToken: String) {
        guard !targetToken.isEmpty else { return }

        do {
            try writer.write { db in
                guard let sourceToken = try activeAccountToken(db) else { return }
                try db.execute(
                    sql: """
                    UPDATE rider_restriction
                    SET state = 'revoked',
                        updated_at = ?
                    WHERE source_account_token = ?
                      AND target_account_token = ?
                    """,
                    arguments: [Date(), sourceToken, targetToken]
                )
            }
        } catch {
            assertionFailure("Unable to release rider restriction: \(error)")
        }
    }

    func currentHasRestrictedAlias(_ alias: String) -> Bool {
        let trimmedAlias = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAlias.isEmpty else { return false }

        return (try? writer.read { db in
            guard let sourceToken = try activeAccountToken(db) else { return false }
            return try Bool.fetchOne(
                db,
                sql: """
                SELECT EXISTS(
                    SELECT 1
                    FROM rider_restriction
                    WHERE source_account_token = ?
                      AND lower(target_alias) = lower(?)
                      AND state = 'active'
                )
                """,
                arguments: [sourceToken, trimmedAlias]
            ) ?? false
        }) ?? false
    }

    func currentHasRestrictedAccount(accountToken targetToken: String) -> Bool {
        guard !targetToken.isEmpty else { return false }

        return (try? writer.read { db in
            guard let sourceToken = try activeAccountToken(db) else { return false }
            return try Bool.fetchOne(
                db,
                sql: """
                SELECT EXISTS(
                    SELECT 1
                    FROM rider_restriction
                    WHERE source_account_token = ?
                      AND target_account_token = ?
                      AND state = 'active'
                )
                """,
                arguments: [sourceToken, targetToken]
            ) ?? false
        }) ?? false
    }

    func currentIsRestrictedByAlias(_ alias: String) -> Bool {
        let trimmedAlias = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAlias.isEmpty else { return false }

        return (try? writer.read { db in
            guard let currentToken = try activeAccountToken(db),
                  let sourceToken = try accountToken(db, displayAlias: trimmedAlias) else {
                return false
            }
            return try Bool.fetchOne(
                db,
                sql: """
                SELECT EXISTS(
                    SELECT 1
                    FROM rider_restriction
                    WHERE source_account_token = ?
                      AND target_account_token = ?
                      AND state = 'active'
                )
                """,
                arguments: [sourceToken, currentToken]
            ) ?? false
        }) ?? false
    }

    func currentRiderCreations() -> [RiderCreationSnapshot] {
        (try? writer.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT c.account_token,
                       c.image_resource,
                       a.display_alias,
                       a.avatar_asset,
                       c.copy_text,
                       c.acclaim_count
                FROM rider_creation c
                JOIN local_session s ON s.account_token = c.account_token
                JOIN rider_account a ON a.account_token = c.account_token
                WHERE s.is_active = 1 AND a.status = 'active'
                ORDER BY c.created_at DESC, c.id DESC
                """
            ).map {
                RiderCreationSnapshot(
                    accountToken: $0["account_token"],
                    imageResource: $0["image_resource"],
                    displayAlias: $0["display_alias"],
                    avatarAsset: $0["avatar_asset"],
                    copyText: $0["copy_text"],
                    acclaimCount: $0["acclaim_count"]
                )
            }
        }) ?? []
    }

    func riderProfile(accountToken: String) -> RiderProfileSnapshot? {
        try? writer.read { db in
            try Row.fetchOne(
                db,
                sql: """
                SELECT a.account_token,
                       a.display_alias,
                       COALESCE(a.bio_text, '') AS bio_text,
                       a.avatar_asset,
                       a.background_asset,
                       COALESCE(st.outbound_connection_count, 0) AS outbound_connection_count,
                       COALESCE(st.inbound_connection_count, 0) AS inbound_connection_count
                FROM rider_account a
                LEFT JOIN rider_account_stats st ON st.account_token = a.account_token
                WHERE a.account_token = ?
                  AND a.status = 'active'
                LIMIT 1
                """,
                arguments: [accountToken]
            ).map {
                RiderProfileSnapshot(
                    accountToken: $0["account_token"],
                    displayAlias: $0["display_alias"],
                    bioText: $0["bio_text"],
                    avatarAsset: $0["avatar_asset"],
                    backgroundAsset: $0["background_asset"],
                    outboundConnectionCount: $0["outbound_connection_count"],
                    inboundConnectionCount: $0["inbound_connection_count"]
                )
            }
        }
    }

    func seededRiderDirectory(limit: Int) -> [RiderDirectorySnapshot] {
        (try? writer.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT account_token,
                       display_alias,
                       avatar_asset
                FROM rider_account
                WHERE login_kind = 'seeded'
                  AND status = 'active'
                ORDER BY random()
                LIMIT ?
                """,
                arguments: [max(limit, 0)]
            ).map {
                RiderDirectorySnapshot(
                    accountToken: $0["account_token"],
                    displayAlias: $0["display_alias"],
                    avatarAsset: $0["avatar_asset"]
                )
            }
        }) ?? []
    }

    func privateDialogThreads() -> [RiderDialogThreadSnapshot] {
        (try? writer.read { db in
            guard let accountToken = try activeAccountToken(db) else { return [] }
            return try Row.fetchAll(
                db,
                sql: """
                SELECT d.dialog_token,
                       CASE
                           WHEN d.first_account_token = ? THEN d.second_account_token
                           ELSE d.first_account_token
                       END AS peer_account_token,
                       a.display_alias,
                       a.avatar_asset,
                       d.preview_text,
                       d.unread_count,
                       d.updated_at
                FROM rider_private_dialog d
                JOIN rider_account a ON a.account_token = CASE
                    WHEN d.first_account_token = ? THEN d.second_account_token
                    ELSE d.first_account_token
                END
                WHERE (d.first_account_token = ? OR d.second_account_token = ?)
                  AND d.state = 'active'
                  AND a.status = 'active'
                ORDER BY d.updated_at DESC, d.id DESC
                """,
                arguments: [accountToken, accountToken, accountToken, accountToken]
            ).compactMap { row in
                guard let updatedAt: Date = row["updated_at"] else { return nil }
                return RiderDialogThreadSnapshot(
                    dialogToken: row["dialog_token"],
                    peerAccountToken: row["peer_account_token"],
                    displayAlias: row["display_alias"],
                    avatarAsset: row["avatar_asset"],
                    previewText: row["preview_text"],
                    unreadCount: row["unread_count"],
                    updatedAt: updatedAt
                )
            }
        }) ?? []
    }

    func privateDialogThread(dialogToken: String) -> RiderDialogThreadSnapshot? {
        let trimmedToken = dialogToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedToken.isEmpty else { return nil }
        return try? writer.read { db in
            guard let accountToken = try activeAccountToken(db) else { return nil }
            return try privateDialogThread(db, dialogToken: trimmedToken, activeToken: accountToken)
        }
    }

    func privateDialogLines(dialogToken: String) -> [RiderPrivateDialogLineSnapshot] {
        let trimmedToken = dialogToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedToken.isEmpty else { return [] }

        return (try? writer.read { db in
            guard let accountToken = try activeAccountToken(db),
                  try currentCanAccessPrivateDialog(db, dialogToken: trimmedToken, activeToken: accountToken) else {
                return []
            }
            return try Row.fetchAll(
                db,
                sql: """
                SELECT l.line_token,
                       l.dialog_token,
                       l.account_token,
                       a.display_alias,
                       a.avatar_asset,
                       l.line_kind,
                       l.body_text,
                       l.duration_text,
                       l.audio_resource,
                       l.created_at
                FROM rider_private_dialog_line l
                JOIN rider_account a ON a.account_token = l.account_token
                WHERE l.dialog_token = ?
                  AND l.state = 'active'
                  AND a.status = 'active'
                ORDER BY l.created_at ASC, l.id ASC
                """,
                arguments: [trimmedToken]
            ).compactMap { row in
                guard let createdAt: Date = row["created_at"] else { return nil }
                return RiderPrivateDialogLineSnapshot(
                    lineToken: row["line_token"],
                    dialogToken: row["dialog_token"],
                    accountToken: row["account_token"],
                    displayAlias: row["display_alias"],
                    avatarAsset: row["avatar_asset"],
                    lineKind: row["line_kind"],
                    bodyText: row["body_text"],
                    durationText: row["duration_text"],
                    audioResource: row["audio_resource"],
                    createdAt: createdAt
                )
            }
        }) ?? []
    }

    @discardableResult
    func addPrivateDialogTextLine(dialogToken: String, bodyText: String) -> Bool {
        let trimmedText = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return false }
        return addPrivateDialogLine(
            dialogToken: dialogToken,
            lineKind: "text",
            bodyText: trimmedText,
            durationText: nil,
            audioResource: nil
        )
    }

    @discardableResult
    func addPrivateDialogVoiceLine(dialogToken: String, durationText: String, audioResource: String?) -> Bool {
        let trimmedDuration = durationText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDuration.isEmpty else { return false }
        return addPrivateDialogLine(
            dialogToken: dialogToken,
            lineKind: "voice",
            bodyText: "",
            durationText: trimmedDuration,
            audioResource: audioResource
        )
    }

    @discardableResult
    func registerPrivateDialog(peerAccountToken: String, previewText: String) -> RiderDialogThreadSnapshot? {
        do {
            return try writer.write { db in
                guard let accountToken = try activeAccountToken(db),
                      accountToken != peerAccountToken else {
                    return nil
                }
                return try upsertPrivateDialog(
                    db,
                    activeToken: accountToken,
                    peerToken: peerAccountToken,
                    previewText: previewText
                )
            }
        } catch {
            assertionFailure("Unable to register rider dialog: \(error)")
            return nil
        }
    }

    @discardableResult
    func registerPrivateDialog(peerAlias: String, previewText: String) -> RiderDialogThreadSnapshot? {
        let trimmedAlias = peerAlias.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAlias.isEmpty else { return nil }
        do {
            return try writer.write { db in
                guard let targetToken = try accountToken(db, displayAlias: trimmedAlias),
                      let activeToken = try activeAccountToken(db),
                      targetToken != activeToken else {
                    return nil
                }
                return try upsertPrivateDialog(
                    db,
                    activeToken: activeToken,
                    peerToken: targetToken,
                    previewText: previewText
                )
            }
        } catch {
            assertionFailure("Unable to register rider dialog: \(error)")
            return nil
        }
    }

    func riderCreations(accountToken: String) -> [RiderCreationSnapshot] {
        (try? writer.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT c.account_token,
                       c.image_resource,
                       a.display_alias,
                       a.avatar_asset,
                       c.copy_text,
                       c.acclaim_count
                FROM rider_creation c
                JOIN rider_account a ON a.account_token = c.account_token
                WHERE c.account_token = ?
                  AND a.status = 'active'
                ORDER BY c.created_at DESC, c.id DESC
                """,
                arguments: [accountToken]
            ).map {
                RiderCreationSnapshot(
                    accountToken: $0["account_token"],
                    imageResource: $0["image_resource"],
                    displayAlias: $0["display_alias"],
                    avatarAsset: $0["avatar_asset"],
                    copyText: $0["copy_text"],
                    acclaimCount: $0["acclaim_count"]
                )
            }
        }) ?? []
    }

    func publicRiderEntries(typeKey: String) -> [RiderEntrySnapshot] {
        (try? writer.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT e.entry_token,
                       e.account_token,
                       e.image_resource,
                       e.movie_resource,
                       COALESCE(e.media_kind, 'image') AS media_kind,
                       a.display_alias,
                       a.avatar_asset,
                       e.copy_text,
                       e.type_key,
                       e.acclaim_count
                FROM rider_entry e
                JOIN rider_account a ON a.account_token = e.account_token
                WHERE e.type_key = ?
                  AND e.state = 'active'
                  AND a.status = 'active'
                ORDER BY e.created_at DESC
                """,
                arguments: [typeKey]
            ).map {
                RiderEntrySnapshot(
                    entryToken: $0["entry_token"],
                    accountToken: $0["account_token"],
                    imageResource: $0["image_resource"],
                    movieResource: $0["movie_resource"],
                    mediaKind: $0["media_kind"],
                    displayAlias: $0["display_alias"],
                    avatarAsset: $0["avatar_asset"],
                    copyText: $0["copy_text"],
                    typeKey: $0["type_key"],
                    acclaimCount: $0["acclaim_count"]
                )
            }
        }) ?? []
    }

    func entryRemarks(entryToken: String) -> [RiderEntryRemarkSnapshot] {
        let trimmedToken = entryToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedToken.isEmpty else { return [] }

        return (try? writer.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT r.remark_token,
                       r.entry_token,
                       r.account_token,
                       a.display_alias,
                       a.avatar_asset,
                       r.body_text,
                       r.created_at
                FROM rider_entry_remark r
                JOIN rider_account a ON a.account_token = r.account_token
                WHERE r.entry_token = ?
                  AND r.state = 'active'
                  AND a.status = 'active'
                ORDER BY r.created_at DESC, r.id DESC
                """,
                arguments: [trimmedToken]
            ).compactMap { row in
                guard let createdAt: Date = row["created_at"] else { return nil }
                return RiderEntryRemarkSnapshot(
                    remarkToken: row["remark_token"],
                    entryToken: row["entry_token"],
                    accountToken: row["account_token"],
                    displayAlias: row["display_alias"],
                    avatarAsset: row["avatar_asset"],
                    bodyText: row["body_text"],
                    createdAt: createdAt
                )
            }
        }) ?? []
    }

    @discardableResult
    func addEntryRemark(entryToken: String, bodyText: String) -> Bool {
        let trimmedToken = entryToken.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedText = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedToken.isEmpty, !trimmedText.isEmpty else { return false }

        do {
            return try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return false }
                let exists = try Bool.fetchOne(
                    db,
                    sql: """
                    SELECT EXISTS(
                        SELECT 1
                        FROM rider_entry
                        WHERE entry_token = ?
                          AND state = 'active'
                    )
                    """,
                    arguments: [trimmedToken]
                ) ?? false
                guard exists else { return false }

                let now = Date()
                try db.execute(
                    sql: """
                    INSERT INTO rider_entry_remark (
                        remark_token,
                        entry_token,
                        account_token,
                        body_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, 'active', ?, ?)
                    """,
                    arguments: [
                        UUID().uuidString,
                        trimmedToken,
                        accountToken,
                        trimmedText,
                        now,
                        now
                    ]
                )
                return true
            }
        } catch {
            assertionFailure("Unable to add entry remark: \(error)")
            return false
        }
    }

    func publicRiderRooms() -> [RiderRoomSnapshot] {
        (try? writer.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT r.room_token,
                       r.account_token,
                       r.cover_resource,
                       r.description_text,
                       a.display_alias,
                       COUNT(ro.account_token) AS member_count,
                       r.created_at
                FROM rider_room r
                JOIN rider_account a ON a.account_token = r.account_token
                LEFT JOIN rider_room_roster ro ON ro.room_token = r.room_token
                    AND ro.state = 'active'
                WHERE r.state = 'active'
                  AND a.status = 'active'
                GROUP BY r.room_token
                ORDER BY member_count DESC, r.created_at DESC, r.id DESC
                """
            ).compactMap { row in
                guard let createdAt: Date = row["created_at"] else { return nil }
                return RiderRoomSnapshot(
                    roomToken: row["room_token"],
                    accountToken: row["account_token"],
                    coverResource: row["cover_resource"],
                    descriptionText: row["description_text"],
                    displayAlias: row["display_alias"],
                    memberCount: row["member_count"],
                    createdAt: createdAt
                )
            }
        }) ?? []
    }

    func riderRoomRoster(roomToken: String, limit: Int = 3) -> [RiderRoomRosterSnapshot] {
        (try? writer.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT ro.account_token,
                       a.avatar_asset,
                       ro.created_at
                FROM rider_room_roster ro
                JOIN rider_account a ON a.account_token = ro.account_token
                WHERE ro.room_token = ?
                  AND ro.state = 'active'
                  AND a.status = 'active'
                ORDER BY ro.created_at DESC, ro.id DESC
                LIMIT ?
                """,
                arguments: [roomToken, max(limit, 0)]
            ).compactMap { row in
                guard let joinedAt: Date = row["created_at"] else { return nil }
                return RiderRoomRosterSnapshot(
                    accountToken: row["account_token"],
                    avatarAsset: row["avatar_asset"],
                    joinedAt: joinedAt
                )
            }
        }) ?? []
    }

    func riderRoomDialogs(roomToken: String) -> [RiderRoomDialogSnapshot] {
        (try? writer.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT d.dialog_token,
                       d.room_token,
                       d.account_token,
                       a.display_alias,
                       a.avatar_asset,
                       d.line_kind,
                       d.body_text,
                       d.duration_text,
                       d.audio_resource,
                       d.created_at
                FROM rider_room_dialog d
                JOIN rider_account a ON a.account_token = d.account_token
                WHERE d.room_token = ?
                  AND d.state = 'active'
                  AND a.status = 'active'
                ORDER BY d.created_at ASC, d.id ASC
                """,
                arguments: [roomToken]
            ).compactMap { row in
                guard let createdAt: Date = row["created_at"] else { return nil }
                return RiderRoomDialogSnapshot(
                    dialogToken: row["dialog_token"],
                    roomToken: row["room_token"],
                    accountToken: row["account_token"],
                    displayAlias: row["display_alias"],
                    avatarAsset: row["avatar_asset"],
                    lineKind: row["line_kind"],
                    bodyText: row["body_text"],
                    durationText: row["duration_text"],
                    audioResource: row["audio_resource"],
                    createdAt: createdAt
                )
            }
        }) ?? []
    }

    @discardableResult
    func addRiderRoomTextDialog(roomToken: String, bodyText: String) -> Bool {
        let trimmedText = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !roomToken.isEmpty, !trimmedText.isEmpty else { return false }
        return addRiderRoomDialog(roomToken: roomToken, lineKind: "text", bodyText: trimmedText, durationText: nil, audioResource: nil)
    }

    @discardableResult
    func addRiderRoomVoiceDialog(roomToken: String, durationText: String, audioResource: String?) -> Bool {
        let trimmedDuration = durationText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !roomToken.isEmpty, !trimmedDuration.isEmpty else { return false }
        return addRiderRoomDialog(roomToken: roomToken, lineKind: "voice", bodyText: "", durationText: trimmedDuration, audioResource: audioResource)
    }

    @discardableResult
    private func addRiderRoomDialog(
        roomToken: String,
        lineKind: String,
        bodyText: String,
        durationText: String?,
        audioResource: String?
    ) -> Bool {
        do {
            return try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return false }
                let roomExists = try Bool.fetchOne(
                    db,
                    sql: """
                    SELECT EXISTS(
                        SELECT 1
                        FROM rider_room
                        WHERE room_token = ?
                          AND state = 'active'
                    )
                    """,
                    arguments: [roomToken]
                ) ?? false
                guard roomExists else { return false }

                let now = Date()
                try db.execute(
                    sql: """
                    INSERT INTO rider_room_roster (
                        room_token,
                        account_token,
                        role_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, 'participant', 'active', ?, ?)
                    ON CONFLICT(room_token, account_token) DO UPDATE SET
                        state = 'active',
                        updated_at = excluded.updated_at
                    """,
                    arguments: [roomToken, accountToken, now, now]
                )

                try db.execute(
                    sql: """
                    INSERT INTO rider_room_dialog (
                        dialog_token,
                        room_token,
                        account_token,
                        line_kind,
                        body_text,
                        duration_text,
                        audio_resource,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, 'active', ?, ?)
                    """,
                    arguments: [
                        UUID().uuidString,
                        roomToken,
                        accountToken,
                        lineKind,
                        bodyText,
                        durationText,
                        audioResource,
                        now,
                        now
                    ]
                )
                return true
            }
        } catch {
            assertionFailure("Unable to add rider room dialog: \(error)")
            return false
        }
    }

    func currentHasAcclaimedEntry(_ entryToken: String) -> Bool {
        (try? writer.read { db in
            guard let accountToken = try activeAccountToken(db) else { return false }
            return try Bool.fetchOne(
                db,
                sql: """
                SELECT EXISTS(
                    SELECT 1
                    FROM rider_entry_acclaim
                    WHERE entry_token = ?
                      AND account_token = ?
                      AND state = 'active'
                )
                """,
                arguments: [entryToken, accountToken]
            ) ?? false
        }) ?? false
    }

    @discardableResult
    func toggleCurrentEntryAcclaim(_ entryToken: String) -> Bool {
        do {
            return try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return false }
                let isActive = try Bool.fetchOne(
                    db,
                    sql: """
                    SELECT EXISTS(
                        SELECT 1
                        FROM rider_entry_acclaim
                        WHERE entry_token = ?
                          AND account_token = ?
                          AND state = 'active'
                    )
                    """,
                    arguments: [entryToken, accountToken]
                ) ?? false
                let now = Date()

                if isActive {
                    try db.execute(
                        sql: """
                        UPDATE rider_entry_acclaim
                        SET state = 'revoked',
                            updated_at = ?
                        WHERE entry_token = ?
                          AND account_token = ?
                        """,
                        arguments: [now, entryToken, accountToken]
                    )
                    try db.execute(
                        sql: """
                        UPDATE rider_entry
                        SET acclaim_count = MAX(acclaim_count - 1, 0),
                            updated_at = ?
                        WHERE entry_token = ?
                        """,
                        arguments: [now, entryToken]
                    )
                    return false
                }

                try db.execute(
                    sql: """
                    INSERT INTO rider_entry_acclaim (
                        entry_token,
                        account_token,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, 'active', ?, ?)
                    ON CONFLICT(entry_token, account_token) DO UPDATE SET
                        state = 'active',
                        updated_at = excluded.updated_at
                    """,
                    arguments: [entryToken, accountToken, now, now]
                )
                try db.execute(
                    sql: """
                    UPDATE rider_entry
                    SET acclaim_count = acclaim_count + 1,
                        updated_at = ?
                    WHERE entry_token = ?
                    """,
                    arguments: [now, entryToken]
                )
                return true
            }
        } catch {
            assertionFailure("Unable to toggle rider entry acclaim: \(error)")
            return false
        }
    }

    @discardableResult
    func addPublicRiderEntry(
        imageResource: String,
        movieResource: String?,
        mediaKind: String,
        typeKey: String,
        copyText: String
    ) -> Bool {
        let trimmedCopy = copyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedCopy.isEmpty else { return false }

        do {
            try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return }
                let now = Date()
                try db.execute(
                    sql: """
                    INSERT INTO rider_entry (
                        entry_token,
                        account_token,
                        image_resource,
                        movie_resource,
                        media_kind,
                        type_key,
                        copy_text,
                        acclaim_count,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, 0, 'active', ?, ?)
                    """,
                    arguments: [
                        UUID().uuidString,
                        accountToken,
                        imageResource,
                        movieResource,
                        mediaKind,
                        typeKey,
                        trimmedCopy,
                        now,
                        now
                    ]
                )
            }
            return true
        } catch {
            assertionFailure("Unable to add rider entry: \(error)")
            return false
        }
    }

    @discardableResult
    func addRiderRoom(
        coverResource: String,
        descriptionText: String,
        spendingAmount: Int
    ) -> Bool {
        let trimmedText = descriptionText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !coverResource.isEmpty, !trimmedText.isEmpty else { return false }

        do {
            return try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return false }
                let balance = try Int.fetchOne(
                    db,
                    sql: "SELECT wallet_balance FROM rider_account WHERE account_token = ? AND status = 'active' LIMIT 1",
                    arguments: [accountToken]
                ) ?? 0
                guard balance >= spendingAmount else { return false }

                let now = Date()
                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET wallet_balance = wallet_balance - ?,
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: [spendingAmount, now, accountToken]
                )
                let roomToken = UUID().uuidString
                try db.execute(
                    sql: """
                    INSERT INTO rider_room (
                        room_token,
                        account_token,
                        cover_resource,
                        description_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, 'active', ?, ?)
                    """,
                    arguments: [
                        roomToken,
                        accountToken,
                        coverResource,
                        trimmedText,
                        now,
                        now
                    ]
                )
                try db.execute(
                    sql: """
                    INSERT INTO rider_room_roster (
                        room_token,
                        account_token,
                        role_text,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, 'owner', 'active', ?, ?)
                    ON CONFLICT(room_token, account_token) DO UPDATE SET
                        role_text = 'owner',
                        state = 'active',
                        updated_at = excluded.updated_at
                    """,
                    arguments: [roomToken, accountToken, now, now]
                )
                return true
            }
        } catch {
            assertionFailure("Unable to add rider room: \(error)")
            return false
        }
    }

    @discardableResult
    func addCurrentRiderCreation(
        imageResource: String,
        modelText: String,
        bodyKit: String,
        styleText: String,
        copyText: String
    ) -> RiderCreationSnapshot? {
        do {
            return try writer.write { db in
                guard let accountToken = try activeAccountToken(db) else { return nil }
                let now = Date()
                let creationToken = UUID().uuidString
                try db.execute(
                    sql: """
                    INSERT INTO rider_creation (
                        creation_token,
                        account_token,
                        image_resource,
                        model_text,
                        body_kit,
                        style_text,
                        copy_text,
                        acclaim_count,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, 0, ?, ?)
                    """,
                    arguments: [
                        creationToken,
                        accountToken,
                        imageResource,
                        modelText,
                        bodyKit,
                        styleText,
                        copyText,
                        now,
                        now
                    ]
                )
                try db.execute(
                    sql: """
                    UPDATE rider_account_stats
                    SET entry_count = entry_count + 1,
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: [now, accountToken]
                )
                return try riderCreation(db, creationToken: creationToken)
            }
        } catch {
            assertionFailure("Unable to add rider creation: \(error)")
            return nil
        }
    }

    private func riderCreation(_ db: Database, creationToken: String) throws -> RiderCreationSnapshot? {
        try Row.fetchOne(
            db,
            sql: """
            SELECT c.account_token,
                   c.image_resource,
                   a.display_alias,
                   a.avatar_asset,
                   c.copy_text,
                   c.acclaim_count
            FROM rider_creation c
            JOIN rider_account a ON a.account_token = c.account_token
            WHERE c.creation_token = ?
            LIMIT 1
            """,
            arguments: [creationToken]
        ).map {
            RiderCreationSnapshot(
                accountToken: $0["account_token"],
                imageResource: $0["image_resource"],
                displayAlias: $0["display_alias"],
                avatarAsset: $0["avatar_asset"],
                copyText: $0["copy_text"],
                acclaimCount: $0["acclaim_count"]
            )
        }
    }

    @discardableResult
    func activateEmailSession(address: String, secret: String) -> Bool {
        let normalizedAddress = address.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let emailDigest = digest(normalizedAddress)
        let secretDigest = digest(secret)
        let deviceToken = ensureStoredToken(key: "localDeviceToken")
        let now = Date()

        do {
            return try writer.write { db in
                let matchedEmailToken = try findAccountToken(db, emailDigest: emailDigest)
                if let matchedEmailToken,
                   let storedSecretDigest = try storedSecretDigest(db, accountToken: matchedEmailToken),
                   storedSecretDigest != secretDigest {
                    return false
                }

                let accountToken: String
                if let matchedEmailToken {
                    accountToken = matchedEmailToken
                } else {
                    accountToken = try createAccount(
                        db,
                        accountToken: UUID().uuidString,
                        loginKind: "email",
                        emailAddress: normalizedAddress,
                        emailDigest: emailDigest,
                        secretDigest: secretDigest,
                        deviceToken: deviceToken,
                        visitorToken: nil,
                        now: now
                    )
                }

                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET login_kind = ?,
                        email_address = ?,
                        email_hash = ?,
                        password_hash = ?,
                        device_token = ?,
                        visitor_token = NULL,
                        bind_email_at = COALESCE(bind_email_at, ?),
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: ["email", normalizedAddress, emailDigest, secretDigest, deviceToken, now, now, accountToken]
                )

                try activate(db, accountToken: accountToken, now: now)
                return true
            }
        } catch {
            assertionFailure("Unable to activate email session: \(error)")
            return false
        }
    }

    func activateVisitorSession() {
        let deviceToken = ensureStoredToken(key: "localDeviceToken")
        let visitorToken = ensureStoredToken(key: "localVisitorToken")
        let now = Date()

        do {
            try writer.write { db in
                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET visitor_token = NULL,
                        updated_at = ?
                    WHERE visitor_token = ?
                        AND login_kind != 'visitor'
                    """,
                    arguments: [now, visitorToken]
                )

                let accountToken = try findAccountToken(db, visitorToken: visitorToken)
                    ?? createAccount(
                        db,
                        accountToken: UUID().uuidString,
                        loginKind: "visitor",
                        emailAddress: nil,
                        emailDigest: nil,
                        secretDigest: nil,
                        deviceToken: deviceToken,
                        visitorToken: visitorToken,
                        now: now
                    )

                try db.execute(
                    sql: """
                    UPDATE rider_account
                    SET device_token = ?,
                        visitor_token = COALESCE(visitor_token, ?),
                        updated_at = ?
                    WHERE account_token = ?
                    """,
                    arguments: [deviceToken, visitorToken, now, accountToken]
                )

                try activate(db, accountToken: accountToken, now: now)
            }
        } catch {
            assertionFailure("Unable to activate visitor session: \(error)")
        }
    }

    func endSession() {
        do {
            try writer.write { db in
                try db.execute(sql: "UPDATE local_session SET is_active = 0, ended_at = ?, updated_at = ?", arguments: [Date(), Date()])
            }
        } catch {
            assertionFailure("Unable to end session: \(error)")
        }
    }

    func clearAccountData() {
        do {
            try writer.write { db in
                let activeAccountToken = try activeAccountToken(db)

                try db.execute(sql: "DELETE FROM local_session")

                if let activeAccountToken {
                    try db.execute(
                        sql: "DELETE FROM rider_connection WHERE source_account_token = ? OR target_account_token = ?",
                        arguments: [activeAccountToken, activeAccountToken]
                    )
                    if activeAccountToken == fixedEmailRiderToken {
                        try db.execute(
                            sql: """
                            UPDATE rider_account_stats
                            SET outbound_connection_count = 0,
                                inbound_connection_count = 0,
                                entry_count = 0,
                                acclaim_count = 0,
                                updated_at = ?
                            WHERE account_token = ?
                            """,
                            arguments: [Date(), activeAccountToken]
                        )
                        try AppDatabase.restoreFixedEmailRiderCredential(db, now: Date())
                    } else {
                        try db.execute(
                            sql: "DELETE FROM rider_account_stats WHERE account_token = ?",
                            arguments: [activeAccountToken]
                        )
                        try db.execute(
                            sql: "DELETE FROM rider_account WHERE account_token = ? AND login_kind != 'seeded'",
                            arguments: [activeAccountToken]
                        )
                    }
                }
            }
        } catch {
            assertionFailure("Unable to clear account data: \(error)")
        }

        defaults.removeObject(forKey: "localDeviceToken")
        defaults.removeObject(forKey: "localVisitorToken")
    }

    private func ensureStoredToken(key: String) -> String {
        if let token = defaults.string(forKey: key), !token.isEmpty {
            return token
        }
        let token = UUID().uuidString
        defaults.set(token, forKey: key)
        return token
    }

    private func activeAccountToken(_ db: Database) throws -> String? {
        try String.fetchOne(
            db,
            sql: "SELECT account_token FROM local_session WHERE is_active = 1 ORDER BY id DESC LIMIT 1"
        )
    }

    private func accountToken(_ db: Database, displayAlias: String) throws -> String? {
        try String.fetchOne(
            db,
            sql: "SELECT account_token FROM rider_account WHERE lower(display_alias) = lower(?) AND status = 'active' ORDER BY id DESC LIMIT 1",
            arguments: [displayAlias]
        )
    }

    private func upsertPrivateDialog(
        _ db: Database,
        activeToken: String,
        peerToken: String,
        previewText: String
    ) throws -> RiderDialogThreadSnapshot? {
        let pair = [activeToken, peerToken].sorted()
        let now = Date()
        let existingToken = try String.fetchOne(
            db,
            sql: """
            SELECT dialog_token
            FROM rider_private_dialog
            WHERE first_account_token = ?
              AND second_account_token = ?
            LIMIT 1
            """,
            arguments: [pair[0], pair[1]]
        )
        let dialogToken = existingToken ?? UUID().uuidString
        let trimmedPreview = previewText.trimmingCharacters(in: .whitespacesAndNewlines)
        if existingToken != nil, trimmedPreview.isEmpty {
            return try privateDialogThread(db, dialogToken: dialogToken, activeToken: activeToken)
        }
        let preview = trimmedPreview.isEmpty ? "Started a conversation." : trimmedPreview

        try db.execute(
            sql: """
            INSERT INTO rider_private_dialog (
                dialog_token,
                first_account_token,
                second_account_token,
                preview_text,
                unread_count,
                state,
                created_at,
                updated_at
            ) VALUES (?, ?, ?, ?, 0, 'active', ?, ?)
            ON CONFLICT(first_account_token, second_account_token) DO UPDATE SET
                preview_text = excluded.preview_text,
                state = 'active',
                updated_at = excluded.updated_at
            """,
            arguments: [dialogToken, pair[0], pair[1], preview, now, now]
        )

        return try privateDialogThread(db, dialogToken: dialogToken, activeToken: activeToken)
    }

    @discardableResult
    private func addPrivateDialogLine(
        dialogToken: String,
        lineKind: String,
        bodyText: String,
        durationText: String?,
        audioResource: String?
    ) -> Bool {
        let trimmedToken = dialogToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedToken.isEmpty else { return false }

        do {
            return try writer.write { db in
                guard let accountToken = try activeAccountToken(db),
                      try currentCanAccessPrivateDialog(db, dialogToken: trimmedToken, activeToken: accountToken) else {
                    return false
                }

                let now = Date()
                try db.execute(
                    sql: """
                    INSERT INTO rider_private_dialog_line (
                        line_token,
                        dialog_token,
                        account_token,
                        line_kind,
                        body_text,
                        duration_text,
                        audio_resource,
                        state,
                        created_at,
                        updated_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, 'active', ?, ?)
                    """,
                    arguments: [
                        UUID().uuidString,
                        trimmedToken,
                        accountToken,
                        lineKind,
                        bodyText,
                        durationText,
                        audioResource,
                        now,
                        now
                    ]
                )

                let preview = lineKind == "voice" ? "[Voice] \(durationText ?? "")" : bodyText
                try db.execute(
                    sql: """
                    UPDATE rider_private_dialog
                    SET preview_text = ?,
                        updated_at = ?
                    WHERE dialog_token = ?
                      AND state = 'active'
                    """,
                    arguments: [preview, now, trimmedToken]
                )
                return true
            }
        } catch {
            assertionFailure("Unable to add rider dialog line: \(error)")
            return false
        }
    }

    private func currentCanAccessPrivateDialog(_ db: Database, dialogToken: String, activeToken: String) throws -> Bool {
        try Bool.fetchOne(
            db,
            sql: """
            SELECT EXISTS(
                SELECT 1
                FROM rider_private_dialog
                WHERE dialog_token = ?
                  AND state = 'active'
                  AND (first_account_token = ? OR second_account_token = ?)
            )
            """,
            arguments: [dialogToken, activeToken, activeToken]
        ) ?? false
    }

    private func privateDialogThread(_ db: Database, dialogToken: String, activeToken: String) throws -> RiderDialogThreadSnapshot? {
        try Row.fetchOne(
            db,
            sql: """
            SELECT d.dialog_token,
                   CASE
                       WHEN d.first_account_token = ? THEN d.second_account_token
                       ELSE d.first_account_token
                   END AS peer_account_token,
                   a.display_alias,
                   a.avatar_asset,
                   d.preview_text,
                   d.unread_count,
                   d.updated_at
            FROM rider_private_dialog d
            JOIN rider_account a ON a.account_token = CASE
                WHEN d.first_account_token = ? THEN d.second_account_token
                ELSE d.first_account_token
            END
            WHERE d.dialog_token = ?
              AND d.state = 'active'
              AND a.status = 'active'
            LIMIT 1
            """,
            arguments: [activeToken, activeToken, dialogToken]
        ).flatMap { row in
            guard let updatedAt: Date = row["updated_at"] else { return nil }
            return RiderDialogThreadSnapshot(
                dialogToken: row["dialog_token"],
                peerAccountToken: row["peer_account_token"],
                displayAlias: row["display_alias"],
                avatarAsset: row["avatar_asset"],
                previewText: row["preview_text"],
                unreadCount: row["unread_count"],
                updatedAt: updatedAt
            )
        }
    }

    private func currentConnectionAliases(sql: String) -> [String] {
        (try? writer.read { db in
            try String.fetchAll(db, sql: sql)
        }) ?? []
    }

    private func adjustConnectionStats(
        _ db: Database,
        sourceToken: String,
        targetToken: String,
        delta: Int,
        now: Date
    ) throws {
        try db.execute(
            sql: """
            INSERT OR IGNORE INTO rider_account_stats (account_token, updated_at)
            VALUES (?, ?), (?, ?)
            """,
            arguments: [sourceToken, now, targetToken, now]
        )
        try db.execute(
            sql: """
            UPDATE rider_account_stats
            SET outbound_connection_count = MAX(outbound_connection_count + ?, 0),
                updated_at = ?
            WHERE account_token = ?
            """,
            arguments: [delta, now, sourceToken]
        )
        try db.execute(
            sql: """
            UPDATE rider_account_stats
            SET inbound_connection_count = MAX(inbound_connection_count + ?, 0),
                updated_at = ?
            WHERE account_token = ?
            """,
            arguments: [delta, now, targetToken]
        )
    }

    private func findAccountToken(_ db: Database, emailDigest: String) throws -> String? {
        try String.fetchOne(
            db,
            sql: "SELECT account_token FROM rider_account WHERE email_hash = ? AND status = 'active' ORDER BY id DESC LIMIT 1",
            arguments: [emailDigest]
        )
    }

    private func storedSecretDigest(_ db: Database, accountToken: String) throws -> String? {
        try String.fetchOne(
            db,
            sql: "SELECT password_hash FROM rider_account WHERE account_token = ? AND status = 'active' LIMIT 1",
            arguments: [accountToken]
        )
    }

    private func findAccountToken(_ db: Database, visitorToken: String) throws -> String? {
        try String.fetchOne(
            db,
            sql: "SELECT account_token FROM rider_account WHERE visitor_token = ? AND login_kind = 'visitor' AND status = 'active' ORDER BY id DESC LIMIT 1",
            arguments: [visitorToken]
        )
    }

    private func findAccountToken(_ db: Database, deviceToken: String) throws -> String? {
        try String.fetchOne(
            db,
            sql: "SELECT account_token FROM rider_account WHERE device_token = ? AND status = 'active' ORDER BY id DESC LIMIT 1",
            arguments: [deviceToken]
        )
    }

    private func createAccount(
        _ db: Database,
        accountToken: String,
        loginKind: String,
        emailAddress: String?,
        emailDigest: String?,
        secretDigest: String?,
        deviceToken: String,
        visitorToken: String?,
        now: Date
    ) throws -> String {
        let alias = makeAlias(from: accountToken)
        try db.execute(
            sql: """
            INSERT INTO rider_account (
                account_token,
                login_kind,
                email_address,
                email_hash,
                password_hash,
                device_token,
                visitor_token,
                bind_email_at,
                display_alias,
                wallet_balance,
                status,
                created_at,
                updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 'active', ?, ?)
            """,
            arguments: [
                accountToken,
                loginKind,
                emailAddress,
                emailDigest,
                secretDigest,
                deviceToken,
                visitorToken,
                emailDigest == nil ? nil : now,
                alias,
                now,
                now
            ]
        )

        try db.execute(
            sql: "INSERT INTO rider_account_stats (account_token, updated_at) VALUES (?, ?)",
            arguments: [accountToken, now]
        )

        return accountToken
    }

    private func activate(_ db: Database, accountToken: String, now: Date) throws {
        try db.execute(sql: "UPDATE local_session SET is_active = 0, ended_at = ?, updated_at = ?", arguments: [now, now])
        try db.execute(
            sql: "INSERT INTO local_session (account_token, is_active, started_at, updated_at) VALUES (?, 1, ?, ?)",
            arguments: [accountToken, now, now]
        )
    }

    private func digest(_ text: String) -> String {
        let data = Data(text.utf8)
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    private func makeAlias(from token: String) -> String {
        let compact = token.replacingOccurrences(of: "-", with: "")
        let suffix = String(compact.prefix(6)).uppercased()
        return "Rider-\(suffix)"
    }

    nonisolated private static func restoreFixedEmailRiderCredential(_ db: Database, now: Date) throws {
        let existingToken = try String.fetchOne(
            db,
            sql: """
            SELECT account_token
            FROM rider_account
            WHERE account_token = ? OR email_hash = ?
            ORDER BY CASE WHEN account_token = ? THEN 0 ELSE 1 END
            LIMIT 1
            """,
            arguments: [fixedEmailRiderToken, fixedEmailRiderAddressDigest, fixedEmailRiderToken]
        )
        let targetToken = existingToken ?? fixedEmailRiderToken

        if existingToken == nil {
            try db.execute(
                sql: """
                INSERT INTO rider_account (
                    account_token,
                    login_kind,
                    email_address,
                    email_hash,
                    password_hash,
                    display_alias,
                    avatar_asset,
                    bio_text,
                    background_asset,
                    wallet_balance,
                    status,
                    created_at,
                    updated_at
                ) VALUES (?, 'email', ?, ?, ?, ?, 'nolly_avatar', ?, 'profile_header_background', 0, 'active', ?, ?)
                """,
                arguments: [
                    targetToken,
                    fixedEmailRiderAddress,
                    fixedEmailRiderAddressDigest,
                    fixedEmailRiderSecretDigest,
                    fixedEmailRiderAlias,
                    fixedEmailRiderBio,
                    now,
                    now
                ]
            )
        } else {
            try db.execute(
                sql: """
                UPDATE rider_account
                SET login_kind = 'email',
                    email_address = ?,
                    email_hash = ?,
                    password_hash = ?,
                    status = 'active',
                    deleted_at = NULL,
                    updated_at = ?
                WHERE account_token = ?
                """,
                arguments: [
                    fixedEmailRiderAddress,
                    fixedEmailRiderAddressDigest,
                    fixedEmailRiderSecretDigest,
                    now,
                    targetToken
                ]
            )
        }

        try db.execute(
            sql: "INSERT OR IGNORE INTO rider_account_stats (account_token, updated_at) VALUES (?, ?)",
            arguments: [targetToken, now]
        )
    }
}

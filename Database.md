## Table of Contents

1. [Introduction](#introduction)
1. [Libraries Used](#libraries-used)
1. [Database Architecture, Concurrency & Encryption at Rest](#database-architecture-concurrency--encryption-at-rest)
1. [Database Schema & Single Source of Truth](#database-schema--single-source-of-truth)
1. [Schema Version Reference](#schema-version-reference)
   * [Downgrades and Newer Databases](#downgrades-and-newer-databases)
1. [Automatic Database Backup Before Schema Migrations](#automatic-database-backup-before-schema-migrations)
   * [Restoring the Database from a Backup](#restoring-the-database-from-a-backup)
1. [See Also](#see-also)

## Introduction

Servy stores every service configuration in a local SQLite database. This page describes how that database is built and accessed, which libraries Servy uses for it, how its schema is versioned, which Servy release introduced each schema version, and what each migration does to an existing database. It also documents the backup that Servy writes before it migrates an existing database, and how to restore it.

## Libraries Used

* **[System.Data.SQLite](https://system.data.sqlite.org/)** - the ADO.NET provider for SQLite. Servy uses it to open connections (`SQLiteConnection`), to register its custom `UNICODE_NOCASE` collation (`UnicodeNoCaseCollation`, a `SQLiteFunction` that compares names with `StringComparison.OrdinalIgnoreCase`), and to take the pre-migration backup with SQLite's online backup API (`SQLiteConnection.BackupDatabase`).
* **[Dapper](https://github.com/DapperLib/Dapper)** - a lightweight micro-ORM. `ServiceRepository` uses it (through `DapperExecutor`) to run parameterized queries and map rows to `ServiceDto` objects, and `SQLiteDbInitializer` uses it to run the schema migrations inside one transaction. See [Architecture](./Architecture#servyinfrastructure-infrastructure-layer) for how the Infrastructure layer is organized.

## Database Architecture, Concurrency & Encryption at Rest

* **One file:** the database is `%ProgramData%\Servy\db\Servy.db`. Its folder, `db\`, is part of the Servy vault and is hardened with it, and service accounts cannot open the database at all (see [Security](./Security#the-servy-trust-boundary)). The database is opened only by the `Servy` service, Servy Manager, the Desktop App and `servy-cli`. Each service wrapper gets its own configuration from the `Servy` service over a named pipe.
* **Connection settings:** Servy always connects with `Busy Timeout=5000;Journal Mode=WAL;Pooling=True;`. In WAL mode SQLite keeps recent changes in `Servy.db-wal` and a shared-memory index in `Servy.db-shm` next to the database, so readers do not block the writer. A connection that finds the database locked waits up to 5 seconds before it fails.
* **Migration locking:** at start-up, `SQLiteDbInitializer` runs every pending migration inside one `Serializable` transaction. Its first statements write to the `SchemaInfo` row, which takes SQLite's write lock at once (the same effect as `BEGIN IMMEDIATE`), so two Servy processes that start at the same time cannot migrate the same database twice. If any migration step fails, the whole transaction is rolled back and the database keeps its previous schema version.
* **Encryption at rest:** `ServiceRepository` encrypts sensitive fields before it writes them and decrypts them when it reads them, through `ISecureData` (`SecureData`). The encrypted fields are `Parameters`, `FailureProgramParameters`, `PreLaunchParameters`, `PostLaunchParameters`, `Password`, `EnvironmentVariables`, `PreLaunchEnvironmentVariables`, `PreStopParameters`, `PostStopParameters` and `HeartbeatUrl`. They use AES-256 with HMAC-SHA256, under a key protected by DPAPI and bound to the machine, so a copy of the database cannot be decrypted on another machine. See [Security](./Security#how-servy-protects-your-data) for the cryptographic and key-management details.

## Database Schema & Single Source of Truth

The database has two tables:

* **`SchemaInfo`** - a single-row table (`Id INTEGER PRIMARY KEY CHECK (Id = 1)`, `Version INTEGER NOT NULL`) that holds the schema version of the database.
* **`Services`** - one row per service configuration, with an `Id INTEGER PRIMARY KEY AUTOINCREMENT` column and one column per configuration field.

Service names are unique without regard to case: the `idx_services_name_unique` unique index is built on `Name COLLATE UNICODE_NOCASE`.

The columns of `Services` have a single source of truth. `SqlConstants` holds the list of column names that every SQL statement is built from, and the `[SqlColumn]` attribute on each `ServiceDto` property holds that column's SQL type. A brand-new database is created from them in one `CREATE TABLE` statement. After the migrations, a reconciliation pass (`ReconcileSchema`) compares the table with them: it adds any column that is missing, and it logs a warning for a column whose type differs and for an orphan column that `SqlConstants` no longer lists.

## Schema Version Reference

`SQLiteDbInitializer.LatestSchemaVersion` is the schema version that the running Servy build creates and migrates to (currently `13`). Servy v7.8 and earlier wrote a database without a `SchemaInfo` table; such an unversioned database is upgraded to version 1 and then through every later migration. Migrations always run in order, so a database at version 5 goes through versions 6 to 13 in one start-up.

The release column is the first Servy release that contains the migration.

| Schema version | Introduced in | Changes | Side effects and notes |
|---|---|---|---|
| 1 | v7.9 | Creates the versioned `Services` table and the `idx_services_name_lower` unique index on `LOWER(Name)`. Upgrades an unversioned database: renames `EnableRotation` to `EnableSizeRotation` and adds every missing column. | When an unversioned database holds two services whose names differ only in case, the oldest row (lowest `Id`) is kept and the others are deleted. |
| 2 | v8.0 | Renames `EnableRotation` to `EnableSizeRotation`. | None. |
| 3 | v8.3 | Adds the `EnableConsoleUI` column. | None. |
| 4 | v8.4 | Rebuilds the `Services` table to drop the strict `NOT NULL` constraints, so that it matches `ServiceDto`. | A column that `SqlConstants` does not list is copied to a `Services_orphans_v4` table, with its `Id`, before the rebuild. Drop that table once you no longer need its data. |
| 5 | v8.4 | Adds the `RecoveryOnCleanExit` column. | None. |
| 6 | v8.5 | Replaces `idx_services_name_lower` with `idx_services_name_unique` (`Name COLLATE UNICODE_NOCASE`). | When two services have names that differ only in Unicode case, the oldest row (lowest `Id`) is kept and the others are deleted. Each removal is logged as a warning. |
| 7 | v8.7 | Adds the `HeartbeatUrl`, `HeartbeatUrlTimeoutSeconds` and `EnableHeartbeatUrlFlags` columns. | None. |
| 8 | v8.8 | Adds the `CpuAffinity` column. | None. |
| 9 | v9.9 | Removes leading and trailing spaces and tabs from existing `UserAccount` values. | Changes stored data in place. |
| 10 | v10.2 | Adds the `RestartAttempts` and `RestartAttemptsUpdatedAtTicks` columns. | Imports the restart-attempt counter files of the legacy `%ProgramData%\Servy\recovery\` folder into the database, then deletes the folder once its counters have been imported. |
| 11 | v10.3 | Adds the `AllowOverriddenRuntimeVars` column. | None. |
| 12 | v10.6 | Encrypts the `HeartbeatUrl` values that are stored in clear text. | Changes stored data in place. |
| 13 | v11.2 | Adds the `PreserveServiceState` and `PreservedStartupType` columns. | None. |

### Downgrades and Newer Databases

A migration cannot be undone. Starting with v10.0, Servy refuses to open a database whose schema version is higher than its own `LatestSchemaVersion` and leaves it untouched; see [Database Created by a Newer Version of Servy](./Troubleshooting#database-created-by-a-newer-version-of-servy). Servy v9.9 and earlier do not perform this check. To go back to an older Servy version, restore the backup that the newer version wrote before it migrated the database (see below).

## Automatic Database Backup Before Schema Migrations

Starting with v11.2, when a new Servy version opens an existing `Servy.db` that needs a schema migration, it first writes a backup copy of the database. The backup is taken before any migration runs, so it holds the database exactly as the previous Servy version left it. It is the database to go back to if you need to downgrade Servy: an older Servy version refuses to open a database that a newer version has migrated (see [Database Created by a Newer Version of Servy](./Troubleshooting#database-created-by-a-newer-version-of-servy)).

* **When:** only for an existing database file that needs a migration, that is, a database at an older schema version or an unversioned database from an early release. No backup is written for a new database, for a database that is already at the current schema version, or for an in-memory database.
* **Where and name:** in the same folder as the database, so it has the same permissions, named `<database file>.v<schema version>_<yyyyMMddHHmmss>.bak`, with the time in UTC. For the default database this is, for example, `%ProgramData%\Servy\db\Servy.db.v12_20261214213000.bak`. An unversioned database is backed up as `v0`.
* **One file:** the backup is made with SQLite's online backup API, so it includes the changes still in the live database's `-wal` file. It uses SQLite's rollback journal mode instead of WAL, so it is one self-contained file with no `-wal` or `-shm` file next to it.
* **On failure:** if the backup cannot be written, Servy logs the error, deletes the incomplete backup file, and stops before any migration runs. The database is left as it was found.
* **Retention:** Servy never deletes these backups. Remove old ones yourself once you no longer need them.

The backup is a copy of the database only. The sensitive fields in it are encrypted with the key in `%ProgramData%\Servy\security\`, so it can be restored only on the machine that wrote it, with that key in place. To move services to another machine, use [Servy-Dump.ps1 and Servy-Restore.ps1](./Backup-Restore-&-VM-Cloning#backup--restore-utility-scripts).

### Restoring the Database from a Backup

1. Stop every Servy-managed service, then stop the `Servy` host service, and close the Servy Desktop App and Servy Manager, so that no process has `Servy.db` open.
2. Open `%ProgramData%\Servy\db\` from an elevated PowerShell or Command Prompt window.
3. Move the current `Servy.db` to another folder, in case you need it again.
4. Delete `Servy.db-wal` and `Servy.db-shm` if they are present. They belong to the database you just moved, and SQLite would apply them to the restored file.
5. Copy the backup (for example `Servy.db.v12_20261214213000.bak`) to `Servy.db`.
6. If you are going back to an older Servy version, install it now.
7. Start the `Servy` host service and your services again, or open the Servy Desktop App or Servy Manager.

Any change made after the backup was taken, such as a service installed or edited with the newer version, is not in the restored database.

If services created with a very old Servy release do not start after a direct upgrade to the latest version, this backup is the first step of the recovery: see [Upgrading from Very Old Versions](./Upgrading-from-Very-Old-Versions) for the full procedure, from restoring the backup to importing and reinstalling the services on the latest version.

## See Also

* [Security](./Security) - encryption at rest, the vault and its permissions
* [Architecture](./Architecture) - the Infrastructure layer and the `Servy` service
* [Backup / Restore & VM Cloning](./Backup-Restore-&-VM-Cloning) - moving service configurations to another machine
* [Upgrading from Very Old Versions](./Upgrading-from-Very-Old-Versions) - recovering and migrating services after a direct upgrade from a very old release
* [Troubleshooting](./Troubleshooting) - a database created by a newer version of Servy

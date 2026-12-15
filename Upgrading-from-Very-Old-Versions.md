## Table of Contents

1. [Introduction](#introduction)
1. [Why Services from Very Old Versions May Fail to Start](#why-services-from-very-old-versions-may-fail-to-start)
1. [Before You Start](#before-you-start)
1. [Recovery and Migration Procedure](#recovery-and-migration-procedure)
   * [Step 1 - Stop the Services](#step-1---stop-the-services)
   * [Step 2 - Uninstall the Latest Version](#step-2---uninstall-the-latest-version)
   * [Step 3 - Restore the Pre-Migration Database Backup](#step-3---restore-the-pre-migration-database-backup)
   * [Step 4 - Reinstall the Old Version](#step-4---reinstall-the-old-version)
   * [Step 5 - Export the Services to XML or JSON](#step-5---export-the-services-to-xml-or-json)
   * [Step 6 - Install the Latest Version](#step-6---install-the-latest-version)
   * [Step 7 - Import, Re-enter Credentials and Install the Services](#step-7---import-re-enter-credentials-and-install-the-services)
   * [Step 8 - Start the Services](#step-8---start-the-services)
1. [See Also](#see-also)

## Introduction

When you upgrade directly from a very old Servy release to the latest version, services that were created with the old release can fail to start even though the installer finished without an error. This page explains why that can happen and describes how to go back to the old version, export the service configurations, and import and install them again on the latest version.

## Why Services from Very Old Versions May Fail to Start

* **The Windows service registration still comes from the old version.** Each Servy service is registered in the Windows Service Control Manager (SCM) by the Servy version that installed it, with that version's executable path, dependencies and logon account. The Servy installer does not change the registration of the services that already exist. Installing a service again from the latest version does: it updates the existing SCM entry, including the executable path, and adds the dependency on the `Servy` service that every service needs since v10.2.
* **The runtime architecture has changed.** Starting with v10.2, a running service no longer opens the database itself. It gets its configuration from the `Servy` host service (`Servy.Host.exe`) over a named pipe, and every service Servy installs depends on the `Servy` service. See [Security](./Security#the-servy-trust-boundary) for details.
* **The database is migrated in one step.** When the latest version opens a database written by a much older release, it runs every schema migration since that release in one start-up. Servy v7.8 and earlier wrote a database without a schema version. A migration cannot be undone, so the old version cannot simply be reinstalled on top of the migrated database. See [Schema Version Reference](./Database#schema-version-reference).

The procedure below gets back to a working old installation, exports the service configurations from it, and then imports and installs them with the latest version, so that each service is registered again by the latest version.

## Before You Start

* Run every command below from an elevated PowerShell or Command Prompt window.
* Keep the installer of the old Servy release that created the services. You need it in [Step 4](#step-4---reinstall-the-old-version).
* Write down which services run under a custom account that has a password (for example `.\svc_account` or `DOMAIN\svc_account`), and have those passwords ready. Passwords are never exported (see [Export & Import Services](./Export-Import-Services#export)).
* The automatic pre-migration backup exists starting with v11.2: the latest version writes it before it migrates the old database. See [Automatic Database Backup Before Schema Migrations](./Database#automatic-database-backup-before-schema-migrations).

## Recovery and Migration Procedure

### Step 1 - Stop the Services

Stop every service that Servy manages, from Servy Manager, `services.msc`, or a command such as `sc stop "MyService"`. If the `Servy` host service exists, stop it too (`sc stop Servy`). Close the Servy Desktop App and Servy Manager, so that no process has `Servy.db` open.

### Step 2 - Uninstall the Latest Version

Uninstall the latest Servy version from **Settings** > **Apps** or from **Control Panel** > **Programs and Features**.

Do not delete `%ProgramData%\Servy`. The uninstaller keeps the `db\`, `security\` and `logs\` folders, so the database, the automatic pre-migration backup and the encryption key stay on disk. The key in `security\` is needed to read the encrypted fields of the restored database.

### Step 3 - Restore the Pre-Migration Database Backup

1. Open `%ProgramData%\Servy\db\`.
2. Find the backup that the latest version wrote before it migrated the database. It is named `Servy.db.v<schema version>_<yyyyMMddHHmmss>.bak`, with the time in UTC, for example `Servy.db.v8_20261214213000.bak`. The schema version in the name is the one the old version used (`v0` for an unversioned database from v7.8 or earlier); see [Schema Version Reference](./Database#schema-version-reference) to match it to a release.
3. Move the current `Servy.db` to another folder, in case you need it again.
4. Delete `Servy.db-wal` and `Servy.db-shm` if they are present. They belong to the database you just moved, and SQLite would apply them to the restored file.
5. Copy the backup to `Servy.db`.

These are the same steps as in [Restoring the Database from a Backup](./Database#restoring-the-database-from-a-backup). Any change made with the latest version after the backup was taken is not in the restored database.

### Step 4 - Reinstall the Old Version

Install the old Servy release that originally created and ran the services. It opens the restored database, which is at its own schema version.

### Step 5 - Export the Services to XML or JSON

Export every service with the export that the old version provides. Menu names and options can differ in old releases; with the current version they are:

* **Servy Manager:** open the row's `⋮` menu and choose **Export XML** or **Export JSON**.
* **Servy Desktop App:** open the service in it (for example with **Open Configuration** in Servy Manager), then use the **Export** menu (**Export XML configuration...** or **Export JSON configuration...**).
* **CLI:**
  ```cmd
  servy-cli export --name="MyService" --config="xml" --path="C:\Backups\MyService.xml"
  ```
* **PowerShell module:**
  ```powershell
  Export-ServyServiceConfig -Name "MyService" -ConfigFileType Xml -Path "C:\Backups\MyService.xml"
  ```
* **All services at once:** `Servy-Dump.ps1` exports every registered service into one `.zip` archive with a `.sha256` sidecar file:
  ```powershell
  .\Servy-Dump.ps1 -DestinationArchivePath "C:\Backups\Servy_Dump.zip"
  ```
  The script is included starting with v10.0. See [Backup & Restore Utility Scripts](./Backup-Restore-&-VM-Cloning#backup--restore-utility-scripts) for the versions it supports, its parameters and its exit codes.

Check that an exported file exists for every service and that it contains the expected configuration. The exported files are not encrypted, so store them in a folder that only administrators can read (see [Export & Import Services](./Export-Import-Services#introduction)).

### Step 6 - Install the Latest Version

Stop the services again as in [Step 1](#step-1---stop-the-services), uninstall the old Servy version, and install the latest release. The latest version migrates the restored database again and writes a new pre-migration backup.

If you want the import to create every service from scratch instead of updating the existing ones, uninstall the services before you uninstall the old version, for example with the `-Uninstall` switch of `Servy-Dump.ps1`, which uninstalls each successfully exported service from the Windows SCM and removes it from the Servy database.

### Step 7 - Import, Re-enter Credentials and Install the Services

1. Import the exported files into the latest version:
   * **Servy Manager:** use the **Import** menu (**Import XML configuration...** or **Import JSON configuration...**).
   * **CLI:**
     ```cmd
     servy-cli import --config="xml" --path="C:\Backups\MyService.xml" --install
     ```
   * **PowerShell module:**
     ```powershell
     Import-ServyServiceConfig -ConfigFileType Xml -Path "C:\Backups\MyService.xml" -Install
     ```
   * **Dump archive:**
     ```powershell
     .\Servy-Restore.ps1 -DumpArchivePath "C:\Backups\Servy_Dump.zip" -Install
     ```
   See [Export & Import Services](./Export-Import-Services#import) and [Servy-Restore.ps1](./Backup-Restore-&-VM-Cloning#servy-restoreps1) for the details.
2. Re-enter the logon account and password of every service that runs under an account with a password. An export contains no password, and no user name for an account that needs one, so a service that did not exist yet is imported as **LocalSystem**. A service that still exists in the database keeps its stored account and password. See [Credential Reset to LocalSystem on Restore](./Backup-Restore-&-VM-Cloning#security-warnings--credential-handling).
3. Install each service with the latest version: in Servy Manager, use **Install** in the row's `⋮` menu, or use **Open Configuration** to open it in the Servy Desktop App and click **Install**. The `--install` option of `servy-cli import`, the `-Install` switch of `Import-ServyServiceConfig` and the `-Install` switch of `Servy-Restore.ps1` install the services during the import. Installing a service that already exists in Windows updates its SCM registration, so it uses the executable path and the dependencies of the latest version.

### Step 8 - Start the Services

Start the services from Servy Manager (**Start**), with `servy-cli start --name="MyService"`, with `Start-ServyService`, or from `services.msc`, and check that they run normally. If a service still does not start, see [Service Won't Start](./Troubleshooting#service-wont-start) and check its log in `%ProgramData%\Servy\logs\services\<ServiceName>\`.

## See Also

* [Database](./Database) - schema versions, migrations and the automatic pre-migration backup
* [Export & Import Services](./Export-Import-Services) - configuration file format and field reference
* [Backup / Restore & VM Cloning](./Backup-Restore-&-VM-Cloning) - `Servy-Dump.ps1`, `Servy-Restore.ps1` and credential handling
* [Installation Guide](./Installation-Guide) - installing and upgrading Servy
* [Troubleshooting](./Troubleshooting) - common problems and fixes

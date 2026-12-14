## Table of Contents

1. [Introduction](#introduction)
1. [Backup & Restore Utility Scripts](#backup--restore-utility-scripts)
   * [Servy-Dump.ps1](#servy-dumpps1)
   * [Servy-Restore.ps1](#servy-restoreps1)
1. [Security Warnings & Credential Handling](#security-warnings--credential-handling)
   * [What does not survive a dump/restore cycle?](#what-does-not-survive-a-dumprestore-cycle)
1. [Virtual Machine Cloning & Migration (VMware / Hyper-V)](#virtual-machine-cloning--migration-vmware--hyper-v)
   * [1. Will cloning VMs or deploying from templates break entropy and encryption?](#1-will-cloning-vms-or-deploying-from-templates-break-entropy-and-encryption)
   * [2. Will changing Virtual CPU or RAM configurations break encryption?](#2-will-changing-virtual-cpu-or-ram-configurations-break-encryption)
   * [3. Will changing Virtual NIC MAC addresses break encryption?](#3-will-changing-virtual-nic-mac-addresses-break-encryption)
   * [4. How does key storage differ from dynamic entropy?](#4-how-does-key-storage-differ-from-dynamic-entropy)
1. [Recommended VMware / Golden Image Deployment Workflow](#recommended-vmware--golden-image-deployment-workflow)
   * [Automation Steps](#automation-steps)
1. [Automatic Database Backup Before Schema Migrations](#automatic-database-backup-before-schema-migrations)
   * [Restoring the Database from a Backup](#restoring-the-database-from-a-backup)
1. [See Also](#see-also)

## Introduction

This document covers backup and recovery procedures for Servy service configurations using the official PowerShell utility scripts (`Servy-Dump.ps1` and `Servy-Restore.ps1`), along with architectural guidelines for machine migrations, Windows reinstalls, virtual machine cloning, imaging, and template migrations (VMware, Hyper-V, Azure, AWS).

Servy automatically encrypts sensitive fields stored in its configuration database; including process parameters, environment variables, passwords, API keys, and pre/post lifecycle hooks; using a master AES key bound to the local OS installation via Windows Data Protection API (DPAPI) and the system's `MachineGuid` (`HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Cryptography\MachineGuid`). Because this cryptographic vault is strictly tied to the specific Windows installation, performing operations that alter machine identity; such as copying database files to another host, reinstalling Windows, restoring OS disk images, or cloning virtual machines (VMware/Hyper-V); permanently breaks decryption capabilities for those protected fields.

The `Servy-Dump.ps1` and `Servy-Restore.ps1` scripts exist to bridge this gap: they export service definitions (without credentials) into XML archives on the source machine and re-import them on the target, where a fresh, machine-bound cryptographic vault is initialized during the restore.

## Backup & Restore Utility Scripts

Starting with **v10.0+**, Servy includes two administrative PowerShell scripts located directly in `%ProgramFiles%\Servy\` (or the root of portable distributions) to streamline environment migrations, backup routines, and template-based provisioning. For versions prior to v10.0, the scripts can be downloaded directly from the official repository:
* [`Servy-Dump.ps1`](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/Servy-Dump.ps1) (`main` branch)
* [`Servy-Restore.ps1`](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/Servy-Restore.ps1) (`main` branch)

For the .NET Framework 4.8 build, the scripts can be downloaded directly from the `net48` branch:

* [`Servy-Dump.ps1`](https://github.com/aelassas/servy/blob/net48/src/Servy.CLI/Servy-Dump.ps1) (`net48` branch)
* [`Servy-Restore.ps1`](https://github.com/aelassas/servy/blob/net48/src/Servy.CLI/Servy-Restore.ps1) (`net48` branch)

> [!IMPORTANT]
> **SYSTEM REQUIREMENTS & OS FLOORS**
>
> Both scripts require Administrator privileges (returns `exit code 1` if not run as Administrator).
> * **`main` Branch (.NET 10.0+ / Modern Builds):**
>   * **`Servy-Dump.ps1`**: Requires **Windows 10 / Windows Server 2016 or later** and **PowerShell 5.1+**. It queries `Servy.db` using the OS-native `%SystemRoot%\System32\winsqlite3.dll` with native UTF-16 marshaling.
>   * **`Servy-Restore.ps1`**: Requires **Windows 10 / Windows Server 2016 or later** and **PowerShell 5.1+**.
>
> * **`net48` Branch (.NET Framework 4.8 / Legacy Builds):**
>   * **`Servy-Dump.ps1`**: Supports **Windows 7 SP1 / Windows Server 2008 R2 or later** and **PowerShell 2.0+**. Uses a multi-tier database inspection layer (prefers `System.Data.SQLite.dll` or `e_sqlite3.dll` in the Servy installation directory, with dynamic fallback to `winsqlite3.dll` / `sqlite3.dll`).
>   * **`Servy-Restore.ps1`**: Supports **Windows 7 SP1 / Windows Server 2008 R2 or later** and **PowerShell 2.0+**. Uses native COM `Shell.Application` extraction as a fallback when `Expand-Archive` or `.NET ZipFile` is unavailable.
>
> * **Cross-Version Restore Compatibility:**
>
> `Servy-Restore.ps1` has no direct SQLite interop dependency; it operates via `Import-ServyServiceConfig`. Dump archives generated on modern machines can be restored directly onto legacy Windows 7 / Server 2008 R2 targets using the `net48` branch version of `Servy-Restore.ps1`.
>

### Servy-Dump.ps1

`Servy-Dump.ps1` inspects the local Servy SQLite database (`%ProgramData%\Servy\db\Servy.db`), enumerates all registered service definitions, and prompts once for confirmation via `ShouldProcess` before exporting the configurations into individual XML files using `Export-ServyServiceConfig`. See [Export & Import Services](./Export-Import-Services) for the configuration file format and the complete field reference. All XML definitions are then compressed into a single consolidated `.zip` archive along with a `.sha256` sidecar file for integrity verification. If `-Uninstall` is specified, that same prompt also covers the uninstallation from the Windows SCM and database.

#### Script Features

* **Native & Multi-Tier Interop:** On the `main` branch, queries `Servy.db` using the Windows native `%SystemRoot%\System32\winsqlite3.dll` without requiring external DLL installations. On the `net48` branch, uses managed `System.Data.SQLite.dll` / `e_sqlite3.dll` with dynamic `kernel32` fallback.
* **Per-Service Error Isolation:** Individual export failures do not delete successfully exported files or abort the entire process. If at least one service exports, the zip archive is produced and exit code `7` is returned. A failure to write the `.sha256` sidecar is reported the same way: the archive is kept and exit code `7` is returned.
* **Sanitized Filenames & Encoding Safety:** Automatically sanitizes service names containing illegal filesystem characters and uses native UTF-16 marshaling to safely handle Unicode service names (e.g., `Café-Svc` or `服务`).
* **Safety Checks:** Requires elevated Administrator privileges and blocks accidental overwrites unless explicit permission is granted.

#### Syntax & Usage

```powershell
# Basic usage (fails with exit code 3 if destination archive already exists)
.\Servy-Dump.ps1 -DestinationArchivePath "C:\Backups\Servy_Dump.zip"

# Force overwrite of existing dump archive
.\Servy-Dump.ps1 -DestinationArchivePath "C:\Backups\Servy_Dump.zip" -Overwrite

# Force overwrite of existing dump archive, uninstall each successfully exported
# service from the Windows SCM, and remove it from the Servy database (prompts for uninstallation confirmation)
.\Servy-Dump.ps1 -DestinationArchivePath "C:\Backups\Servy_Dump.zip" -Overwrite -Uninstall

# Suppress confirmation prompts for uninstallation in an automated workflow
.\Servy-Dump.ps1 -DestinationArchivePath "C:\Backups\Servy_Dump.zip" -Overwrite -Uninstall -Confirm:$false
```

#### Parameters

| Parameter | Type | Required | Description |
| --- | --- | --- | --- |
| `-DestinationArchivePath` | `String` | **Yes** | Target zip archive destination file (e.g., `C:\Backups\Servy_Dump.zip`). If a directory path or trailing separator is provided, it writes to `$DestinationArchivePath\Servy_Dump.zip`; if no file extension is specified, `.zip` is appended. Use `-Overwrite` to replace an existing archive. |
| `-Overwrite` | `Switch` | No | Overwrite the destination dump archive if it already exists. |
| `-Uninstall` | `Switch` | No | When present, uninstalls each successfully exported service from the Windows SCM and removes it from the Servy database after successful export. The script's single `ShouldProcess` prompt covers this as well, unless `-Confirm:$false` is specified. |

#### Exit Codes

| Code | Meaning |
| --- | --- |
| `0` | Success. All registered service configurations were successfully exported and archived. (Note: Also returned when no database exists, when no services are registered, or when the confirmation prompt is declined or `-WhatIf` is used, in all of which cases **no archive is written**). |
| `1` | Not running with Administrator privileges. |
| `2` | The Servy PowerShell module (`Servy.psm1`) could not be located or imported. |
| `3` | The destination archive already exists and `-Overwrite` was not specified. |
| `4` | I/O & Inspection Failure. The database could not be read, the destination path is invalid or unwritable, an existing SHA-256 sidecar could not be replaced under `-Overwrite`, archive compression or ACL hardening failed, or an unexpected runtime error occurred. |
| `5` | Setup Compilation Failure. Failed to compile native SQLite dynamic P/Invoke assembly bindings. |
| `6` | Complete Export Failure. No service configurations could be exported; no output archive was generated. |
| `7` | Partial Export Warning. The dump archive was created, but one or more services failed to export or uninstall, or the `.sha256` sidecar could not be written. Without the sidecar, `Servy-Restore.ps1` refuses the archive (exit `5`) unless `-SkipIntegrityCheck` is used; regenerate it with `Get-FileHash` before restoring. |
| `8` | Archive Staging Mismatch. Staged configuration count does not match exported count; dump aborted. |

> [!WARNING]
> In an automated backup job, check that the archive file exists and is
> non-empty in addition to checking the exit code. Exit code `0` alone does not
> guarantee an archive was produced.

> [!WARNING]
> **SECURITY & FILE PERMISSIONS NOTICE**
>
> Dump archives created by `Servy-Dump.ps1` (`.zip` dumps and `.sha256` sidecars) contain unencrypted, plaintext service configurations. No credentials of any kind are exported (`Password` and `RunAsLocalSystem` are omitted from every export, and `UserAccount` is written only for a passwordless account, which has no secret), but sensitive data such as execution parameters, API keys, command-line arguments, environment variables, and pre/post hooks are written in plaintext.
>
> To prevent credential and configuration exposure, `Servy-Dump.ps1` automatically enforces strict Windows Access Control Lists (ACLs) on all generated output files:
> * Permission inheritance from parent directories is broken.
> * All broad group permissions (`Users`, `Authenticated Users`, `Everyone`) and custom user ACEs are stripped.
> * Access is restricted exclusively to **Built-in Administrators** (`S-1-5-32-544`) and **Local SYSTEM** (`S-1-5-18`).
>
> If secondary service runner accounts require read access to dump archives, administrators must explicitly grant those permissions after the dump completes.

> [!TIP]
> `Servy-Dump.ps1` prompts for confirmation before exporting configurations and uninstalling services. To suppress prompts in an automated workflow, use `-Confirm:$false`:
> ```powershell
> .\Servy-Dump.ps1 -DestinationArchivePath "C:\Backups\Servy_Dump.zip" -Overwrite -Uninstall -Confirm:$false
> ```

### Servy-Restore.ps1

`Servy-Restore.ps1` ingests a consolidated `.zip` dump archive generated by `Servy-Dump.ps1`, verifies its integrity against the accompanying `.sha256` sidecar file (which must be located in the same directory as the dump file), extracts the individual service XML files into a secure staging location, and prompts once for confirmation via `ShouldProcess` before importing the configurations into the local Servy database via `Import-ServyServiceConfig` (and optionally installing services into the SCM when `-Install` is supplied), unless `-Confirm:$false` is specified.

#### Syntax & Usage

```powershell
# Restore service configurations (imports definitions into the Servy database)
.\Servy-Restore.ps1 -DumpArchivePath "C:\Backups\Servy_Dump.zip"

# Restore service configurations AND install them into Windows SCM with confirmation prompt
.\Servy-Restore.ps1 -DumpArchivePath "C:\Backups\Servy_Dump.zip" -Install

# Restore service configurations AND install them into Windows SCM without confirmation prompt
.\Servy-Restore.ps1 -DumpArchivePath "C:\Backups\Servy_Dump.zip" -Install -Confirm:$false

# Restore service configurations AND install them into Windows SCM without SHA-256 sidecar integrity verification
.\Servy-Restore.ps1 -DumpArchivePath "C:\Backups\Servy_Dump.zip" -Install -SkipIntegrityCheck
```

> [!WARNING]
> **RESTORING OVERWRITES EXISTING SERVICES**
>
> `Servy-Restore.ps1` asks for one confirmation for the whole archive (`ConfirmImpact = 'High'`),
> then imports every configuration in it. If a service of the same name already exists on the
> target machine, its stored configuration is **replaced**, except the logon account and password of an account that has a password, which are kept (see the credential callout below); and with the `-Install` option, its
> Windows SCM registration is rewritten.
> There is no undo capability: any configuration changes made on the target since the dump was taken will be overwritten.
> `-Confirm:$false` suppresses the prompt, so an unattended restore overwrites without asking.
>
> This behavior is intentional in the golden image cloning workflow below, where stale inherited configuration is purged prior to importing. However, be deliberate when restoring onto a machine that is actively in service.
>
> **Important Cryptographic Prerequisite:**
>
> You can only create a pre-restore safety dump if the target system's local machine identity and DPAPI keys are intact. If the target OS has already undergone Sysprep, a Windows reinstall, or a machine SID regeneration, its existing database cannot be decrypted by `Servy-Dump.ps1`; the stale vault (`%ProgramData%\Servy\db` and `%ProgramData%\Servy\security`) must be purged instead. Do not delete the entire `%ProgramData%\Servy` directory, as `%ProgramData%\Servy\logs` contains valuable runtime logs that should be preserved.
>
> If the target machine's DPAPI scope is intact and active services are running, take a fresh safety dump **before** restoring over them:
>
> ```powershell
> # Take a safety backup on an active, healthy host prior to running a restore
> .\Servy-Dump.ps1 -DestinationArchivePath "C:\Backups\Servy_PreRestore.zip" -Overwrite
> ```

#### Parameters

| Parameter | Type | Required | Description |
| --- | --- | --- | --- |
| `-DumpArchivePath` | `String` | **Yes** | Path specifying the target `.zip` dump archive to restore. |
| `-Install` | `Switch` | No | Automatically registers each imported service with the Windows Service Control Manager (SCM). The single confirmation prompt the script shows then covers both the import and the installation, unless `-Confirm:$false` is specified.|
| `-SkipIntegrityCheck` | `Switch` | No | Skips SHA-256 sidecar verification entirely: the archive is restored without an integrity check, whether the `.sha256` sidecar is absent, stale, or mismatching. |
| `-MaxAllowedEntries` | `Int32` | No | Maximum number of entries permitted in the archive to prevent zip bomb attacks during extraction (defaults to `1000`, range: `1`-`100,000`). |
| `-MaxUncompressedBytes` | `Int64` | No | Maximum total uncompressed size in bytes permitted during extraction (defaults to `104857600` bytes / 100 MB, range: `1`-`10737418240` bytes / 10 GB). |

> [!TIP]
> `Servy-Restore.ps1` prompts for confirmation before importing configurations into the database and installing services into the SCM. To suppress prompts in an automated workflow, use `-Confirm:$false`:
> ```powershell
> .\Servy-Restore.ps1 -DumpArchivePath "C:\Backups\Servy_Dump.zip" -Install -Confirm:$false
> ```

#### Exit Codes

| Code | Meaning |
| --- | --- |
| `0` | Success. Also returned when the archive contains no XML configuration files, or when the confirmation prompt is declined or `-WhatIf` is used, in which cases **nothing is imported**. |
| `1` | Not running with Administrator privileges. |
| `2` | The Servy PowerShell module (`Servy.psm1`) could not be located or imported. |
| `3` | The specified dump archive does not exist. |
| `4` | I/O & Extraction Failure. The archive path is invalid, the archive could not be extracted, ACL hardening failed, malformed entries were detected, the `-MaxAllowedEntries` or `-MaxUncompressedBytes` safety limit was exceeded, or an unexpected runtime error occurred. |
| `5` | Checksum Verification Failure. The `.sha256` sidecar is missing (without `-SkipIntegrityCheck`), the sidecar could not be read or the archive could not be hashed, or a hash mismatch was detected. |
| `6` | Complete Import Failure. No service configurations could be imported from the archive. |
| `7` | Partial Import Warning. The restore completed, but one or more services failed to import. |

## Security Warnings & Credential Handling

> [!CAUTION]
> **CRITICAL SECURITY WARNING: UNENCRYPTED CONFIGURATION**
>
> The dump archive generated by `Servy-Dump.ps1` contains **unencrypted
> plain-text XML files**. No credentials of any kind are exported (`Password` and
> `RunAsLocalSystem` are omitted from every export, and `UserAccount` is written only
> for a passwordless account, which has no secret), but sensitive
> data such as execution parameters, API keys, command-line arguments, environment
> variables, and pre/post hooks are written in plaintext. Restrict access to
> generated dump archives to authorized administrative personnel only.
> See [Export & Import Services](./Export-Import-Services) for the full field reference.
>
> The archive also contains every **executable path** the service configuration
> references: the wrapped program and its startup directory, the failure
> program, and the pre-launch, post-launch, pre-stop, and post-stop hook executables with their
> arguments and environment.
>
> Because restored services default to `LocalSystem` unless the file names a passwordless account (see the callout below), anyone able to **modify** a dump archive controls what runs as `LocalSystem` on every machine restored from it. Restrict **write** access as strictly as read access, and store dump archives in a directory whose ACL grants access only to Administrators and SYSTEM, which is the same protection the installer applies to `%ProgramData%\Servy`:
>
> ```powershell
> icacls "C:\Staging" /inheritance:r /grant:r "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F"
> ```

> [!IMPORTANT]
> **CREDENTIAL RESET TO LOCALSYSTEM ON RESTORE**
>
> For security reasons, Servy does not export Windows Service Account passwords, nor the user name of an account that needs one. Restoring configurations via `Servy-Restore.ps1`, `servy-cli`, or Servy Manager resets those service logon identities to `LocalSystem`. This applies to a service that does not exist on the target yet. When a service of the same name already exists there, a stored account that has a password is kept together with its password, and a stored passwordless account that the archive does not name is reset to `LocalSystem` (see [Export & Import Services](./Export-Import-Services)).
>
> Passwordless accounts (LocalService, NetworkService, `NT SERVICE\<name>`, `IIS APPPOOL\<pool>` or a gMSA (`DOMAIN\name$`)) are exported and restored as they are, so a service that ran under one keeps it. A local user account with a blank password is exported too, and restored only when the target machine has `LimitBlankPasswordUse` set to `0` and the account still logs on there with a blank password. Setting `LimitBlankPasswordUse` to `0` is not recommended; see [Local Accounts with a Blank Password](./Security#7-local-accounts-with-a-blank-password-limitblankpassworduse).
>
> **Post-Restore Action Required:**
>
> If any restored service ran under a custom account with a password
> (`.\svc_account` or `DOMAIN\svc_account`) and did not already exist on the target, you must manually re-enter the logon
> **username and password** via [Servy Manager](./Servy-Manager), [`servy-cli`](./Servy-CLI)
> or the [PowerShell module](./Servy-PowerShell-Module). Reinstalling the service this way re-applies the hardening
> automatically (v10.2+): the account gets write access to the log folder of the service (`logs\services\<ServiceName>\`) and access to the `Servy` service's named pipe,
> and the binaries and configuration files are hardened (see [Security](./Security)). On Servy 10.1 and earlier, also re-run
> `Set-ServyExePermissions.ps1` for the account (see [Servy 10.1 and Earlier](./Security#servy-101-and-earlier)).

### What does not survive a dump/restore cycle?

Not every field in a service definition is carried through an export. Plan for these
before relying on a restored clone being identical to its template:

| Field | Behavior on import | Operational impact |
| --- | --- | --- |
| `UserAccount` | Exported and kept for a passwordless account; a local account with a blank password is exported and kept only when the target allows it (`LimitBlankPasswordUse` = `0`); otherwise not exported and reset to `LocalSystem`, unless the service already exists on the target with a stored account that has a password, which is kept | Re-enter for every service using an account with a password |
| `Password` | Not exported; reset to empty, unless the service already exists on the target with a stored password, which is kept | Re-enter alongside `UserAccount` |
| `RunAsLocalSystem` | Not exported; `false` for a kept passwordless account or a kept stored account, otherwise forced to the `LocalSystem` baseline | This is the field that causes the reset above |
| `Pid` | Silently ignored | Runtime state; expected |
| `PreviousStopTimeout` | Silently ignored | Recovery tuning is not carried over |
| `ActiveStdoutPath` | Silently ignored | The resolved log destination is re-derived on the clone |
| `ActiveStderrPath` | Silently ignored | As above |
| `RestartAttempts` | Silently ignored | The restart attempts counter starts empty on the clone; recovery counts from zero |
| `RestartAttemptsUpdatedAtTicks` | Silently ignored | As above (the time the counter was last written) |

An informational notice is written to the log on import, saying whether a passwordless account
named by the file was kept or the file carries the `LocalSystem` identity. When an import over an existing service keeps
a stored account that has a password, a second notice names that account. The six
silently-ignored fields produce no warning at all, so check them explicitly if your
template depends on them.

See [Export & Import Services](./Export-Import-Services) for the complete field reference.

## Virtual Machine Cloning & Migration (VMware / Hyper-V)

When managing virtualized infrastructure (VMware vSphere, Hyper-V, Azure VMs, AWS EC2), understanding how Servy handles cryptographic machine identity is essential for template-based provisioning and image cloning.

### 1. Will cloning VMs or deploying from templates break entropy and encryption?

**It depends on whether the clone is generalized.**

Servy binds its master AES key to two machine-specific inputs: the Windows DPAPI
LocalMachine master key, and registry entropy read from
`HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Cryptography\MachineGuid`.

* **Sysprep / guest customization (`sysprep /generalize`, VMware Guest OS
  Customization, Azure and AWS image deployment): YES, decryption breaks.**
  Generalization regenerates both the machine SID and `MachineGuid`, and resets
  the DPAPI machine keys. The cloned instance cannot decrypt `Password`,
  `Parameters`, `EnvironmentVariables` or any other protected field in
  `%ProgramData%\Servy\db\Servy.db`. Follow the workflow below.

* **A raw clone with no generalization (VMware "Clone" without customization, a
  Hyper-V export/import, a restored disk image): NO, decryption continues to
  work.** Both the registry hive and the DPAPI machine keys are files on the
  copied disk, so they are identical to the source and the existing vault stays
  readable. No purge or re-import is required.

* **The source machine / template master** is unaffected in either case.

> [!WARNING]
> A raw clone keeps the source machine's keys, which means every clone shares
> them. If that is not acceptable in your environment, generalize the image and
> follow the workflow below so each instance derives its own key.

### 2. Will changing Virtual CPU or RAM configurations break encryption?

**NO.**

Servy does **not** bind its keying material to hardware metrics such as CPU ID, RAM capacity, BIOS UUIDs, or motherboard serial numbers. It binds exclusively to the Windows DPAPI master key and the OS-stored registry value (`MachineGuid`). Modifying vCPU or RAM allocations in VMware has zero impact on cryptographic decryption.

### 3. Will changing Virtual NIC MAC addresses break encryption?

**NO.**

Servy does not inspect or bind keying material to network adapters, IP addresses, or MAC addresses. Swapping virtual NICs, reconfiguring networks, or upgrading VMware Tools will not invalidate existing decryption keys.

### 4. How does key storage differ from dynamic entropy?

* **Key Storage:** Encrypted key material (`aes_key.dat`) is stored on disk in `%ProgramData%\Servy\security\`.
* **Dynamic Entropy:** Additional runtime entropy is derived directly from the operating system registry (`MachineGuid`).

If `HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Cryptography\MachineGuid` is missing, unreadable, or restricted by registry permissions during initial key generation, Servy falls back to using the host's `Environment.MachineName` as its dynamic entropy source and logs a critical security degradation event. A hostname is predictable and not unique per OS installation; two clones sharing a hostname would derive identical entropy. Furthermore, if a system running under this fallback state is subsequently renamed, the entropy calculation changes and breaks decryption for all protected fields.

> [!WARNING]
> **DYNAMIC ENTROPY DEPENDENCY & REGISTRY SENSITIVITY**
>
> Servy binds its DPAPI master key (`%ProgramData%\Servy\security\aes_key.dat`) to the system's `MachineGuid`. If `MachineGuid` is modified, deleted, corrupted, or blocked by registry permissions on an active installation, Servy will fail to unprotect its keying material; causing Servy Manager, `servy-cli`, and the background service to immediately fail decryption and halt operations.
> If you encounter a decryption failure on an existing installation:
> * Restore the original `MachineGuid` string in `HKLM\SOFTWARE\Microsoft\Cryptography`.
> * Fix registry Access Control Lists (ACLs) if permission restrictions prevent Servy from reading `MachineGuid`.
> * Revert the hostname if running under the fallback state.
> * Otherwise, if a valid pre-existing dump archive is available, purge the stale vault (`%ProgramData%\Servy\db` and `%ProgramData%\Servy\security`) and restore configurations using `Servy-Restore.ps1`.

> [!NOTE]
> Key material written by Servy 7.8 or earlier carries no entropy. Servy reads it
> through a compatibility path, logs a `SECURITY DEGRADATION WARNING`, and
> transparently re-saves it in the entropy-protected format on first successful
> read. Seeing that warning once per file during an upgrade is expected.

When machine identity is altered (such as on generalized clones, Windows reinstalls, or OS migrations):

* **Windows DPAPI host keys change:** the OS resets its local cryptographic master keys.
* **Registry `MachineGuid` changes:** the OS customization process generates a new unique identifier for the installation.

Both alterations invalidate the decryption capability of the DPAPI master key (`%ProgramData%\Servy\security\aes_key.dat`) copied over from the original machine.

## Recommended VMware / Golden Image Deployment Workflow

To avoid DPAPI decryption failures across cloned virtual machines, do **not** attempt to copy `%ProgramData%\Servy\security\aes_key.dat` between OS instances. Instead, leverage `Servy-Dump.ps1` and `Servy-Restore.ps1` within your automated post-clone customization pipeline:

```text
[ Golden Image / Template ]
         │
         ├── 1. Install Servy (%ProgramFiles%\Servy)
         ├── 2. Run Servy-Dump.ps1 (if pre-configured services exist)
         │      └─> .\Servy-Dump.ps1 -DestinationArchivePath "C:\Sysprep\Servy_Base_Dump.zip" -Overwrite
         │
         ▼ (VMware Clone / Sysprep Deployment)
[ New Cloned VM Instance ]
         │
         ├── 3. Execute Sysprep / Guest Customization (New IP, Hostname, MachineGuid)
         ├── 4. Purge the stale vault: delete %ProgramData%\Servy\db and %ProgramData%\Servy\security
         ├── 5. Run Servy-Restore.ps1 -DumpArchivePath "C:\Sysprep\Servy_Base_Dump.zip" -Install
         ├── 6. Re-enter Service Account Passwords (accounts with a password only)
                └─> Servy re-applies the hardening automatically (v10.2+)
         └── 7. Remove Staged Dump Archive (C:\Sysprep\Servy_Base_Dump.zip)
```

### Automation Steps

1. **Prepare Golden Template:** Install Servy on the master image.
2. **Export Base Configurations:** If your template includes standard base service definitions, run:
    ```powershell
    .\Servy-Dump.ps1 -DestinationArchivePath "C:\Sysprep\Servy_Base_Dump.zip" -Overwrite
    ```
    Use the `-Uninstall` switch to remove every successfully exported service from both the Windows Service Control Manager (SCM) and the Servy database:
    ```powershell
    .\Servy-Dump.ps1 -DestinationArchivePath "C:\Sysprep\Servy_Base_Dump.zip" -Overwrite -Uninstall
    ```
3. **Deploy Clone:** Clone the VM in VMware and execute standard Guest OS Customization / Sysprep.
4. **Purge the Stale Vault:** On the cloned VM, delete the database and key material inherited from the template. Servy recreates both folders, with their hardened ACLs, on the next CLI operation.
    ```powershell
    Remove-Item -LiteralPath "$env:ProgramData\Servy\db" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath "$env:ProgramData\Servy\security" -Recurse -Force -ErrorAction SilentlyContinue
    ```
    Only the `db\` and `security\` folders need to be removed from the vault `%ProgramData%\Servy`. Deleting all of `%ProgramData%\Servy` also discards `logs\`, which is unnecessary and costs you the service logs from the template.
5. **Restore Configurations:** On first boot of the newly cloned VM, run:
    ```powershell
    .\Servy-Restore.ps1 -DumpArchivePath "C:\Sysprep\Servy_Base_Dump.zip" -Install
    ```
    Servy will automatically initialize a brand-new `aes_key.dat` tied to the new VM's unique `MachineGuid` and DPAPI scope.
6. **Re-apply Logon Credentials & Binary Hardening:** Re-assign custom service runner credentials (e.g., Servy Manager, `servy-cli`, or Servy PowerShell module). Since v10.2, reinstalling the service re-applies the hardening automatically: the account gets write access to the log folder of the service (`logs\services\<ServiceName>\`) and access to the `Servy` service's named pipe, and the binary and configuration file permissions are enforced. On Servy 10.1 and earlier, run the hardening script afterwards (see [Servy 10.1 and Earlier](./Security#servy-101-and-earlier)):
    ```powershell
    .\Set-ServyExePermissions.ps1 -TargetAccount "DOMAIN\svc-runner"
    ```
7. **Remove Staged Dump Archive:** The archive is plaintext (see the security warning above) and, staged inside the golden image, it is replicated to every VM deployed from that template. Delete it as the last step of guest customization:
    ```powershell
    Remove-Item -LiteralPath "C:\Sysprep\Servy_Base_Dump.zip" -Force -ErrorAction SilentlyContinue
    ```

> [!CAUTION]
> Deleting the staged dump archive on the template is not enough. Because each clone receives its own copy from the image, the removal must run on every deployed VM after the restore completes.

## Automatic Database Backup Before Schema Migrations

Starting with v11.2, when a new Servy version opens an existing `Servy.db` that needs a schema migration, it first writes a backup copy of the database. The backup is taken before any migration runs, so it holds the database exactly as the previous Servy version left it. It is the database to go back to if you need to downgrade Servy: an older Servy version refuses to open a database that a newer version has migrated (see [Database Created by a Newer Version of Servy](./Troubleshooting#database-created-by-a-newer-version-of-servy)).

* **When:** only for an existing database file that needs a migration, that is, a database at an older schema version or an unversioned database from an early release. No backup is written for a new database, for a database that is already at the current schema version, or for an in-memory database.
* **Where and name:** in the same folder as the database, so it has the same permissions, named `<database file>.v<schema version>_<yyyyMMddHHmmss>.bak`, with the time in UTC. For the default database this is, for example, `%ProgramData%\Servy\db\Servy.db.v12_20261214213000.bak`. An unversioned database is backed up as `v0`.
* **One file:** the backup is made with SQLite's online backup API, so it includes the changes still in the live database's `-wal` file. It uses SQLite's rollback journal mode instead of WAL, so it is one self-contained file with no `-wal` or `-shm` file next to it.
* **On failure:** if the backup cannot be written, Servy logs the error, deletes the incomplete backup file, and stops before any migration runs. The database is left as it was found.
* **Retention:** Servy never deletes these backups. Remove old ones yourself once you no longer need them.

The backup is a copy of the database only. The sensitive fields in it are encrypted with the key in `%ProgramData%\Servy\security\`, so it can be restored only on the machine that wrote it, with that key in place. To move services to another machine, use [Servy-Dump.ps1 and Servy-Restore.ps1](#backup--restore-utility-scripts).

### Restoring the Database from a Backup

1. Stop every Servy-managed service, then stop the `Servy` host service, and close the Servy Desktop App and Servy Manager, so that no process has `Servy.db` open.
2. Open `%ProgramData%\Servy\db\` from an elevated PowerShell or Command Prompt window.
3. Move the current `Servy.db` to another folder, in case you need it again.
4. Delete `Servy.db-wal` and `Servy.db-shm` if they are present. They belong to the database you just moved, and SQLite would apply them to the restored file.
5. Copy the backup (for example `Servy.db.v12_20261214213000.bak`) to `Servy.db`.
6. If you are going back to an older Servy version, install it now.
7. Start the `Servy` host service and your services again, or open the Servy Desktop App or Servy Manager.

Any change made after the backup was taken, such as a service installed or edited with the newer version, is not in the restored database.

## See Also

* [Export & Import Services](./Export-Import-Services) - configuration file format and field reference
* [Security](./Security) - the vault, key material, and executable hardening
* [Servy PowerShell Module](./Servy-PowerShell-Module) - `Export-ServyServiceConfig` and `Import-ServyServiceConfig`
* [Troubleshooting](./Troubleshooting) - DPAPI decryption failures after a restore

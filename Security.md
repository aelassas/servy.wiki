## Table of Contents

1. [Security Overview](#security-overview)
   1. [The Double-Lock System](#the-double-lock-system)
1. [How Servy Protects Your Data](#how-servy-protects-your-data)
   1. [Automatic Directory Hardening (ACLs)](#1-automatic-directory-hardening-acls)
   1. [Machine-Unique Encryption (Dynamic Entropy)](#2-machine-unique-encryption-dynamic-entropy)
   1. [Cryptographic Key Derivation (HKDF)](#3-cryptographic-key-derivation-hkdf)
   1. [Authenticated Encryption (v6.5+)](#4-authenticated-encryption-v65)
   1. [In-Memory Defense (Memory Zeroing)](#5-in-memory-defense-memory-zeroing)
   1. [Sensitive Command-Line Arguments & Service Account Credentials](#6-sensitive-command-line-arguments--service-account-credentials)
1. [Infiltration Guard: Local Import Enforcement](#infiltration-guard-local-import-enforcement)
   1. [Mitigation: Defense-in-Depth Pipeline](#mitigation-defense-in-depth-pipeline)
1. [Supply Chain and Trust](#supply-chain-and-trust)
1. [The Servy Trust Boundary](#the-servy-trust-boundary)
   1. [Architectural Design & Runtime Permissions](#architectural-design--runtime-permissions)
   1. [Executable Permission Hardening](#executable-permission-hardening)
      1. [What Is Hardened](#what-is-hardened)
      1. [Servy 10.1 and Earlier](#servy-101-and-earlier)
   1. [What This Means for Your Deployment](#what-this-means-for-your-deployment)
   1. [Automatic Permissions Table (v7.9+)](#automatic-permissions-table-v79)
1. [File Locations and Recovery](#file-locations-and-recovery)
1. [Critical Warning: Machine Migration](#critical-warning-machine-migration)
1. [Best Practices](#best-practices)
1. [Troubleshooting](#troubleshooting)

## Security Overview

Servy acts as a secure vault for your Windows service configurations. Servy encrypts sensitive data, including passwords, environment variables, and all execution arguments (`Parameters`, `Password`, `EnvironmentVariables`, `FailureProgramParameters`, `PreLaunchParameters`, `PreLaunchEnvironmentVariables`, `PostLaunchParameters`, `PreStopParameters`, and `PostStopParameters`), using industry-standard AES-256 encryption. If the database is compromised, your actual secrets remain unreadable text.

### The Double-Lock System

Starting in version 7.9, Servy uses a two-layer defense strategy to keep your secrets safe:

  * **The Locked Room (ACLs):** Servy automatically restricts who can even view the Servy folders on your hard drive.
  * **The Machine-Unique Key (Dynamic Entropy):** Servy ties your encryption key to the unique machine identity of your specific computer. If the files are moved to another PC, they cannot be decrypted without the machine-specific entropy stored in the originating system's registry.

You can verify that the "Locked Room" is active by checking the Access Control List (ACL) of the data directory. Run the following command in an elevated PowerShell window:

```powershell
(Get-Acl "$env:ProgramData\Servy").Access | Select-Object IdentityReference, IsInherited, AccessControlType, FileSystemRights
```

**What to look for in the output:**

* **IdentityReference:** You should see two principals: `NT AUTHORITY\SYSTEM` and `BUILTIN\Administrators`.
* *Note:* The installer grants no personal user ACE, and removes any grant it finds for the installing account, because it always runs elevated (`PrivilegesRequired=admin`). A third, per-user Full Control ACE appears only when the vault was created or re-hardened by a Servy process running non-elevated and not as `SYSTEM` (`SecurityHelper.ApplySecurityRules`). Since v10.2, custom service accounts do **not** appear here: they get access only to the `db\`, `logs\` and `recovery\` folders and to the files they read (see [What Is Hardened](#what-is-hardened)). On 10.1 and earlier they appear here with `Modify` rights once `Set-ServyExePermissions.ps1` has been run for them.

* **IsInherited:** This must be **False** for all entries. Servy explicitly breaks inheritance from the `%ProgramData%` root to prevent "sideways" access from other applications or standard users.
* **AccessControlType:** This should be **Allow**. There should be **no entries** for broad identity groups such as `Everyone`, `Users`, or `Authenticated Users`, as these are surgically purged during the hardening phase.
* **Executable Hardening Status:** When inspecting individual core binaries under `%ProgramData%\Servy` (such as `Servy.Service.exe`), the executable permission hardening ensures that custom service runner accounts display `ReadAndExecute` rights rather than directory-inherited `Modify` or `FullControl` rights. See this [section](./Security#executable-permission-hardening) for further details.

#### Implementation Context for Auditors
To reconcile this with the source code, auditors can refer to the following logic gates:
* **Inno Setup (`servy.iss`):** The installer executes with `PrivilegesRequired=admin` and explicitly grants permissions only to `BUILTIN\Administrators` and `NT AUTHORITY\SYSTEM`. It intentionally grants no personal user ACE because the elevated installer's user account is already fully covered by the `Administrators` group grant.
* **Runtime (`SecurityHelper.cs`):** The `ApplySecurityRules` method adds an explicit Full Control ACE for the current user **only when the process is running non-elevated and is not the LocalSystem account** (elevated admins and SYSTEM are already covered by the mandatory Administrators/SYSTEM ACEs). Any non-elevated runtime process invoking vault creation triggers this path.

#### Subdirectory Inheritance Note
While the root vault (`%ProgramData%\Servy`) has inheritance explicitly broken, all internal child folders such as `recovery`, `db`, and `security` are created with inheritance enabled relative to the vault root. This ensures the three-principal "Locked Room" security model is maintained consistently throughout the entire data structure without redundant ACL writes.

## How Servy Protects Your Data

Servy has overhauled its security model to be proactive rather than reactive.

### 1. Automatic Directory Hardening (ACLs)

In previous versions, Servy relied on Windows defaults for the `%ProgramData%\Servy` folder. In v7.9+, Servy takes control. Upon installation or startup, the application automatically performs the following actions:

* **Breaks Inheritance:** Servy disconnects the folder from the open permissions of the parent drive.
* **Explicit Purge:** Servy removes access for the `Users`, `Authenticated Users`, and `Everyone` groups.
* **Restricted Entry:** Only broad, unprivileged groups are removed - `Users`, `Authenticated Users` and `Everyone`. `SYSTEM` and `Administrators` are granted Full Control, the installing user is preserved (see the table below), and explicit `Allow` rules you have granted to named accounts are kept. This prevents Local Privilege Escalation: the risk of a standard user tampering with a service to gain Admin rights.

* **Downward Inheritance:** All subfolders and files within `%ProgramData%\Servy` automatically inherit these strict parent ACLs, ensuring new service directories, configurations, and logs remain locked down by default.
* **Custom Permissions Preserved (with caveat):** Explicit `Allow` ACEs you have added for *named identities* are retained. Any **`Allow`** rule targeting the broad groups `Users`, `Authenticated Users`, or `Everyone` is removed on every run. **`Deny`** rules for those broad groups are left in place; only `Deny` rules targeting `Administrators`, `LocalSystem`, or the installing user are removed as an anti-squatting measure.

### 2. Machine-Unique Encryption (Dynamic Entropy)

Servy uses the Windows Data Protection API (DPAPI) with an added security layer. To prevent binary analysis (where someone reads the source code to find a secret), Servy derives its encryption entropy from your computer's unique `MachineGuid`.

* **Why it is safe:** Encryption entropy is derived at runtime from your Windows Registry rather than hardcoded in the application binary.
* **Non-Portable:** Because every computer has a different ID, your `aes_key.dat` file is useless if copied to another machine.

If `HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Cryptography\MachineGuid` is missing, unreadable, or restricted by registry permissions, Servy logs a critical security degradation error and falls back to deriving entropy from the host's `Environment.MachineName`. Under this fallback mode, renaming the host computer alters the entropy calculation and permanently breaks decryption for all protected configuration fields.

> [!CAUTION]
> **DYNAMIC ENTROPY DEPENDENCY & REGISTRY SENSITIVITY**
>
> Servy binds its DPAPI master key (`%ProgramData%\Servy\security\aes_key.dat`) to the system's `MachineGuid`. If `MachineGuid` is modified, deleted, corrupted, or blocked by registry permissions on an active installation, Servy will fail to unprotect its keying material; causing Servy Manager, `servy-cli`, and the background service to immediately fail decryption and halt operations.
>
> If `MachineGuid` is missing or unreadable during initial key generation, Servy falls back to using the machine's hostname (`Environment.MachineName`) as its dynamic entropy source and logs a critical security degradation event. If the host is subsequently renamed while running under this fallback state, DPAPI decryption will also fail.
>
> To recover from a decryption failure without re-importing service configurations:
> * Restore the original `MachineGuid` string in `HKLM\SOFTWARE\Microsoft\Cryptography`.
> * Fix registry Access Control Lists (ACLs) if permission restrictions prevent Servy from reading `MachineGuid`.
> * Revert the hostname if running under the fallback state.
> * Otherwise, if a valid pre-existing dump archive is available, purge the stale vault (`%ProgramData%\Servy\db` and `%ProgramData%\Servy\security`) and restore configurations using `Servy-Restore.ps1` (see [Backup/Restore & VM Cloning](./Backup-Restore-&-VM-Cloning)).

### 3. Cryptographic Key Derivation (HKDF)

To adhere to strict cryptographic best practices, Servy uses **HKDF (RFC 5869)** to derive independent sub-keys from your master key. Distinct `info` context strings (`V2_AES_ENCRYPTION` and `V2_HMAC_AUTHENTICATION`) give the encryption and authentication sub-keys domain separation, ensuring neither can be derived from or substitute for the other.

### 4. Authenticated Encryption (v6.5+)

Servy protects sensitive data using DPAPI-derived keying material combined with machine-specific registry entropy. Authenticated encryption (HMAC-SHA256 + AES-256-CBC) ensures both confidentiality and tamper detection, preventing bit-flipping attacks by refusing to decrypt any modified payload.

### 5. In-Memory Defense (Memory Zeroing)

Security doesn't stop at the hard drive. To protect against advanced memory scraping attacks, Servy securely handles secrets in RAM. The `SecureData` class implements `IDisposable` and utilizes `CryptographicOperations.ZeroMemory()` to wipe every sensitive buffer as soon as it is no longer needed:

* **Transient Data:** Plaintext and ciphertext buffers are zeroed immediately after each encryption/decryption call.
* **Initialization Material:** The master key clone passed during construction is wiped as soon as sub-keys are derived.
* **Key Material:** All active sensitive buffers are securely zeroed upon the object's disposal. This includes the two HKDF-derived V2 sub-keys required for modern AES encryption and HMAC authentication. (Note: The two legacy V1 buffers, used for master key cloning and static IV retention, remain unallocated in shipped production builds as `AllowLegacyV1Decryption` is permanently disabled at compile-time).

Unlike standard array clearing methods, this approach ensures that the memory wipe is never elided by the JIT compiler's release optimizations, significantly reducing the window of opportunity for an attacker to extract keying material from a memory dump.

### 6. Sensitive Command-Line Arguments & Service Account Credentials

While Servy supports CLI flags for configuration convenience (e.g., `--password`, `--envVars`, `--params`), passing sensitive data via command-line arguments is **insecure**. Command-line arguments are visible to any user or process able to enumerate the process list (e.g., `Get-Process`, `pslist`, or Event Tracing for Windows) and are often recorded in shell history files and system audit logs.

#### The Preferred Methods

Starting in **v8.5**, Servy provides two secure alternatives to handle sensitive data:

1. **Environment Variables (Recommended for per-service secrets):** For each sensitive field, Servy supports an associated environment variable. Servy reads these variables transparently at install time, ensuring the secret never touches the process argument string.
2. **Import Configuration (Recommended for complex deployments):** Use the `import` command with an XML or JSON configuration file. This keeps sensitive values entirely out of the command line and allows for structured, version-controlled configuration management.

#### Sensitive Fields Reference

The following parameters are considered sensitive and should be provided via environment variables (v8.5+) or configuration files:

| Parameter | Environment Variable | Description |
| --- | --- | --- |
| `--password` | `SERVY_PASSWORD` | Windows service account password. |
| `--params` | `SERVY_PROCESS_PARAMETERS` | Command-line arguments for the service process. |
| `--envVars` | `SERVY_ENVIRONMENT_VARIABLES` | Environment variables for the service process. |
| `--failureProgramParams` | `SERVY_FAILURE_PROGRAM_PARAMETERS` | Arguments for the failure recovery program. |
| `--preLaunchParams` | `SERVY_PRE_LAUNCH_PARAMETERS` | Arguments for the pre-launch executable. |
| `--preLaunchEnv` | `SERVY_PRE_LAUNCH_ENVIRONMENT_VARIABLES` | Env vars for the pre-launch executable. |
| `--postLaunchParams` | `SERVY_POST_LAUNCH_PARAMETERS` | Arguments for the post-launch executable. |
| `--preStopParams` | `SERVY_PRE_STOP_PARAMETERS` | Arguments for the pre-stop executable. |
| `--postStopParams` | `SERVY_POST_STOP_PARAMETERS` | Arguments for the post-stop executable. |

##### PowerShell Example:

```powershell
# Set the secrets in the process-level environment
$env:SERVY_PASSWORD = 'p@ssw0rd_123!'
$env:SERVY_ENVIRONMENT_VARIABLES = 'API_KEY=secret_key_123;DB_URL=...'

# Install the service (omit sensitive flags)
servy-cli install --name="MySecureService" --path="C:\App\app.exe" --user="DOMAIN\svc_account"

# Clear variables immediately after use
Remove-Item Env:SERVY_PASSWORD
Remove-Item Env:SERVY_ENVIRONMENT_VARIABLES
```

## Infiltration Guard: Local Import Enforcement

Importing service configurations from Universal Naming Convention (UNC) paths or through redirected paths (such as symbolic links or junctions) poses severe security risks. These techniques are designed to bypass system trust boundaries and expose the application execution layer to malicious configuration injection.

To preserve system integrity, the import pipeline explicitly blocks non-local paths. The primary attack vectors mitigated by this enforcement include:

* **Attacker-Controlled Configuration Injection:** UNC targets (e.g., `\\attacker\share\evil.xml`) allow a remote adversary to host a malicious configuration file on an infrastructure node under their direct control. If ingested, an attacker can inject arbitrary executable paths, unauthorized parameters, or unverified environment variables, effectively hijacking the service's runtime behavior.
* **Path Redirection Attacks:** By leveraging filesystem symbolic links, directory junctions, or specialized Win32 reparse points, an attacker can manipulate the path resolution mechanics. This can trick the engine into reading from an entirely different backend target than intended, exposing sensitive files or pulling parameters from unexpected network locations.
* **Privilege Escalation and System Integrity:** Because the engine performs administrative elevation validation checks to operate securely, it possesses high-privilege access to the local machine. If an import task is manipulated into processing files from protected operating system directories (such as the `Windows` or `System32` namespaces), it can facilitate unintended system-level file access or manipulation.
* **Network-Based Mapping Bypasses:** Virtual local paths - including mapped network drives (e.g., `Z:\config.json`) or local DOS device substitutions (`subst`) - frequently mask underlying remote storage volumes. These targets inherently lack the rigid security boundaries of localized storage hardware, introducing network-level interception vectors.

### Mitigation: Defense-in-Depth Pipeline

To counter these vectors, the engine pipes all configuration paths through a strict, sequential validation chain before any file access occurs across the CLI or GUI interfaces:

1. **Explicit UNC Inspection:** Rejects any raw path strings starting with standard network prefixes (`\\`) or parsing as a remote URI.
2. **Drive Interface Queries:** Evaluates the target volume via `DriveInfo` to proactively block network-backed logical drive letters.
3. **Reparse Point Ancestor Walks:** Recursively traces the full directory tree to verify that no parent or sibling paths utilize symbolic links or directory junctions.
4. **File-Level Symlink Evaluation:** Directly inspects filesystem attributes to confirm the target file is a physical, non-symbolic entity.
5. **Reserved Device Blocks:** Prevents spoofing attempts using legacy system device designations (e.g., `CON`, `PRN`, `AUX`).
6. **Protected System Directory Fencing:** Prevents configuration loading out of primary administrative operating system paths.
7. **Win32 Kernel Handle Finalization:** Opens a temporary restricted read handle and resolves the target's final canonical path via `GetFinalPathNameByHandle`, ensuring junctions, subst mappings, and virtual devices cannot conceal a UNC target.

## Supply Chain and Trust

Security requires transparency. You should not have to guess if Servy is safe.

  * **Digitally Signed:** All executables and installers are signed by SignPath. This proves the code has not been altered since it left the build server.
  * **SBOM (Software Bill of Materials):** Servy releases include a full inventory of every component and dependency in the CycloneDX format.
  * **Vulnerability Scanning:** GitHub Dependabot raises an alert whenever a published advisory matches one of the dependencies.
  * **Scanned Releases:** Release binaries are scanned on VirusTotal, and false-positive reports are submitted to Microsoft Security Intelligence and affected AV vendors.

## The Servy Trust Boundary

Servy operates under a **Single Trust Boundary** security model. All services managed by Servy execute and persist runtime data within a shared root vault directory: `%ProgramData%\Servy`.

### Architectural Design & Runtime Permissions

Because `Servy.Service.exe` (and `Servy.Restarter.exe`, which it launches) executes directly under the identity of your configured service account, that account needs write access to three places under `%ProgramData%\Servy`, and read access to the files it loads. Starting from v10.2, Servy grants exactly that when the service is installed (see [Executable Permission Hardening](#executable-permission-hardening)):

* **Database Operations:** Writing service status updates to `db\Servy.db`. SQLite runs in WAL mode, so it also creates and deletes the `Servy.db-wal` and `Servy.db-shm` files next to it.
* **Logging:** Writing, rotating and pruning `logs\Servy.Service.log` and `logs\Servy.Restarter.log`.
* **Recovery:** Saving the restart-attempt state in `recovery\`, which replaces the file through a temporary file on every save.
* **Reading:** The executables (and, in the .NET Framework 4.8 build, the DLLs), their configuration files, and the encryption key `security\aes_key.dat`.

### Executable Permission Hardening

A service account gets the least privilege the service needs: nothing on the vault root, write access only in `db\`, `logs\` and `recovery\`, **Read & Execute** on the binaries and **Read** on the configuration files and the encryption key. Starting from v10.2, Servy applies this hardening itself. It is built into the Desktop App, Servy Manager, `servy-cli` and the PowerShell module, so it works wherever they run, including a portable `servy-cli.exe` copied on its own. No script and no manual step are needed.

> [!NOTE]
> **AUTOMATIC SINCE v10.2**
>
> Servy hardens the vault for an account:
>
> * when it installs a service under an account other than Local System (including `LocalService`, `NetworkService`, virtual accounts and gMSAs), and when it reconfigures an existing service under such an account;
> * again for every account a service runs under, whenever the Desktop App, Servy Manager or `servy-cli` extracts one of its binaries into `%ProgramData%\Servy` (a first run or an update), because a newly written file carries no grant for the service accounts and would be unreadable to them.
>
> Local System, the `BUILTIN\Administrators` group and its members are left untouched: they keep **Full Control**, so there is nothing to restrict. The outcome is written to the Servy log. If the hardening cannot be applied, the service is still installed and the log says why; installing the service again re-applies it.

#### What Is Hardened

| Path under `%ProgramData%\Servy` | Service account's rights |
| :--- | :--- |
| The vault folder itself | **None**. A grant a previous version wrote there is removed. |
| `db\`, `logs\`, `recovery\` | On the folder: **List** and **Create Files**, never **Delete** (it cannot rename or delete the folder). On the files in `db\` and `logs\`: **Read, Write, Delete** (SQLite's side files, log rotation). On the files in `recovery\`: **Read, Write** only, because the restart-attempts counter is rewritten in place and never renamed or deleted. The folders are created if missing. |
| `Servy.Service.exe`, `Servy.Service.CLI.exe`, `Servy.Restarter.exe`, `handle64.exe` / `handle64a.exe` (.NET Framework 4.8 build: the `*.Net48.exe` binaries, `handle64.exe` and every `*.dll`) | **Read & Execute** |
| `appsettings.service.json`, `appsettings.restarter.json` (.NET Framework 4.8 build: the `*.exe.config` files) | **Read** |
| `db\Servy.db` | **Read, Write** (no **Delete**), hardened on its own |
| `security\aes_key.dat` | **Read** |

Each hardened file stops inheriting from the vault, is owned by `BUILTIN\Administrators`, and keeps **Full Control** for `NT AUTHORITY\SYSTEM` and `BUILTIN\Administrators` (well-known SIDs, so it works on any Windows language). Explicit grants to `Everyone`, `Users` and `Authenticated Users` are removed. Explicit entries for other accounts are kept, so hardening one service account never removes another's access. Since v10.2 the access is taken back when the last service using an account goes away: after a service is uninstalled, or reinstalled under another account, Servy removes the former account's explicit entries from the vault root, `db\`, `logs\`, `recovery\` and every hardened file, unless another service in the database still runs under that account (the same account written as `.\user` or `MACHINE\user` counts as one). A failure is logged and does not fail the uninstall. The service account can delete nothing outside `db\` and `logs\`, and neither `Servy.db`, a file in `recovery\`, nor any folder. A file that is a symbolic link or a junction, or that has more than one hard link, is left untouched and reported as a failure. A binary that is not present yet (for example `Servy.Service.CLI.exe` when only the Desktop App has been used) is hardened once it is extracted.

Since v10.2, `Servy.Restarter.exe` is extracted by the Desktop App, Servy Manager and `servy-cli` rather than by the service, so the service account needs no **Delete** right on it.

**Behavior Once Hardened:**
The hardening breaks ACL inheritance on Servy's core binaries and restricts explicit execution rights, so a custom service account added later does **not** inherit rights on the hardened binaries from the `%ProgramData%\Servy` parent directory. Servy hardens each account when a service is installed under it; an account that is only granted permissions on the vault root by hand would be denied execution rights on `Servy.Service.exe` by the Windows Service Control Manager (SCM) (`ERROR_ACCESS_DENIED`).

The executable permission hardening protects your deployment against:
* **Unprivileged Binary Replacement & Tampering:** Prevents a compromised service process or runner account from overwriting core binaries (`Servy.Service.exe`, `Servy.Restarter.exe`, etc.) to execute arbitrary code under elevated administrative contexts.
* **DLL Hijacking:** Blocks rogue or compromised non-admin identities from planting or replacing shared `.dll` dependencies within the application vault directory.
* **Local Privilege Escalation (LPE):** Ensures that service runner privileges cannot be leveraged to gain unauthorized write access over executable components executed by `SYSTEM` or `Administrators`.
* **Configuration Database Deletion:** `%ProgramData%\Servy\db\Servy.db` is granted **Read, Write** without **Delete**, so a compromised runner account cannot delete or replace the shared configuration database. It can still change its records; see [What This Means for Your Deployment](#what-this-means-for-your-deployment).
* **Encryption Key Replacement:** `%ProgramData%\Servy\security\aes_key.dat` is **Read** only, so a compromised runner account can neither replace nor delete the key every Servy process trusts.

> [!IMPORTANT]
> **Administrative Service Accounts:** Use a dedicated, unprivileged service account. Because Windows evaluates all group SIDs attached to an access token and `Allow` ACEs do not subtract rights, any member of `BUILTIN\Administrators` inherently keeps `FullControl` over the hardened files through group membership, which is why Servy skips the hardening for such an account. Membership through a nested group (for example a domain group added to the local `Administrators` group) cannot always be detected; Servy then applies the hardening and logs that it could not rule it out.

> [!NOTE]
> Starting from v9.7, Servy automatically captures and preserves existing explicit Access Control Lists (ACLs) across atomic file updates for `*.exe` and `*.dll` files located in `%ProgramData%\Servy`. Once configured, your **Read & Execute** permission boundaries will persist automatically across application updates and embedded resource re-extractions.

#### Servy 10.1 and Earlier

Servy 10.1 and earlier do not harden the vault automatically. Run `Set-ServyExePermissions.ps1` from an **Elevated (Administrator)** PowerShell session for every custom account (or a group containing it) that runs a Servy service. Without it, the account has no access to the vault, or, if the vault was granted **Modify** by hand, it keeps inherited `Modify` rights on the core binaries and can replace or tamper with code executed by `SYSTEM` and `Administrators`.

* **Servy v9.7 to 10.1:** the script is located in `%ProgramFiles%\Servy` after installation, and in the root of the portable package. That copy does not grant the vault access: with it, first grant the account **Modify** on `%ProgramData%\Servy` (inherited by subfolders and files), or use the version linked below.
* **Latest script for these versions** (it keeps the **Delete** right on `Servy.Restarter.exe` that these versions need, because their service extracts the restarter itself):
  * [Modern Build (.NET 10.0+)](https://raw.githubusercontent.com/aelassas/servy/e11bd64c772da66c7c83b18c9c32576fd259594c/setup/Set-ServyExePermissions.ps1)
  * [.NET Framework 4.8 Build](https://raw.githubusercontent.com/aelassas/servy/3e91477330644e3c8edacf29ea0bd75927d3c3a7/setup/Set-ServyExePermissions.ps1)

```powershell
# LocalService account
.\Set-ServyExePermissions.ps1 -TargetAccount "LocalService"

# Local account / relative notation
.\Set-ServyExePermissions.ps1 -TargetAccount ".\user_svc"

# Active Directory domain user or group
.\Set-ServyExePermissions.ps1 -TargetAccount "MYDOMAIN\svc-servy"

# Group Managed Service Account (gMSA)
.\Set-ServyExePermissions.ps1 -TargetAccount "CORP\app-gmsa$"
```

The script applies the same hardening as the table above, except for `aes_key.dat`, which it does not cover. Re-running it for another account preserves the permissions of the accounts it hardened before. If `Servy.db` is recreated (for example after purging `db\` on a cloned VM), re-run it.

> [!TIP]
> **Managing Multiple Service Accounts:** On these versions, if you manage dozens of custom runner accounts on a single server, consider creating a dedicated local or domain security group (e.g., `Servy-ServiceRunners`), running `Set-ServyExePermissions.ps1 -TargetAccount "Servy-ServiceRunners"` once, and adding each new service account to that group.

> [!IMPORTANT]
> Prior to v9.7, ACLs for `*.exe` and `*.dll` files inside `%ProgramData%\Servy` are **not preserved** across atomic updates. Upgrading or re-extracting binaries on older versions will cause new files to inherit default directory permissions (`Modify`), requiring `Set-ServyExePermissions.ps1` to be re-run after each update to restore **Read & Execute** hardening.

### What This Means for Your Deployment

* **Shared Trust Tier:** All service accounts share the configuration database, the logs folder and the recovery folder. A custom service account can read and change the shared SQLite configuration database and read or delete the logs of other services and read or overwrite their recovery state.
* **Cross-Service Influence:** A compromised service account could alter shared database records, or tamper with the logs and recovery state of co-located services. The executable permission hardening protects the binaries, DLLs, configuration files and encryption key against tampering and prevents deletion of `Servy.db`, but it does not isolate runtime database access, logs or recovery state between co-located services.
* **Intended Use Environment:** Servy is engineered for dedicated application servers, CI/CD runner environments, and workstations where all configured service accounts belong to a single, mutually trusted administrative tier.
* **Zero Trust Isolation:** If your security architecture requires strict multi-tenant isolation (where Service A must be cryptographically and permission-isolated from Service B), services should be deployed across distinct Virtual Machines, isolated OS installations, or Windows Containers.

### Automatic Permissions Table (v7.9+)

| Identity | Access Level | Managed By | Description |
| :--- | :--- | :--- | :--- |
| **SYSTEM** | Full Control | Servy (Automatic) | Required for local system service host management. |
| **Administrators** | Full Control | Servy (Automatic) | Required for administrative configuration. |
| **Installing User** | Full Control | Servy (Automatic) | Preserved for operational continuity when installed non-elevated. |
| **Custom Service Accounts** | None on the vault root; scoped access below it (see [What Is Hardened](#what-is-hardened)) | Servy (Automatic, v10.2+) | Granted by Servy when a service is installed under a non-SYSTEM identity. On 10.1 and earlier, **Modify** on the vault, granted by `Set-ServyExePermissions.ps1` run by hand. |
| **Standard Users** | None | Servy (Automatic) | Explicitly purged on startup to prevent standard user tampering. |

> [!NOTE]
> In Servy's ACL hardening context, **Standard Users** refers to broad identity groups including `Everyone`, `Users`, or `Authenticated Users`.

> [!NOTE]
> The installing user ACE is added by `SecurityHelper.ApplySecurityRules` only when the current process identity is **neither SYSTEM nor an Administrator**. An elevated (admin) install adds no ACE of its own: that account is already covered by the `BUILTIN\Administrators` grant.

> [!IMPORTANT]
> If you configure a service to run under a custom local or domain Service Account (or gMSA), that account needs write access to the database, logs and recovery folders and read access to the binaries, configuration files and encryption key. Starting from v10.2 Servy grants exactly that automatically when it installs the service; on 10.1 and earlier, run `Set-ServyExePermissions.ps1` for the account, which grants `Modify` on `%ProgramData%\Servy`. Without that access, the service runner will fail to initialize database write locks or logs. See [Executable Permission Hardening](./Security#executable-permission-hardening) section for details.

## File Locations and Recovery

Your master encryption keys are stored here:

  * **Database:** `%ProgramData%\Servy\db\Servy.db`
  * **Key:** `%ProgramData%\Servy\security\aes_key.dat`
  * **IV:** `%ProgramData%\Servy\security\aes_iv.dat`

The `aes_iv.dat` file holds the static IV used by the legacy v1 cipher format (Servy < 6.5). Servy 6.5+ uses a per-message random IV embedded in the ciphertext, so the static IV is no longer used to encrypt or decrypt anything in current builds - v1 decryption is permanently disabled (`AllowLegacyV1Decryption = false`) to mitigate downgrade attacks. While disabled, the file is **not** read on service start and is **not** loaded into memory; the entire load path is compiled out via the `AllowLegacyV1Decryption` constant, so the runtime no longer creates `aes_iv.dat` on fresh installs; the file is only present on machines that were first set up by an older (pre-gating) build, where it should be retained - **do not delete it.** To migrate records written by a pre-6.5 build, export them with a v1-compatible Servy version and import the resulting file into the current version; they will be re-encrypted as v2.

## Critical Warning: Machine Migration

Because the encryption is tied to your specific Windows installation, you cannot copy the `.dat` files to a new server.

To move Servy to a new PC, use [Servy-Dump.ps1 and Servy-Restore.ps1](https://github.com/aelassas/servy/wiki/Backup-Restore-&-VM-Cloning) to export and import your service configurations. If you attempt to copy the `.dat` files to a new machine, Servy will fail to decrypt any of the sensitive fields.

## Best Practices

  * **Backup the Whole Servy Data Folder:** Before doing a Windows Reset or Refresh, back up the entire `%ProgramData%\Servy\` tree. The keys (`security\*.dat`) and the encrypted configuration database (`db\Servy.db`) must be restored together - keys alone cannot decrypt anything, and the database alone cannot be decrypted without the matching keys.
  * **Use Managed Accounts:** When possible, run services under Group Managed Service Accounts (gMSA) for the best balance of security and ease of use.
  * **Audit Access:** Periodically check the Security tab of the `%ProgramData%\Servy` folder to ensure no unauthorized users have been added manually.

## Troubleshooting

  * **Access Denied on Startup:** This usually means the account running the service does not have permissions to the `%ProgramData%\Servy` folder. Refer to the Permissions Table above.
  * **Decryption Error:** This happens if the `.dat` files were moved from another computer or if the Windows `MachineGuid` was altered. You will need to re-enter every encrypted field - `Password`, `Parameters`, `EnvironmentVariables`, `PreLaunchEnvironmentVariables`, and the corresponding hook `Parameters` (`PreLaunchParameters`, `PostLaunchParameters`, `PreStopParameters`, `PostStopParameters`, `FailureProgramParameters`) - because all of them are stored under the same machine-bound AES key. If you have an Export from the original machine, import it now (per *Critical Warning: Machine Migration*) instead of reconfiguring each service by hand.

Servy v7.9+ automates the routine parts of Windows security - Access Control Lists (ACLs) and machine-bound key derivation - so a locked-down setup is the default rather than a manual checklist.

Questions? Check the full [Troubleshooting Guide](./Troubleshooting) or open a [GitHub Issue](https://github.com/aelassas/servy/issues) to get help from the community and developers.

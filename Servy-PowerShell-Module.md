## Table of Contents

1. [Introduction](#introduction)
   1. [Compatibility & Runtime Requirements](#compatibility--runtime-requirements)
1. [Installation](#installation)
1. [Usage Examples](#usage-examples)
   1. [Why use parameter splatting?](#why-use-parameter-splatting)
   1. [Install a New Service](#install-a-new-service)
   1. [Show Service Configuration](#show-service-configuration)
   1. [Export Service Configuration](#export-service-configuration)
   1. [Import Service Configuration](#import-service-configuration)
   1. [Start, Stop, Restart, and Check Status](#start-stop-restart-and-check-status)
   1. [Uninstall a Service](#uninstall-a-service)
1. [Cmdlets Reference](#cmdlets-reference)
   1. [Install-ServyService Parameter Reference](#install-servyservice-parameter-reference)
1. [Troubleshooting](#troubleshooting)
1. [See Also](#see-also)
1. [References](#references)

> [!IMPORTANT]
> **Console UI Compatibility**
> If your app tries to visually update the command prompt (like clearing the screen or moving the cursor), it will crash when running as a background service since services don't have visible windows. To fix this without changing your code, enable the `-EnableConsoleUI` option in the service configuration while installing your service.

## Introduction

The Servy PowerShell Module provides a lightweight, scriptable interface for managing background services. It is designed to be highly portable, allowing sysadmins to automate deployments across diverse Windows environments.

### Compatibility & Runtime Requirements

The PowerShell module (`Servy.psm1`) is authored to be compatible with **PowerShell 2.0 and later**. However, its ability to run on older operating systems depends on which version of the Servy CLI is present:

* **For Windows 10 / 11 / Server 2016+**: Use the **Modern CLI (.NET 10.0+)**. This version offers the best performance and utilizes the latest Windows security features.
* **For Windows 7 SP1 / 8 / Server 2008 R2**: Use the **Legacy CLI (.NET Framework 4.8)**. When paired with this build, the PowerShell module is fully functional on older distributions.

> [!NOTE]
> The Task Scheduler hooks shipped under `taskschd/`
> (`ServyFailureEmail.ps1`, `ServyFailureNotification.ps1`, `Get-ServyLastErrors.ps1`,
> `Servy-Watermark.psm1`) have stricter requirements:
> - `Get-WinEvent`-based scripts need **PowerShell 5.1+** (Windows 7 SP1 / Server 2008 R2 SP1+).
> - Toast notifications need **PowerShell 5.1+** (Windows 10 1607+).
> Only `Servy.psm1` itself is fully PS 2.0 compatible.

## Installation

Import the module in your PowerShell session:

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force
```

Display the version:

```powershell
Get-ServyVersion
```

Display help:

```powershell
# View general module help and available commands
Get-ServyHelp

# Get help for other supported commands
Get-ServyHelp -Command "install"
Get-ServyHelp -Command "start"
Get-ServyHelp -Command "stop"
```

## Usage Examples

**Pro Tip:** In PowerShell, switch parameters (like `-Quiet`, `-Install`, or `-EnableHealth`) are toggle flags.
When calling a command **inline**, do not pass values like `$true` or `$false`; including the flag enables it, and omitting it leaves it disabled. When using **parameter splatting**, it is correct and idiomatic to set switch parameters to `$true` in the splat hashtable.

### Why use parameter splatting?

Parameter splatting makes PowerShell commands easier to read, maintain, and extend.

Instead of long command lines with many parameters, options are grouped into a single hashtable that clearly shows intent and defaults. This is especially useful for Servy commands, which support many optional parameters and advanced scenarios such as hooks, logging, and recovery configuration.

Splatting also:

* Avoids line continuation backticks
* Makes it easier to add or remove parameters
* Keeps examples readable as the API evolves

### Install a New Service

```powershell
# CORRECT: Switch flags are included by presence or set to $true in the splat hashtable
$installParams = @{
    Name              = "WexflowServer"
    Description       = "Wexflow Workflow Engine"
    Path              = "C:\Program Files\dotnet\dotnet.exe"
    StartupDir        = "C:\Program Files\Wexflow Server\Wexflow.Server"
    Params            = "Wexflow.Server.dll"
    StartupType       = "Automatic"
    EnableHealth      = $true
    RecoveryAction    = "RestartService"
    HeartbeatInterval = 30
    MaxFailedChecks   = 3
}

Install-ServyService @installParams

# INCORRECT: Do not do this with inline switches
# Install-ServyService -Quiet $true -EnableHealth $true

# CORRECT: Use inline switches without values, or use splatting
# Inline: Install-ServyService -Quiet -EnableHealth
# Splatting:
# $params = @{ Quiet = $true; EnableHealth = $true }
# Install-ServyService @params

```

### Show Service Configuration

`Show-ServyService` prints every stored setting of one service in a readable, category-grouped
form - the name first, then the live status and process id, then the rest. `Show-ServyServices`
lists all services instead, one line each, and takes an optional `-Search` keyword matched
against the service name or description.

Both require an elevated session, and neither ever prints the stored password.

> [!NOTE]
> **Encrypted fields are masked by default.** `Show-ServyService` prints the parameter,
> environment-variable and heartbeat URL fields as `********`, and without `-Decrypt` it does not decrypt them at all.
> Pass `-Decrypt` to read the values. The stored password stays masked either way.
> `Show-ServyServices` renders no encrypted column, so it has nothing to mask.

```powershell
# One service, full configuration - encrypted fields masked
Show-ServyService -Name "WexflowServer"

# Same, with the parameters, environment variables and heartbeat URL in clear text
Show-ServyService -Name "WexflowServer" -Decrypt

# Every service in the Servy database
Show-ServyServices

# Only the services whose name or description matches a keyword
Show-ServyServices -Search "wexflow"
```

```text
PS> Show-ServyServices
NAME          DISPLAY NAME      DESCRIPTION               STARTUP TYPE           STATUS   PID
------------  ----------------  ------------------------  ---------------------  -------  ----
backup-agent  Backup Agent      Nightly backup job        Manual                 Stopped  -
nginx         Nginx Web Server  Reverse proxy             Automatic              Running  4188
telegraf      Telegraf Agent    Metrics collection agent  AutomaticDelayedStart  Running  7312

3 service(s).
```

> [!NOTE]
> These two cmdlets are for reading configuration at a console. To consume a service
> configuration from a script, use `Export-ServyServiceConfig` and parse the XML or JSON,
> which is a stable contract; the `show` layout is not.

### Export Service Configuration

```powershell
$exportXmlParams = @{
    Name           = "WexflowServer"
    ConfigFileType = "xml"
    Path           = "C:\WexflowServer.xml"
}

Export-ServyServiceConfig @exportXmlParams

$exportJsonParams = @{
    Name           = "WexflowServer"
    ConfigFileType = "json"
    Path           = "C:\WexflowServer.json"
}

Export-ServyServiceConfig @exportJsonParams
```

### Import Service Configuration

```powershell
# CORRECT: Switch flags are included by presence or set to $true in the splat hashtable
$importXmlParams = @{
    ConfigFileType = "xml"
    Path           = "C:\WexflowServer.xml"
    Install        = $true
}

Import-ServyServiceConfig @importXmlParams

$importJsonParams = @{
    ConfigFileType = "json"
    Path           = "C:\WexflowServer.json"
}

Import-ServyServiceConfig @importJsonParams
```

### Start, Stop, Restart, and Check Status

Servy installs a **standard Windows service** that is fully registered with the Service Control Manager (SCM). Once installed, the service can be managed using **any normal Windows service control mechanism** such as `Start-Service`, `sc.exe`, `services.msc`, or third-party tools.

The Servy PowerShell cmdlets shown below are provided as **convenience wrappers** for scripting consistency. They are **not required** to start or stop the service.

```powershell
$serviceParams = @{
    Name  = "WexflowServer"
}

Start-ServyService @serviceParams
Get-ServyServiceStatus @serviceParams
Stop-ServyService @serviceParams
Restart-ServyService @serviceParams
```

#### Using standard Windows service commands

The same service can be controlled using built-in PowerShell and Windows tools:

```powershell
Start-Service -Name WexflowServer
Get-Service   -Name WexflowServer
Stop-Service  -Name WexflowServer
```

Or from an **elevated** Command Prompt:

```cmd
sc.exe start WexflowServer
sc.exe stop  WexflowServer
```

**Note:** When using PowerShell, invoke `sc.exe` explicitly (for example, `sc.exe start ServiceName`) from an **elevated PowerShell session**. PowerShell defines `sc` as an alias, so omitting the `.exe` may result in unexpected behavior. This is standard PowerShell behavior and not related to Servy.

Once installed, the service behaves like any other native Windows service and does not depend on Servy-specific commands to run.

### Uninstall a Service

```powershell
$uninstallParams = @{
    Name  = "WexflowServer"
}

Uninstall-ServyService @uninstallParams
```

## Cmdlets Reference

| Cmdlet | Parameters | Description |
| --- | --- | --- |
| `Set-ServyConfig` | `-TimeoutSeconds` (int, optional, Default: 600)<br>`-MaxBufferChars` (int, optional, **no longer used** since 9.9; accepted for compatibility) | **Configures module-level execution settings for the Servy CLI.**<br>Sets the execution timeout used by every cmdlet. This is useful for exceptionally long-running operations.<br><br>**Example:**<br>- `Set-ServyConfig -TimeoutSeconds 1200` |
| `Install-ServyService` | `-Name` (string, **required**)<br>`-Path` (string, **required**)<br>*(See [Install-ServyService Parameters](#install-servyservice-parameter-reference) for the complete parameter list)* | **Installs a new Windows service with advanced configuration.**<br><br>Wraps the Servy CLI `install` command to turn any executable into a managed Windows service. It supports complex lifecycle management, logging, and self-healing features.<br><br>**Key Features:**<br>- **Logging:** Redirect output to files with rotation by size or date.<br>- **Health:** Automated recovery actions (e.g., `RestartService`) based on failed heartbeats.<br>- **Lifecycle:** Execute tasks *before* (`PreLaunch`) or *after* (`PostLaunch`) startup.<br><br>**Examples:**<br>- `Install-ServyService -Name "MyApp" -Path "C:\App\app.exe"`<br>- `Install-ServyService -Name "MyApp" -DisplayName "My App" -Path "C:\App\app.exe"`<br>- `Install-ServyService -Name "LogApp" -Path "C:\App\app.exe" -Stdout "C:\App\stdout.log" -EnableSizeRotation -RotationSize 10`<br>- `Install-ServyService -Name "SecureApp" -Path "C:\App\app.exe" -EnvVars "API_KEY=12345;DB_PORT=5432"` |
| `Uninstall-ServyService` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Uninstalls a Windows service by name.**<br>Completely removes the service entry from the Windows Service Control Manager (SCM) and the Servy internal database. A service that is not in Servy's database is removed only if it runs a Servy service executable; any other service is refused and left untouched.<br><br>**Example:**<br>- `Uninstall-ServyService -Name "MyApp" -Quiet` |
| `Start-ServyService` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Starts a Windows service.**<br>Triggers the service start signal. If any `PreLaunch` settings were defined during installation, the pre-launch process will be executed and must succeed before the main service starts (unless `PreLaunchIgnoreFailure` was used).<br><br>**Example:**<br>- `Start-ServyService -Name "MyApp"` |
| `Stop-ServyService` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Stops a Windows service.**<br>Sends a termination signal to the service process. It respects the `StopTimeout` value set during installation, allowing the application to shut down gracefully before forcing termination.<br><br>**Example:**<br>- `Stop-ServyService -Name "MyApp" -Quiet` |
| `Restart-ServyService` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Restarts a Windows service.**<br>Performs a full stop operation followed by a start operation. This is the recommended way to apply configuration changes after an import.<br><br>**Example:**<br>- `Restart-ServyService -Name "MyApp"` |
| `Get-ServyServiceStatus` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Retrieves the current status of the service.**<br>Queries the SCM for the real-time state of the process.<br><br>**Possible Results:** `NotInstalled`, `Stopped`, `StartPending`, `StopPending`, `Running`, `ContinuePending`, `PausePending`, `Paused`, `Unknown`.<br><br>**Example:**<br>- `Get-ServyServiceStatus -Name "MyApp"` |
| `Show-ServyService` | `-Name` (string, **required**)<br>`-Decrypt` (switch, optional)<br>`-Quiet` (switch, optional) | **Shows the full configuration of one service in a human-readable form.**<br>Wraps the Servy CLI `show` command. Prints the service name, its live status and process id first, then every stored setting grouped by category (`Account`, `Logs`, `Timeouts`, `Recovery`, `Failure Program`, `Environment`, `Pre-Launch`, `Post-Launch`, `Pre-Stop`, `Post-Stop`, `Other`). Categories with nothing configured are omitted. The fields Servy encrypts at rest - parameters, environment variables and the heartbeat URL - are masked as `********` unless `-Decrypt` is passed, and without it they are not decrypted at all. The stored password stays masked either way and is never printed. Requires an elevated session.<br><br>**Examples:**<br>- `Show-ServyService -Name "MyApp"`<br>- `Show-ServyService -Name "MyApp" -Decrypt` |
| `Show-ServyServices` | `-Search` (string, optional)<br>`-Quiet` (switch, optional) | **Lists every service stored in the Servy database.**<br>Wraps the Servy CLI `show` command with no service name, printing one line per service with its name, display name, description, startup type, status and process id. Use `-Search` to narrow the list by a keyword matched against the service name or description, the same way the Servy Manager search box does. Requires an elevated session.<br><br>**Examples:**<br>- `Show-ServyServices`<br>- `Show-ServyServices -Search "web"` |
| `Export-ServyServiceConfig` | `-Name` (string, **required**)<br>`-ConfigFileType` (string, **required**: `xml`, `json`)<br>`-Path` (string, **required**)<br>`-Quiet` (switch, optional) | **Exports the service configuration to a file.**<br>Saves all metadata (paths, timeouts, health checks, etc.) to an external file for backup or template creation.<br><br>**Examples:**<br>- `Export-ServyServiceConfig -Name "MyApp" -ConfigFileType "json" -Path "C:\Backups\MyApp.json"`<br>- `Export-ServyServiceConfig -Name "MyApp" -ConfigFileType "xml" -Path "C:\Backups\MyApp.xml"` |
| `Import-ServyServiceConfig` | `-ConfigFileType` (string, **required**: `xml`, `json`)<br>`-Path` (string, **required**)<br>`-Install` (switch, optional)<br>`-SkipPathValidation` (switch, optional)<br>`-Quiet` (switch, optional) | **Imports a configuration from a file.**<br>Loads settings from a previously exported file into the Servy database. Use the `-Install` switch to register the service with Windows immediately after import. Use the `-SkipPathValidation` switch to import a configuration whose executables or startup directories do not exist on this machine yet: the paths are saved as they are and a warning lists them. The service can be installed, but it does not start until the files exist.<br><br>**Examples:**<br>- `Import-ServyServiceConfig -ConfigFileType "json" -Path "C:\Configs\NewApp.json" -Install`<br>- `Import-ServyServiceConfig -ConfigFileType "xml" -Path "C:\Configs\NewApp.xml"`<br>- `Import-ServyServiceConfig -ConfigFileType "xml" -Path "C:\Configs\NewApp.xml" -SkipPathValidation` |
| `Get-ServyHelp` | `-Command` (string, optional)<br>`-Quiet` (switch, optional) | **Displays the Servy CLI help manual.**<br>Provides global usage instructions or detailed parameter explanations for a specific command if requested.<br><br>**Examples:**<br>- `Get-ServyHelp`<br>- `Get-ServyHelp -Command "install"` |
| `Get-ServyVersion` | `-Quiet` (switch, optional) | **Displays the version of the Servy binary.**<br>Outputs the version string of the `servy-cli.exe` file being utilized by the module.<br><br>**Example:**<br>- `Get-ServyVersion -Quiet` |
| `Set-ServyHardenedFileAcl` | `-Path` (string, **required**)<br>`-IsDirectory` (switch, optional) | **Helper for the Dump and Restore scripts, not a general-purpose cmdlet.**<br>It is exported by the module only because `Servy-Dump.ps1` and `Servy-Restore.ps1` call it to lock down their staging files and folders. Makes `BUILTIN\Administrators` the owner, removes inheritance and all existing ACEs, and grants Full Control only to `BUILTIN\Administrators` and `NT AUTHORITY\SYSTEM`. |

### Install-ServyService Parameter Reference

#### Core Configuration

| Parameter | Type | Required | Values / Range / Notes |
| --- | --- | --- | --- |
| `-Name` | string | **Yes** | Service unique identifier name |
| `-Path` | string | **Yes** | Path to the executable process |
| `-DisplayName` | string | No | Display name in Windows Services (`services.msc`) |
| `-Description` | string | No | Descriptive text about the service |
| `-StartupDir` | string | No | Working directory for the service process |
| `-Params` | string | No | Additional parameters passed to the executable |
| `-StartupType` | string | No | Options: `Automatic`, `AutomaticDelayedStart`, `Manual`, `Disabled` |
| `-PreserveServiceState` | switch | No | Preserve the service state across system reboots: `Start-ServyService` and `Restart-ServyService` set the startup type given by `-PreservedStartupType`, and `Stop-ServyService` sets `Manual`, so after a reboot the service runs only if it was running before. A new service is installed with the `Manual` startup type, and `-StartupType` is not used. Starts and stops from `services.msc` or `sc.exe`, crashes and OS shutdowns leave the startup type unchanged, and dependent services are not changed. See [Preserve Service State Across System Reboots](./Servy-Desktop-App#preserve-service-state-across-system-reboots) |
| `-PreservedStartupType` | string | No | Options: `Automatic`, `AutomaticDelayedStart` (default: `Automatic`). The automatic startup type applied when the service is started or restarted through Servy while `-PreserveServiceState` is enabled |
| `-Priority` | string | No | Options: `Idle`, `BelowNormal`, `Normal`, `AboveNormal`, `High`, `RealTime` |
| `-CpuAffinity` | string | No | Logical CPUs allowed (e.g., `'0-3,8'` or `'0xFF00'`) |
| `-User` | string | No | Service account username (`.\username` or `DOMAIN\username`) |
| `-Password` | SecureString | No | Password for the service account |
| `-EnvVars` | string | No | Environment variables (`Name=Value;Name=Value`) |
| `-AllowOverriddenRuntimeVars` | switch | No | Allow the service's environment variables to override protected runtime variables (e.g., `JAVA_HOME`, `JAVA_OPTS`, `CATALINA_OPTS`) |
| `-Deps` | string | No | Windows service dependencies (by service name) |
| `-StartTimeout` | int | No | Timeout to wait for successful start (range: `1`-`86400` seconds) |
| `-StopTimeout` | int | No | Timeout to wait for process exit (range: `1`-`86400` seconds) |
| `-EnableConsoleUI` | switch | No | Enable console UI (disables stdout/stderr redirection) |
| `-Quiet` | switch | No | Suppress spinner and run non-interactively |

#### Logging

| Parameter | Type | Required | Values / Range / Notes |
| --- | --- | --- | --- |
| `-Stdout` | string | Optional | Log file path for capturing stdout |
| `-Stderr` | string | Optional | Log file path for capturing stderr |
| `-EnableRotation` | switch | Optional | *Deprecated*: use `-EnableSizeRotation` |
| `-EnableSizeRotation` | switch | Optional | Enable size-based log rotation |
| `-RotationSize` | int | Optional | Max log file size before rotation (range: `1`-`10240` MB) |
| `-EnableDateRotation` | switch | Optional | Enable date-based log rotation |
| `-DateRotationType` | string | Optional | Options: `Daily`, `Weekly`, `Monthly`, `None` |
| `-MaxRotations` | int | Optional | Rotated logs to keep (range: `0`-`10000`; `0` = unlimited) |
| `-UseLocalTimeForRotation` | switch | Optional | Calculate rotation using local server time instead of UTC |
| `-EnableDebugLogs` | switch | Optional | Enable debug logging to `Servy.Service.log` |

#### Health Monitoring & Self-Healing

| Parameter | Type | Required | Values / Range / Notes |
| --- | --- | --- | --- |
| `-EnableHealth` | switch | Optional | Enable automated health monitoring |
| `-HeartbeatInterval` | int | Optional | Heartbeat interval in seconds (range: `5`-`86400` seconds) |
| `-MaxFailedChecks` | int | Optional | Failed checks before triggering recovery (range: `1`-`100000`) |
| `-RecoveryAction` | string | Optional | Options: `None`, `RestartService`, `RestartProcess`, `RestartComputer` |
| `-RecoveryOnCleanExit` | switch | Optional | Run recovery action even if process exits with code 0 |
| `-MaxRestartAttempts` | int | Optional | Max restart attempts (range: `0`-`100000`; `0` = unlimited) |
| `-HeartbeatUrl` | string | Optional | Out-of-band diagnostic ping URL (e.g., healthchecks.io) |
| `-HeartbeatUrlTimeoutSeconds` | int | Optional | Ping response timeout (range: `2`-`30` seconds) |
| `-EnableHeartbeatUrlFlags` | switch | Optional | Include heartbeat URL flags (`/start`, `/fail`) |
| `-FailureProgramPath` | string | Optional | Path to program/script run upon service failure |
| `-FailureProgramStartupDir` | string | Optional | Working directory for failure program |
| `-FailureProgramParams` | string | Optional | Parameters for failure program |

#### Lifecycle Hooks (Pre/Post Launch & Stop)

| Parameter | Type | Required | Values / Range / Notes |
| --- | --- | --- | --- |
| `-PreLaunchPath` | string | Optional | Executable/script run before service launch |
| `-PreLaunchStartupDir` | string | Optional | Working directory for PreLaunch script |
| `-PreLaunchParams` | string | Optional | Additional parameters for PreLaunch executable |
| `-PreLaunchEnv` | string | Optional | Environment variables for PreLaunch executable |
| `-PreLaunchStdout` | string | Optional | File path for PreLaunch stdout log |
| `-PreLaunchStderr` | string | Optional | File path for PreLaunch stderr log |
| `-PreLaunchTimeout` | int | Optional | PreLaunch timeout (range: `0`-`86400`s; `0` = fire-and-forget) |
| `-PreLaunchRetryAttempts` | int | Optional | Retry attempts for PreLaunch executable (range: `0`-`100000`) |
| `-PreLaunchIgnoreFailure` | switch | Optional | Proceed with service start even if PreLaunch fails |
| `-PostLaunchPath` | string | Optional | Executable/script run after service launch (fire-and-forget) |
| `-PostLaunchStartupDir` | string | Optional | Working directory for PostLaunch script |
| `-PostLaunchParams` | string | Optional | Additional parameters for PostLaunch executable |
| `-PreStopPath` | string | Optional | Executable/script run before service stops |
| `-PreStopStartupDir` | string | Optional | Working directory for PreStop script |
| `-PreStopParams` | string | Optional | Additional parameters for PreStop executable |
| `-PreStopTimeout` | int | Optional | PreStop timeout (range: `0`-`86400`s; `0` = fire-and-forget) |
| `-PreStopLogAsError` | switch | Optional | Treat PreStop failures as errors |
| `-PostStopPath` | string | Optional | Executable/script run after service stops |
| `-PostStopStartupDir` | string | Optional | Working directory for PostStop script |
| `-PostStopParams` | string | Optional | Additional parameters for PostStop executable |

For more details on CPU affinity, see the [FAQ](./FAQ#how-and-why-should-i-use-cpu-affinity-with-servy).

## Troubleshooting
1. Installation Fails When Passing `$true` or `$false`

    A common mistake in PowerShell is attempting to pass a boolean value to a switch parameter (e.g., `-Quiet $true`).
    * The Symptom: The command fails with a "Parameter cannot be found" error or, more commonly, PowerShell interprets `$true` as the next positional argument. In `Install-ServyService`, this often results in `$true` being mistakenly assigned to the `-Path` or `-Name` parameters, causing the underlying CLI call to fail.
    * The Fix: Remove the `$true` or `$false` reference. Use `-Quiet` to turn it on, and omit it to keep it off.
1. "Access Denied" Errors

   Most Servy operations (install, uninstall, start, stop) interact directly with the Windows Service Control Manager.
   * Solution: Ensure your PowerShell session is running with Administrator privileges. If you are using an IDE like VS Code, restart it as an Administrator.
1. Service Fails to Start

   If `Start-ServyService` returns a success message but the service status remains Stopped, the issue is likely within the application executable or the PreLaunch configuration.
   * Solution: Check your `stdout` and `stderr` logs if you configured them during installation.
   * Validation: Run the command defined in `-Path` and `-Params` manually in a command prompt to see if it crashes immediately.
1. CLI Executable Not Found

   In portable mode, the module expects `servy-cli.exe` to be in the same folder as `Servy.psm1`.
   * Solution: Verify that the files haven't been separated. If you are using the installed version, ensure `%ProgramFiles%\Servy\` is in your System **PATH** or that the files exist in that directory.
1. Issues in Automated Environments (Ansible/CI/CD)

   Automated runners often hang if a process attempts to draw an interactive progress bar or spinner.
   * Solution: Always use the `-Quiet` switch in non-interactive scripts. This forces the module to output plain text logs instead of interactive UI elements.
1. Environment Variable Formatting

   The `-EnvVars` and `-PreLaunchEnv` parameters require a specific string format.
   * Requirement: Use the `Key=Value` format, separated by semicolons.
   * Example: `-EnvVars "NODE_ENV=production;PORT=3000"`

1. Non-ASCII Characters Displayed as `?`

   The module decodes `servy-cli` output as UTF-8, so the strings it returns keep Chinese, Japanese, Korean and other non-ASCII characters. When such a string is printed to an interactive console window, Windows uses the console's active output code page, typically an OEM code page such as 437 or 850, and characters outside it are displayed as `?`.
   * Solution (Windows 10 and Windows 11): Run `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8` in the session before printing module output, or add it to `$PROFILE`.
   * Windows 7: Do not change `[Console]::OutputEncoding` in a `conhost.exe` console window; under code page `65001` it can crash the window when writing multi-byte CJK characters. Use **Windows PowerShell ISE**, or keep the values in variables. See [Non-ASCII Characters in the Console](./Servy-CLI#non-ascii-characters-in-the-console).

## See Also
* [Export/Import Services](./Export-Import-Services)

## References

* [Servy.psm1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/Servy.psm1)
* [servy-module-examples.ps1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/servy-module-examples.ps1)

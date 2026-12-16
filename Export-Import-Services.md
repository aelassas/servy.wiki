## Table of Contents

1. [Introduction](#introduction)
1. [Export](#export)
   1. [GUI](#gui)
   1. [CLI](#cli)
   1. [PowerShell](#powershell)
1. [Import](#import)
   1. [Security Note](#security-note)
   1. [Format](#format)
   1. [XML Sample](#xml-sample)
   1. [JSON Sample](#json-sample)
   1. [GUI](#gui-1)
   1. [CLI](#cli-1)
   1. [PowerShell](#powershell-1)

## Introduction
Servy supports exporting and importing service configurations through the GUI, the CLI, and the PowerShell module.

All services created via Servy, whether through the GUI, CLI, or PowerShell, are stored in a dedicated SQLite database.

The GUI can export both registered and non-registered services.

The CLI and PowerShell module can export only services already registered in the Servy database.

The database is located at:
```text
%ProgramData%\Servy\db\Servy.db
```

Passwords are securely encrypted using AES with a key protected via Windows DPAPI. You can find more details on the [Security](./Security) page.

> [!IMPORTANT]
> Passwords are not included in exports, and neither is the user name of an account that needs one, but other sensitive fields like Parameters and EnvironmentVariables may still be present. Always handle exported files securely. Do not share them publicly, commit them to source control, or leave them in unprotected locations. Consider encrypting these files or restricting access to ensure they remain confidential.

## Export

Password is never exported. UserAccount is exported only for a passwordless account (LocalService, NetworkService, `NT SERVICE\<name>`, `IIS APPPOOL\<pool>` or a gMSA (`DOMAIN\name$`)), or for a local user account with no stored password (one configured with a blank password); an account that needs a password is not exported, and must be re-entered after import for security reasons.

### GUI
* Open Servy
* Fill your service configuration
* Click on **Export** menu on the top left
* Choose your export format (XML or JSON)
* Specify the export file path and confirm

### CLI
* Run the following command to export in XML format:
  ```cmd
  servy-cli export --name="MyRegisteredService" --config="xml" --path="C:\MyRegisteredService.xml"
  ```
* Run the following command to export in JSON format:
  ```cmd
  servy-cli export --name="MyRegisteredService" --config="json" --path="C:\MyRegisteredService.json"
  ```

If the specified service is not found in Servy's database, the CLI will terminate with an exit code of 1.

### PowerShell
* Import Servy PowerShell module:
  ```powershell
  Import-Module "C:\Program Files\Servy\Servy.psm1" -Force
  ```

* Run the following script to export in XML format:
  ```powershell
  $exportParamsXml = @{
      Name           = "MyRegisteredService"
      ConfigFileType = "Xml"
      Path           = "C:\MyRegisteredService.xml"
  }

  Export-ServyServiceConfig @exportParamsXml
  ```
* Run the following script to export in JSON format:
  ```powershell
  $exportParamsJson = @{
      Name           = "MyRegisteredService"
      ConfigFileType = "Json"
      Path           = "C:\MyRegisteredService.json"
  }

  Export-ServyServiceConfig @exportParamsJson
  ```

If the specified service is not found in Servy's database, the PowerShell cmdlet will **throw an error**. You can handle this using `try/catch` to check for failure, similar to how the CLI exits with exit code 1.

## Import
> [!NOTE]
> A passwordless account (LocalService, NetworkService, `NT SERVICE\<name>`, `IIS APPPOOL\<pool>` or a gMSA (`DOMAIN\name$`)) in the file is imported as it is, and the service runs under it. A local user account (`.\name` or `MACHINE\name`) with a blank password is treated the same way, but only when `LimitBlankPasswordUse` is `0` on the importing machine and a blank-password logon for the account succeeds there; setting `LimitBlankPasswordUse` to `0` is not recommended (see [Local Accounts with a Blank Password](./Security#7-local-accounts-with-a-blank-password-limitblankpassworduse)). Any other account is discarded. The service is reset to **LocalSystem**, unless it already exists and a `servy-cli`, PowerShell module or Servy Manager import finds a stored account that has a password, which is kept with its password (see the note under [Fields](#fields)). If a password and user are needed on a reset service, they must be re-entered after import.

### Security Note

> [!CAUTION]
> **Infiltration Guard: Local Import Enforcement**
>
> Importing service configurations from Universal Naming Convention (UNC) paths or through redirected paths (such as symbolic links, junctions, or mapped network drives) poses severe security risks, including attacker-controlled configuration injection, path redirection exploits, and privilege escalation.
>
> To preserve system integrity, the import pipeline explicitly blocks non-local paths using a multi-layered validation chain that inspects explicit UNC prefixes, queries drive interfaces, walks reparse point ancestors, evaluates file-level symlinks, blocks reserved device names, enforces protected directory boundaries, and verifies the canonical handle via `GetFinalPathNameByHandle`.
>
> For full technical details on these attack vectors and the defensive validation pipeline, see [Infiltration Guard: Local Import Enforcement](./Security#infiltration-guard-local-import-enforcement) on the Security page.

### Format
You can import service configurations in XML or JSON formats.

Only the **Name** and **ExecutablePath** fields are required; all others are optional.

#### Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| Name | string | **Yes** | The unique name of the service. |
| DisplayName | string? | No | The human-readable name shown in the Windows Services console. If empty, the service name is used. |
| Description | string? | No | Optional description of the service. |
| ExecutablePath | string | **Yes** | Path to the executable of the service. |
| StartupDirectory | string? | No | Optional startup directory for the service executable. |
| Parameters | string? | No | Optional parameters to pass to the service executable. |
| StartupType | int? | No | Startup type of the service (integer value from [StartupType](#startuptype) table). |
| PreserveServiceState | bool? | No | When true, the service's Windows startup type follows its Start, Restart and Stop actions through Servy (the `PreservedStartupType` while it runs, `Manual` while it is stopped), so it comes back after a reboot in the state it was last left in through Servy. See [Preserve Service State Across System Reboots](./Servy-Desktop-App#preserve-service-state-across-system-reboots). Default is false. |
| PreservedStartupType | int? | No | The automatic startup type applied when the service is started or restarted through Servy while `PreserveServiceState` is true: `2` (Automatic) or `5` (AutomaticDelayedStart) from the [StartupType](#startuptype) table. Default is `2`. |
| Priority | int? | No | Process priority of the service (integer value from [Priority](#priority) table). |
| CpuAffinity | string? | No | Logical CPUs the process may run on, as a core list/range or hex mask (e.g. `0-3,8` or `0xFF00`). |
| StdoutPath | string? | No | Optional path for the standard output log. |
| StderrPath | string? | No | Optional path for the standard error log. |
| StartTimeout | int? | No | The timeout in seconds to wait for the process to start successfully before considering the startup as failed (range: `1`-`86400`). |
| StopTimeout | int? | No | The timeout in seconds to wait for the process to exit (range: `1`-`86400`). |
| EnableConsoleUI | bool? | No | When true, the wrapped process runs with a visible console window; stdout/stderr redirection is disabled. Default is false. |
| EnableSizeRotation | bool? | No | Whether size-based log rotation is enabled. |
| RotationSize | int? | No | Maximum size of the log file in Megabytes (MB) before rotation (range: `1`-`10240`). |
| EnableDateRotation | bool? | No | Whether date-based log rotation is enabled. |
| DateRotationType | int? | No | Date rotation type. (integer value from [DateRotationType](#daterotationtype) table). |
| UseLocalTimeForRotation | bool? | No | Whether to use local server time for log rotation instead of UTC. Default is false (UTC). |
| MaxRotations | int? | No | Max log files to keep (range: `0`-`10000`; `0` = unlimited). |
| EnableDebugLogs | bool? | No | Whether to enable debug logs in the local log file. Not recommended on production environments, as these logs may contain sensitive data. |
| EnableHealthMonitoring | bool? | No | Whether health monitoring is enabled. |
| HeartbeatInterval | int? | No | Heartbeat interval in seconds for health monitoring (range: `5`-`86400`). |
| MaxFailedChecks | int? | No | Maximum number of consecutive failed health checks before triggering recovery (range: `1`-`100000`). |
| RecoveryAction | int? | No | Recovery action (integer value from [RecoveryAction](#recoveryaction) table). |
| RecoveryOnCleanExit | bool? | No | Whether to trigger the recovery action even when the wrapped process exits with a clean (zero) exit code. Default is `false`. (Available since 8.4) |
| MaxRestartAttempts | int? | No | Maximum number of restart attempts if the service fails (range: `0`-`100000`; `0` = unlimited, which bypasses the failure program - see [Health Monitoring & Recovery](./Health-Monitoring-&-Recovery)). |
| HeartbeatUrl | string? | No | Absolute URL for out-of-band diagnostic heartbeat pings. |
| HeartbeatUrlTimeoutSeconds | int? | No | Timeout in seconds for the heartbeat URL request (range: `2`-`30`). |
| EnableHeartbeatUrlFlags | bool? | No | Append /start and /fail lifecycle suffixes to heartbeat URL pings. |
| FailureProgramPath | string? | No | Optional path to the process to run on failure. |
| FailureProgramStartupDirectory | string? | No | Optional working directory for the failure program. |
| FailureProgramParameters | string? | No | Optional command-line parameters for the failure program. |
| EnvironmentVariables | string? | No | Optional environment variables, in `key=value` format separated by semicolons. |
| AllowOverriddenRuntimeVars | bool? | No | Whether the environment variables may override protected runtime (Tier 2) variables such as `JAVA_HOME` or `JAVA_OPTS` (see [Protected Variables](./Environment-Variables#protected-variables)). Defaults to `false`. |
| ServiceDependencies | string? | No | Optional names of the services this service depends on, separated by semicolons. |
| UserAccount | string? | No | Optional logon account. Imported and exported only when it is passwordless: LocalService, NetworkService, `NT SERVICE\<name>`, `IIS APPPOOL\<pool>` or a gMSA (`DOMAIN\name$`), or a local user account with a blank password (imported only when `LimitBlankPasswordUse` is `0` on the importing machine and a blank-password logon succeeds; see [Local Accounts with a Blank Password](./Security#7-local-accounts-with-a-blank-password-limitblankpassworduse)). Any other account is discarded on import and the service runs as LocalSystem, unless it already exists with a stored account that has a password, which a `servy-cli`, PowerShell module or Servy Manager import keeps. |
| PreLaunchExecutablePath | string? | No | Optional path to an executable that runs before the service starts. |
| PreLaunchStartupDirectory | string? | No | Optional startup directory for the pre-launch executable. |
| PreLaunchParameters | string? | No | Optional parameters for the pre-launch executable. |
| PreLaunchEnvironmentVariables | string? | No | Optional environment variables for the pre-launch executable, in `key=value` format. |
| PreLaunchStdoutPath | string? | No | Optional path for the pre-launch executable's standard output log. |
| PreLaunchStderrPath | string? | No | Optional path for the pre-launch executable's standard error log. |
| PreLaunchTimeoutSeconds | int? | No | Maximum time in seconds to wait for the pre-launch executable to complete (range: `0`-`86400`; `0` = fire-and-forget). |
| PreLaunchRetryAttempts | int? | No | Maximum number of retry attempts for the pre-launch executable (range: `0`-`100000`). |
| PreLaunchIgnoreFailure | bool? | No | Whether to ignore failure of the pre-launch executable. |
| PostLaunchExecutablePath | string? | No | Optional path to an executable that runs after the process starts successfully. |
| PostLaunchStartupDirectory | string? | No | Optional startup directory for the post-launch executable. |
| PostLaunchParameters | string? | No | Optional parameters for the post-launch executable. |
| PreStopExecutablePath | string? | No | Optional path to an executable that runs before the service stops. |
| PreStopStartupDirectory | string? | No | Optional startup directory for the pre-stop executable. |
| PreStopParameters | string? | No | Optional parameters for the pre-stop executable. |
| PreStopTimeoutSeconds | int? | No | Maximum time in seconds to wait for the pre-stop executable to complete (range: `0`-`86400`; `0` = fire-and-forget). |
| PreStopLogAsError | bool? | No | Whether to log pre-stop failure as error. |
| PostStopExecutablePath | string? | No | Optional path to an executable that runs after the service stops. |
| PostStopStartupDirectory | string? | No | Optional startup directory for the post-stop executable. |
| PostStopParameters | string? | No | Optional parameters for the post-stop executable. |

> [!IMPORTANT]
> `Password` and `RunAsLocalSystem` are never exported or imported. `UserAccount` is exported only for a passwordless account (LocalService, NetworkService, `NT SERVICE\<name>`, `IIS APPPOOL\<pool>` or a gMSA (`DOMAIN\name$`)), or a local user account with no stored password, on a service that does not run as LocalSystem. On import, a passwordless `UserAccount` is **kept** and the service runs under it. A local user account (`.\name` or `MACHINE\name`) with a blank password is treated the same way, but only when `LimitBlankPasswordUse` is `0` on the importing machine and a blank-password logon for the account succeeds there; setting `LimitBlankPasswordUse` to `0` is not recommended (see [Local Accounts with a Blank Password](./Security#7-local-accounts-with-a-blank-password-limitblankpassworduse)). Any other account in the file is **discarded** (the service is reset to a password-less **LocalSystem** baseline). Either way an informational notice is logged; re-enter an account that needs a password manually after import. When the service already exists, an imported passwordless account replaces its stored account and password. When the file names no such account, a stored passwordless account (one an export would have written) is cleared and the service is reset to LocalSystem, while a stored account that has a password is kept together with its password. `Pid`, `PreviousStopTimeout`, `ActiveStdoutPath`, `ActiveStderrPath`, `RestartAttempts` and `RestartAttemptsUpdatedAtTicks` are silently ignored and cannot be set through an import file.

> [!NOTE]
> On import, any `PreservedStartupType` other than `5` becomes `2`. When `PreserveServiceState` is true and `PreservedStartupType` is missing, an automatic `StartupType` (`2` or `5`) is used for it, and `StartupType` is replaced by the preserved type, which is what an export of such a service writes. When the import installs or updates the service, a new service is created with the `Manual` startup type, and an existing one gets the preserved type while it is running and `Manual` while it is stopped (unchanged while it is starting, stopping or paused).

#### StartupType

| Value | Name      | Description |
|-------|-----------|-------------|
| 2     | Automatic | The service starts automatically by the Service Control Manager during system startup. |
| 3     | Manual    | The service must be started manually by the user or an application. |
| 4     | Disabled  | The service is disabled and cannot be started. |
| 5     | AutomaticDelayedStart | The service starts automatically, but with a delay after other auto-start services. |

#### Priority

| Value | Name        | Description |
|-------|-------------|-------------|
| 0     | Idle        | The process runs only when the system is idle and other processes are not using the CPU. This is the lowest priority level. |
| 1     | BelowNormal | The process has below normal priority, less than normal but higher than idle. |
| 2     | Normal      | The process has normal priority, which is the default priority for processes. |
| 3     | AboveNormal | The process has above normal priority, higher than normal but lower than high. |
| 4     | High        | The process has high priority, it receives more CPU time compared to normal priority. |
| 5     | RealTime    | The process has real-time priority, the highest priority. Use with caution as it can monopolize CPU resources and starve other processes. |

#### DateRotationType

| Value | Name    | Description |
|-------|---------|-------------|
| 0     | Daily   | Rotates the log file once per calendar day (UTC by default; local if `UseLocalTimeForRotation` is true). |
| 1     | Weekly  | Rotates the log file once per calendar week (UTC by default; local if `UseLocalTimeForRotation` is true; FirstFourDayWeek, Monday as first day; also rotates on 1 January). |
| 2     | Monthly | Rotates the log file once per calendar month (UTC by default; local if `UseLocalTimeForRotation` is true). |
| 3     | None    | Disables date-based rotation. Use this when only size-based rotation is desired. |

#### RecoveryAction

| Value | Name             | Description |
|-------|------------------|-------------|
| 0     | None             | No action will be taken. |
| 1     | RestartService   | Restart the service. |
| 2     | RestartProcess   | Restart the process. |
| 3     | RestartComputer  | Restart the computer. |

### XML Sample

```xml
<?xml version="1.0" encoding="utf-8"?>
<ServiceDto>
  <Name>MyTestService</Name>
  <DisplayName>My Test Service</DisplayName>
  <Description>Sample service for testing import</Description>
  <ExecutablePath>C:\Program Files\TestService\TestService.exe</ExecutablePath>
  <StartupDirectory>C:\Program Files\TestService</StartupDirectory>
  <Parameters>-arg1 -arg2</Parameters>
  <StartupType>2</StartupType>
  <PreserveServiceState>false</PreserveServiceState>
  <PreservedStartupType>2</PreservedStartupType>
  <Priority>1</Priority>
  <CpuAffinity>0-3,8</CpuAffinity>
  <StdoutPath>C:\Logs\TestService_out.log</StdoutPath>
  <StderrPath>C:\Logs\TestService_err.log</StderrPath>
  <StartTimeout>10</StartTimeout>
  <StopTimeout>5</StopTimeout>
  <EnableSizeRotation>true</EnableSizeRotation>
  <RotationSize>10</RotationSize>
  <EnableDateRotation>false</EnableDateRotation>
  <DateRotationType>0</DateRotationType>
  <MaxRotations>0</MaxRotations>
  <UseLocalTimeForRotation>false</UseLocalTimeForRotation>
  <EnableConsoleUI>false</EnableConsoleUI>
  <EnableDebugLogs>false</EnableDebugLogs>
  <EnableHealthMonitoring>true</EnableHealthMonitoring>
  <HeartbeatInterval>30</HeartbeatInterval>
  <MaxFailedChecks>3</MaxFailedChecks>
  <RecoveryAction>1</RecoveryAction>
  <MaxRestartAttempts>5</MaxRestartAttempts>
  <HeartbeatUrl>https://hc-ping.com/your-uuid</HeartbeatUrl>
  <HeartbeatUrlTimeoutSeconds>5</HeartbeatUrlTimeoutSeconds>
  <EnableHeartbeatUrlFlags>true</EnableHeartbeatUrlFlags>
  <RecoveryOnCleanExit>false</RecoveryOnCleanExit>
  <FailureProgramPath>C:\Program Files\nodejs\node.exe</FailureProgramPath>
  <FailureProgramStartupDirectory>C:\Apps\Notify</FailureProgramStartupDirectory>
  <FailureProgramParameters>C:\Apps\Notify\index.js</FailureProgramParameters>
  <EnvironmentVariables>APP_ENV=production;APP_CONFIG=C:\Apps\App\config.json</EnvironmentVariables>
  <AllowOverriddenRuntimeVars>false</AllowOverriddenRuntimeVars>
  <ServiceDependencies>ServiceA;ServiceB</ServiceDependencies>
  <UserAccount>NT SERVICE\MyTestService</UserAccount>
  <PreLaunchExecutablePath>C:\Program Files\TestService\PreLaunch.exe</PreLaunchExecutablePath>
  <PreLaunchStartupDirectory>C:\Program Files\TestService</PreLaunchStartupDirectory>
  <PreLaunchParameters>-preArg1 -preArg2</PreLaunchParameters>
  <PreLaunchEnvironmentVariables>CONFIG=C:\Config;LOGS=C:\Logs</PreLaunchEnvironmentVariables>
  <PreLaunchStdoutPath>C:\Logs\PreLaunch_out.log</PreLaunchStdoutPath>
  <PreLaunchStderrPath>C:\Logs\PreLaunch_err.log</PreLaunchStderrPath>
  <PreLaunchTimeoutSeconds>60</PreLaunchTimeoutSeconds>
  <PreLaunchRetryAttempts>2</PreLaunchRetryAttempts>
  <PreLaunchIgnoreFailure>true</PreLaunchIgnoreFailure>
  <PostLaunchExecutablePath>C:\Program Files\TestService\PostLaunch.exe</PostLaunchExecutablePath>
  <PostLaunchStartupDirectory>C:\Program Files\TestService</PostLaunchStartupDirectory>
  <PostLaunchParameters>-postArg1 -postArg2</PostLaunchParameters>
  <PreStopExecutablePath>C:\Program Files\TestService\PreStop.exe</PreStopExecutablePath>
  <PreStopStartupDirectory>C:\Program Files\TestService</PreStopStartupDirectory>
  <PreStopParameters>-stopArg1 -stopArg2</PreStopParameters>
  <PreStopTimeoutSeconds>30</PreStopTimeoutSeconds>
  <PreStopLogAsError>true</PreStopLogAsError>
  <PostStopExecutablePath>C:\Program Files\TestService\PostStop.exe</PostStopExecutablePath>
  <PostStopStartupDirectory>C:\Program Files\TestService</PostStopStartupDirectory>
  <PostStopParameters>-stopArg1 -stopArg2</PostStopParameters>
</ServiceDto>
```

### JSON Sample

```json
{
  "Name": "MyTestService",
  "DisplayName": "My Test Service",
  "Description": "Sample service for testing import",
  "ExecutablePath": "C:\\Program Files\\TestService\\TestService.exe",
  "StartupDirectory": "C:\\Program Files\\TestService",
  "Parameters": "-arg1 -arg2",
  "StartupType": 2,
  "PreserveServiceState": false,
  "PreservedStartupType": 2,
  "Priority": 1,
  "CpuAffinity": "0-3,8",
  "StdoutPath": "C:\\Logs\\TestService_out.log",
  "StderrPath": "C:\\Logs\\TestService_err.log",
  "StartTimeout": 10,
  "StopTimeout": 5,
  "EnableSizeRotation": true,
  "RotationSize": 10,
  "EnableDateRotation": false,
  "DateRotationType": 0,
  "MaxRotations": 0,
  "UseLocalTimeForRotation": false,
  "EnableConsoleUI": false,
  "EnableDebugLogs": false,
  "EnableHealthMonitoring": true,
  "HeartbeatInterval": 30,
  "MaxFailedChecks": 3,
  "RecoveryAction": 1,
  "MaxRestartAttempts": 5,
  "HeartbeatUrl": "https://hc-ping.com/your-uuid",
  "HeartbeatUrlTimeoutSeconds": 5,
  "EnableHeartbeatUrlFlags": true,
  "RecoveryOnCleanExit": false,
  "FailureProgramPath": "C:\\Program Files\\nodejs\\node.exe",
  "FailureProgramStartupDirectory": "C:\\Apps\\Notify",
  "FailureProgramParameters": "C:\\Apps\\Notify\\index.js",
  "EnvironmentVariables": "APP_ENV=production;APP_CONFIG=C:\\Apps\\App\\config.json",
  "AllowOverriddenRuntimeVars": false,
  "ServiceDependencies": "ServiceA;ServiceB",
  "UserAccount": "NT SERVICE\\MyTestService",
  "PreLaunchExecutablePath": "C:\\Program Files\\TestService\\PreLaunch.exe",
  "PreLaunchStartupDirectory": "C:\\Program Files\\TestService",
  "PreLaunchParameters": "-preArg1 -preArg2",
  "PreLaunchEnvironmentVariables": "CONFIG=C:\\Config;LOGS=C:\\Logs",
  "PreLaunchStdoutPath": "C:\\Logs\\PreLaunch_out.log",
  "PreLaunchStderrPath": "C:\\Logs\\PreLaunch_err.log",
  "PreLaunchTimeoutSeconds": 60,
  "PreLaunchRetryAttempts": 2,
  "PreLaunchIgnoreFailure": true,
  "PostLaunchExecutablePath": "C:\\Program Files\\TestService\\PostLaunch.exe",
  "PostLaunchStartupDirectory": "C:\\Program Files\\TestService",
  "PostLaunchParameters": "-postArg1 -postArg2",
  "PreStopExecutablePath": "C:\\Program Files\\TestService\\PreStop.exe",
  "PreStopStartupDirectory": "C:\\Program Files\\TestService",
  "PreStopParameters": "-stopArg1 -stopArg2",
  "PreStopTimeoutSeconds": 30,
  "PreStopLogAsError": true,
  "PostStopExecutablePath": "C:\\Program Files\\TestService\\PostStop.exe",
  "PostStopStartupDirectory": "C:\\Program Files\\TestService",
  "PostStopParameters": "-stopArg1 -stopArg2"
}
```

### GUI
* Open Servy
* Click on **Import** menu on the top left
* Choose your import format (XML or JSON)
* Choose the file to import

If valid, the configuration is displayed in the UI. If the service is installed, the configuration is persisted in the database.

If the file is rejected, an error dialog names the reason and nothing is written to the database.

If the only problem is that executables or startup directories in the file do not exist on this machine, for example because the configuration was exported on another server and the binaries are not deployed here yet, Servy lists those paths and asks whether to import anyway. Click **Yes** to load the configuration with the paths as they are, so you can check or update them; Servy Manager saves it to the database with the paths as they are. Click **No** to cancel the import. The service can be installed with the paths as they are, but it does not start until the files exist: only starting the service checks them.

### CLI
* Run the following command to import in XML format:
  ```cmd
  servy-cli import --config="xml" --path="C:\MyRegisteredService.xml"
  ```
* Run the following command to import in JSON format:
  ```cmd
  servy-cli import --config="json" --path="C:\MyRegisteredService.json"
  ```
* Run the following command to import an XML and install:
  ```cmd
  servy-cli import --config="xml" --path="C:\MyRegisteredService.xml" --install
  ```
* Run the following command to import a JSON and install:
  ```cmd
  servy-cli import --config="json" --path="C:\MyRegisteredService.json" --install
  ```
* Run the following command to import an XML whose executables or startup directories do not exist on this machine yet:
  ```cmd
  servy-cli import --config="xml" --path="C:\MyRegisteredService.xml" --skipPathValidation
  ```

If valid, the configuration is saved to the database and the service is installed if `--install` option is supplied.

By default every executable and startup directory in the file must exist. With `--skipPathValidation` they only have to be absolute paths: the configuration is saved with the paths as they are and a warning lists the ones that do not exist on this machine. An empty executable path and a relative path are still rejected. Only starting the service checks the paths: with `--install` the service is installed, but it does not start until the files exist.

If the file is missing, malformed, blocked by the local-path guard, or contains an invalid field, no service is created and the CLI terminates with an exit code of 1.

### PowerShell
* Import Servy PowerShell module:
  ```powershell
  Import-Module "C:\Program Files\Servy\Servy.psm1" -Force
  ```
* Import service configuration from XML:
  ```powershell
  Import-ServyServiceConfig -ConfigFileType Xml -Path "C:\MyRegisteredService.xml"
  ```

* Import service configuration from JSON:
  ```powershell
  Import-ServyServiceConfig -ConfigFileType Json -Path "C:\MyRegisteredService.json"
  ```

* Import service configuration from XML and install the service:
  ```powershell
  Import-ServyServiceConfig -ConfigFileType Xml -Path "C:\MyRegisteredService.xml" -Install
  ```

* Import service configuration from JSON and install the service:
  ```powershell
  Import-ServyServiceConfig -ConfigFileType Json -Path "C:\MyRegisteredService.json" -Install
  ```

* Import service configuration from XML whose executables or startup directories do not exist on this machine yet:
  ```powershell
  Import-ServyServiceConfig -ConfigFileType Xml -Path "C:\MyRegisteredService.xml" -SkipPathValidation
  ```

If the configuration is valid, it is saved to the Servy database and the service is installed if the `-Install` switch is provided.

`-SkipPathValidation` passes `--skipPathValidation` to `servy-cli import`: the configuration is saved with paths that do not exist on this machine, as described in the [CLI](#cli-1) section.

If the file is missing, malformed, blocked by the local-path guard, or contains an invalid field, no service is created and the cmdlet throws; wrap the call in `try/catch` as with `Export-ServyServiceConfig`.

This guide explains how to fine-tune the Servy ecosystem, from application refresh rates to advanced log rotation strategies.

## Table of Contents

1. [File Locations & Prerequisites](#file-locations--prerequisites)
1. [Logging Configuration](#logging-configuration)
1. [Settings Reference](#settings-reference)
    1. [General Logging](#general-logging)
    1. [Servy Windows Service](#servy-windows-service)
    1. [Restarter Settings](#restarter-settings)
    1. [Desktop App Settings](#desktop-app-settings)
    1. [Manager App Settings](#manager-app-settings)
    1. [CLI Settings](#cli-settings)
1. [Build Configuration Examples](#build-configuration-examples)
1. [See Also](#see-also)


## File Locations & Prerequisites

### Prerequisites
* **Administrator Privileges**: You must run your text editor (e.g., VS Code, Notepad++) as an **Administrator** to save changes to `%ProgramFiles%` or `%ProgramData%`.
* **Restart Required**: Changes to configuration files do not take effect dynamically. You must restart the associated application (Desktop/Manager) or the Windows Service (via SCM or CLI) for changes to apply.

### Where to Find Settings

| Component | Modern Build (.NET 10.0+) | Legacy Build (.NET 4.8) |
| :--- | :--- | :--- |
| **Windows Service** | `%ProgramData%\Servy\appsettings.service.json` | `...\Servy.Service.Net48.exe.config` |
| **Windows Service (CLI)** | `%ProgramData%\Servy\appsettings.service.json` | `...\Servy.Service.CLI.Net48.exe.config` |
| **Restarter** | `%ProgramData%\Servy\appsettings.restarter.json` | `...\Servy.Restarter.Net48.exe.config` |
| **Desktop App** | `%ProgramFiles%\Servy\appsettings.desktop.json` | `...\Servy.exe.config` |
| **Manager App** | `%ProgramFiles%\Servy\appsettings.manager.json` | `...\Servy.Manager.exe.config` |
| **CLI** | `%ProgramFiles%\Servy\appsettings.cli.json` | `...\servy-cli.exe.config` |

> [!NOTE]
> For Servy v8.7 and below, the settings file for the desktop app and service is named `appsettings.json`. For Servy v8.8+, refer to the table above.

## Logging Configuration

Servy uses a dual-channel logging engine that writes to both the **Windows Event Log** (for high-level monitoring) and **local flat files** (for detailed diagnostics).

**Log Directory:** `%ProgramData%\Servy\logs\`

### Logging Levels (`LogLevel`)
Determines output verbosity. Values are case-insensitive.

| Level | Target | Description |
| :--- | :--- | :--- |
| **DEBUG** | **File Only** | Most verbose; logs internal state and heartbeats. Not recommended for production. |
| **INFO** | **Both** | **(Default)** Logs major milestones (starts, stops, configuration changes). |
| **WARN** | **Both** | Logs non-fatal issues like slow shutdowns or configuration typos. |
| **ERROR** | **Both** | Logs critical failures, crashes, or access denied errors. |
| **NONE** | **None** | Disables the logging engine entirely. |

### Log Rolling Interval (`LogRollingInterval`)
Determines how often a new log file is created. Available from Servy v7.8+.

> [!IMPORTANT]
> **Size Rotation Precedence**: The `LogRotationSizeMB` limit always takes precedence. If a log reaches the size limit (e.g., 10MB) before the time interval (e.g., `Monthly`), it will rotate immediately to prevent disk overflow.

* `Daily`: Rotates at the start of each new calendar day. **Defaults to UTC**; set
    `UseLocalTimeForRotation: true` to rotate at midnight in the server's local time.
* `Weekly`: Rotates once per calendar week (ISO 8601, FirstFourDayWeek, Monday as the
    first day). **Defaults to UTC**; set `UseLocalTimeForRotation: true` to use local time.
* `Monthly`: Rotates on the first day of every calendar month. **Defaults to UTC**;
    set `UseLocalTimeForRotation: true` to use local time.
* `None`: **(Default)** Files only rotate when they hit the size limit.


## Settings Reference

### General Logging
* `LogLevel`: (Default: `INFO`) Verbosity of the output.
* `EnableSizeRotation`: (`true`/`false`, Default: `true`) Controls whether size-based log rotation is performed for internal log files. When disabled, the `LogRotationSizeMB` option has no effect (available starting from v9.4+).
* `LogRotationSizeMB`: (Integer, Default: `10`) Specifies the maximum log file size in megabytes (MB) before a log file is archived. Requires `EnableSizeRotation` to be `true`.
* `MaxBackupLogFiles`: (Default: `10`) Number of archived logs to retain. Set to `0` for unlimited.
* `EnableEventLog`: (`true`/`false`, Default: `true`) Controls whether Servy and the underlying Windows Service infrastructure write logs to the Windows Event Log.
* `UseLocalTimeForRotation`: (`true`/`false`) Use local system time instead of UTC when determining date-based **log rotation** boundaries (Default: `false`/UTC).
* `LogRollingInterval`: (Default: `None`) Date-based rotation interval - `Daily`, `Weekly`, `Monthly`, or `None`. See "Log Rolling Interval" above. Available from Servy v7.8+.

> [!NOTE]
> The `EnableEventLog` setting is primarily respected by the **Servy Windows Service** wrapper and **Servy Windows Service Restarter** utility. Setting this in the **CLI**, **Desktop App**, or **Manager App** configuration has no effect.

> [!WARNING]
> **Side Effect of `EnableEventLog: false` on Service Failure Diagnostics**
> 
> Setting `EnableEventLog` to `false` disables both Servy's event logger and the framework's automatic service state logging (`AutoLog = false`). 
> 
> When set to `false`, startup or shutdown failures (such as `SR.StartFailed`, `SR.StopFailed`, or `SR.ShutdownFailed`) will **not** generate entry logs in the Windows Event Viewer. In this state, critical diagnostic entries will only be captured in the local file logs under `%ProgramData%\Servy\logs\`.

### Servy Windows Service
* `Timing:WaitChunkMs`: (Default: `5000`) The granularity, in milliseconds, of the wait loop used while running synchronous **pre-launch / pre-stop hooks** - it controls how often the wait is sliced to check for cancellation/timeout. It does **not** control the health-check/heartbeat frequency (that is the per-service `HeartbeatInterval`, default 30s).
* `Timing:ScmAdditionalTimeMs`: (Default: `15000`) Buffer time in milliseconds added to Service Control Manager (SCM) operations to prevent premature timeouts.

### Restarter Settings
*   `RestartTimeoutSeconds`: (Default: `120`) Maximum time in seconds the Restarter waits for the service to stop and start again before giving up. Bounded to `[1, 86400]`.
*   General Logging settings (see **General Logging** section)

### Desktop App Settings
* `ManagerAppPublishPath`: (Default: `.\Servy.Manager.exe`) Path to the Servy Manager app launched from the Desktop app. Resolved relative to the Desktop app's base directory if not absolute.
* General Logging settings (see **General Logging** section)

### Manager App Settings
* `RefreshIntervalInSeconds`: (Default: `4`) Refresh interval in seconds for the main service list. Bounded to `[1, 3600]`.
* `PerformanceRefreshIntervalInMs`: (Default: `800`) Frequency in milliseconds of CPU/RAM graph updates. Bounded to `[100, 300,000]`.
* `ConsoleRefreshIntervalInMs`: (Default: `800`) Polling rate in milliseconds for `stdout`/`stderr` updates in Console tab. Bounded to `[100, 300,000]`.
* `ConsoleMaxLines`: (Default: `20,000`) Maximum number of stdout/stderr lines retained in the Console tab buffer. Bounded to `[100, 2 × default]`.
* `DependenciesRefreshIntervalInMs`: (Default: `800`) Polling rate in milliseconds for the Dependencies tab. Bounded to `[100, 300,000]`.
* `MaxBulkOperationParallelism`: (Default: `8`) Max concurrent SCM operations during bulk tasks. Bounded to `[1, 64]`.
    * *Note:* To prevent SCM contention, the actual parallelism is capped by: `Math.Max(1, Math.Min(Environment.ProcessorCount * 2, MaxBulkOperationParallelism))`.
* `SearchDebounceDelayMs`: (Default: `300`) Debounce window in milliseconds before the search box re-runs the filter in Console tab. Bounded to `[100, 2,000]`.
* `LogsWindowDays`: (Default: `3`) Number of days of Windows Event Log history shown in the Logs tab. Bounded to `[1, 30]`.
* `DesktopAppPublishPath`: (Default: `.\Servy.exe`) Path to the Servy desktop app launched from the Manager. Resolved relative to the Manager's base directory if not absolute.
* General Logging settings (see **General Logging** section)

### CLI Settings
*   General Logging settings (see **General Logging** section)

## Build Configuration Examples

### Modern Build (.NET 10.0+)
**File:** `%ProgramData%\Servy\appsettings.service.json` (Servy Windows Service Wrapper)
```json
{
  "Timing": {
    "WaitChunkMs": 5000,
    "ScmAdditionalTimeMs": 15000
  },
  "LogLevel": "INFO",
  "EnableSizeRotation": true,
  "LogRotationSizeMB": 10,
  "LogRollingInterval": "Daily",
  "MaxBackupLogFiles": 10,
  "UseLocalTimeForRotation": true,
  "EnableEventLog": true
}
```

> [!TIP]
> If you only want to disable logging to the Windows Event Log while keeping local file logging for all Servy services, create a `%ProgramData%\Servy\appsettings.service.json` file with this content:
> ```json
> {
>   "EnableEventLog": false
> }
> ```

### Legacy Build (.NET Framework 4.8)
**File:** `%ProgramData%\Servy\Servy.Service.Net48.exe.config` (Servy Windows Service Wrapper)
```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <add key="Timing:WaitChunkMs" value="5000" />
    <add key="Timing:ScmAdditionalTimeMs" value="15000" />
    <add key="LogLevel" value="INFO" />
    <add key="EnableSizeRotation" value="true" />
    <add key="LogRotationSizeMB" value="10" />
    <add key="LogRollingInterval" value="Daily" />
    <add key="MaxBackupLogFiles" value="10" />
    <add key="UseLocalTimeForRotation" value="true" />
    <add key="EnableEventLog" value="true" />
  </appSettings>
</configuration>
```

## See Also
* [Logging & Log Rotation](./Logging-&-Log-Rotation)
* [Servy Manager](./Servy-Manager)
* [Installation Guide](./Installation-Guide)

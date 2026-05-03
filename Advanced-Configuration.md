This guide explains how to fine-tune the Servy ecosystem, from app refresh rates to advanced log rotation strategies.


## Table of Contents

1.  [File Locations & Prerequisites](#file-locations--prerequisites)
1.  [Logging Configuration](#logging-configuration)
1.  [Settings Reference](#settings-reference)
    1.  [General Logging](#general-logging)
    1.  [Servy Windows Service](#servy-windows-service)
    1.  [Manager App Settings](#manager-app-settings)
1.  [Build Configuration Examples](#build-configuration-examples)
1.  [See Also](#see-also)


## File Locations & Prerequisites

### Prerequisites

  * **Administrator Privileges**: You must run your text editor (Notepad++, VS Code, etc.) as an **Administrator** to save changes to `%ProgramFiles%` or `%ProgramData%`.
  * **Restart Required**: Changes to `.json` or `.config` files require a restart of the associated application or service to take effect.

### Where to Find Settings

| Component | Modern Build (.NET 10+) | Legacy Build (.NET 4.8) |
| :--- | :--- | :--- |
| **Desktop App** | `%ProgramFiles%\Servy\appsettings.json` | `...\Servy.exe.config` |
| **CLI** | `%ProgramFiles%\Servy\appsettings.cli.json` | `...\Servy.CLI.exe.config` |
| **Manager App** | `%ProgramFiles%\Servy\appsettings.manager.json` | `...\Servy.Manager.exe.config` |
| **Windows Service** | `%ProgramData%\Servy\appsettings.json` | `...\Servy.Service.Net48.exe.config` |
| **Restarter** | `%ProgramData%\Servy\appsettings.restarter.json` |  `...\Servy.Restarter.Net48.exe.config` |


## Logging Configuration

Servy uses a dual-channel logging engine that writes to both the Windows Event Log (high-level monitoring) and local flat files (detailed diagnostics).

All components write their logs to: `%ProgramData%\Servy\logs\`

### Log File Map

| Component | Log File Name |
| :--- | :--- |
| **Desktop App** | `Servy.log` |
| **CLI** | `Servy.CLI.log` |
| **Manager App** | `Servy.Manager.log` |
| **Windows Service** | `Servy.Service.log` |
| **Restarter** | `Servy.Restarter.log` |

### Logging Levels (`LogLevel`)

Determines the verbosity of the output. Values are case-insensitive.

| Level | Target | Description |
| :--- | :--- | :--- |
| **DEBUG** | **File Only** | Most verbose; logs internal state and heartbeats. Not recommended for production use. |
| **INFO** | **Both** | **(Default)** Logs major milestones (starts, stops, config changes). |
| **WARN** | **Both** | Logs non-fatal issues like slow shutdowns or configuration typos. |
| **ERROR** | **Both** | Logs critical failures, crashes, or access denied errors. |
| **NONE** | **None** | Disables the logging engine entirely. |

### Log Rolling Interval (`LogRollingInterval`)
<!--
> [!Note]
> `LogRollingInterval` is available starting from Servy v7.8.
-->
Determines how often a new log file is created.

> [!Important]
> **Size Rotation Precedence**: The `LogRotationSizeMB` limit always takes precedence. If the log reaches the size limit (e.g., 10MB) before the time interval (e.g., `Monthly`), it will rotate immediately to prevent disk overflow.

  * `Daily`: Rotates at midnight local time.
  * `Weekly`: Rotates once per calendar week (ISO 8601, starting on Monday).
  * `Monthly`: Rotates on the first day of every month.
  * `None`: `(Default)` Files only rotate when they hit the size limit.


## Settings Reference

### General Logging

  * `LogLevel`: (Default: `INFO`) verbosity of the output.
  * `LogRotationSizeMB`: (Default: `10`) Max size in MB before a file is archived.
  * `LogRollingInterval`: (Default: `NONE`) Periodic rotation (Daily, Weekly, Monthly).
  * `MaxBackupLogFiles`: (Default: `10`) Maximum number of backup log files to keep. Set to 0 for unlimited.
  * `EnableEventLog`: (`true`/`false`) Mirrors logs to the Windows Event Log (available for Servy Windows Service wrapper only).
  * `UseLocalTimeForRotation`: (`true`/`false`) Whether to use local time or UTC for local logs (Default: UTC).
<!--
> [!Note]
> The CLI and Desktop App do not provide the `EnableEventLog` setting; all other components do, particularly the Servy Windows Service. Setting this in the CLI or Desktop App configuration has no effect and will be ignored.
-->

> [!Warning]
> If `EnableEventLog` is set to `false`, the "Event Logs" tab in the Manager App will appear empty.

### Servy Windows Service
* `Timing:WaitChunkMs`: (Default: `5000`) The interval, in milliseconds, at which the launcher checks the process status and invokes the OnScmHeartbeat.
* `Timing:ScmAdditionalTimeMs`: (Default: `15000`) Additional time, in milliseconds, used for Service Control Manager (SCM) operations.

**appsettings.json:**
```json
{
  "Timing": {
    "WaitChunkMs": 5000,
    "ScmAdditionalTimeMs": 15000
  },
  "LogLevel": "INFO",
  "EnableEventLog": true,
  "LogRotationSizeMB": 10,
  "LogRollingInterval": "NONE",
  "MaxBackupLogFiles": 10,
  "UseLocalTimeForRotation": false
}

```
**Servy.Service.Net48.exe.config:**
```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <add key="Timing:WaitChunkMs" value="5000" />
    <add key="Timing:ScmAdditionalTimeMs" value="15000" />
    <add key="LogLevel" value="INFO" />
    <add key="EnableEventLog" value="true" />
    <add key="LogRotationSizeMB" value="10" />
    <add key="LogRollingInterval" value="NONE" />
    <add key="MaxBackupLogFiles" value="10" />
    <add key="UseLocalTimeForRotation" value="false" />
  </appSettings>
</configuration>
```

### Servy Restarter
* `RestartTimeoutSeconds`: (Default: `120`) Windows service restart timeout.

### Manager App Settings

  * `RefreshIntervalInSeconds`: (Default: `4`) Update frequency for the main service list.
  * `PerformanceRefreshIntervalInMs`: (Default: `800`) Frequency of CPU/RAM updates in the performance tab.
  * `ConsoleRefreshIntervalInMs`: (Default: `800`) Polling rate for new `stdout`/`stderr` from the wrapped process.
  * `ConsoleMaxLines`: (Default: `20000`) Maximum lines kept in the Console tab buffer.
  * `DependenciesRefreshIntervalInMs`: (Default: `800`) Frequency of updates for the dependency tree.
  * `LogsWindowDays`: (Default: `3`) Window period in days for the logs tab search.
  * `SearchDebounceDelayMs`: (Default: `300`) Delay in milliseconds to debounce search keystrokes before filtering in console tab.
  * `MaxBulkOperationParallelism`: (Default: `8`) Maximum number of concurrent Service Control Manager (SCM) operations permitted during bulk lifecycle tasks (start, stop, or restart). To prevent thread starvation and SCM contention, the actual degree of parallelism is throttled by a hardware-aware ceiling: `Math.Min(Environment.ProcessorCount * 2, MaxBulkOperationParallelism)`.

## Build Configuration Examples

### Modern Build (.NET 10.0+)

Example `appsettings.json`:

```json
{
  "LogLevel": "INFO",
  "EnableEventLog": true,
  "LogRotationSizeMB": 10,
  "LogRollingInterval": "Daily",
  "MaxBackupLogFiles": 10,
  "UseLocalTimeForRotation": true
}
```

### Legacy Build (.NET Framework 4.8)

Example `Servy.Service.Net48.exe.config`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <add key="LogLevel" value="INFO" />
    <add key="EnableEventLog" value="true" />
    <add key="LogRotationSizeMB" value="10" />
    <add key="LogRollingInterval" value="Daily" />
    <add key="MaxBackupLogFiles" value="10" />
    <add key="UseLocalTimeForRotation" value="true" />
  </appSettings>
</configuration>
```


## See Also

  * [Advanced Logging & Log Rotation](https://github.com/aelassas/servy/wiki/Logging-&-Log-Rotation)
  * [Troubleshooting Service Startup](https://github.com/aelassas/servy/wiki/Troubleshooting)


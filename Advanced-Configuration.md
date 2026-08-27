This guide explains how to fine-tune the Servy ecosystem, from application refresh rates to advanced log rotation strategies.

## Table of Contents

1. [File Locations & Prerequisites](#file-locations--prerequisites)
1. [Logging Configuration](#logging-configuration)
1. [Settings Reference](#settings-reference)
    1. [Shared Core Settings](#shared-core-settings)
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

The settings below apply to the Windows service wrapper, restarter, desktop app, manager app, and CLI. Use them when you need to fine-tune logging, refresh behavior, or operational limits for a specific component.

### Shared Core Settings

These settings configure data storage and encryption locations across the Servy ecosystem. Every Servy component reads these keys.

> [!CAUTION]
> **Cross-Component Agreement & Path Formatting**
>
> * **Absolute Paths Required:** In JSON configuration files, environment variables like `%ProgramData%` are not automatically expanded in connection strings. Always specify fully qualified absolute paths (e.g., `C:\\ProgramData\\Servy\\db\\Servy.db`) and escape backslashes (`\\\\`).
> * **Consistency:** If you override any of these settings, **you must apply the exact same values across all components** (`appsettings.service.json`, `appsettings.restarter.json`, `appsettings.desktop.json`, `appsettings.manager.json`, and `appsettings.cli.json`).

| Setting | Default Example | Description |
| :--- | :--- | :--- |
| `ConnectionStrings:DefaultConnection` | `Data Source=C:\ProgramData\Servy\db\Servy.db;Busy Timeout=5000;Journal Mode=WAL;Pooling=True;` | SQLite connection string. Configures database location, connection pooling, and WAL mode parameters. |
| `Security:AESKeyFilePath` | `C:\ProgramData\Servy\security\aes_key.dat` | Absolute path to the AES encryption key file used to protect sensitive service credentials. |
| `Security:AESIVFilePath` | `C:\ProgramData\Servy\security\aes_iv.dat` | **(Legacy)** Absolute path to the static AES Initialization Vector (IV) file used by the v1 cipher format (Servy < 6.5). Unused in current builds (`AllowLegacyV1Decryption = false`). |

Here's a sample `appsettings.service.json`:
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Data Source=C:\\ProgramData\\Servy\\db\\Servy.db;Busy Timeout=5000;Journal Mode=WAL;Pooling=True;"
  },
  "Security": {
    "AESKeyFilePath": "C:\\ProgramData\\Servy\\security\\aes_key.dat"
  },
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

Here's a sample `Servy.Service.Net48.exe.config`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <!-- Shared Core Settings -->
    <add key="DefaultConnection" value="Data Source=C:\ProgramData\Servy\db\Servy.db;Busy Timeout=5000;Journal Mode=WAL;Pooling=True;" />
    <add key="Security:AESKeyFilePath" value="C:\ProgramData\Servy\security\aes_key.dat" />

    <!-- Timing Configurations -->
    <add key="Timing:WaitChunkMs" value="5000" />
    <add key="Timing:ScmAdditionalTimeMs" value="15000" />

    <!-- Logging Configurations -->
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

### General Logging

| Setting | Default | Description |
| :--- | :--- | :--- |
| `LogLevel` | `INFO` | Verbosity of the output. |
| `EnableSizeRotation` | `true` | Enables size-based log rotation for internal log files. When disabled, `LogRotationSizeMB` has no effect (available from v9.4+). |
| `LogRotationSizeMB` | `10` | Maximum log file size in MB before a file is archived. Requires `EnableSizeRotation` to be `true`. Must be greater than `0`; `0` or a negative value is silently replaced by the `10` MB default. To disable size-based rotation, set `EnableSizeRotation` to `false` instead. |
| `MaxBackupLogFiles` | `10` | Number of archived logs retained. Set to `0` for unlimited. |
| `EnableEventLog` | `true` | Controls whether Servy and the Windows Service infrastructure write to the Windows Event Log. |
| `UseLocalTimeForRotation` | `false` | Uses local system time instead of UTC when determining date-based log rotation boundaries. |
| `LogRollingInterval` | `None` | Date-based rotation interval: `Daily`, `Weekly`, `Monthly`, or `None`. See the Log Rolling Interval section above. Available from Servy v7.8+. |

> [!NOTE]
> The `EnableEventLog` setting is primarily respected by the **Servy Windows Service** wrapper and **Servy Windows Service Restarter** utility. Setting this in the **CLI**, **Desktop App**, or **Manager App** configuration has no effect.

> [!WARNING]
> **Side Effect of `EnableEventLog: false` on Service Failure Diagnostics**
>
> Setting `EnableEventLog` to `false` disables both Servy's event logger and the framework's automatic service state logging (`AutoLog = false`).
>
> When set to `false`, startup or shutdown failures (such as `SR.StartFailed`, `SR.StopFailed`, or `SR.ShutdownFailed`) will **not** generate entry logs in the Windows Event Viewer. In this state, critical diagnostic entries will only be captured in the local file logs under `%ProgramData%\Servy\logs\`.

### Servy Windows Service

| Setting | Default | Description |
| :--- | :--- | :--- |
| `Timing:WaitChunkMs` | `5000` | Granularity, in milliseconds, of the wait loop used while running synchronous **pre-launch / pre-stop hooks**. It controls how often the wait is sliced to check for cancellation or timeout, and does not control health-check frequency. |
| `Timing:ScmAdditionalTimeMs` | `15000` | Additional buffer time, in milliseconds, added to Service Control Manager (SCM) operations to prevent premature timeouts. |

### Restarter Settings

| Setting | Default | Description |
| :--- | :--- | :--- |
| `RestartTimeoutSeconds` | `120` | Maximum time, in seconds, that the Restarter waits for the service to stop and start again before giving up. Bounded to `[1, 86400]`. **Values above 240 are not reachable in practice:** the Servy host service force-kills `Servy.Restarter.exe` after 240 seconds (4 minutes), and the Restarter logs a warning at startup when the configured value exceeds it. |
| `General Logging` | - | Uses the settings from the **General Logging** section above. |

### Desktop App Settings

| Setting | Default | Description |
| :--- | :--- | :--- |
| `ManagerAppPublishPath` | `.\Servy.Manager.exe` | Path to the Servy Manager app launched from the Desktop app. Resolved relative to the Desktop app's base directory if not absolute. |
| `General Logging` | - | Uses the settings from the **General Logging** section above. |

### Manager App Settings

| Setting | Default | Description |
| :--- | :--- | :--- |
| `RefreshIntervalInSeconds` | `4` | Refresh interval, in seconds, for the main service list. Bounded to `[1, 3600]`. |
| `PerformanceRefreshIntervalInMs` | `800` | Frequency, in milliseconds, of CPU/RAM graph updates. Bounded to `[100, 300000]`. |
| `ConsoleRefreshIntervalInMs` | `800` | Polling rate, in milliseconds, for `stdout`/`stderr` updates in the Console tab. Bounded to `[100, 300000]`. |
| `ConsoleMaxLines` | `20000` | Maximum number of `stdout`/`stderr` lines retained in the Console tab buffer. Bounded to `[100, 40000]`. |
| `DependenciesRefreshIntervalInMs` | `800` | Polling rate, in milliseconds, for the Dependencies tab. Bounded to `[100, 300000]`. |
| `MaxBulkOperationParallelism` | `8` | Maximum concurrent SCM operations during bulk tasks. Bounded to `[1, 64]`. |
| `SearchDebounceDelayMs` | `300` | Debounce window, in milliseconds, before the search box re-runs the filter in the Console tab. Bounded to `[100, 2000]`. |
| `LogsWindowDays` | `3` | Number of days of Windows Event Log history shown in the Logs tab. Bounded to `[1, 30]`. |
| `DesktopAppPublishPath` | `.\Servy.exe` | Path to the Servy desktop app launched from the Manager. Resolved relative to the Manager's base directory if not absolute. |
| `General Logging` | - | Uses the settings from the **General Logging** section above. |

> [!NOTE]
> To prevent SCM contention, the actual bulk-operation parallelism is capped by: `Math.Max(1, Math.Min(Environment.ProcessorCount * 2, MaxBulkOperationParallelism))`.

### CLI Settings

| Setting | Default | Description |
| :--- | :--- | :--- |
| `General Logging` | - | Uses the settings from the **General Logging** section above. |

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

## Table of Contents

1. [Introduction](#introduction)
1. [File Locations & Prerequisites](#file-locations--prerequisites)
   1. [Prerequisites](#prerequisites)
   1. [Where to Find Settings](#where-to-find-settings)
1. [Logging Configuration](#logging-configuration)
   1. [Logging Levels (`LogLevel`)](#logging-levels-loglevel)
   1. [Log Rolling Interval (`LogRollingInterval`)](#log-rolling-interval-logrollinginterval)
1. [Settings Reference](#settings-reference)
   1. [Shared Core Settings](#shared-core-settings)
   1. [General Logging](#general-logging)
   1. [Servy Windows Service](#servy-windows-service)
   1. [Servy Host Service](#servy-host-service)
   1. [Restarter Settings](#restarter-settings)
   1. [Desktop App Settings](#desktop-app-settings)
   1. [Manager App Settings](#manager-app-settings)
   1. [CLI Settings](#cli-settings)
1. [Build Configuration Examples](#build-configuration-examples)
   1. [Modern Build (.NET 10.0+)](#modern-build-net-100)
   1. [Legacy Build (.NET Framework 4.8)](#legacy-build-net-framework-48)
   1. [Servy Host Service (.NET 10.0+ and .NET Framework 4.8)](#servy-host-service-net-100-and-net-framework-48)
1. [See Also](#see-also)

## Introduction

This guide explains how to fine-tune the Servy ecosystem, from application refresh rates to advanced log rotation strategies.

## File Locations & Prerequisites

### Prerequisites
* **Administrator Privileges**: You must run your text editor (e.g., VS Code, Notepad++) as an **Administrator** to save changes to `%ProgramFiles%` or `%ProgramData%`.
* **Restart Required**: Changes to configuration files do not take effect dynamically. You must restart the associated application (Desktop/Manager) or the Windows Service (via SCM or CLI) for changes to apply.

### Where to Find Settings

| Component | Modern Build (.NET 10.0+) | Legacy Build (.NET 4.8) |
| :--- | :--- | :--- |
| **Windows Service** | `%ProgramData%\Servy\appsettings.service.json` | `...\Servy.Service.Net48.exe.config` |
| **Windows Service (CLI)** | `%ProgramData%\Servy\appsettings.service.json` | `...\Servy.Service.CLI.Net48.exe.config` |
| **Servy Host Service** | `%ProgramData%\Servy\appsettings.host.json` | `...\Servy.Host.Net48.exe.config` |
| **Restarter** | `%ProgramData%\Servy\appsettings.restarter.json` | `...\Servy.Restarter.Net48.exe.config` |
| **Desktop App** | `%ProgramFiles%\Servy\appsettings.desktop.json` | `...\Servy.exe.config` |
| **Manager App** | `%ProgramFiles%\Servy\appsettings.manager.json` | `...\Servy.Manager.exe.config` |
| **CLI** | `%ProgramFiles%\Servy\appsettings.cli.json` | `...\servy-cli.exe.config` |

> [!NOTE]
> For Servy v8.7 and below, the settings file for the desktop app and service is named `appsettings.json`. For Servy v8.8+, refer to the table above.

## Logging Configuration

The Servy Windows service wrapper, the Servy host service and the Restarter write to both the **Windows Event Log** (for high-level monitoring) and **local flat files** (for detailed diagnostics). The Desktop App, Servy Manager and the CLI write their log to a local file only.

**Log Directory:** `%ProgramData%\Servy\logs\`

> [!NOTE]
> The log directory is inside the Servy vault, which only `SYSTEM` and `Administrators` can access. Open the log files from an elevated editor or PowerShell session; access granted through Windows Explorer's **Continue** prompt is removed the next time the Desktop App or Servy Manager starts. See [Why does my editor show "not authorized" / "Access is denied" for `%ProgramData%\Servy\logs`?](./FAQ#why-does-my-editor-show-not-authorized--access-is-denied-for-programdataservylogs-after-opening-servy-or-servy-manager)

### Logging Levels (`LogLevel`)
Determines output verbosity. Values are case-insensitive.

| Level | Target | Description |
| :--- | :--- | :--- |
| **DEBUG** | **File Only** | Most verbose; logs internal state and heartbeats. Not recommended for production. |
| **INFO** | **Both** | **(Default)** Logs major milestones (starts, stops, configuration changes). |
| **WARN** | **Both** | Logs non-fatal issues like slow shutdowns or configuration typos. |
| **ERROR** | **Both** | Logs critical failures, crashes, or access denied errors. |
| **NONE** | **None** | Disables the logging engine entirely. |

The **Target** column applies to the three services. In the Desktop App, Manager and CLI every level is written to the log file only.

### Log Rolling Interval (`LogRollingInterval`)
Determines how often a new log file is created. Available from Servy v7.8+.

> [!IMPORTANT]
> **Size Rotation Precedence**: The `LogRotationSizeMB` limit always takes precedence. If a log reaches the size limit (e.g., 10MB) before the time interval (e.g., `Monthly`), it will rotate immediately to prevent disk overflow.

* `Daily`: Rotates at the start of each new calendar day. **Defaults to UTC**; set
    `UseLocalTimeForRotation: true` to rotate at midnight in the server's local time.
* `Weekly`: Rotates when the week number changes, with weeks starting on Monday and week 1
    being the first week with at least four days in the new year (.NET `FirstFourDayWeek`).
    This is close to ISO 8601 but not identical: the last days of December keep week 52 or 53,
    so a week that spans 1 January also rotates on 1 January. **Defaults to UTC**; set
    `UseLocalTimeForRotation: true` to use local time.
* `Monthly`: Rotates on the first day of every calendar month. **Defaults to UTC**;
    set `UseLocalTimeForRotation: true` to use local time.
* `None`: **(Default)** Files only rotate when they hit the size limit.

## Settings Reference

The settings below apply to the Windows service wrapper, the Servy host service, the restarter, the desktop app, the manager app, and the CLI. Use them when you need to fine-tune logging, refresh behavior, or operational limits for a specific component.

### Shared Core Settings

Servy keeps one configuration database and one encryption key for all its components. The Servy host service, the desktop app, the manager app and the CLI open them; since v10.2 the Windows service wrapper and the restarter do not, and get what they need from the Servy host service. Starting from v10.2 their locations are **fixed and read-only**: they always live in the Servy vault, `%ProgramData%\Servy`, which is the only folder whose permissions Servy hardens (see [Executable Permission Hardening](./Security#executable-permission-hardening)). A database or key stored anywhere else would not get those permissions.

The keys below were configurable up to v10.1. Since v10.2 Servy **ignores** them if they are present in a settings file (`appsettings.*.json` in the .NET 10 build, `*.exe.config` in the .NET Framework 4.8 build), and logs a warning naming the key and the settings file when one of them is still set. Remove the entry to silence the warning.

| Setting (ignored since v10.2) | Fixed value | Description |
| :--- | :--- | :--- |
| `ConnectionStrings:DefaultConnection` (`DefaultConnection` in `.exe.config`) | `Data Source=%ProgramData%\Servy\db\Servy.db;BusyTimeout=5000;Journal Mode=WAL;Pooling=True;` | SQLite connection string of the configuration database. |
| `Security:AESKeyFilePath` | `%ProgramData%\Servy\security\aes_key.dat` | AES encryption key file used to protect sensitive service settings such as passwords. |
| `Security:AESIVFilePath` | `%ProgramData%\Servy\security\aes_iv.dat` | **(Legacy)** Static AES Initialization Vector (IV) file used by the v1 cipher format (Servy < 6.5). Unused in current builds (`AllowLegacyV1Decryption = false`). |

> [!IMPORTANT]
> **Upgrading from v10.1 or earlier with a custom location:** if you moved the database or the key with one of these settings, move the files back before you upgrade. Stop every Servy-managed service, close the desktop and manager apps, copy the database to `%ProgramData%\Servy\db\Servy.db` and the key to `%ProgramData%\Servy\security\aes_key.dat` (keep `aes_iv.dat` next to it if you have one), then upgrade. Otherwise v10.2 creates a new, empty database and a new key in the vault and does not see the services recorded in the old database. The key is bound to the machine, so this works only on the machine that created it; to move services to another machine, use [Backup, Restore & VM Cloning](./Backup-Restore-&-VM-Cloning).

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
> The `EnableEventLog` setting is respected by the **Servy Windows Service** wrapper, the **Servy host service** and the **Servy Windows Service Restarter** utility. Setting this in the **CLI**, **Desktop App**, or **Manager App** configuration has no effect.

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

### Servy Host Service

The `Servy` service (`Servy.Host.exe`, or `Servy.Host.Net48.exe` in the .NET Framework 4.8 build, see [Architecture](./Architecture#servyhost-servy-service)) reads its settings from the file next to its executable, `%ProgramData%\Servy`. The file is optional: when it is missing, every setting takes its default. It has no settings of its own beyond logging; the `Timing:*` settings above belong to the service wrapper and the host ignores them.

| Setting | Default | Description |
| :--- | :--- | :--- |
| `General Logging` | - | Uses the settings from the **General Logging** section above. The host writes `Servy.Host.log` to `%ProgramData%\Servy\logs\`. |

### Restarter Settings

| Setting | Default | Description |
| :--- | :--- | :--- |
| `RestartTimeoutSeconds` | `120` | Maximum time, in seconds, that the Restarter waits for the service to stop and start again before giving up. Bounded to `[1, 86400]`. **Values above 240 are not reachable in practice:** the service wrapper (`Servy.Service.exe`) that starts `Servy.Restarter.exe` force-kills it after 240 seconds (4 minutes), and the Restarter logs a warning at startup when the configured value exceeds it. |
| `General Logging` | - | Uses the settings from the **General Logging** section above. |

### Desktop App Settings

| Setting | Default | Description |
| :--- | :--- | :--- |
| `ManagerAppPublishPath` | `.\Servy.Manager.exe` | Path to the Servy Manager app launched from the Desktop app. A relative path is resolved against the Desktop app's directory. The resolved path must stay inside that directory: a path outside it, a UNC path, a path through a junction or symbolic link below that directory, or a target that is itself a link is refused, a `Security refusal` warning is written to `Servy.log`, and the Manager is treated as unavailable. The application directory itself may be a junction, as on a Scoop install (`apps\servy\current`). |
| `Language` | `system` | Display language of the Desktop app: `system` follows the Windows display language (French, German, Spanish, Italian, Simplified Chinese, Japanese and Korean display languages, regional variants such as `fr-CA`, `de-CH`, `es-MX`, `it-CH` or `ko-KR` included, get that language; a Traditional Chinese one (`zh-TW`, `zh-HK`, `zh-MO`, `zh-Hant`) gets Traditional Chinese; a Portuguese one gets Brazilian Portuguese for `pt-BR` and the neutral `pt`, and European Portuguese for `pt-PT` and every other region; every other one gets English), `en` is English, `fr` is French, `de` is German, `es` is Spanish, `pt-BR` is Brazilian Portuguese, `pt-PT` is European Portuguese, `it` is Italian, `zh-CN` is Simplified Chinese, `zh-TW` is Traditional Chinese, `ja` is Japanese and `ko` is Korean. The **Language** menu rewrites it, and so does the `--lang` command-line option (`Servy.exe --lang zh-CN`), which takes precedence over the stored value. The **Language** menu asks for confirmation and restarts the app to apply the change; a value edited by hand applies the next time the app starts. The Desktop app and the Manager share the language: the menu and `--lang` write it to the settings of both. A value edited by hand changes only the app whose file was edited, until one app opens the other: it then passes its own language with `--lang`, which the opened app saves for both. Set it in both files to keep the two apps in the same language. An unsupported value is treated as `system` and logged as a warning at startup. See [Display Language](Servy-Desktop-App#display-language). |
| `Theme` | `system` | Color theme of the Desktop app, .NET 10 build only: `system` follows the Windows app mode (light or dark), `light` and `dark` force that theme. Windows High Contrast always takes precedence. Case-insensitive; a missing or empty value means `system`, and any other value is treated as `system` and logged as a warning at startup. The Desktop app rewrites it when a theme is picked from its **Theme** menu, and writes the same value to the Manager settings file, see [Theme](Servy-Desktop-App#theme). The .NET Framework 4.8 build has no themes and ignores this key. |
| `ShowInfoDialogs` | `true` | Whether the Desktop app shows an information message after a service state change succeeds: service installed, removed, started, stopped or restarted. `false` turns these messages off; warnings, errors and confirmation prompts are always shown. Case-insensitive; a missing, empty or unrecognized value means `true`. The Desktop app rewrites it when **Settings > Show Info Dialogs** is checked or unchecked and the restart that applies it is confirmed, and writes the same value to the Manager settings file. See [Information Messages](Servy-Desktop-App#information-messages). |
| `MainWindowHeight` | `""` | Height of the Desktop app's main window in device-independent units, written with a dot as the decimal separator and at most two decimals, for example `700` or `812.5`. Only the height is kept: the width of the window is fixed, and its position is not stored, so Windows places the window as usual. The Desktop app rewrites it shortly (400 ms) after the user resizes the window, and when the window closes, whenever the height differs from the stored one; when the window is minimized or maximized, its normal height is saved. A height that is not a finite positive number is not saved. At the next start the stored height is fitted to the usable work area of the monitor (taskbar excluded, with a margin of 16), so it follows the current monitor and display scaling, and the window is moved up if needed to stay inside the work area; the minimum height of 480 is lowered on a smaller work area, down to 320. An empty or unreadable value, or one below 320, uses the default height: 810 on a monitor at least 1080 high, 680 otherwise. The **View > Reset window layout** menu item clears it. See [Window Height](Servy-Desktop-App#window-height). |
| `General Logging` | - | Uses the settings from the **General Logging** section above. |

### Manager App Settings

| Setting | Default | Description |
| :--- | :--- | :--- |
| `RefreshIntervalInSeconds` | `4` | Refresh interval, in seconds, for the main service list. Bounded to `[1, 3600]`. |
| `PerformanceRefreshIntervalInMs` | `800` | Frequency, in milliseconds, of CPU/RAM graph updates. Bounded to `[100, 300000]`. |
| `PerformanceMaxCachedServices` | `10` | Maximum number of services whose CPU and RAM graphs in the Performance tab are kept in memory while another service is shown. When the limit is passed, the least recently used one is dropped, and its graphs start again the next time it is selected. The service on screen does not count. `0` disables caching completely. A value outside `[0, 50]` is set to the nearest bound; a value that is not a valid whole number falls back to `10`. Both cases log a warning at startup; a missing or empty value uses `10` without one. The key is the same in `appsettings.manager.json` (.NET 10 build) and in the Manager's `.exe.config` file (.NET Framework 4.8 build). |
| `ConsoleRefreshIntervalInMs` | `800` | Polling rate, in milliseconds, for `stdout`/`stderr` updates in the Console tab. Bounded to `[100, 300000]`. |
| `ConsoleMaxLines` | `20000` | Maximum number of `stdout`/`stderr` lines retained in the Console tab buffer. Bounded to `[100, 40000]`. |
| `ConsoleMaxPausedServices` | `10` | Maximum number of services whose paused Console tab state (log lines, scroll position and selected logs) is kept in memory while another service is shown. When the limit is passed, the least recently used one is dropped, and that service opens with live output the next time it is selected. The service on screen does not count. Each state holds up to `ConsoleMaxLines` lines (`stdout` and `stderr` together), so a higher value can use more memory. `0` disables caching completely. Unlike most other numeric settings, a value outside `[0, 50]` is set to the nearest bound instead of the default; a value that is not a valid whole number falls back to `10`. Both cases log a warning at startup; a missing or empty value uses `10` without one. The key is the same in `appsettings.manager.json` (.NET 10 build) and in the Manager's `.exe.config` file (.NET Framework 4.8 build). |
| `DependenciesRefreshIntervalInMs` | `800` | Polling rate, in milliseconds, for the Dependencies tab. Bounded to `[100, 300000]`. |
| `DependenciesMaxCachedServices` | `100` | Maximum number of services whose expanded and collapsed nodes in the Dependencies tab are kept in memory while another service is shown. When the limit is passed, the least recently used one is dropped, and its tree opens in the default state the next time it is selected. The service on screen does not count. Only the state of the nodes is kept, never the dependencies: these are always read again. `0` disables caching completely. A value outside `[0, 1000]` is set to the nearest bound; a value that is not a valid whole number falls back to `100`. Both cases log a warning at startup; a missing or empty value uses `100` without one. The key is the same in `appsettings.manager.json` (.NET 10 build) and in the Manager's `.exe.config` file (.NET Framework 4.8 build). |
| `MaxBulkOperationParallelism` | `8` | Maximum concurrent SCM operations during bulk tasks. Bounded to `[1, 64]`. |
| `SearchDebounceDelayMs` | `300` | Debounce window, in milliseconds, before the search box re-runs the filter in the Console tab. Bounded to `[100, 2000]`. |
| `LogsWindowDays` | `3` | Number of days of Windows Event Log history shown in the Logs tab. Bounded to `[1, 30]`. |
| `DesktopAppPublishPath` | `.\Servy.exe` | Path to the Servy desktop app launched from the Manager. A relative path is resolved against the Manager's directory. The resolved path must stay inside that directory: a path outside it, a UNC path, a path through a junction or symbolic link below that directory, or a target that is itself a link is refused, a `Security refusal` warning is written to `Servy.Manager.log`, and the desktop app is treated as unavailable. The application directory itself may be a junction, as on a Scoop install (`apps\servy\current`). |
| `ServicesHiddenColumns` | `""` | Comma-separated list of services-grid column headers hidden in the Manager's Services tab, for example `Description,Log On As`. The Manager rewrites it when a column is shown or hidden from the column-header context menu; an empty value shows every column. Entries are matched case-insensitively against the English column header text (Display Name, Description, Status, Startup Type, Log On As, PID, CPU, RAM), whatever the display language is. The Display Name column is hidden by default: the first start of the Manager adds `Display Name` to this value. |
| `LogsHiddenColumns` | `""` | Comma-separated list of logs-grid column headers hidden in the Manager's Logs tab, for example `Event ID,Level`. The Manager rewrites it when a column is shown or hidden from the column-header context menu; an empty value shows every column. Entries are matched case-insensitively against the English column header text (`Time`, `Level`, `Event ID`), whatever the display language is. |
| `IsDisplayNameColumnMigrated` | `false` | One-time migration flag the Manager manages itself. While it is `false`, the next start adds `Display Name` to `ServicesHiddenColumns` and then sets it to `true`. There is no need to edit it; setting it back to `false` hides the Display Name column again on the next start. |
| `MainWindowPlacement` | `""` | Position, size and state of the Manager's main window, as `Left,Top,Width,Height,State`, for example `120,80,1200,700,Normal`. The four numbers are the bounds of the non-maximized window in device-independent units and `State` is `Normal` or `Maximized`. The Manager rewrites it shortly after the window is moved, resized, maximized or restored, and again when the window closes, and restores it at the next start, moved and resized if needed so the window fits the current screens and its minimum size of 1000 x 500. An empty or unreadable value starts the window at its default size of 1000 x 600. The **View > Reset window layout** menu item restores that default size, centers the window, resets the column widths of both grids and saves that layout in this setting and the two below. |
| `ServicesColumnWidths` | `""` | Column widths of the services grid in the Manager's Services tab, as a comma-separated list of `Header=Width` entries, for example `Name=180,Status=95`. The Manager rewrites it shortly after a column is resized, and again when the window closes, and restores it at the next start. Entries are matched case-insensitively against the English column header text (Name, Display Name, Description, Status, Startup Type, Log On As, PID, CPU, RAM), whatever the display language is; a hidden column keeps the width it had. An empty value uses the default widths, and an unreadable entry is ignored. |
| `LogsColumnWidths` | `""` | Column widths of the logs grid in the Manager's Logs tab, in the same `Header=Width` form, for example `Time=200,Level=100`. It covers the `Time`, `Level` and `Event ID` columns; the `Message` column always fills the remaining width. The Manager rewrites it shortly after a column is resized, and again when the window closes, provided the Logs tab was opened in that session. An empty value uses the default widths. |
| `Language` | `system` | Display language of the Manager app: `system` follows the Windows display language (French, German, Spanish, Italian, Simplified Chinese, Japanese and Korean display languages, regional variants such as `fr-CA`, `de-CH`, `es-MX`, `it-CH` or `ko-KR` included, get that language; a Traditional Chinese one (`zh-TW`, `zh-HK`, `zh-MO`, `zh-Hant`) gets Traditional Chinese; a Portuguese one gets Brazilian Portuguese for `pt-BR` and the neutral `pt`, and European Portuguese for `pt-PT` and every other region; every other one gets English), `en` is English, `fr` is French, `de` is German, `es` is Spanish, `pt-BR` is Brazilian Portuguese, `pt-PT` is European Portuguese, `it` is Italian, `zh-CN` is Simplified Chinese, `zh-TW` is Traditional Chinese, `ja` is Japanese and `ko` is Korean. The **Language** menu rewrites it, and so does the `--lang` command-line option (`Servy.Manager.exe --lang zh-CN`), which takes precedence over the stored value. The **Language** menu asks for confirmation and restarts the app to apply the change; a value edited by hand applies the next time the app starts. The Desktop app and the Manager share the language: the menu and `--lang` write it to the settings of both. A value edited by hand changes only the app whose file was edited, until one app opens the other: it then passes its own language with `--lang`, which the opened app saves for both. Set it in both files to keep the two apps in the same language. An unsupported value is treated as `system` and logged as a warning at startup. See [Display Language](Servy-Manager#display-language). |
| `Theme` | `system` | Color theme of the Manager app, .NET 10 build only: `system` follows the Windows app mode (light or dark), `light` and `dark` force that theme. Windows High Contrast always takes precedence. Case-insensitive; a missing or empty value means `system`, and any other value is treated as `system` and logged as a warning at startup. The Manager app rewrites it when a theme is picked from its **Theme** menu, and writes the same value to the Desktop app settings file, see [Theme](Servy-Manager#theme). The .NET Framework 4.8 build has no themes and ignores this key. |
| `ShowInfoDialogs` | `true` | Whether the Manager app shows an information message after a service state change succeeds: service installed, started, stopped or restarted, and the summary of a bulk operation that succeeded. `false` turns these messages off; warnings, errors and confirmation prompts are always shown. Case-insensitive; a missing, empty or unrecognized value means `true`. The Manager app rewrites it when **Settings > Show Info Dialogs** is checked or unchecked and the restart that applies it is confirmed, and writes the same value to the Desktop app settings file. See [Information Messages](Servy-Manager#information-messages). |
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

### Servy Host Service (.NET 10.0+ and .NET Framework 4.8)

**Modern build file:** `%ProgramData%\Servy\appsettings.host.json`
```json
{
  "LogLevel": "INFO",
  "EnableSizeRotation": true,
  "LogRotationSizeMB": 10,
  "LogRollingInterval": "None",
  "MaxBackupLogFiles": 10,
  "UseLocalTimeForRotation": false,
  "EnableEventLog": true
}
```

**Legacy build file:** `%ProgramData%\Servy\Servy.Host.Net48.exe.config`
```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <add key="LogLevel" value="INFO" />
    <add key="EnableSizeRotation" value="true" />
    <add key="LogRotationSizeMB" value="10" />
    <add key="LogRollingInterval" value="None" />
    <add key="MaxBackupLogFiles" value="10" />
    <add key="UseLocalTimeForRotation" value="false" />
    <add key="EnableEventLog" value="true" />
  </appSettings>
</configuration>
```

## See Also
* [Logging & Log Rotation](./Logging-&-Log-Rotation)
* [Servy Manager](./Servy-Manager)
* [Installation Guide](./Installation-Guide)

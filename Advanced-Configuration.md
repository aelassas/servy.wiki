

## Table of Contents

1.  [Introduction](#introduction)
1.  [Prerequisites](#prerequisites)
1.  [Logging Levels](#logging-levels)
1.  [Settings Detail](#settings-detail)
1.  [.NET 10.0+ Build Configuration](#net-100-build)
1.  [.NET Framework 4.8 Build Configuration](#net-framework-48-build)

## Introduction

While the **Servy Manager** provides a graphical interface for most operations, certain low-level behaviors such as UI refresh rates, log verbosity, and console buffer limits can be fine-tuned through configuration files. This guide details the manual adjustment of these parameters.

## Prerequisites

  * **Administrator Privileges**: Modifying files within `%ProgramFiles%` or `%ProgramData%` requires an elevated text editor.
  * **Installation Path**: This guide assumes the default installation directory is `%ProgramFiles%\Servy`.
  * **Log Location**: Internal diagnostic logs for all Servy components are stored in `%ProgramData%\Servy\logs`.

## Logging Levels

Servy uses a granular logging system to help troubleshoot service behavior. The `LogLevel` key accepts the following values (case-insensitive). 

### Storage Strategy
* **Dual-Channel (INFO, WARN, ERROR):** Written to both the **Windows Event Log** (Source: `Servy`) and local log files in `%ProgramData%\Servy\logs`. This allows for high-level monitoring via Event Viewer while maintaining detailed local records.
* **File-Only (DEBUG):** To prevent cluttering the Windows Event Log, `DEBUG` entries are written **exclusively** to the local log files.
* **No Logging (NONE):** Disables the logging engine entirely.

| Level | Description |
| :--- | :--- |
| **DEBUG** | **(File Only)** Most verbose; logs internal state changes, detailed process heartbeats, and low-level threading info. |
| **INFO** | **(Default)** Logs major operational milestones such as service starts, stops, and configuration changes. |
| **WARN** | Logs non-fatal issues, such as a process taking longer than expected to stop or minor configuration typos. |
| **ERROR** | Logs critical failures, including process crashes, access denied errors, or failed service dependencies. |
| **NONE** | **Disables all logging.** No log files or Windows Event Log entries will be created or updated. |


## Settings Detail

### General Logging Settings

These settings apply to all Servy components:

  * **LogLevel**: Sets the verbosity of the internal logs.
  * **EnableEventLog**: Specifies whether logs are mirrored to the Windows Event Log. Default is `true`. If set to `false` especially for the wrapper service in `%ProgramData%\Servy\appsettings.json`, logs will be written to local files only. Be aware that the Event Logs viewer within the Servy Manager UI will be empty, as it relies specifically on the Windows Event Log provider to display data.
  * **LogRotationSizeMB**: Defines the maximum size (in Megabytes) a log file can reach before the rotation engine renames it and starts a new file. Default is **10**.

### Manager App Settings

The following settings are specific to the **Servy Manager** UI:

  * **RefreshIntervalInSeconds**: Controls how often the main service status (Running, Stopped, Paused) is polled from the system.
  * **PerformanceRefreshIntervalInMs**: The frequency of CPU and Memory usage updates in the performance monitoring tab.
  * **ConsoleRefreshIntervalInMs**: Determines the polling rate for new standard output (stdout) and error (stderr) data from the wrapped process.
  * **ConsoleMaxLines**: Limits the number of lines kept in the UI console buffer to prevent excessive memory consumption.
  * **DependenciesRefreshIntervalInMs**: Controls the update frequency for the service dependencies tree view.

## .NET 10.0+ Build

Modern builds use `appsettings.json` files for configuration.

### Desktop App

`%ProgramFiles%\Servy\appsettings.json`

```json
{
  "LogLevel": "INFO",
  "LogRotationSizeMB": 10
}
```

### CLI

`%ProgramFiles%\Servy\appsettings.cli.json`

```json
{
  "LogLevel": "INFO",
  "LogRotationSizeMB": 10
}
```

### Manager App

`%ProgramFiles%\Servy\appsettings.manager.json`

```json
{
  "RefreshIntervalInSeconds": 4,
  "PerformanceRefreshIntervalInMs": 800,
  "ConsoleRefreshIntervalInMs": 800,
  "ConsoleMaxLines": 20000,
  "DependenciesRefreshIntervalInMs": 800,
  "LogLevel": "INFO",
  "EnableEventLog": true,
  "LogRotationSizeMB": 10
}
```

### Windows Service

`%ProgramData%\Servy\appsettings.json`

```json
{
  "LogLevel": "INFO",
  "EnableEventLog": true,
  "LogRotationSizeMB": 10
}
```

### Restarter

`%ProgramData%\Servy\appsettings.restarter.json`

```json
{
  "LogLevel": "INFO",
  "EnableEventLog": true,
  "LogRotationSizeMB": 10
}
```

## .NET Framework 4.8 Build

Legacy builds utilize standard XML-based `.config` files.

### Desktop App

`%ProgramFiles%\Servy\Servy.exe.config`

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <add key="LogLevel" value="INFO" />
    <add key="LogRotationSizeMB" value="10" />
  </appSettings>
</configuration>
```

### CLI

`%ProgramFiles%\Servy\Servy.CLI.exe.config`

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <add key="LogLevel" value="INFO" />
    <add key="LogRotationSizeMB" value="10" />
  </appSettings>
</configuration>
```

### Manager App

`%ProgramFiles%\Servy\Servy.Manager.exe.config`

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <add key="RefreshIntervalInSeconds" value="4" />
    <add key="PerformanceRefreshIntervalInMs" value="800" />
    <add key="ConsoleRefreshIntervalInMs" value="800" />
    <add key="ConsoleMaxLines" value="20000" />
    <add key="DependenciesRefreshIntervalInMs" value="800" />
    <add key="LogLevel" value="INFO" />
    <add key="EnableEventLog" value="true" />
    <add key="LogRotationSizeMB" value="10" />
  </appSettings>
</configuration>
```

### Windows Service

`%ProgramData%\Servy\Servy.Service.Net48.exe.config`  
`%ProgramData%\Servy\Servy.Service.Net48.CLI.exe.config`

```xml
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <appSettings>
    <add key="LogLevel" value="INFO" />
    <add key="EnableEventLog" value="true" />
    <add key="LogRotationSizeMB" value="10" />
  </appSettings>
</configuration>
```

### Restarter

The restarter (`%ProgramData%\Servy\Servy.Restarter.Net48.exe`) does not have logging in the .NET Framework 4.8 build.




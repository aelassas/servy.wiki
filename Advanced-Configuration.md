
## Table of Contents

1.  [Introduction](#introduction)
2.  [Prerequisites](#prerequisites)
3.  [Logging Levels](#logging-levels)
4.  [.NET 10.0+ Build Configuration](#net-100-build)
5.  [.NET Framework 4.8 Build Configuration](#net-framework-48-build)
6.  [Manager App Settings Detail](#manager-app-settings-detail)

## Introduction

While the **Servy Manager** provides a graphical interface for most operations, certain low-level behaviors such as UI refresh rates, log verbosity, and console buffer limits can be fine-tuned through configuration files. This guide details the manual adjustment of these parameters.

## Prerequisites

* **Administrator Privileges**: Modifying files within `%ProgramFiles%` or `%ProgramData%` requires an elevated text editor.
* **Installation Path**: This guide assumes the default installation directory is `%ProgramFiles%\Servy`.
* **Log Location**: Internal diagnostic logs for all Servy components are stored in `%ProgramData%\Servy\logs`.

## Logging Levels

Servy uses a granular logging system to help troubleshoot service behavior. The `LogLevel` key accepts the following values (case-insensitive):

| Level | Description |
| :--- | :--- |
| **DEBUG** | Most verbose; logs internal state changes and detailed process. |
| **INFO** | Default level; logs service starts, stops, and major configuration changes. |
| **WARN** | Logs non-fatal issues, such as a process taking longer than expected to stop. |
| **ERROR** | Logs critical failures, such as process crashes or access denied errors. |

## .NET 10.0+ Build

Modern builds use `appsettings.json` files for configuration.

### Desktop App

`%ProgramFiles%\Servy\appsettings.json`

```json
{
  "LogLevel": "INFO"
}
```

### CLI

`%ProgramFiles%\Servy\appsettings.cli.json`

```json
{
  "LogLevel": "INFO"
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
  "LogLevel": "INFO"
}
```

### Windows Service

`%ProgramData%\Servy\appsettings.json`

```json
{
  "LogLevel": "INFO"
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
  </appSettings>
</configuration>
```

## Manager App Settings Detail

The following settings are specific to the **Servy Manager** and impact the UI responsiveness and memory usage:

  * **RefreshIntervalInSeconds**: Controls how often the main service status (Running, Stopped, Paused) is polled from the system.
  * **PerformanceRefreshIntervalInMs**: The frequency of CPU and Memory usage updates in the performance monitoring tab.
  * **ConsoleRefreshIntervalInMs**: Determines the polling rate for new standard output (stdout) and error (stderr) data from the wrapped process.
  * **ConsoleMaxLines**: To prevent excessive memory consumption during high-volume logging, this limits the number of lines kept in the UI console buffer.
  * **DependenciesRefreshIntervalInMs**: Controls the update frequency for the service dependencies tree view.
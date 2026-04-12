
## Table of Contents

1. [Introduction](#introduction)
2. [Logs in Servy Manager](#logs-in-servy-manager)
3. [Event IDs](#event-ids)
4. [Internal Servy Logs](#internal-servy-logs)
5. [Logging Settings](#logging-settings)
6. [CLI Options](#cli-options)
7. [CLI Example](#cli-example)
8. [PowerShell Options](#powershell-options)
9. [PowerShell Example](#powershell-example)


## Introduction

Servy provides flexible logging to monitor your services in real time, capturing both important events in Windows Event Logs as well as standard output and error streams (`stdout`/`stderr`). Logs can be viewed in Servy Manager, filtered by level, date, or keyword, and optionally rotated to prevent disk space issues.


## Logs in Servy Manager

<img alt="servy-gui-logs" src="https://github.com/user-attachments/assets/53eba82a-a879-4aa6-8af8-68928fa5aa5a" />

- Important events are logged in **Windows Event Viewer** and can be browsed from **Servy Manager**.
- **Logs Tab**: Quickly search logs by log level, date, and keyword for easy monitoring and troubleshooting.
- **Message Format**: Each log entry starts with `[ServiceName]` followed by the message.  
  - Example: `[MyService] Health monitoring started.`


## Event IDs

Servy assigns specific **Event IDs** to distinguish between types of service logs. These IDs are recorded in **Windows Event Viewer** and are useful for filtering, searching, and automation.

| Level   | Event ID | Description |
|--------|--------|------------|
| Info   | 1000   | Informational events such as service start or health checks. Example: `[MyService] Health monitoring started.` |
| Warning| 2000   | Potential issues that do not stop the service. Example: `[MyService] Performing recovery action 'RestartService' (1/3).` |
| Error  | 3000   | Critical errors such as crashes or failures. Example: `[MyService] Recovery disabled and child process failed. Stopping service.` |

**Note:** Event IDs are per event type, not unique per entry.


## Internal Servy Logs

Servy uses a dual-channel logging engine that writes to both the Windows Event Log (high-level monitoring) and local flat files (detailed diagnostics).

All components write their logs to: `%ProgramData%\Servy\logs\`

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
| **Restarter** | `%ProgramData%\Servy\appsettings.restarter.json` | `...\Servy.Restarter.Net48.exe.config` |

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

Determines how often a new log file is created.

> **Important: Size Rotation Precedence**
> The `LogRotationSizeMB` limit always takes precedence. If the log reaches the size limit (e.g., 10MB) before the time interval (e.g., `Monthly`), it will rotate immediately to prevent disk overflow.

  * `Daily`: Rotates at midnight local time.
  * `Weekly`: Rotates once per calendar week (ISO 8601, starting on Monday).
  * `Monthly`: Rotates on the first day of every month.
  * `None`: `(Default)` Files only rotate when they hit the size limit.


### General Logging

  * `LogRotationSizeMB`: (Default: `10`) Max size in MB before a file is archived.
  * `LogRollingInterval`: (Default: `NONE`) Periodic rotation (Daily, Weekly, Monthly).
  * `EnableEventLog`: (`true`/`false`) Mirrors logs to the Windows Event Log.
  * `UseLocalTimeForRotation`: (`true`/`false`) Whether to use local time or UTC (Default: UTC).

## CLI Options

- `--stdout` – stdout log path  
- `--stderr` – stderr log path  
- `--enableSizeRotation`  
- `--rotationSize` – size in MB  
- `--enableDateRotation`  
- `--dateRotationType` – Daily, Weekly, Monthly  
- `--maxRotations` – number of files (0 = unlimited)  


## CLI Example

```powershell
servy-cli install `
  --name="My NodeJS Service" `
  --description="My NodeJS Server" `
  --path="C:\Program Files\nodejs\node.exe" `
  --startupDir="C:\Apps\App" `
  --params="C:\Apps\App\index.js" `
  --startupType="Automatic" `
  --priority="Normal" `
  --stdout="C:\Apps\App\stdout.log" `
  --stderr="C:\Apps\App\stderr.log" `
  --enableSizeRotation `
  --rotationSize="10"
  --maxRotations="5"
````


## PowerShell Options

* `-Stdout` (string)
* `-Stderr` (string)
* `-EnableSizeRotation` (switch)
* `-RotationSize` (int)
* `-EnableDateRotation` (switch)
* `-DateRotationType` (Daily, Weekly, Monthly)
* `-MaxRotations` (int, 0 = unlimited)


## PowerShell Example

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Quiet              = $true
    Name               = "My NodeJS Service"
    Description        = "My NodeJS Server"
    Path               = "C:\Program Files\nodejs\node.exe"
    StartupDir         = "C:\Apps\App"
    Params             = "C:\Apps\App\index.js"
    StartupType        = "Automatic"
    Priority           = "Normal"

    Stdout             = "C:\Apps\App\stdout.log"
    Stderr             = "C:\Apps\App\stderr.log"
    EnableSizeRotation = $true
    RotationSize       = 10
    MaxRotations       = 5
}

Install-ServyService @installParams
```


**Tip:** Combine log rotation with health monitoring and pre-launch scripts to avoid disk space issues.

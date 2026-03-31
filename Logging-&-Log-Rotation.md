## Table of Contents

1. [Introduction](#introduction)
1. [Logs in Servy Manager](#logs-in-servy-manager)
1. [Event IDs](#event-ids)
1. [Internal Servy Logs](#internal-servy-logs)
1. [Logging Settings](#logging-settings)
1. [CLI Options](#cli-options)
1. [CLI Example](#cli-example)
1. [PowerShell Options](#powershell-options)
1. [PowerShell Example](#powershell-example)

## Introduction

Servy provides flexible logging to monitor your services in real time, capturing both important events in Windows Event Logs as well as standard output and error streams (`stdout`/`stderr`). Logs can be viewed in Servy Manager, filtered by level, date, or keyword, and optionally rotated to prevent disk space issues.

## Logs in Servy Manager

<img alt="servy-gui-logs" src="https://github.com/user-attachments/assets/53eba82a-a879-4aa6-8af8-68928fa5aa5a" />

- Important events are logged in **Windows Event Viewer** and can be browsed from **Servy Manager**.  
- **Logs Tab**: Quickly search logs by log level, date, and keyword for easy monitoring and troubleshooting.
- **Message Format**: Each log entry from a service starts with `[ServiceName]` followed by the actual message.  
  - Example: `[MyService] Health monitoring started.`

## Event IDs

Servy assigns specific **Event IDs** to distinguish between types of service logs. These IDs are recorded in **Windows Event Viewer** and are useful for filtering, searching, and automation.  

| Level    | Event ID | Description |
|----------|----------|-------------|
| Info     | 1000     | Informational events such as service start, successful health checks, or routine messages. Example: `[MyService] Health monitoring started.` |
| Warning  | 2000     | Warnings indicating potential issues that do not stop the service. Example: `[MyService] Performing recovery action 'RestartService' (1/3).` |
| Error    | 3000     | Critical errors that indicate failed operations, unhandled exceptions, or service crashes. Example: `[MyService] Recovery disabled and child process failed. Stopping service.` |

**Note:** Event IDs are **per type of event**, not unique per log entry.  

## Internal Servy Logs

### Native Win32 Atomic Append
Servy utilizes a **Native Win32 Atomic Append** engine. Unlike standard logging libraries, Servy communicates directly with the Windows Kernel using the `AppendData` flag. This ensures that even if a log file is truncated or cleared by an external process while the service is running, the next log entry will start at the beginning of the file, preventing "NULL holes" or file corruption.

### Log File Locations
All Servy components write their operational logs to `%ProgramData%\Servy\logs\`.

| Component | Log File Path |
| :--- | :--- |
| **Desktop App** | `%ProgramData%\Servy\logs\Servy.log` |
| **CLI** | `%ProgramData%\Servy\logs\Servy.CLI.log` |
| **Manager App** | `%ProgramData%\Servy\logs\Servy.Manager.log` |
| **Windows Service** | `%ProgramData%\Servy\logs\Servy.Service.log` |
| **Restarter** | `%ProgramData%\Servy\logs\Servy.Restarter.log` |

### Rotation Policy
Servy includes a built-in, thread-safe rotation engine. By default, logs are rotated based on **Size** (10MB default) to prevent disk exhaustion. 

* **Atomic Rename:** When a rotation threshold is met, the active log is renamed using a `Delete` right-granting handle, ensuring no log entries are dropped during the transition.
* **Archiving:** Rotated logs are suffixed with a timestamp (e.g., `Servy.Service.20260325_001611.log`).

> [!CAUTION]
> Because Servy uses strict Win32 file rights, ensure that the `%ProgramData%\Servy` folder grants `Modify` permissions to the account running the **Servy Service** (typically `LocalSystem` or a dedicated Service Account).

## Configuration

To modify log verbosity (LogLevel) or adjust refresh intervals, refer to the [Advanced Configuration Guide](https://github.com/aelassas/servy/wiki/Advanced-Configuration).

<!--
### Troubleshooting Access Issues
If you encounter an "Access Denied" error when trying to view logs in real-time (e.g., using `tail` or VS Code):
1. Servy opens logs with `FileShare.ReadWrite`, allowing external viewers to read the file while the service is active.
2. If the file cannot be opened, verify that your user account has inherited permissions from the `%ProgramData%\Servy` directory.
-->

## Logging Settings

The Logging tab lets you configure `stdout`/`stderr` logging, including size-based log rotation, date-based log rotation, the maximum number of rotated log files to retain, and additional options such as enabling debug logs.

<img alt="servy-config-logging-4 0-2" src="https://github.com/user-attachments/assets/0aa10551-e113-4a54-9ecb-ca56a4c2d681" />

- **Stdout/Stderr File Paths** – optional. Specify paths for standard output and error logs.  
- **Rotation Size** – optional. Maximum log file size in Megabytes (MB). Must be greater than 1 MB. When the limit is reached, logs are rotated automatically.
- **Date Rotation Interval** - optional. Daily, Weekly or Monthly.
- **Max Rotations** - optional. Maximum rotated log files to retain. Set to `0` for unlimited.

## CLI Options

- `--stdout`: Path to stdout log file.  
- `--stderr`: Path to stderr log file.  
- `--enableSizeRotation`: Enable size-based log rotation.  
- `--rotationSize`: Log rotation size in Megabytes (MB).  
- `--enableDateRotation`: Enable date-based log rotation.  
- `--dateRotationType`: Date rotation type (Daily, Weekly, Monthly).
- `--maxRotations` - Maximum rotated log files to retain. Set to `0` for unlimited.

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
```

## PowerShell Options

- `-Stdout` (string, optional): Path to the standard output log file.
- `-Stderr` (string, optional): Path to the standard error log file.
- `-EnableSizeRotation` (switch, optional): Enables size-based log rotation.
- `-RotationSize` (int, optional): Maximum log file size in megabytes (MB) before rotation occurs.
- `-EnableDateRotation` (switch, optional): Enables date-based log rotation.
- `-DateRotationType` (string, optional): Date rotation type. Supported values are `Daily`, `Weekly`, and `Monthly`.
- `-MaxRotations` (int, optional): Maximum number of rotated log files to retain. Set to `0` for unlimited retention.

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


**Tip:** Combine log rotation with health monitoring and pre-launch scripts to maintain robust service management and avoid disk space issues.

## Table of Contents

1.  [Introduction](#introduction)
2.  [Logs in Servy Manager](#logs-in-servy-manager)
3.  [Event IDs](#event-ids)
4.  [Internal Servy Logs](#internal-servy-logs)
5.  [Logging Settings](#logging-settings)
6.  [CLI Options](#cli-options)
7.  [CLI Example](#cli-example)
8.  [PowerShell Options](#powershell-options)
9.  [PowerShell Example](#powershell-example)

## Introduction

Servy provides flexible logging to monitor your services in real time, capturing both important events in Windows Event Logs as well as standard output and error streams (`stdout`/`stderr`). You can adjust the verbosity of internal logs via **Log Levels**, allowing you to balance detailed troubleshooting data with disk space conservation.

## Logs in Servy Manager

<img alt="servy-gui-logs" src="https://github.com/user-attachments/assets/53eba82a-a879-4aa6-8af8-68928fa5aa5a" />

  - **Unified View**: Important events are logged in the **Windows Event Log** and can be browsed directly from **Servy Manager**.
  - **Search & Filter**: The Logs Tab allows you to quickly filter entries by log level (Info, Warning, Error), date range, and keyword.
  - **Message Format**: Each log entry from a managed service is prefixed with `[ServiceName]` for easy identification.
      - Example: `[MyService] Health monitoring started.`

## Event IDs

Servy assigns specific **Event IDs** to distinguish between types of operational logs. These are recorded in the **Windows Event Viewer** under the `Application` log (Source: `Servy`).

| Level    | Event ID | Description |
|----------|----------|-------------|
| **Info** | 1000     | Informational events such as service starts, successful health checks, or routine milestones. |
| **Warning** | 2000     | Warnings indicating potential issues that do not stop the service, such as recovery retries. |
| **Error** | 3000     | Critical failures, unhandled exceptions, or service crashes. |

**Note:** Event IDs are categorized by severity level to facilitate system-wide monitoring and automated alerts.

## Internal Servy Logs

Internal logs track the behavior of the Servy components themselves (Desktop App, Manager App, CLI, the Windows Service wrapper, and Restarter).

### Log Levels & Dual-Channel Storage

Servy uses a dual-channel strategy to ensure accessibility for both administrators and developers:

  * **INFO, WARN, ERROR**: These levels are written to **both** the Windows Event Log and the local `.log` files.
  * **DEBUG**: High-verbosity diagnostic data is written **exclusively** to the local `.log` files to avoid cluttering the system Event Viewer.
  * **NONE**: Disables all internal logging entirely. No files are created and no event entries are generated.

### Native Win32 Atomic Append

To ensure log integrity, Servy utilizes a **Native Win32 Atomic Append** engine. By communicating directly with the Windows Kernel using the `AppendData` flag, Servy guarantees that entries are never overwritten or corrupted, even if an external process truncates the file while the service is active.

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

Internal logs are protected by a thread-safe rotation engine to prevent disk exhaustion.

  * **Threshold:** By default, files are rotated when they reach **10MB**. This is configurable via the `LogRotationSizeMB` setting in the `appsettings.json` files.
  * **Naming Convention:** Rotated logs are archived with a local timestamp inserted before the extension (e.g., `Servy.Service.20260325_001611.log`).

> [!CAUTION]
> Ensure that the `%ProgramData%\Servy` folder grants `Modify` permissions to the account running the **Servy Service** (typically `LocalSystem`) to allow the rotation engine to rename and create files.

## Configuration

To modify the internal log verbosity (`LogLevel`) or the rotation size (`LogRotationSizeMB`), refer to the [Advanced Configuration Guide](https://github.com/aelassas/servy/wiki/Advanced-Configuration).

<!--
### Troubleshooting Access Issues
If you encounter an "Access Denied" error when trying to view logs in real-time (e.g., using `tail` or VS Code):
1. Servy opens logs with `FileShare.ReadWrite`, allowing external viewers to read the file while the service is active.
2. If the file cannot be opened, verify that your user account has inherited permissions from the `%ProgramData%\Servy` directory.
-->

## Logging Settings

The Logging tab in the **Servy Manager** configures the `stdout` and `stderr` streams for the **managed (wrapped) process**, separate from Servy's internal logs.

<img alt="servy-config-logging-4 0-2" src="https://github.com/user-attachments/assets/0aa10551-e113-4a54-9ecb-ca56a4c2d681" />

  - **Stdout/Stderr File Paths**: Specify where the managed application's output should be saved.
  - **Rotation Size**: Maximum size in MB before the wrapped application's logs are rotated.
  - **Date Rotation Interval**: Optional rotation based on Daily, Weekly, or Monthly intervals.
  - **Max Rotations**: Number of archived logs to retain (set to `0` for unlimited).

## CLI Options

  - `--stdout`: Path to stdout log file.
  - `--stderr`: Path to stderr log file.
  - `--enableSizeRotation`: Enable size-based log rotation.
  - `--rotationSize`: Log rotation size in Megabytes (MB).
  - `--enableDateRotation`: Enable date-based log rotation.
  - `--dateRotationType`: Date rotation type (Daily, Weekly, Monthly).
  - `--maxRotations`: Maximum rotated log files to retain.

## CLI Example

```powershell
servy-cli install `
  --name="My NodeJS Service" `
  --path="C:\Program Files\nodejs\node.exe" `
  --params="C:\Apps\App\index.js" `
  --stdout="C:\Apps\App\stdout.log" `
  --stderr="C:\Apps\App\stderr.log" `
  --enableSizeRotation `
  --rotationSize="10" `
  --maxRotations="5"
```

## PowerShell Options

  - `-Stdout` (string): Path to the standard output log file.
  - `-Stderr` (string): Path to the standard error log file.
  - `-EnableSizeRotation` (switch): Enables size-based log rotation.
  - `-RotationSize` (int): Maximum log file size in MB.
  - `-EnableDateRotation` (switch): Enables date-based log rotation.
  - `-DateRotationType` (string): `Daily`, `Weekly`, or `Monthly`.
  - `-MaxRotations` (int): Maximum number of rotated log files to retain.

## PowerShell Example

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Name               = "My NodeJS Service"
    Path               = "C:\Program Files\nodejs\node.exe"
    Params             = "C:\Apps\App\index.js"
    Stdout             = "C:\Apps\App\stdout.log"
    Stderr             = "C:\Apps\App\stderr.log"
    EnableSizeRotation = $true
    RotationSize       = 10
    MaxRotations       = 5
}

Install-ServyService @installParams
```

**Tip:** For production environments, use `LogLevel: INFO` to maintain a clear audit trail in the Windows Event Log without excessive disk usage.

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

See [Advanced Configuration](./Advanced-Configuration).

## CLI Options

- `--stdout` - stdout log path  
- `--stderr` - stderr log path  
- `--enableSizeRotation`  
- `--rotationSize` - size in MB  
- `--enableDateRotation`  
- `--dateRotationType` - Daily, Weekly, Monthly  
- `--useLocalTimeForRotation` - use local time instead of UTC (default: false)
- `--maxRotations` - number of files (0 = unlimited)  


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
* `-UseLocalTimeForRotation` (switch)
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

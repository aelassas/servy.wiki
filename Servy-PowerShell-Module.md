## Table of Contents

*   [Introduction](#introduction)
*   [Installation](#installation)
*   [Usage Examples](#usage-examples)
*   [Cmdlets Reference](#cmdlets-reference)
*   [References](#references)
    
## Introduction

The Servy PowerShell Module [Servy.psm1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/Servy.psm1) allows you to manage Windows services easily using PowerShell. You can install, start, stop, restart, export/import configurations, check service status, show help, display the version, and uninstall services.

Once you install Servy, the Servy PowerShell module is available at:
```
%ProgramFiles%\Servy\Servy.psm1
```

The PowerShell module is compatible with PowerShell 2.0+, Windows 7+ and Windows Server 2008+. If Servy is installed, the module will automatically locate the CLI executable. For the portable version of Servy, place the module `Servy.psm1` in the same folder as `servy-cli.exe` The module will automatically detect and use the local executable.

You can find detailed examples of how to use it [here](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/servy-module-examples.ps1).

**Important:** If you face any issues with the PowerShell module in automated or non-interactive environments (e.g., CI/CD, Ansible, WinRM), use `-Quiet` option to suppress interactive output such as spinners or loading animations.


## Installation

Import the module in your PowerShell session:

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force
```

Display the version:

```powershell
Show-ServyVersion -Quiet
```

Display help:

```powershell
Show-ServyHelp
```



## Usage Examples

### Install a New Service

```powershell
Install-ServyService `
  -Quiet `
  -Name "WexflowServer" `
  -Description "Wexflow Workflow Engine" `
  -Path "C:\Program Files\dotnet\dotnet.exe" `
  -StartupDir "C:\Program Files\Wexflow Server\Wexflow.Server" `
  -Params "Wexflow.Server.dll" `
  -StartupType "Automatic"
```

### Export Service Configuration

```powershell
Export-ServyServiceConfig `
  -Quiet `
  -Name "WexflowServer" `
  -ConfigFileType "xml" `
  -Path "C:\WexflowServer.xml"

Export-ServyServiceConfig `
  -Quiet `
  -Name "WexflowServer" `
  -ConfigFileType "json" `
  -Path "C:\WexflowServer.json"
```

### Import Service Configuration

```powershell
Import-ServyServiceConfig `
  -Quiet `
  -ConfigFileType "xml" `
  -Path "C:\WexflowServer.xml" `
  -Install

Import-ServyServiceConfig `
  -Quiet `
  -ConfigFileType "json" `
  -Path "C:\WexflowServer.json"
```

### Start, Stop, Restart, and Check Status

```powershell
Start-ServyService -Quiet -Name "WexflowServer"
Get-ServyServiceStatus -Quiet -Name "WexflowServer"
Stop-ServyService -Quiet -Name "WexflowServer"
Restart-ServyService -Quiet -Name "WexflowServer"
```

### Uninstall a Service

```powershell
Uninstall-ServyService -Quiet -Name "WexflowServer"
```



## Cmdlets Reference

| Cmdlet | Parameters | Description |
| :--- | :--- | :--- |
| ``Install-ServyService`` | `-Name` (string, **required**)<br>`-Path` (string, **required**)<br>`-DisplayName` (string, optional)<br>`-Description` (string, optional)<br>`-StartupDir` (string, optional)<br>`-Params` (string, optional)<br>`-StartupType` (string, optional: `Automatic`, `AutomaticDelayedStart`, `Manual`, `Disabled`)<br>`-Priority` (string, optional: `Idle`, `BelowNormal`, `Normal`, `AboveNormal`, `High`, `RealTime`)<br>`-Stdout` (string, optional)<br>`-Stderr` (string, optional)<br>`-StartTimeout` (string, optional)<br>`-StopTimeout` (string, optional)<br>`-EnableSizeRotation` (switch, optional)<br>`-RotationSize` (string, optional)<br>`-EnableDateRotation` (switch, optional)<br>`-DateRotationType` (string, optional: `Daily`, `Weekly`, `Monthly`)<br>`-MaxRotations` (string, optional)<br>`-EnableHealth` (switch, optional)<br>`-HeartbeatInterval` (string, optional)<br>`-MaxFailedChecks` (string, optional)<br>`-RecoveryAction` (string, optional: `None`, `RestartService`, `RestartProcess`, `RestartComputer`)<br>`-MaxRestartAttempts` (string, optional)<br>`-FailureProgramPath` (string, optional)<br>`-FailureProgramStartupDir` (string, optional)<br>`-FailureProgramParams` (string, optional)<br>`-Env` (string, optional)<br>`-Deps` (string, optional)<br>`-User` (string, optional)<br>`-Password` (string, optional)<br>`-PreLaunchPath` (string, optional)<br>`-PreLaunchStartupDir` (string, optional)<br>`-PreLaunchParams` (string, optional)<br>`-PreLaunchEnv` (string, optional)<br>`-PreLaunchStdout` (string, optional)<br>`-PreLaunchStderr` (string, optional)<br>`-PreLaunchTimeout` (string, optional)<br>`-PreLaunchRetryAttempts` (string, optional)<br>`-PreLaunchIgnoreFailure` (switch, optional)<br>`-PostLaunchPath` (string, optional)<br>`-PostLaunchStartupDir` (string, optional)<br>`-PostLaunchParams` (string, optional)<br>`-EnableDebugLogs` (switch, optional)<br>`-Quiet` (switch, optional) | **Installs a new Windows service with advanced configuration.**<br><br>Wraps the Servy CLI `install` command to turn any executable into a managed Windows service. It supports complex lifecycle management, logging, and self-healing features.<br><br>**Key Features:**<br>• **Logging:** Redirect standard output and error to files with automatic rotation by size (MB) or date (Daily/Weekly/Monthly).<br>• **Health Monitoring:** Actively monitors the process; if it fails a set number of heartbeats, Servy can automatically restart the service, the process, or the entire computer.<br>• **Lifecycle Hooks:** Execute scripts or binaries *before* (`PreLaunch`) or *after* (`PostLaunch`) the main service process. This is ideal for cleaning temp files or initializing databases.<br>• **Security:** Set specific environment variables using `Key=Value;` syntax and run the service under a specific user account.<br><br>**Examples:**<br>• **Basic:** `Install-ServyService -Name "MyApp" -Path "C:\App\app.exe"`<br>• **With Logging:** `Install-ServyService -Name "MyApp" -Path "C:\App\app.exe" -Stdout "C:\Logs\out.log" -EnableSizeRotation -RotationSize 10`<br>• **With Recovery:** `Install-ServyService -Name "MyApp" -Path "C:\App\app.exe" -EnableHealth -MaxFailedChecks 3 -RecoveryAction RestartService`<br>• **With Env Vars:** `Install-ServyService -Name "MyApp" -Path "C:\App\app.exe" -Env "PORT=8080;NODE_ENV=production"` |
| ``Uninstall-ServyService`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | Uninstalls a Windows service by name.<br>Removes the service from both Windows Service Control Manager and the Servy database. |
| ``Start-ServyService`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | Starts a Windows service.<br>If `PreLaunch` parameters are configured, they are executed before the service starts. |
| ``Stop-ServyService`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | Stops a Windows service.<br>Gracefully terminates the service process based on the configured `StopTimeout`. |
| ``Restart-ServyService`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | Restarts a Windows service.<br>Sequentially performs a stop and then a start operation. |
| ``Get-ServyServiceStatus`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | Gets the current status of a Windows service.<br>Possible results: `Stopped`, `StartPending`, `StopPending`, `Running`, `ContinuePending`, `PausePending`, `Paused`. |
| ``Export-ServyServiceConfig`` | `-Name` (string, **required**)<br>`-ConfigFileType` (string, **required**: `xml`, `json`)<br>`-Path` (string, **required**)<br>`-Quiet` (switch, optional) | Exports the configuration of a service to a file.<br>Allows backing up service settings to `xml` or `json` formats. |
| ``Import-ServyServiceConfig`` | `-ConfigFileType` (string, **required**: `xml`, `json`)<br>`-Path` (string, **required**)<br>`-Install` (switch, optional)<br>`-Quiet` (switch, optional) | Imports a service configuration from a file into Servy's database.<br>If the `-Install` switch is provided, the service is automatically registered with Windows after import. |
| ``Show-ServyHelp`` | `-Command` (string, optional)<br>`-Quiet` (switch, optional) | Displays help information for all Servy CLI commands.<br>Can provide detailed help for a specific command if the `-Command` parameter is used. |
| ``Show-ServyVersion`` | `-Quiet` (switch, optional) | Displays the current version of the Servy CLI module.<br>Verifies the version of the underlying `servy-cli.exe`. |


## References

* [Servy.psm1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/Servy.psm1)
* [servy-module-examples.ps1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/servy-module-examples.ps1)

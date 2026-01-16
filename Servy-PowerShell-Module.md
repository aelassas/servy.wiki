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
| ``Install-ServyService`` | `-Name` (string, **required**)<br>`-Path` (string, **required**)<br>`-DisplayName` (string, optional)<br>`-Description` (string, optional)<br>`-StartupDir` (string, optional)<br>`-Params` (string, optional)<br>`-StartupType` (string, optional: `Automatic`, `AutomaticDelayedStart`, `Manual`, `Disabled`)<br>`-Priority` (string, optional: `Idle`, `BelowNormal`, `Normal`, `AboveNormal`, `High`, `RealTime`)<br>`-Stdout` (string, optional)<br>`-Stderr` (string, optional)<br>`-StartTimeout` (string, optional)<br>`-StopTimeout` (string, optional)<br>`-EnableSizeRotation` (switch, optional)<br>`-RotationSize` (string, optional)<br>`-EnableDateRotation` (switch, optional)<br>`-DateRotationType` (string, optional: `Daily`, `Weekly`, `Monthly`)<br>`-MaxRotations` (string, optional)<br>`-EnableHealth` (switch, optional)<br>`-HeartbeatInterval` (string, optional)<br>`-MaxFailedChecks` (string, optional)<br>`-RecoveryAction` (string, optional: `None`, `RestartService`, `RestartProcess`, `RestartComputer`)<br>`-MaxRestartAttempts` (string, optional)<br>`-FailureProgramPath` (string, optional)<br>`-FailureProgramStartupDir` (string, optional)<br>`-FailureProgramParams` (string, optional)<br>`-Env` (string, optional)<br>`-Deps` (string, optional)<br>`-User` (string, optional)<br>`-Password` (string, optional)<br>`-PreLaunchPath` (string, optional)<br>`-PreLaunchStartupDir` (string, optional)<br>`-PreLaunchParams` (string, optional)<br>`-PreLaunchEnv` (string, optional)<br>`-PreLaunchStdout` (string, optional)<br>`-PreLaunchStderr` (string, optional)<br>`-PreLaunchTimeout` (string, optional)<br>`-PreLaunchRetryAttempts` (string, optional)<br>`-PreLaunchIgnoreFailure` (switch, optional)<br>`-PostLaunchPath` (string, optional)<br>`-PostLaunchStartupDir` (string, optional)<br>`-PostLaunchParams` (string, optional)<br>`-EnableDebugLogs` (switch, optional)<br>`-Quiet` (switch, optional) | **Installs a new Windows service with advanced configuration.**<br><br>Wraps the Servy CLI `install` command to turn any executable into a managed Windows service. It supports complex lifecycle management, logging, and self-healing features.<br><br>**Key Features:**<br>• **Logging:** Redirect output to files with rotation by size or date.<br>• **Health:** Automated recovery actions (e.g., `RestartService`) based on failed heartbeats.<br>• **Lifecycle:** Execute tasks *before* (`PreLaunch`) or *after* (`PostLaunch`) startup.<br><br>**Examples:**<br>• `Install-ServyService -Name "MyApp" -Path "C:\App\app.exe"`<br>• `Install-ServyService -Name "LogApp" -Path "C:\App\app.exe" -EnableSizeRotation -RotationSize 10`<br>• `Install-ServyService -Name "SecureApp" -Path "C:\App\app.exe" -Env "API_KEY=12345;DB_PORT=5432"` |
| ``Uninstall-ServyService`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Uninstalls a Windows service by name.**<br>Completely removes the service entry from the Windows Service Control Manager (SCM) and the Servy internal database.<br><br>**Example:**<br>• `Uninstall-ServyService -Name "MyApp" -Quiet` |
| ``Start-ServyService`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Starts a Windows service.**<br>Triggers the service start signal. If any `PreLaunch` settings were defined during installation, the pre-launch process will be executed and must succeed before the main service starts (unless `PreLaunchIgnoreFailure` was used).<br><br>**Example:**<br>• `Start-ServyService -Name "MyApp"` |
| ``Stop-ServyService`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Stops a Windows service.**<br>Sends a termination signal to the service process. It respects the `StopTimeout` value set during installation, allowing the application to shut down gracefully before forcing termination.<br><br>**Example:**<br>• `Stop-ServyService -Name "MyApp" -Quiet` |
| ``Restart-ServyService`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Restarts a Windows service.**<br>Performs a full stop operation followed by a start operation. This is the recommended way to apply configuration changes after an import.<br><br>**Example:**<br>• `Restart-ServyService -Name "MyApp"` |
| ``Get-ServyServiceStatus`` | `-Name` (string, **required**)<br>`-Quiet` (switch, optional) | **Retrieves the current status of the service.**<br>Queries the SCM for the real-time state of the process.<br><br>**Possible Results:** `Stopped`, `StartPending`, `Running`, `StopPending`, `Paused`.<br><br>**Example:**<br>• `Get-ServyServiceStatus -Name "MyApp"` |
| ``Export-ServyServiceConfig`` | `-Name` (string, **required**)<br>`-ConfigFileType` (string, **required**: `xml`, `json`)<br>`-Path` (string, **required**)<br>`-Quiet` (switch, optional) | **Exports the service configuration to a file.**<br>Saves all metadata (paths, timeouts, health checks, etc.) to an external file for backup or template creation.<br><br>**Examples:**<br>• `Export-ServyServiceConfig -Name "MyApp" -ConfigFileType "json" -Path "C:\Backups\MyApp.json"`<br>• `Export-ServyServiceConfig -Name "MyApp" -ConfigFileType "xml" -Path "C:\Backups\MyApp.xml"` |
| ``Import-ServyServiceConfig`` | `-ConfigFileType` (string, **required**: `xml`, `json`)<br>`-Path` (string, **required**)<br>`-Install` (switch, optional)<br>`-Quiet` (switch, optional) | **Imports a configuration from a file.**<br>Loads settings from a previously exported file into the Servy database. Use the `-Install` switch to register the service with Windows immediately after import.<br><br>**Examples:**<br>• `Import-ServyServiceConfig -ConfigFileType "json" -Path "C:\Configs\NewApp.json" -Install`<br>• `Import-ServyServiceConfig -ConfigFileType "xml" -Path "C:\Configs\NewApp.xml"` |
| ``Show-ServyHelp`` | `-Command` (string, optional)<br>`-Quiet` (switch, optional) | **Displays the Servy CLI help manual.**<br>Provides global usage instructions or detailed parameter explanations for a specific command if requested.<br><br>**Examples:**<br>• `Show-ServyHelp`<br>• `Show-ServyHelp -Command "install"` |
| ``Show-ServyVersion`` | `-Quiet` (switch, optional) | **Displays the version of the Servy binary.**<br>Outputs the version string of the `servy-cli.exe` file being utilized by the module.<br><br>**Example:**<br>• `Show-ServyVersion -Quiet` |



## References

* [Servy.psm1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/Servy.psm1)
* [servy-module-examples.ps1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/servy-module-examples.ps1)

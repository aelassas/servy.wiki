The Servy PowerShell Module [Servy.psm1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/Servy.psm1) allows you to manage Windows services easily using PowerShell. You can install, start, stop, restart, export/import configurations, check service status, show help, display the version, and uninstall services.

Once you install Servy, Servy PowerShell module is available at:
```
%ProgramFiles%\Servy\Servy.psm1
```

The PowerShell module is compatible with PowerShell 2.0+, Windows 7+ and Windows Server 2008+. If Servy is installed, the module will automatically locate the CLI executable. For the portable version of Servy, place the module `Servy.psm1` in the same folder as `servy-cli.exe` The module will automatically detect and use the local executable.

You can find detailed examples of how to use it [here](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/servy-module-examples.ps1).

**Important:** If you face any issues with the PowerShell module in automated or non-interactive environments (e.g., CI/CD, Ansible, WinRM), use `-Quiet` option to suppress interactive output such as spinners or loading animations.

## Table of Contents

*   [Installation](#installation)
*   [Usage Examples](#usage-examples)
*   [Cmdlets Reference](#cmdlets-reference)
*   [References](#references)
    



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
  -StartupType "Automatic" `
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

Cmdlet | Parameters | Description
-- | -- | --
`Install-ServyService` | `-Quiet` (switch, optional)<br>`-Name` (string, **required**)<br>`-DisplayName` (string, optional)<br>`-Description` (string, optional)<br>`-Path` (string, **required**)<br>`-StartupDir` (string, optional)<br>`-Params` (string, optional)<br>`-StartupType` (string, optional: Automatic, Manual, Disabled)<br>`-ProcessPriority` (string, optional: Idle, BelowNormal, Normal, AboveNormal, High, RealTime)<br>`-StdoutPath` (string, optional)<br>`-StderrPath` (string, optional)<br>`-StartTimeout` (int, optional)<br>`-StopTimeout ` (int, optional)<br>`-EnableRotation` (switch, optional)<br>`-EnableSizeRotation` (switch, optional)<br>`-RotationSize` (int, optional)<br>`-EnableDateRotation` (switch, optional)<br>`-DateRotationType` (string, optional: Daily, Weekly, Monthly)<br>`-MaxRotations` (int, optional)<br>`-EnableHealth` (switch, optional)<br>`-HeartbeatInterval` (int, optional)<br>`-MaxFailedChecks` (int, optional)<br>`-RecoveryAction` (string, optional: None, RestartService, RestartProcess, RestartComputer)<br>`-MaxRestartAttempts` (int, optional)<br>`-FailureProgramPath` (string, optional)<br>`-FailureProgramStartupDir` (string, optional)<br>`-FailureProgramParams` (string, optional)<br>`-EnvironmentVariables` (string, optional)<br>`-ServiceDependencies` (string, optional)<br>`-User` (string, optional)<br>`-Password` (string, optional)<br>`-PreLaunchPath` (string, optional)<br>`-PreLaunchStartupDir` (string, optional)<br>`-PreLaunchParams` (string, optional)<br>`-PreLaunchEnv` (string, optional)<br>`-PreLaunchStdout` (string, optional)<br>`-PreLaunchStderr` (string, optional)<br>`-PreLaunchTimeout` (int, optional)<br>`-PreLaunchRetryAttempts` (int, optional)<br>`-PreLaunchIgnoreFailure` (switch, optional)<br>`-PostLaunchPath` (string, optional)<br>`-PostLaunchStartupDir` (string, optional)<br>`-PostLaunchParams` (string, optional)<br>`-EnableDebugLogs` (switch, optional) | Installs a new Windows service with the specified parameters.
`Uninstall-ServyService` | `-Quiet` (switch, optional)<br>`-Name` (string, **required**) | Uninstalls a Windows service by name.
`Start-ServyService` | `-Quiet` (switch, optional)<br>`-Name` (string, **required**) | Starts a Windows service.
`Stop-ServyService` | `-Quiet` (switch, optional)<br>`-Name` (string, **required**) | Stops a Windows service.
`Restart-ServyService` | `-Quiet` (switch, optional)<br>`-Name` (string, **required**) | Restarts a Windows service.
`Get-ServyServiceStatus` | `-Quiet` (switch, optional)<br>`-Name` (string, **required**) | Gets the current status of a Windows service. Possible results: `Stopped`, `StartPending`, `StopPending`, `Running`, `ContinuePending`, `PausePending`, `Paused`.
`Export-ServyServiceConfig` | `-Quiet` (switch, optional)<br>`-Name` (string, **required**)<br>`-ConfigFileType` (string, **required**: xml, json)<br>`-Path` (string, **required**) | Exports the configuration of a service to a file (XML or JSON).
`Import-ServyServiceConfig` | `-Quiet` (switch, optional)<br>`-ConfigFileType` (string, **required**: xml, json)<br>`-Path` (string, **required**)<br>`-Install` (switch, optional) | Imports a service configuration from a file into Servy's database.
`Show-ServyHelp` | `-Quiet` (switch, optional)<br>`-Command` (string, optional) | Displays help information for all Servy CLI commands.
`Show-ServyVersion` | `-Quiet` (switch, optional) | Displays the current version of the Servy CLI module.


## References

* [Servy.psm1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/Servy.psm1)
* [servy-module-examples.ps1](https://github.com/aelassas/servy/blob/main/src/Servy.CLI/servy-module-examples.ps1)

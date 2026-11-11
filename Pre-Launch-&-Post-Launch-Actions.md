## Table of Contents

1. [Introduction](#introduction)
1. [Startup Hook Lifecycle](#startup-hook-lifecycle)
1. [Pre-Launch](#pre-launch)
   1. [Pre-Launch Settings](#pre-launch-settings)
   1. [GUI Example](#gui-example)
   1. [CLI Example](#cli-example)
   1. [PowerShell Example](#powershell-example)
1. [Post-Launch](#post-launch)
   1. [Post-Launch Settings](#post-launch-settings)
   1. [GUI Example](#gui-example-1)
   1. [CLI Example](#cli-example-1)
   1. [PowerShell Example](#powershell-example-1)

## Introduction

Servy supports running an optional script or executable before the main service starts. This can be used for tasks like:

* Preparing or generating configuration files
* Fetching secrets or credentials dynamically
* Running any setup or initialization required before the main process

Additionally, Servy supports running an optional script or executable after the process starts successfully. This can be used for tasks such as:

* Initializing dependent services or processes
* Running database migrations or setup scripts
* Sending notifications or logging startup events
* Performing environment-specific configuration

> [!NOTE]
> If the pre-launch (or post-launch) script is a PowerShell script (`.ps1`) or any non-executable file, it **must** be invoked through an executable such as `powershell.exe` or `pwsh.exe`.
>
> For example:
>
> ```powershell
> --preLaunchPath="C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
> --preLaunchParams="-File C:\Scripts\GenerateConfig.ps1 -VaultUrl https://vault.example.com"
> ```
>
> Directly specifying `--preLaunchPath="C:\Scripts\GenerateConfig.ps1"` **will not work**.

## Startup Hook Lifecycle

| Hook Type | Mode | Trigger | Failure Impact | Orphan Cleanup |
| :--- | :--- | :--- | :--- | :--- |
| **Pre-Launch** | **Synchronous** | Timeout > 0 | Service won't start unless **Ignore Failure** is enabled | Yes |
| **Pre-Launch** | **Fire-and-Forget** | Timeout = 0 | Exit code not awaited; a launch failure stops the service unless **Ignore Failure** is enabled | Yes |
| **Post-Launch** | **Fire-and-Forget** | Default | Logged, service stays up | Yes |

*For shutdown-related hooks, see [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions).*

*Servy tracks processes launched during startup to ensure that if the main service crashes, all setup scripts are also terminated.*

> [!NOTE]
> While a synchronous hook is running, Servy periodically notifies the Windows Service Control Manager that the service is still active, so the SCM's own start timeout does not kill the service while a long-running hook is still within its configured timeout. See `Timing:ScmAdditionalTimeMs` in [Advanced Configuration](./Advanced-Configuration#servy-windows-service).

## Pre-Launch
### Pre-Launch Settings

* **Pre-Launch Executable Path** - full path to the pre-launch script or executable
* **Pre-Launch Startup Directory** - working directory for the pre-launch process (optional; defaults to the main service's working directory)
* **Pre-Launch Parameters** - command-line arguments for the pre-launch executable
* **Pre-Launch Environment Variables** - optional environment variables for the pre-launch process (same format as main process)
* **Pre-Launch Stdout/Stderr File Paths** - log files for capturing output and errors
* **Pre-Launch Timeout (seconds)** - maximum allowed time per attempt, set to **0** to run in fire-and-forget mode (default: 30 seconds)
* **Pre-Launch Retry Attempts** - number of retries on failure (default: 0)
* **Ignore Failure** - if enabled, service startup proceeds even if pre-launch script fails

By default, the pre-launch hook runs synchronously with a timeout. If the pre-launch script exits with a non-zero exit code or times out, the service will fail to start unless the **Ignore Failure** option is enabled.

Setting the timeout to 0 runs the pre-launch hook in fire-and-forget mode. When set to 0, the hook is started and the service is launched immediately without waiting for completion. Use this only for tasks that do not affect the service's ability to start or run correctly. `stdout`/`stderr` redirection and retries are not available in fire-and-forget mode. The hook's exit code is not awaited in this mode, but if the hook cannot be launched at all, the service still fails to start unless **Ignore Failure** is enabled.

Fire-and-forget pre-launch hooks are executed as part of the start sequence and are tracked for orphan cleanup when the service stops.

### GUI Example

<img alt="servy-config-pre-launch" src="https://github.com/user-attachments/assets/74dc7d88-60cf-453d-b070-9bf270a42e77" />

### CLI Example

```powershell
servy-cli install `
  --name="MyService" `
  --description="Runs app with dynamic config" `
  --path="C:\Apps\App\App.exe" `
  --startupDir="C:\Apps\App" `
  --params="--mode=production" `
  --preLaunchPath="C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" `
  --preLaunchStartupDir="C:\Scripts" `
  --preLaunchParams="-File C:\Scripts\GenerateConfig.ps1 -VaultUrl https://vault.example.com" `
  --preLaunchEnv="ENV=production;CONFIG_MODE=strict" `
  --preLaunchStdout="C:\Logs\prelaunch_stdout.log" `
  --preLaunchStderr="C:\Logs\prelaunch_stderr.log" `
  --preLaunchTimeout="60" `
  --preLaunchRetryAttempts="2" `
  --preLaunchIgnoreFailure
```

### PowerShell Example

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Name                    = "MyService"
    Description             = "Runs app with dynamic config"
    Path                    = "C:\Apps\App\App.exe"
    StartupDir              = "C:\Apps\App"
    Params                  = "--mode=production"

    PreLaunchPath            = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
    PreLaunchStartupDir      = "C:\Scripts"
    PreLaunchParams          = "-File C:\Scripts\GenerateConfig.ps1 -VaultUrl https://vault.example.com"
    PreLaunchEnv             = "ENV=production;CONFIG_MODE=strict"
    PreLaunchStdout          = "C:\Logs\prelaunch_stdout.log"
    PreLaunchStderr          = "C:\Logs\prelaunch_stderr.log"
    PreLaunchTimeout         = 60
    PreLaunchRetryAttempts   = 2
    PreLaunchIgnoreFailure   = $true
}

Install-ServyService @installParams
```

## Post-Launch
### Post-Launch Settings

* **Post-Launch Executable Path** - full path to the post-launch script or executable
* **Post-Launch Startup Directory** - working directory for the post-launch process (optional; defaults to the main service's working directory)
* **Post-Launch Parameters** - command-line arguments for the post-launch executable

**Environment Variables:** This hook inherits the **main service's** `EnvironmentVariables`. There is no separate `Post-Launch / Pre-Stop / Post-Stop / Failure-Program EnvironmentVariables` setting - only `Pre-Launch` supports a per-hook override.

The post-launch script is executed after the service process has fully started in fire-and-forget mode.

Post-launch hooks run after the service has started and are tracked for orphan cleanup when the service stops.

### GUI Example

<img alt="servy-config-post-launch" src="https://github.com/user-attachments/assets/8877dca7-c89f-4285-b5f4-b6ccab17e538" />

### CLI Example

```powershell
servy-cli install `
  --name="MyService" `
  --description="Runs app with dynamic config" `
  --path="C:\Apps\App\App.exe" `
  --startupDir="C:\Apps\App" `
  --params="--mode=production" `
  --postLaunchPath="C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" `
  --postLaunchStartupDir="C:\Scripts" `
  --postLaunchParams="-File C:\Scripts\Notify.ps1 -VaultUrl https://vault.example.com"
```

### PowerShell Example

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Name                   = "MyService"
    Description            = "Runs app with dynamic config"
    Path                   = "C:\Apps\App\App.exe"
    StartupDir             = "C:\Apps\App"
    Params                 = "--mode=production"

    PostLaunchPath         = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
    PostLaunchStartupDir   = "C:\Scripts"
    PostLaunchParams       = "-File C:\Scripts\Notify.ps1 -VaultUrl https://vault.example.com"
}

Install-ServyService @installParams
```

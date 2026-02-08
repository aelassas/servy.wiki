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

- Preparing or generating configuration files  
- Fetching secrets or credentials dynamically  
- Running any setup or initialization required before the main process  

Additionally, Servy supports running an optional script or executable after the process starts successfully. This can be used for tasks such as:

- Initializing dependent services or processes
- Running database migrations or setup scripts
- Sending notifications or logging startup events
- Performing environment-specific configuration

> [!Note]
> If the pre-launch (or post-launch) script is a PowerShell script (`.ps1`) or any non-executable file, it **must** be invoked through an executable such as `powershell.exe` or `pwsh.exe`. This is because Servy runs hooks with `EnableShellExecute = false` by default, which prevents directly launching scripts that are not native executables.
> 
> For example:
> 
> ```powershell
> --preLaunchPath="C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
> --preLaunchParams="-File C:\Scripts\GenerateConfig.ps1 -VaultUrl https://vault.example.com -SecretName AppSecrets"
> ```

### Startup Hook Lifecycle

| Hook Type | Mode | Trigger | Failure Impact | Orphan Cleanup |
| :--- | :--- | :--- | :--- | :--- |
| **Pre-Launch** | **Synchronous** | Timeout > 0 | **Service won't start** | Yes |
| **Pre-Launch** | **Fire-and-Forget** | Timeout = 0 | Logged, service starts | Yes |
| **Post-Launch** | **Fire-and-Forget** | Default | Logged, service stays up | Yes |

*For shutdown-related hooks, see [Pre-Stop & Post-Stop Actions](./Pre‐Stop-&-Post‐Stop-Actions).*

*Servy tracks processes launched during startup to ensure that if the main service crashes, all setup scripts are also terminated. For Stop hooks, cleanup is disabled because these processes are intended to finish their work as the service environment itself is being torn down.*

## Pre-Launch
### Pre-Launch Settings

- **Pre-Launch Executable Path** – full path to the pre-launch script or executable  
- **Pre-Launch Startup Directory** – working directory for the pre-launch process (optional; defaults to main service working directory)  
- **Pre-Launch Parameters** – command-line arguments for the pre-launch executable  
- **Pre-Launch Environment Variables** – optional environment variables for the pre-launch process (same format as main process)  
- **Pre-Launch Stdout/Stderr File Paths** – log files for capturing output and errors  
- **Pre-Launch Timeout (seconds)** – maximum allowed time per attempt (default: 30 seconds)  
- **Pre-Launch Retry Attempts** – number of retries on failure (default: 0)  
- **Ignore Failure** – if enabled, service startup proceeds even if pre-launch script fails  

The pre-launch script is executed **synchronously**. If it fails or times out (and **Ignore Failure** is disabled), the main service will not start.

Setting the timeout to 0 runs the pre-launch hook in fire-and-forget mode. When set to 0, the hook is started and the service is launched immediately without waiting for completion. Use this only for tasks that do not affect the service's ability to start or run correctly. Stdout/Stderr redirection and retries are not available in fire-and-forget mode.

Fire-and-forget pre-launch hooks are executed as part of the start sequence and are tracked for orphan cleanup when the service stops.

### GUI Example

<img alt="servy-config-pre-launch" src="https://github.com/user-attachments/assets/74dc7d88-60cf-453d-b070-9bf270a42e77" />

### CLI Example

```powershell
servy-cli install `
  -n="MyService" `
  -d="Runs app with dynamic config" `
  -p="C:\Apps\App\App.exe" `
  --startupDir="C:\Apps\App" `
  --params="--mode=production" `
  --preLaunchPath="C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" `
  --preLaunchStartupDir="C:\Scripts" `
  --preLaunchParams="-File C:\Scripts\GenerateConfig.ps1 -VaultUrl https://vault.example.com -SecretName AppSecrets" `
  --preLaunchEnv="ENV=production;API_KEY=abcdef123" `
  --preLaunchStdout="C:\Logs\prelaunch_stdout.log" `
  --preLaunchStderr="C:\Logs\prelaunch_stderr.log" `
  --preLaunchTimeout="60" `
  --preLaunchRetryAttempts="2" `
  --preLaunchIgnoreFailure `
```

## PowerShell Example

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Quiet                   = $true
    Name                    = "MyService"
    Description             = "Runs app with dynamic config"
    Path                    = "C:\Apps\App\App.exe"
    StartupDir              = "C:\Apps\App"
    Params                  = "--mode=production"

    PreLaunchPath            = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
    PreLaunchStartupDir      = "C:\Scripts"
    PreLaunchParams          = "-File C:\Scripts\GenerateConfig.ps1 -VaultUrl https://vault.example.com -SecretName AppSecrets"
    PreLaunchEnv             = "ENV=production;API_KEY=abcdef123"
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

- **Post-Launch Executable Path** – full path to the post-launch script or executable  
- **Post-Launch Startup Directory** – working directory for the post-launch process (optional; defaults to the directory of the post-launch program)  
- **Post-Launch Parameters** – command-line arguments for the post-launch executable

The post-launch script is executed after the service process has fully started in fire-and-forget mode.

Post-launch hooks run after the service has started and are tracked for orphan cleanup when the service stops.

### GUI Example

<img alt="servy-config-post-launch" src="https://github.com/user-attachments/assets/c5b83f80-d2aa-428a-bbfc-8c4a015a3525" />

### CLI Example

```powershell
servy-cli install `
  -n="MyService" `
  -d="Runs app with dynamic config" `
  -p="C:\Apps\App\App.exe" `
  --startupDir="C:\Apps\App" `
  --params="--mode=production" `
  --postLaunchPath="C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" `
  --postLaunchStartupDir="C:\Scripts" `
  --postLaunchParams="-File C:\Scripts\Notify.ps1 -VaultUrl https://vault.example.com -SecretName AppSecrets" `
```

## PowerShell Example

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Quiet                  = $true
    Name                   = "MyService"
    Description            = "Runs app with dynamic config"
    Path                   = "C:\Apps\App\App.exe"
    StartupDir             = "C:\Apps\App"
    Params                 = "--mode=production"

    PostLaunchPath         = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
    PostLaunchStartupDir   = "C:\Scripts"
    PostLaunchParams       = "-File C:\Scripts\Notify.ps1 -VaultUrl https://vault.example.com -SecretName AppSecrets"
}

Install-ServyService @installParams
```
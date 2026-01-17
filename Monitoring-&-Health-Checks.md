## Table of Contents

1. [Introduction](#introduction)
1. [Health Monitoring Settings](#health-monitoring-settings)
1. [GUI](#gui)
1. [CLI Options](#cli-options)
1. [CLI Example](#cli-example)

## Introduction

Servy includes **built-in health monitoring** to ensure that your services are running correctly and recover automatically from failures.  

## Health Monitoring Settings

- **Heartbeat Interval** – optional, default is 30 seconds. This is the frequency at which Servy checks if the service is responsive. Minimum is 5 seconds.  
- **Max Failed Checks** – optional, default is 3. The number of consecutive failed checks allowed before triggering a recovery action.  
- **Recovery Action** – optional. Defines what happens when health checks fail. Options:  
  - `RestartService` – restart the service  
  - `RestartProcess` – restart the process without full service restart  
  - `RestartComputer` – restart the host machine  
  - `None` – take no action  
- **Max Restart Attempts** – optional, default is 3. The maximum number of recovery attempts before giving up.
- **Failure Program Path** – optional failure program to run when process fails to start
- **Failure Startup Directory** – optional failure program startup directory
- **Failure Program Parameters** – optional failure program parameters

## GUI

You can set up recovery actions (restart, stop, or run a failure program) to automatically handle process crashes and failed health checks.

<img alt="servy-config-recovery-3 2" src="https://github.com/user-attachments/assets/93203dfd-013b-41ee-b48d-9dd8acf58da0" />

## CLI Options

- `--enableHealth` – Enable health monitoring.  
- `--heartbeatInterval` – Heartbeat interval in seconds.  
- `--maxFailedChecks` – Maximum allowed failed health checks.  
- `--recoveryAction` – Recovery action on failure. Options: `None`, `RestartService`, `RestartProcess`, `RestartComputer`.  
- `--maxRestartAttempts` – Maximum restart attempts on failure.  

## CLI Example
```powershell
.\servy-cli install `
  --name="My NodeJS Service" `
  --description="My NodeJS Server" `
  --path="C:\Program Files\nodejs\node.exe" `
  --startupDir="C:\Apps\App" `
  --params="C:\Apps\App\index.js" `
  --startupType="Automatic" `
  --enableHealth `
  --heartbeatInterval="10" `
  --maxFailedChecks="3" `
  --recoveryAction="RestartService" `
  --maxRestartAttempts="5" `
```

**Tip:** Combining health monitoring with service dependencies and pre-launch scripts ensures your services start reliably and automatically recover from failures.

## Table of Contents

1. [Introduction](#introduction)
1. [Health Monitoring Settings](#health-monitoring-settings)
1. [GUI](#gui)
1. [CLI Options](#cli-options)
1. [CLI Example](#cli-example)
1. [PowerShell Options](#powershell-options)
1. [PowerShell Example](#powershell-example)
1. [How Health Monitoring Works](#how-health-monitoring-works)
   1. [Transient Detection (Memory-Based)](#transient-detection-memory-based)
   1. [Recovery Orchestration (The Gatekeeper)](#recovery-orchestration-the-gatekeeper)
   1. [Stability Verification (Persistence-Based)](#stability-verification-persistence-based)
   1. [Health Monitoring Logic Flow](#health-monitoring-logic-flow)
   1. [Reboot Detection Example](#reboot-detection-example)
   1. [Service Restart Detection Example](#service-restart-detection-example)

## Introduction

Servy includes **built-in health monitoring** to ensure that your services are running correctly and recover automatically from failures.

If you are just getting started, here are the core behaviors of the Servy health monitor:

* **Heartbeats are Liveness Checks:** Servy checks if your process is running and responding every **30 seconds** (default).
* **Consecutive Failures Only:** Recovery is only triggered if the service fails $N$ times **in a row**. A single successful heartbeat resets the transient failure counter to zero.
* **The "Flapping" Protection:** Servy doesn't forget failures immediately. The persistent restart counter only resets to zero after the service has been stable (running without issue) for a specific **Probationary Period**.
* **Reboot Persistence:** If Servy restarts the computer to fix a service, it **remembers** how many times it has tried to fix it across reboots. This prevents your machine from entering an infinite reboot loop.
* **Safety Stop:** Once the `MaxRestartAttempts` limit is reached, Servy stops trying, runs your optional `FailureProgram`, and leaves the service **Stopped** for manual inspection.


## Health Monitoring Settings

- **Heartbeat Interval**: optional, default is 30 seconds. This is the frequency at which Servy checks if the service is responsive. Minimum is 5 seconds. A heartbeat is an internal liveness check (process existence and state), not an application-level health probe.
- **Max Failed Checks**: optional, default is 3. The number of consecutive failed checks allowed before triggering a recovery action.  
- **Recovery Action**: optional. Defines what happens when health checks fail. Options:  
  - `RestartService`: restart the service  
  - `RestartProcess`: restart the process without full service restart  
  - `RestartComputer`: restart the host machine  
  - `None`: take no action  
- **Recovery On Clean Exit**: optional (*Available starting from Servy 8.4*). Triggers the defined recovery action even if the child process exits gracefully with a clean exit code (0). By default, a clean exit stops the service intentionally without triggering recovery.
- **Max Restart Attempts**: optional, default is 3. Minimum is 0; set to 0 for unlimited restart attempts. The maximum number of recovery attempts before giving up.
- **Failure Program Path**: optional failure program to run when the process fails to start or all recovery attempts have failed.
- **Failure Startup Directory**: optional failure program startup directory.
- **Failure Program Parameters**: optional failure program parameters.

If health-monitoring is disabled, the failure program will run when the **child process exits with a non-zero code**. If health-monitoring is enabled, the failure program will only run after all recovery action retries have failed. Note: **start-up failures (e.g. a missing executable path) currently do not trigger the failure program** - check the Windows Event Log under Source `Servy` for those.

**Environment Variables:** the failure program inherits the **main service's** `EnvironmentVariables`. There is no separate `Post-Launch / Pre-Stop / Post-Stop / Failure-Program EnvironmentVariables` setting - only `Pre-Launch` supports a per-hook override.

> [!WARNING]
> Setting Max Restart Attempts to 0 (unlimited retries) bypasses the FailureProgram path, because the "quota reached" condition is never met.

## GUI

You can set up recovery actions (restart service, restart process, restart computer, or run a failure program) to automatically handle process crashes and failed health checks.

<img alt="servy-config-recovery-8 4" src="https://github.com/user-attachments/assets/9f302be8-827f-41a2-868c-d4ecac616f38" />

## CLI Options

- `--enableHealth`: Enable health monitoring.  
- `--heartbeatInterval`: Heartbeat interval in seconds.  
- `--maxFailedChecks`: Maximum allowed failed health checks.  
- `--recoveryAction`: Recovery action on failure. Options: `None`, `RestartService`, `RestartProcess`, `RestartComputer`.  
- `--recoveryOnCleanExit`: Enable recovery actions even if the process exits with a clean exit code (0). (*Available starting from Servy 8.4*)
- `--maxRestartAttempts`: Maximum restart attempts on failure.  
- `--failureProgramPath`: Path to an optional program to execute if all recovery attempts fail.  
- `--failureProgramStartupDir`: Optional working directory for the failure program.  
- `--failureProgramParams`: Optional parameters to pass to the failure program.

## CLI Example
```powershell
servy-cli install `
  --name="MyNodeService" `
  --description="My NodeJS Server" `
  --path="C:\Program Files\nodejs\node.exe" `
  --startupDir="C:\Apps\App" `
  --params="C:\Apps\App\index.js" `
  --startupType="Automatic" `
  --enableHealth `
  --heartbeatInterval="10" `
  --maxFailedChecks="3" `
  --recoveryAction="RestartProcess" `
  --recoveryOnCleanExit `
  --maxRestartAttempts="3" `
  --failureProgramPath="C:\Apps\FailureHandler.exe" `
  --failureProgramStartupDir="C:\Apps" `
  --failureProgramParams="-log C:\Logs\failure.log"
```

## PowerShell Options

The following parameters are the PowerShell equivalents of the CLI health monitoring options when using `Install-ServyService` with splatting.

- `-EnableHealth`: Enables health monitoring for the service. This is a switch parameter.
- `-HeartbeatInterval`: Heartbeat interval in seconds.
- `-MaxFailedChecks`: Maximum number of consecutive failed health checks allowed before triggering recovery.
- `-RecoveryAction`: Recovery action on failure. Valid values: `None`, `RestartService`, `RestartProcess`, `RestartComputer`.
- `-RecoveryOnCleanExit`: Switch parameter to trigger recovery actions even on a clean process exit (exit code 0). (*Available starting from Servy 8.4*)
- `-MaxRestartAttempts`: Maximum number of recovery attempts before the service is stopped.
- `-FailureProgramPath`: Path to an optional program to execute after all recovery attempts have failed.
- `-FailureProgramStartupDir`: Optional working directory for the failure program.
- `-FailureProgramParams`: Optional parameters passed to the failure program.

## PowerShell Example
```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Name                     = "MyNodeService"
    Description              = "My NodeJS Server"
    Path                     = "C:\Program Files\nodejs\node.exe"
    StartupDir               = "C:\Apps\App"
    Params                   = "C:\Apps\App\index.js"
    StartupType              = "Automatic"

    EnableHealth             = $true
    HeartbeatInterval        = 10
    MaxFailedChecks          = 3
    RecoveryAction           = "RestartService"
    RecoveryOnCleanExit      = $true
    MaxRestartAttempts       = 3

    FailureProgramPath       = "C:\Apps\FailureHandler.exe"
    FailureProgramStartupDir = "C:\Apps"
    FailureProgramParams     = "-log C:\Logs\failure.log"
}

Install-ServyService @installParams
```

## How Health Monitoring Works

Servy implements a **Tiered Recovery Architecture** designed to maximize uptime while protecting the host system from an infinite reboot loop. The logic is divided into three primary layers: **Transient Detection (Memory-Based)**, **Recovery Orchestration (The Gatekeeper)**, and **Stability Verification (Persistence-Based)**.

### Transient Detection (Memory-Based)

The service monitors the child process using a periodic heartbeat timer to filter out **noise** and transient glitches.

* **Failed Checks:** If the process is missing, has crashed, or exited cleanly while `RecoveryOnCleanExit` is enabled, a memory-based counter (`_failedChecks`) increments. (By default, a clean exit code of 0 stops the service intentionally).
* **Transient Reset:** If the process returns to a healthy state and the current failure count is greater than 0, the memory counter is immediately reset to `0`. This ensures that occasional missed heartbeats do not accumulate over long periods; recovery is only triggered by **consecutive** failures.
* **Persistence Sync:** When the process is healthy, the `restartAttempts` file is reset to `0` only if it is determined to be **expired**. A counter is considered expired if its last modification (the last recorded failure) occurred longer ago than the calculated **Adaptive Stability Window**. This ensures that the failure history is only cleared after a proven period of consistent uptime, rather than being wiped by a single "lucky" heartbeat from a "flapping" service.
* **Threshold:** Recovery is only triggered after the number of consecutive failures reaches `MaxFailedChecks`. This prevents unnecessary restarts due to momentary OS hiccups or slow process responses.
* **Purpose:** This dual-reset strategy ensures the watchdog is sensitive to immediate crashes but forgiving of intermittent, non-critical hiccups.


### Recovery Orchestration (The Gatekeeper)

When the failure threshold is reached, the system enters a managed **Recovery State**.

* **The Gatekeeper Pattern:** A thread-safe flag (`_isRecovering`) blocks any further health checks until the recovery action (Restart Process, Service, or Computer) has completely finished.
* **Quota Management:** Before executing recovery, the service checks a persistent file-based counter. If `MaxRestartAttempts` is reached, the service executes the `FailureProgram` and stops the service to allow for manual intervention.

The failure program is executed only after the persistent restart counter reaches `MaxRestartAttempts`, never during intermediate recovery attempts.

### Stability Verification (Persistence-Based)

This is the most critical layer. It manages the `restartAttempts` file on disk for each service. Unlike the transient counter, this is **not** reset immediately upon a successful heartbeat.

* **Stability Reset:** The persistent counter is only reset to `0` once the service has been running successfully for longer than the **Adaptive Stability Window**. 
* **Logic:** If the file's "Last Write Time" is older than the calculated threshold, Servy considers the service **stable** and clears the failure history.

**Pro Tip:** To manually reset the failure counter after performing maintenance, you can delete the `restartAttempts` file located in the service's data directory (`%ProgramData%\Servy\recovery\ServiceName_restartAttempts.dat`). This bypasses the Stability Window and allows for a clean start.

#### Reboot Detection (Session Persistence)

The watchdog compares the timestamp of the last restart attempt against the **System Boot Time**.

* **Logic:** If the file was modified before the current OS session, the stability reset logic is ignored for this boot session and the counter is maintained, even if the service starts cleanly after boot.
* **Purpose:** This ensures that if the service triggered a `RestartComputer` action, it "remembers" that attempt when the machine boots back up. This prevents a reboot from being used to bypass recovery quotas.

#### The Adaptive Stability Window

To prevent "Flapping" (where a process crashes shortly after starting), the persistent counter is only reset to `0` after the service survives a calculated **Probationary Period**.

**The Formula:**

The watchdog calculates the required stable uptime before the persistent restart counter is reset to zero. This formula balances high-frequency "flapping" protection with long-term operational sanity.

$$Threshold = \max(\min(D + \text{buffer}, 3600), D) + \text{PreLaunchTimeout}$$

Where:
* **$D$ (Detection Window):** `HeartbeatInterval` × `MaxFailedChecks`. The minimum time required to detect a failure.
* **Buffer:** $\max(D, 30s)$. An additional safety margin to ensure the service is stable.
* **$3600$:** A 1-hour cap (3600 seconds) to ensure administrators don't wait indefinitely for a reset on slow-pulse services.
* **$\min(\dots, 3600)$:** Applies the 1-hour "Operator Sanity" cap.
* **$\max(\dots, D)$:** Acts as a **Safety Floor**, ensuring the reset threshold is never shorter than the time it takes to perform a single detection cycle.

The combination of a "Cap" and a "Floor" ensures the system is pragmatic but safe. Without the **1-hour cap**, a service checking in once a day would take 48 hours to reset, which frustrates manual troubleshooting. Without the **Detection Window floor**, a very slow service could "reset" its failure counter before it even performs its first real health check.

* **Fast Services:** Must stay healthy for at least **twice** their detection window.
* **Human-Scale Cap:** The stability window is capped at **1 hour** to remain pragmatic for operators.
* **Safety Floor:** The window is never shorter than the detection window ($D$), ensuring at least one full health cycle passes.
* **Warm-up Awareness:** If Pre-Launch is enabled, the threshold is extended by the `PreLaunchTimeout` to account for slow initialization.

**Logic Examples & Threshold Scenarios**

The following table demonstrates how the watchdog adapts to different heartbeat configurations:

| Heartbeat Interval | Max Failed Checks | Detection Window $D$ | Raw Buffer $D + \max(D, 30s)$ | Final Reset Threshold | Strategy Applied |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **5 Seconds** | 3 | **15 Seconds** | 45 Seconds | **45 Seconds** | **Buffered:** $D$ + 30s (minimum safety margin). |
| **5 Seconds** | 1 | **5 Seconds** | 35 Seconds | **35 Seconds** | **Buffered:** $D$ + 30s (minimum safety margin). |
| **10 Seconds** | 3 | **30 Seconds** | 60 Seconds | **60 Seconds** | **Proportional:** Standard $2 \times D$ window. |
| **1 Minute** | 3 | **3 Minutes** | 6 Minutes | **6 Minutes** | **Proportional:** Ensures survival through multiple beats. |
| **15 Minutes** | 3 | **45 Minutes** | 90 Minutes | **60 Minutes** | **Capped:** 1-hour limit for operator sanity. |
| **1 Hour** | 3 | **3 Hours** | 6 Hours | **3 Hours** | **Floored:** Safety floor overrides the cap. |
| **1 Day** | 3 | **3 Days** | 6 Days | **3 Days** | **Floored:** Ensures functionality for slow-pulse services. |

**Pre-Launch Considerations**

If `PreLaunchEnabled` is active, the stability timer does not effectively start until the process has completed its initialization. For example, if a service has a **15-minute detection window**, its base stability requirement is **30 minutes** (15m window + 15m buffer). If it also takes **10 minutes to load its database** (`PreLaunchTimeout`), the final reset threshold will be **40 minutes** (30m stability + 10m warm-up). This prevents the "warm-up" period from consuming the "stability" period.

### Health Monitoring Logic Flow

For every heartbeat cycle, Servy follows this decision-making process:

1. **The Heartbeat Check**
   * Servy checks the liveness of the child process (process existence and responsiveness).

2. **IF HEALTHY:**
   * **Transient Reset:** The memory-based `_failedChecks` counter is immediately reset to `0`.
   * **Stability Check:** Servy compares the current time against the `restartAttempts` file's "Last Write Time."
   * **Persistence Reset:** If the duration exceeds the **Adaptive Stability Window**, the file-based `restartAttempts` is reset to `0`.

3. **IF UNHEALTHY:**
   * **Transient Increment:** The memory-based `_failedChecks` counter increments.
   * **Threshold Check:** If `_failedChecks < MaxFailedChecks`, the cycle ends (waiting for the next heartbeat).
   * **Gatekeeper Check:** If the threshold is met, Servy checks if a recovery is already in progress (`_isRecovering`). If true, the cycle ends to prevent overlapping recovery actions.

4. **RECOVERY ORCHESTRATION:**
   * **Quota Check:** Servy reads the persistent `restartAttempts` from disk.
   * **Failure State:** If `restartAttempts >= MaxRestartAttempts`, the recovery limit is reached. Servy executes the `FailureProgram` (if configured) and **stops the service** to allow for manual intervention.
   * **Action State:** If the limit is not reached:
     * Increment the persistent `restartAttempts` and update the file's Last Write Time.
     * Set `_isRecovering = true`.
     * Execute the configured `RecoveryAction` (Restart Process, Service, or Computer).
   * **Reboot Persistence:** If the action was `RestartComputer`, the persistent timestamp remains on disk. Upon system reboot, the "Stability Check" (Step 2) will see the recent timestamp and preserve the failure count, preventing a reboot loop.

### Reboot Detection Example

Consider a service configured with:

- **Heartbeat Interval**: 10 seconds  
- **Max Failed Checks**: 3  
- **Max Restart Attempts**: 3  
- **Recovery Action**: `RestartComputer`
- **Failure Program**: `C:\Apps\FailureHandler.exe` 

#### Timeline

**Session 1: First crash sequence**

1. **12:00** Service starts normally. `restartAttempts = 0`  
2. **12:05** Service crashes repeatedly and exceeds `MaxFailedChecks` 
   - Servy triggers `RestartComputer`
   - `restartAttempts` is incremented to 1 and written to disk  
   - `restartAttempts` increments before attempting the recovery action
3. **12:06** System reboots  

**Session 2: Second crash sequence**

4. **12:10** Windows finishes reboot. Servy starts automatically  
   - Loads `restartAttempts = 1` 
   - File Last Write Time is before current OS boot time, reboot detection prevents reset  
5. **12:15** Service crashes again  
   - Servy triggers `RestartComputer`
   - `restartAttempts` increments to 2  
6. **12:16** System reboots again  

**Session 3: Third crash sequence**

7. **12:20** Windows finishes reboot. Servy starts automatically  
   - Loads `restartAttempts = 2`  
8. **12:25** Service crashes  
   - Servy triggers `RestartComputer`
   - `restartAttempts` increments to 3  
9. **12:26** System reboots again  

**Session 4: Fourth crash sequence**

10. **12:30** Windows finishes reboot. Servy starts automatically  
    - Loads `restartAttempts = 3` (already reached `MaxRestartAttempts`)  
11. **12:35** Service crashes again  
    - Servy sees that `restartAttempts` has reached the `MaxRestartAttempts` limit  
    - Recovery action is not executed  
    - Configured failure program is executed (`C:\Apps\FailureHandler.exe`)  
    - Servy stops the service to prevent infinite reboot loops  

#### Key Points

- `restartAttempts` persists across reboots. Each reboot increments it only once per recovery action  
- `MaxRestartAttempts` limit prevents endless reboot loops  
- After reaching the limit, Servy runs the failure program if configured and stops the service  
- Operators can manually intervene after the fourth crash

### Service Restart Detection Example

Consider a service configured with:

- **Heartbeat Interval**: 10 seconds  
- **Max Failed Checks**: 3  
- **Max Restart Attempts**: 3  
- **Recovery Action**: `RestartService`
- **Failure Program**: `C:\Apps\FailureHandler.exe` 

#### Timeline

**Session 1: First crash sequence**

1. **12:00** Service starts normally. `restartAttempts = 0`  
2. **12:05** Service crashes repeatedly and exceeds `MaxFailedChecks`  
   - Servy triggers `RestartService`
   - `restartAttempts` is incremented to 1 and written to disk  
   - `restartAttempts` increments before attempting the recovery action
3. **12:06** Service successfully restarts  

**Session 2: Second crash sequence**

4. **12:10** Service crashes again  
   - Servy triggers `RestartService`  
   - `restartAttempts` increments to 2  
5. **12:11** Service successfully restarts  

**Session 3: Third crash sequence**

6. **12:15** Service crashes again  
   - Servy triggers `RestartService`
   - `restartAttempts` increments to 3  
7. **12:16** Service successfully restarts  

**Session 4: Fourth crash sequence**

8. **12:20** Service crashes again  
   - Servy sees that `restartAttempts` has reached the `MaxRestartAttempts` limit  
   - Recovery action is **not** executed  
   - Configured failure program is executed (`C:\Apps\FailureHandler.exe`)  
   - Servy stops the service to prevent endless restart loops  

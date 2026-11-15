## Table of Contents

1. [Introduction](#introduction)
1. [Health Monitoring Settings](#health-monitoring-settings)
1. [CLI Options](#cli-options)
1. [CLI Example](#cli-example)
1. [PowerShell Options](#powershell-options)
1. [PowerShell Example](#powershell-example)
1. [How Health Monitoring Works](#how-health-monitoring-works)
   1. [Transient Detection (Memory-Based)](#transient-detection-memory-based)
   1. [Recovery Orchestration (The Gatekeeper)](#recovery-orchestration-the-gatekeeper)
   1. [Stability Verification (Persistence-Based)](#stability-verification-persistence-based)
      1. [Reboot Detection (Session Persistence)](#reboot-detection-session-persistence)
      1. [The Adaptive Stability Window](#the-adaptive-stability-window)
   1. [Heartbeat Ping URL Logic](#heartbeat-ping-url-logic)
   1. [Logic Examples & Threshold Scenarios](#logic-examples--threshold-scenarios)
   1. [Health Monitoring Logic Flow](#health-monitoring-logic-flow)
   1. [Reboot Detection Example](#reboot-detection-example)
   1. [Service Restart Detection Example](#service-restart-detection-example)

## Introduction

Servy includes **built-in health monitoring** to ensure that your services are running correctly and recover automatically from failures.

If you are getting started, here are the core behaviors of the Servy health monitor:

- **Heartbeats are Liveness Checks:** Servy checks if your process is running and responding every **30 seconds** (default).
- **Consecutive Failures Only:** Recovery is only triggered if the service fails $N$ times **in a row**. A single successful heartbeat resets the transient failure counter to zero.
- **The "Flapping" Protection:** Servy doesn't forget failures immediately. The persistent restart counter only resets to zero after the service has been stable (running without issue) for a specific **Probationary Period**.
- **Reboot Persistence:** If Servy restarts the computer to fix a service, it **remembers** how many times it has tried to fix it across reboots. This prevents your machine from entering an infinite reboot loop.
- **Safety Stop:** Once the `MaxRestartAttempts` limit is reached, Servy stops trying, runs your optional `FailureProgram`, and leaves the service **Stopped** for manual inspection.

## Health Monitoring Settings

The "Recovery" tab in the desktop app lets you configure automated health-monitoring and failure-handling behavior. It enables continuous internal liveness checks, optional out-of-band diagnostic pings to external monitoring platforms (e.g., [healthchecks.io](https://healthchecks.io) or [Uptime Kuma](https://github.com/louislam/uptime-kuma) Push Monitors), and customizable recovery actions to keep your application running reliably without manual intervention.

<img alt="servy-config-recovery" src="https://github.com/user-attachments/assets/84c1efba-096c-4573-88e6-5ca5b4c61a4c" />

Here are the available recovery options:

  - **Heartbeat Interval**: optional, default is 30 seconds. This is the frequency at which Servy checks if the service is responsive. A heartbeat is an internal liveness check (process existence and state), not an application-level health probe. Minimum is 5 seconds, maximum is 86400 seconds (24 hours).
  - **Max Failed Checks**: optional, default is 3. The number of consecutive failed checks allowed before triggering a recovery action. Minimum is 1, maximum is 100000.
  - **Recovery Action**: optional. Defines what happens when health checks fail. Options:
    - `RestartService` (default): restart the service
    - `RestartProcess`: restart the process without full service restart
    - `RestartComputer`: restart the host machine
    - `None`: take no action
  - **Recovery On Clean Exit**: optional. Triggers the defined recovery action even if the child process exits gracefully with a clean exit code (0). By default, a clean exit stops the service intentionally without triggering recovery.
  - **Max Restart Attempts**: optional, default is 3. The maximum number of recovery attempts before giving up. Minimum is 0 (set to 0 for unlimited restart attempts), maximum is 100000.
  - **Heartbeat URL**: optional string. An absolute HTTP/HTTPS URL (e.g., `https://hc-ping.com/uuid`) used for sending out-of-band diagnostic heartbeat pings to external monitoring services (such as healthchecks.io or Uptime Kuma).
  - **Heartbeat URL Timeout**: optional integer, default is 10 seconds (range: 2-30 seconds). Timeout for the heartbeat HTTP GET request.
  - **Heartbeat URL Flags**: optional switch/boolean. Appends `/start` to the Heartbeat URL when the service starts and when the process is healthy again after failed checks, and `/fail` when the process fails (right before any recovery action runs, or when the service stops on an error exit) (e.g., transforming `https://hc-ping.com/your-uuid` into `https://hc-ping.com/your-uuid/start` or `https://hc-ping.com/your-uuid/fail`).
  - **Failure Program Path**: optional failure program to run after all recovery attempts have failed (and, when health-monitoring is disabled, when the child process exits with a non-zero code).
  - **Failure Startup Directory**: optional failure program startup directory.
  - **Failure Program Parameters**: optional failure program parameters.

If health-monitoring is disabled, the failure program will run when the **child process exits with a non-zero code**. If health-monitoring is enabled, the failure program will only run after all recovery action retries have failed. Note: **start-up failures (e.g. a missing executable path) currently do not trigger the failure program** - check Logs tab in Servy Manager or the Windows Event Log under Source `Servy` for those.

**Environment Variables:** the failure program inherits the **main service's** `EnvironmentVariables`. There is no separate `Post-Launch / Pre-Stop / Post-Stop / Failure-Program EnvironmentVariables` setting - only `Pre-Launch` supports a per-hook override.

> [!NOTE]
> `RestartService` and `RestartComputer` are not available if the service runs under `NT AUTHORITY\LocalService`, `NT AUTHORITY\NetworkService`, an IIS AppPool identity (`IIS APPPOOL\...`), or a user account without the required privileges.

> [!WARNING]
> Setting Max Restart Attempts to 0 (unlimited retries) bypasses the FailureProgram path, because the "quota reached" condition is never met.

## CLI Options

- `--enableHealth`: Enable health monitoring.
- `--heartbeatInterval`: Heartbeat interval in seconds.
- `--maxFailedChecks`: Maximum allowed failed health checks.
- `--recoveryAction`: Recovery action on failure. Options: `None`, `RestartService`, `RestartProcess`, `RestartComputer`.
- `--recoveryOnCleanExit`: Enable recovery actions even if the process exits with a clean exit code (0). (*Available starting from Servy 8.4*)
- `--maxRestartAttempts`: Maximum restart attempts on failure.
- `--heartbeatUrl`: Absolute URL for out-of-band diagnostic heartbeat pings. This is a sensitive option: prefer the `SERVY_HEARTBEAT_URL` environment variable (v10.4+), which takes precedence over `--heartbeatUrl` when both are set (see [Security](https://github.com/aelassas/servy/wiki/Security) for the full list of sensitive fields).
- `--heartbeatUrlTimeoutSeconds`: Timeout in seconds for the heartbeat URL request.
- `--enableHeartbeatUrlFlags`: Appends `/start` to the Heartbeat URL when the service starts and when the process is healthy again after failed checks, and `/fail` when the process fails (right before any recovery action runs, or when the service stops on an error exit).
- `--failureProgramPath`: Path to an optional program to execute if all recovery attempts fail.
- `--failureProgramStartupDir`: Optional working directory for the failure program.
- `--failureProgramParams`: Optional parameters to pass to the failure program.

> [!NOTE]
> Health monitoring (`--enableHealth`) must be enabled to use `--heartbeatUrl` or recovery options. Setting recovery parameters without `--enableHealth` has no effect.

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
  --heartbeatUrl="https://hc-ping.com/your-uuid-here" `
  --heartbeatUrlTimeoutSeconds="5" `
  --enableHeartbeatUrlFlags `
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
- `-HeartbeatUrl`: String, optional. Absolute HTTP/HTTPS URL (e.g. `https://hc-ping.com/uuid`) for heartbeat pings. `Install-ServyService` passes it to `servy-cli` (v10.4+) through the `SERVY_HEARTBEAT_URL` environment variable of the child process, not on the command line, so it is not visible in the process list. If `-HeartbeatUrl` is omitted, a `SERVY_HEARTBEAT_URL` already set in the PowerShell session is passed on.
- `-HeartbeatUrlTimeoutSeconds`: Timeout in seconds for the heartbeat URL request.
- `-EnableHeartbeatUrlFlags`: Switch parameter, optional. Appends `/start` to the Heartbeat URL when the service starts and when the process is healthy again after failed checks, and `/fail` when the process fails (right before any recovery action runs, or when the service stops on an error exit).
- `-FailureProgramPath`: Path to an optional program to execute after all recovery attempts have failed.
- `-FailureProgramStartupDir`: Optional working directory for the failure program.
- `-FailureProgramParams`: Optional parameters passed to the failure program.

> [!NOTE]
> Health monitoring (`-EnableHealth`) must be enabled to use `-HeartbeatUrl` or recovery options. Setting recovery parameters without `-EnableHealth` has no effect.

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

    HeartbeatUrl             = "https://hc-ping.com/your-uuid-here"
    HeartbeatUrlTimeoutSeconds = 5
    EnableHeartbeatUrlFlags  = $true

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

- **Failed Checks:** If the process is missing, has crashed, or exited cleanly while `RecoveryOnCleanExit` is enabled, a memory-based counter (`_failedChecks`) increments. (By default, a clean exit code of 0 stops the service intentionally).
- **Transient Reset:** If the process returns to a healthy state and the current failure count is greater than 0, the memory counter is immediately reset to `0`. This ensures that occasional missed heartbeats do not accumulate over long periods; recovery is only triggered by **consecutive** failures.
- **Persistence Sync:** When the process is healthy, the persistent `restartAttempts` counter is reset to `0` only if it is determined to be **expired**. A counter is considered expired if the time it was last written (the last recorded failure) is longer ago than the calculated **Adaptive Stability Window**. This ensures that the failure history is only cleared after a proven period of consistent uptime, rather than being wiped by a single "lucky" heartbeat from a "flapping" service.
- **Threshold:** Recovery is only triggered after the number of consecutive failures reaches `MaxFailedChecks`. This prevents unnecessary restarts due to momentary OS hiccups or slow process responses.
- **Purpose:** This dual-reset strategy ensures the watchdog is sensitive to immediate crashes but forgiving of intermittent, non-critical hiccups.

### Recovery Orchestration (The Gatekeeper)

When the failure threshold is reached, the system enters a managed **Recovery State**.

- **The Gatekeeper Pattern:** A thread-safe flag (`_isRecovering`) blocks any further health checks until the recovery action (Restart Process, Service, or Computer) has completely finished.
- **Quota Management:** Before executing recovery, the service checks a persistent counter kept by the Servy host service. If `MaxRestartAttempts` is reached, the service resets the persistent `restartAttempts` counter to `0`, executes the `FailureProgram` and stops the service to allow for manual intervention. A manual start therefore begins with a full quota again.

The failure program is executed only after the persistent restart counter reaches `MaxRestartAttempts`, never during intermediate recovery attempts.

### Stability Verification (Persistence-Based)

This is the most critical layer. It manages the persistent `restartAttempts` counter for each service, which the Servy host service stores in `Servy.db` (the `RestartAttempts` and `RestartAttemptsUpdatedAtTicks` columns). Unlike the transient counter, this is **not** reset immediately upon a successful heartbeat.

- **Stability Reset:** The persistent counter is only reset to `0` once the service has been running successfully for longer than the **Adaptive Stability Window**.
- **Logic:** If the time the counter was last written is older than the calculated threshold, Servy considers the service **stable** and clears the failure history.

#### Reboot Detection (Session Persistence)

The watchdog compares the timestamp of the last restart attempt against the **System Boot Time**.

- **Logic:** If the counter was last written before the current OS session, the reset is skipped for that evaluation and its timestamp is re-anchored to the current session. The failure count survives the reboot, and the Adaptive Stability Window then starts counting fresh from boot - the counter clears only after the service stays healthy for the full window within the new session.
- **Purpose:** This ensures that if the service triggered a `RestartComputer` action, it "remembers" that attempt when the machine boots back up. This prevents a reboot from being used to bypass recovery quotas.

#### The Adaptive Stability Window

To prevent "Flapping" (where a process crashes shortly after starting), the persistent counter is only reset to `0` after the service survives a calculated **Probationary Period**.

The watchdog calculates the required stable uptime before the persistent restart counter is reset to zero. This formula balances high-frequency "flapping" protection with long-term operational sanity.

$$Threshold =
\begin{cases}
D + PreLaunchTimeout & \text{if } D > 3600 \\
\max(\min(D + \max(D, 30), 3600), D) + PreLaunchTimeout & \text{if } D \le 3600
\end{cases}$$

Where:

- **Detection Window** ($D$): `HeartbeatInterval` × `MaxFailedChecks`. The minimum time required to detect a service failure.
- **Buffer:** $\max(D, 30s)$. An additional safety margin to ensure the service has stabilized past its detection horizon.
- **$3600$ (Operator Sanity Cap):** A 1-hour limit (3600 seconds) to ensure administrators do not have to wait indefinitely for a counter reset on slow-pulse services.
- **Safety Floor** ($D$): Ensures that the final reset threshold is never shorter than the detection window itself, guaranteeing the service survives at least one full health cycle before clearing its fault history.
- **Pre-Launch Timeout:** If pre-launch is enabled, the threshold is extended by `PreLaunchTimeoutInSeconds` to prevent slow initialization cycles from consuming the stability evaluation budget.

### Heartbeat Ping URL Logic

When `HeartbeatUrl` is configured and health monitoring is enabled, Servy transmits asynchronous HTTP GET pings to the configured external monitoring endpoint according to the following rules:

- **Service Lifecycle Start:** Inside the startup sequence, if extended flags are enabled (`EnableHeartbeatUrlFlags`), Servy appends `/start` to the `HeartbeatUrl` (e.g., `https://hc-ping.com/your-uuid/start`).
- **Health Check Loop Pass (steady state):** When a health check finds the process healthy and the consecutive-failure counter is already `0`, Servy pings the exact base `HeartbeatUrl` (e.g., `https://hc-ping.com/your-uuid`).
- **Health Check Loop Pass (recovered):** When a health check finds the process healthy after one or more failed checks and extended flags are enabled (`EnableHeartbeatUrlFlags`), Servy sends `/start` instead of the bare URL, signalling that the service came back. With flags disabled, no ping is sent on that check; the bare ping resumes on the next healthy check.
- **Health Check Loop Fail / Process Crash:** Right before triggering configured recovery actions, upon process crash, or when all restart attempt quotas have been exhausted, if extended flags are enabled (`EnableHeartbeatUrlFlags`), Servy appends `/fail` to the `HeartbeatUrl` and sends the ping (e.g., `https://hc-ping.com/your-uuid/fail`).

If `HeartbeatUrl` has a query string, the `/start` or `/fail` flag is added to the URL path and the query is kept: `https://hc-ping.com/your-uuid?create=1` becomes `https://hc-ping.com/your-uuid/fail?create=1`.

### Logic Examples & Threshold Scenarios

The following table demonstrates how the watchdog adapts to different heartbeat configurations:

| Heartbeat Interval | Max Failed Checks | Detection Window ($D$) | Buffer (max(D, 30s)) | Final Reset Threshold | Strategy Applied |
| --- | --- | --- | --- | --- | --- |
| **5 Seconds** | 3 | 15 Seconds | 30 Seconds | **45 Seconds** | **Buffered:** $D$ + 30s minimum safety margin. |
| **5 Seconds** | 1 | 5 Seconds | 30 Seconds | **35 Seconds** | **Buffered:** $D$ + 30s minimum safety margin. |
| **10 Seconds** | 3 | 30 Seconds | 30 Seconds | **60 Seconds** | **Proportional:** $D$ + 30s minimum safety margin. |
| **1 Minute** | 3 | 3 Minutes ($180s$) | 3 Minutes ($180s$) | **6 Minutes** ($360s$) | **Proportional:** Standard $2 \times D$ window. |
| **15 Minutes** | 3 | 45 Minutes ($2700s$) | 45 Minutes ($2700s$) | **60 Minutes** ($3600s$) | **Capped:** 1-hour limit for operator sanity. |
| **1 Hour** | 3 | 3 Hours ($10800s$) | 3 Hours ($10800s$) | **3 Hours** ($10800s$) | **Floored (not recommended):** Detection window exceeds cap; overrides to $D$. |
| **1 Day** | 3 | 3 Days ($259200s$) | 3 Days ($259200s$) | **3 Days** ($259200s$) | **Floored (not recommended):** Detection window exceeds cap; overrides to $D$. |

> [!WARNING]
> **Floored Configurations:** If `HeartbeatInterval × MaxFailedChecks` exceeds 3600 seconds (1 hour), the detection window itself exceeds the reset cap. Servy falls back to using $D$ as the threshold and logs a warning on every stability evaluation. Keep `HeartbeatInterval × MaxFailedChecks` at or below 3600 seconds to stay within the recommended operational range.

**Pre-Launch Considerations:**

If a pre-launch script is configured (`PreLaunchExecutablePath` is set), the stability timer does not effectively start until the process has completed its initialization phase.

For example, if a service has a **1-minute detection window** ($60\text{s}$), its base stability requirement is **2 minutes** ($120\text{s}$). If it takes **5 minutes** ($300\text{s}$) to load its database dependencies (`PreLaunchTimeout`), the final reset threshold will be **7 minutes** ($420\text{s}$). This configuration architecture insulates the execution paths, ensuring warm-up latency never penalizes stability tracking.

### Health Monitoring Logic Flow

For every heartbeat cycle, Servy follows this decision-making process:

1. **The Heartbeat Check**
   - Servy checks the liveness of the child process (process existence and responsiveness).

2. **IF HEALTHY:**
   - **Transient Reset:** The memory-based `_failedChecks` counter is immediately reset to `0`.
   - **Ping URL:** If `HeartbeatUrl` is configured, Servy pings the bare URL when the failure counter was already `0`. When the process has just recovered from one or more failed checks, it sends `/start` instead if `EnableHeartbeatUrlFlags` is enabled, and no ping otherwise (see [Heartbeat Ping URL Logic](#heartbeat-ping-url-logic)).
   - **Stability Check:** Servy compares the current time against the time the `restartAttempts` counter was last written.
   - **Persistence Reset:** If the duration exceeds the **Adaptive Stability Window**, the persistent `restartAttempts` counter is reset to `0`.

3. **IF UNHEALTHY:**
   - **Transient Increment:** The memory-based `_failedChecks` counter increments.
   - **Threshold Check:** If `_failedChecks < MaxFailedChecks`, the cycle ends (waiting for the next heartbeat).
   - **Gatekeeper Check:** If the threshold is met, Servy checks if a recovery is already in progress (`_isRecovering`). If true, the cycle ends to prevent overlapping recovery actions.

4. **RECOVERY ORCHESTRATION:**
   - **Failure Signal:** If `EnableHeartbeatUrlFlags` is enabled, Servy sends a `/fail` HTTP GET ping to `HeartbeatUrl`.
   - **Quota Check:** Servy reads the persistent `restartAttempts` counter from the Servy host service.
   - **Failure State:** If `restartAttempts >= MaxRestartAttempts`, the recovery limit is reached. Servy resets the persistent `restartAttempts` counter to `0`, executes the `FailureProgram` (if configured) and **stops the service** to allow for manual intervention. A manual start therefore begins with a full quota again.
   - **Action State:** If the limit is not reached:
     - Increment the persistent `restartAttempts` counter. The host stamps the write with the current UTC time.
     - Set `_isRecovering = true`.
     - Execute the configured `RecoveryAction` (Restart Process, Service, or Computer).
   - **Reboot Persistence:** If the action was `RestartComputer`, the persistent timestamp is kept in `Servy.db`. Upon system reboot, the "Stability Check" (Step 2) will see the recent timestamp and preserve the failure count, preventing a reboot loop.

### Reboot Detection Example

Consider a service configured with:

- **Heartbeat Interval**: 10 seconds
- **Max Failed Checks**: 3
- **Max Restart Attempts**: 3
- **Recovery Action**: `RestartComputer`
- **Failure Program**: `C:\Apps\FailureHandler.exe`

With these settings the Adaptive Stability Window is 60 seconds (`D` = 30 s plus a 30 s buffer). The timeline below shows a service that fails again within that window each time. If it stayed healthy for more than 60 seconds between two crashes, `restartAttempts` would be reset to `0` and the limit would not be reached.

#### Timeline

**Session 1: First crash sequence**

1. **12:00** Service starts normally. `restartAttempts = 0`
2. **12:05** Service crashes repeatedly and exceeds `MaxFailedChecks`
   - Servy triggers `RestartComputer`
   - `restartAttempts` is incremented to 1 and persisted
   - `restartAttempts` increments before attempting the recovery action
3. **12:06** System reboots

**Session 2: Second crash sequence**

4. **12:10:00** Windows finishes reboot. Servy starts automatically
   - Loads `restartAttempts = 1`
   - The counter was last written before the current OS boot time, so it is kept and its timestamp is re-anchored to this session
5. **12:10:40** Service crashes again, inside the 60-second window
   - Servy triggers `RestartComputer`
   - `restartAttempts` increments to 2
6. **12:11** System reboots again

**Session 3: Third crash sequence**

7. **12:15:00** Windows finishes reboot. Servy starts automatically
   - Loads `restartAttempts = 2`
8. **12:15:40** Service crashes
   - Servy triggers `RestartComputer`
   - `restartAttempts` increments to 3
9. **12:16** System reboots again

**Session 4: Fourth crash sequence**

10. **12:20:00** Windows finishes reboot. Servy starts automatically
    - Loads `restartAttempts = 3` (already reached `MaxRestartAttempts`)
11. **12:20:40** Service crashes again
    - Servy sees that `restartAttempts` has reached the `MaxRestartAttempts` limit
    - Recovery action is not executed
    - Configured failure program is executed (`C:\Apps\FailureHandler.exe`)
    - Servy stops the service to prevent infinite reboot loops

#### Key Points

- `restartAttempts` persists across reboots. Each reboot increments it only once per recovery action
- `MaxRestartAttempts` limit prevents endless reboot loops
- After reaching the limit, Servy resets the counter to `0`, runs the failure program if configured and stops the service, so a manual start begins with a full quota again
- Operators can manually intervene after the fourth crash

### Service Restart Detection Example

Consider a service configured with:

- **Heartbeat Interval**: 10 seconds
- **Max Failed Checks**: 3
- **Max Restart Attempts**: 3
- **Recovery Action**: `RestartService`
- **Failure Program**: `C:\Apps\FailureHandler.exe`

With these settings the Adaptive Stability Window is 60 seconds (`D` = 30 s plus a 30 s buffer). The timeline below shows a service that fails again within that window each time. If it stayed healthy for more than 60 seconds between two crashes, `restartAttempts` would be reset to `0` and the limit would not be reached.

#### Timeline

**Session 1: First crash sequence**

1. **12:00** Service starts normally. `restartAttempts = 0`
2. **12:05** Service crashes repeatedly and exceeds `MaxFailedChecks`
   - Servy triggers `RestartService`
   - `restartAttempts` is incremented to 1 and persisted
   - `restartAttempts` increments before attempting the recovery action
3. **12:05:10** Service successfully restarts

**Session 2: Second crash sequence**

4. **12:05:40** Service crashes again, inside the 60-second window
   - Servy triggers `RestartService`
   - `restartAttempts` increments to 2
5. **12:05:50** Service successfully restarts

**Session 3: Third crash sequence**

6. **12:06:20** Service crashes again
   - Servy triggers `RestartService`
   - `restartAttempts` increments to 3
7. **12:06:30** Service successfully restarts

**Session 4: Fourth crash sequence**

8. **12:07:00** Service crashes again
   - Servy sees that `restartAttempts` has reached the `MaxRestartAttempts` limit
   - Recovery action is **not** executed
   - Configured failure program is executed (`C:\Apps\FailureHandler.exe`)
   - Servy stops the service to prevent endless restart loops

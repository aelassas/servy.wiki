## Table of Contents

1. [OS Shutdown Handling (v6.2+)](#os-shutdown-handling-v62)
1. [The Shutdown Sequence](#the-shutdown-sequence)
1. [Key Features](#key-features)
1. [Mandatory Reinstallation](#mandatory-reinstallation)
1. [Extending the Shutdown Window](#extending-the-shutdown-window)
1. [Notes](#notes)

## OS Shutdown Handling (v6.2+)

Servy v6.2+ introduces high reliability service teardown during operating system shutdown and reboot, matching the graceful-shutdown behavior expected of a Windows service wrapper.

## The Shutdown Sequence

When a system shutdown or reboot is detected, Servy executes a specialized teardown workflow designed to ensure data integrity and a graceful exit. The sequence is as follows:

1. **Pre-Shutdown Event:** Servy immediately captures the `SERVICE_CONTROL_PRESHUTDOWN` signal from the Windows Service Control Manager (SCM).
2. **Pre-Stop Hook:** If a Pre-Stop hook is configured, it is executed. By default, this runs synchronously to allow for cleanup. However, if the **Pre-Stop Timeout** is set to **0**, the hook runs in **fire-and-forget** mode and Servy proceeds immediately to the next step.
3. **Process Termination:** Servy stops the managed child process. It first attempts a graceful close (sending `WM_CLOSE` or `CTRL_C_EVENT`) before resorting to a forced termination if the process does not exit within the configured timeout.
4. **Post-Stop Hook:** If a Post-Stop hook is configured, it is executed in **fire-and-forget** mode. This hook runs after the child process has exited but does not block the service from finishing its own shutdown.
5. **Logging & Finalization:** Servy logs the successful completion of the pre-shutdown sequence to the Windows Event Log and officially transitions to the `STOPPED` state.

## Key Features

* **Pre-Shutdown Registration:** Registers for `SERVICE_CONTROL_PRESHUTDOWN`. This allows Servy to begin cleanup immediately when an OS shutdown or reboot is initiated, occurring before the standard service stop command is issued.
* **SCM Progress Reporting:** Periodically reports progress using wait hints and checkpoints to the Windows Service Control Manager (SCM), preventing premature termination during long cleanup tasks.
* **Synchronized Teardown:** Protects against race conditions when `STOP` and `PRESHUTDOWN` control codes are received concurrently.

## Mandatory Reinstallation

> [!IMPORTANT]
> **Compatibility:** You must reinstall your service using Servy v6.2+. Services installed with earlier versions lack the `SERVICE_ACCEPT_PRESHUTDOWN` flag in the SCM database and will ignore these high-priority notifications.


## Extending the Shutdown Window

By default, a Servy service (v6.2+, which registers for pre-shutdown notifications) receives the global `PreshutdownTimeout` window (180 seconds on standard Windows configurations) before the SCM proceeds. Servy dynamically sends wait hints and checkpoints to report shutdown progress, preventing the OS from prematurely killing the wrapper during active cleanup.

If your service and shutdown hooks complete within 180 seconds (or complete steadily while sending progress updates), no extra configuration is required. However, if your service needs an even higher hard ceiling before the OS enforces a timeout, you can increase the global system timeouts. Note that standard services receiving `SERVICE_CONTROL_STOP` in the subsequent shutdown phase are governed by `WaitToKillServiceTimeout`, which defaults to only **5 seconds** on current Windows versions.

Because the Service Control Manager reads these global control registry keys during system startup, a full reboot is required after applying changes.

The following PowerShell script extends the shutdown timeouts. Run it as **Administrator**, set the desired timeout in milliseconds, and then reboot the system.

```powershell
# Registry path
$registryPath = "HKLM:\SYSTEM\CurrentControlSet\Control"

# Timeout in milliseconds (example: 80 seconds)
$timeoutValue = 80000

# 1. Set PreshutdownTimeout (DWORD, milliseconds)
if (Get-ItemProperty -Path $registryPath -Name "PreshutdownTimeout" -ErrorAction SilentlyContinue) {
    Set-ItemProperty -Path $registryPath -Name "PreshutdownTimeout" -Value $timeoutValue
} else {
    New-ItemProperty -Path $registryPath -Name "PreshutdownTimeout" -Value $timeoutValue -PropertyType DWord -Force
}

# 2. Set WaitToKillServiceTimeout (REG_SZ, milliseconds)
# Note: This is stored as a string (REG_SZ) in the Windows Registry
Set-ItemProperty -Path $registryPath -Name "WaitToKillServiceTimeout" -Value "$timeoutValue"

Write-Host "Shutdown timeouts updated to $timeoutValue ms."
Write-Host "A system reboot is required for these changes to take effect."
```

## Notes

* **PreshutdownTimeout:** Controls the global fallback timeout (in milliseconds) Windows grants to pre-shutdown handling services (`SERVICE_CONTROL_PRESHUTDOWN`) before transitioning to the standard service stop phase.
* **WaitToKillServiceTimeout:** Controls the global fallback timeout (in milliseconds) Windows grants to standard services (`SERVICE_CONTROL_STOP`) before forcibly terminating non-responsive processes.
* **Configuration Tip:** Set `$timeoutValue` to exceed the maximum expected duration of your longest-running managed process and its associated shutdown hooks so Windows doesn't force-terminate it prematurely - this reduces the risk of an unclean exit but cannot guarantee one for a process that hangs or ignores its stop signal.

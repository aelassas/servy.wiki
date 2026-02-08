### OS Shutdown Handling (v6.2+)

Servy v6.2+ introduces high reliability service teardown during operating system shutdown and reboot, matching the behavior expected from robust Windows service wrappers such as NSSM.

### Key Features

* **Pre-Shutdown Registration:** Registers for `SERVICE_CONTROL_PRESHUTDOWN`. This allows Servy to begin cleanup immediately when an OS shutdown or reboot is initiated, occurring before the standard service stop command is issued.
* **SCM Progress Reporting:** Periodically reports progress using wait hints and checkpoints to the Windows Service Control Manager (SCM), preventing premature termination during long cleanup tasks.
* **Synchronized Teardown:** Protects against race conditions when `STOP` and `PRESHUTDOWN` control codes are received concurrently.

### Mandatory Reinstallation

> [!IMPORTANT]
> You must reinstall the service using a Servy v6.2 or later. Services installed with earlier versions are not registered with the `SERVICE_ACCEPT_PRESHUTDOWN` flag in the SCM database and will not receive pre-shutdown notifications.

### Extending the Shutdown Window

By default, Windows provides a limited grace period for services to stop during system shutdown. If your service and all configured shutdown hooks complete within approximately **20 to 30 seconds**, additional configuration is likely unnecessary.

However, if your service requires more time (for example, to drain long running connections or flush large buffers), you must increase the global operating system timeouts. The Service Control Manager reads these values only during system startup, so a full reboot is required after applying changes.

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

### Notes

* **PreshutdownTimeout:** This defines how long Windows waits for services that specifically handle pre-shutdown notifications before moving to the next shutdown phase.
* **WaitToKillServiceTimeout:** This defines the global time Windows waits for all services to stop before forcing termination of the remaining processes.
* **Configuration Tip:** Set `$timeoutValue` to the maximum time required for your longest running service and its associated shutdown hooks to complete cleanly.

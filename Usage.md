This page provides a comprehensive guide on how to configure, install, and manage services using Servy. Whether you are using the Servy (GUI), CLI, or PowerShell, the underlying principles remain the same.

## Table of Contents

1. [Introduction](#introduction)
1. [Quick Start](#quick-start)
1. [Service Configuration](#service-configuration)
1. [Logging & Log Rotation](#logging--log-rotation)
1. [Health Monitoring & Recovery](#health-monitoring--recovery)
1. [Advanced Configuration](#advanced-configuration)
1. [Logon & Security](#logon--security)
1. [Launch & Stop Hooks](#launch--stop-hooks)
1. [Managing Services](#managing-services)
1. [See Also](#see-also)

## Introduction

Servy is a service wrapper that transforms any executable, script, or runtime (Node.js, Python, Java, etc.) into a managed Windows Service. It provides enterprise-grade features like automatic recovery, log rotation, CPU and RAM monitoring, and lifecycle hooks that native Windows services lack.

## Quick Start

Here is the updated note for `Usage.md` with the requested hyperlink included:

> [!IMPORTANT]
> Before installing a service, make sure you are running with administrator rights. If the service runs under an account other than Local System, you must grant **Modify** access to `%ProgramData%\Servy` for the service account and run the mandatory hardening script (`Set-ServyExePermissions.ps1 -TargetAccount domain\user`) to lock down binary executables to **Read & Execute**, preventing unprivileged binary tampering and local privilege escalation. For script location and execution instructions, see the [Executable Permission Hardening Guide](./Security#executable-permission-hardening-mandatory).

1. **Launch** `Servy.exe` (Servy GUI).
2. **Name your service**: Enter a unique service name in the **Service Name** field.
3. **Select your executable**: Provide the full path to your binary in **Process Path**.
4. **Configure optional settings**: Set **Process Parameters**, **Startup Directory**, or **Description** as needed.
5. **Install**: Click the **Install** button to register it with the Windows Service Control Manager (SCM).
6. **Start**: Click **Start** to bring your service online immediately.

## Service Configuration

> [!IMPORTANT]
> **Permissions:** If the service runs under an account other than `LocalSystem`, you **must** grant **Modify** access to `%ProgramData%\Servy` for that account. For more information, check out Servy's [Security Model](./Security).

### Primary Settings
* **Service Name (required)**: The unique service name for Windows.
* **Display Name**: The human-readable name shown in `services.msc`.
* **Description**: A brief summary of the service's purpose.
* **Process Path (required)**: Full path to the executable (e.g., `C:\Program Files\nodejs\node.exe`). Supports environment variable expansion.
* **Startup Directory**: The working directory for the process. Defaults to the executable's folder.
* **Parameters**: Command-line arguments passed to the executable.
* **Startup Type**: Choose between `Automatic (Default)`, `Automatic (Delayed start)`, `Manual`, or `Disabled`.
* **Process Priority**: Choose between `Idle`, `Below Normal`, `Normal (Default)`, `Above Normal`, `High` or `Real Time (Use with caution)`.
* **Cpu Affinity**: Logical CPUs the process may run on (e.g., `0-3,8` or `0xFF00`). See this [FAQ](./FAQ#how-and-why-should-i-use-cpu-affinity-with-servy) for further details.
* **Timeouts**:
    * **Start Timeout**: Seconds to wait for a successful start (Default: `10s`).
    * **Stop Timeout**: Seconds to wait for the process to exit gracefully before killing it (Default: `5s`).
* **Enable Console UI**: For interactive console apps; disables stdout/stderr redirection.

## Logging & Log Rotation

Servy captures `stdout` (standard output) and `stderr` (error output) and writes them to files.

* **Size-based Rotation**: Automatically rolls logs when they reach a specific size (e.g., 10MB).
* **Date-based Rotation**: Rolls logs on a `Daily`, `Weekly`, or `Monthly` interval.
* **Retention**: Set **Max Rotations** to limit the number of old log files kept on disk.

For advanced logging configurations, see [Logging & Log Rotation](./Logging-&-Log-Rotation).

## Health Monitoring & Recovery

Servy can monitor your application's health and automatically take action if it fails.

* **Heartbeat**: Servy checks if the process is still alive at defined intervals.
* **Recovery Actions**: Choose to **Restart Process**, **Restart Service**, or **Restart Computer** upon failure.
* **Heartbeat URL**: An absolute HTTP/HTTPS URL (e.g., `https://hc-ping.com/uuid`) used for sending out-of-band diagnostic heartbeat pings to external monitoring services (such as [healthchecks.io](https://healthchecks.io/) or Uptime Kuma).
* **Failure Program**: Specify an external script or app to run specifically when a failure is detected.

For detailed setup, see [Health Monitoring & Recovery](./Health-Monitoring-&-Recovery).

## Advanced Configuration

### Environment Variables
Define process-specific environment variables without polluting the system-wide environment.
* **Format**: `KEY=VALUE` (one per line or separated by `;`).
* **Expansion**: Supports referencing other variables, e.g., `PATH=%PATH%;C:\CustomBin`.
* **Escaping**: Use `\;` for literal semicolons and `\=`  for literal equals.

See [Environment Variables](./Environment-Variables) for the full resolution order.

### Service Dependencies
Ensure your service only starts after other required services (like `MSSQLSERVER` or `Docker`) are ready. Use the internal **Service Name**, not the Display Name.

See [Service Dependencies](./Service-Dependencies).

## Logon & Security

Servy allows you to configure the service identity, supporting:
* **Local Accounts**: `.\username`
* **Domain Accounts**: `DOMAIN\username`
* **Managed Service Accounts**: `DOMAIN\gMSA$`

**Security Note:** Stored passwords are encrypted using **AES-256**. For technical details on how Servy handles credentials, see the [Security](./Security) model.

## Launch & Stop Hooks

Servy provides four distinct hook points to manage your service lifecycle:

| Hook | Typical Use Case |
| :--- | :--- |
| **Pre-Launch** | Fetching secrets, generating config files. |
| **Post-Launch** | Sending "Started" notifications, initializing DB migrations. |
| **Pre-Stop** | Graceful drain of connections, flushing buffers. |
| **Post-Stop** | Temporary file cleanup, post-mortem logging. |

* Detailed Startup Guide: [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions)
* Detailed Shutdown Guide: [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions)

## Managing Services

* **Servy Manager**: Use the GUI for real-time status monitoring, log viewing, and configuration updates. See [Servy Manager](./Servy-Manager).
* **Servy CLI**: Ideal for automation and remote management. See [Servy CLI](./Servy-CLI).
* **PowerShell**: Use the native module for CI/CD integration. See [Servy PowerShell Module](./Servy-PowerShell-Module).
* **Portability**: Use the **Export/Import** feature to move service configurations between servers. See [Export/Import Services](./Export-Import-Services).

**Next Step:** Ready to deploy? Check out the [Examples & Recipes](./Examples-&-Recipes) for pre-configured setups for Node.js, Python, and Java applications.

## See Also
* [Servy Desktop App](./Servy-Desktop-App)
* [Servy Manager](./Servy-Manager)
* [Servy CLI](./Servy-CLI)
* [PowerShell Module](./Servy-PowerShell-Module)
* [Examples & Recipes](./Examples-&-Recipes)
* [Shutdown & Teardown](./Shutdown-&-Teardown)
* [Service Event Notifications](./Service-Event-Notifications)
* [Comparison with Alternatives](./Comparison-with-Alternatives)
* [Troubleshooting](./Troubleshooting)
* [FAQ](./FAQ)

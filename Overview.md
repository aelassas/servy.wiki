## Table of Contents

1. [Get Started](#get-started)
1. [Quick Example](#quick-example)
1. [Desktop App](#desktop-app)
   1. [Service Details](#service-details)
   1. [Logging](#logging)
   1. [Recovery](#recovery)
   1. [Advanced](#advanced)
   1. [Log On](#log-on)
   1. [Pre-Launch](#pre-launch)
   1. [Post-Launch](#post-launch)
   1. [Pre-Stop](#pre-stop)
   1. [Post-Stop](#post-stop)
1. [Manager App](#manager-app)
   1. [Services](#services)
   1. [Performance](#performance)
   1. [Console](#console)
   1. [Dependencies](#dependencies)
   1. [Logs](#logs)
1. [CLI / PowerShell](#cli--powershell)
   1. [CLI](#cli)
   1. [PowerShell](#powershell)
1. [See Also](#see-also)

> [!IMPORTANT]
> **Console UI Compatibility**
> If your app tries to visually update the command prompt (like clearing the screen or moving the cursor), it will crash when running as a background service since services don't have visible windows. To fix this without changing your code, enable the **Enable Console UI** option in the service configuration while installing your service.

## Get Started

Servy lets you run any application as a native Windows service with full control over startup, environment, logging, and lifecycle management.

You can manage services using the desktop app (GUI), the CLI (`servy-cli`), or PowerShell.

> [!NOTE]
> **Before You Begin**
>
> Servy requires administrator rights to install and manage Windows services. If you are using a modern Windows workstation or server, choose the .NET 10.0+ build. If you need support for older platforms such as Windows 7 SP1 or Windows Server 2008 R2, use the .NET Framework 4.8 build instead.

To get started, download the latest release from [GitHub](https://github.com/aelassas/servy/releases/latest) or install via a package manager:

**WinGet**
```powershell
winget install servy
```

**Chocolatey**
```powershell
choco install -y servy
```

**Scoop**
```powershell
scoop bucket add extras
scoop install servy
```

**Patch My PC**

Servy is available in the official [Patch My PC catalog](https://patchmypc.com/supported-products/) for enterprise automated deployment and updates via Microsoft Intune and ConfigMgr (SCCM).

After installation, the Servy directory is automatically added to the system **PATH** environment variable. This allows you to run `servy-cli` directly from any elevated Command Prompt or PowerShell session.

## Quick Example

You can manage services using the [desktop app (GUI)](./Servy-Desktop-App), the [CLI](./Servy-CLI), or [PowerShell](./Servy-PowerShell-Module).

Here's a minimal example using the CLI to run a Node.js app as a Windows service:

```powershell
servy-cli install `
  --name="MyService" `
  --path="C:\Program Files\nodejs\node.exe" `
  --startupDir="C:\MyServer" `
  --params="server.js" `
  --enableHealth
```

This creates a service named `MyService` that runs your Node.js server in the background, starts automatically with Windows, and has [health monitoring](./Health-Monitoring-&-Recovery) enabled.

Then start the service:

```cmd
servy-cli start --name="MyService"
```

Or from an **elevated** Command Prompt:

```cmd
sc.exe start MyService
```

Explore more [examples and recipes](./Examples-&-Recipes) for Python, Java, Go, and other popular frameworks.

## Desktop App

### Service Details

This tab lets you configure the main service properties such as name, description, executable path, arguments, startup directory, and startup type.

<img alt="servy-config-main" src="https://github.com/user-attachments/assets/ada585ff-1f6a-487f-ac37-4779137dd6b4" />

For more details on CPU affinity, see the [FAQ](./FAQ#how-and-why-should-i-use-cpu-affinity-with-servy).

### Logging

This tab lets you configure `stdout` and `stderr` logging, including size-based log rotation, date-based log rotation, the maximum number of rotated log files to retain, and additional options such as enabling debug logs.

<img alt="servy-config-logging" src="https://github.com/user-attachments/assets/b79978ec-1740-464d-b9c7-57b2151cc853" />

> [!NOTE]
> Enabling the debug option will record sensitive information in the local log file at `%ProgramData%\Servy\logs\Servy.Service.log`. This behavior only occurs when internal local logging is enabled in the `Servy.Service` configuration settings file (enabled by default). To maintain security, sensitive data is never recorded in the Windows Event Log or displayed within the CLI and PowerShell module.

For detailed information about logging, check out the [Logging & Log Rotation](./Logging-&-Log-Rotation) documentation.

### Recovery

This tab lets you configure automated health-monitoring and failure-handling behavior. It enables continuous internal liveness checks, optional out-of-band diagnostic pings to external monitoring platforms (e.g., [healthchecks.io](https://healthchecks.io) or [Uptime Kuma](https://github.com/louislam/uptime-kuma) Push Monitors), and customizable recovery actions to keep your application running reliably without manual intervention.

<img alt="servy-config-recovery" src="https://github.com/user-attachments/assets/84c1efba-096c-4573-88e6-5ca5b4c61a4c" />

For detailed information about health monitoring and recovery, check out the [Health Monitoring & Recovery](./Health-Monitoring-&-Recovery) documentation.

### Advanced

The advanced tab provides additional configuration options such as environment variables and service dependencies.

<img alt="servy-config-advanced" src="https://github.com/user-attachments/assets/75aaf4e2-8b6d-4d9f-a3e3-5534dd466961" />

For detailed information about environment variables, check out the [Environment Variables](./Environment-Variables) documentation.

For detailed information about service dependencies, check out the [Service Dependencies](./Service-Dependencies) documentation.

### Log On

This tab allows you to configure the service account, including support for local accounts, domain accounts, and gMSA accounts.

Servy securely encrypts stored passwords using AES. For more details, see the [Security](./Security) page.

<img alt="servy-config-logon" src="https://github.com/user-attachments/assets/e1d8e4cd-dcbb-4126-8928-a0428566a6dc" />

You can also run the service under:

* `NT AUTHORITY\NetworkService`
* `NT AUTHORITY\LocalService`
* Passwordless accounts

<img alt="servy-config-logon-builtin-accounts" src="https://github.com/user-attachments/assets/5681b397-6f38-4a19-9754-c5999e670fd7" />

> [!IMPORTANT]
> If the service runs under an account other than Local System, you must grant **Modify** access to `%ProgramData%\Servy` for the service account and run the mandatory hardening script (`Set-ServyExePermissions.ps1 -TargetAccount "domain\user"`) to lock down binary executables to **Read & Execute**, preventing unprivileged binary tampering and local privilege escalation. For script location and execution instructions, see the [Executable Permission Hardening Guide](./Security#executable-permission-hardening-mandatory).

### Pre-Launch

Configure an optional pre-launch program that runs before the main service process starts. This can be used to prepare the environment, set up dependencies, or run initialization scripts. By default, the pre-launch hook runs synchronously with a timeout. If the pre-launch script exits with a non-zero exit code or times out, the service will fail to start unless the **Ignore Failure** option is enabled.

Set the timeout to 0 to run the pre-launch hook in fire-and-forget mode. When set to 0, the hook is started and the service is launched immediately without waiting for completion. Use this only for tasks that do not affect the service's ability to start or run correctly. `stdout`/`stderr` redirection and retries are not available in fire-and-forget mode.

Orphaned fire-and-forget pre-launch hooks are cleaned up when the service stops.

<img alt="servy-config-pre-launch" src="https://github.com/user-attachments/assets/74dc7d88-60cf-453d-b070-9bf270a42e77" />

For detailed information about the pre-launch hook, check out the [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions) documentation.

### Post-Launch

Configure an optional post-launch program that runs after the process starts successfully.

<img alt="servy-config-post-launch" src="https://github.com/user-attachments/assets/8877dca7-c89f-4285-b5f4-b6ccab17e538" />

Orphaned post-launch hooks are cleaned up when the service stops.

For detailed information about the post-launch hook, check out the [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions) documentation.

### Pre-Stop

Configure an optional script or executable to run before the main service stops. This can be used for graceful shutdown tasks such as notifying external systems or draining resources. The pre-stop process runs synchronously and extends the service stop timeout while it is running. Set the timeout to 0 to run the pre-stop process in fire-and-forget mode.

<img alt="servy-config-pre-stop" src="https://github.com/user-attachments/assets/8b69bf5b-1e74-4d5d-b64f-55635e3cb798" />

For detailed information about the pre-stop hook, check out the [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions) documentation.

### Post-Stop

Configure an optional script or executable to run after the wrapped process and all of its child processes have exited. The post-stop process is started in fire-and-forget mode and does not block service shutdown.

<img alt="servy-config-post-stop" src="https://github.com/user-attachments/assets/43eb220c-f38a-41f7-ba36-cba9661a064c" />

For detailed information about the post-stop hook, check out the [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions) documentation.

## Manager App

Servy Manager is a utility for Servy that provides a centralized interface to manage and monitor all services installed or imported into Servy.

### Services

The Manager provides a central place to view all installed services, their status, CPU & RAM usage in real time, and quick actions (start, stop, restart, install, uninstall, remove, edit, copy PID).

<img alt="servy-manager-services" src="https://github.com/user-attachments/assets/bed472ea-35b5-4b78-9f19-3377f2a73342" />

### Performance

Monitor CPU & RAM usage in real time from the Performance tab with live graphs.

<img alt="servy-manager-performance" src="https://github.com/user-attachments/assets/82ad2034-eb74-49fd-aabd-f68e9bac7394" />

### Console

Monitor service `stdout` and `stderr` output in real time from a single, unified console.

The Console view automatically loads recent log history, continues tailing live output, and keeps both streams ordered by timestamp for accurate troubleshooting.

You can filter logs instantly, pause updates while selecting or copying text, and resume live streaming without losing context.

<img alt="servy-manager-console" src="https://github.com/user-attachments/assets/8734acde-b59c-478c-b4af-797ea99d5884" />

### Dependencies

The Dependencies tab provides a visual representation of a service dependency tree retrieved from the Service Control Manager (SCM). Each dependency is displayed with its current status, where running services are shown in green, stopped services in red, and cycles in orange. The tree can be refreshed at any time using the Refresh button or by pressing **F5**.

This view is especially useful for understanding startup and shutdown order, diagnosing why a service fails to start, and quickly identifying stopped or missing dependencies that may impact service availability.

<img alt="servy-manager-dependencies" src="https://github.com/user-attachments/assets/9d69b45c-4059-4dd1-86f8-a9a5f9a35427" />

### Logs

Servy writes logs to both the Windows Event Log and log files in `%ProgramData%\Servy\logs`, and its built-in log viewer lets you inspect them in real time directly from the GUI.

<img alt="servy-manager-logs" src="https://github.com/user-attachments/assets/53eba82a-a879-4aa6-8af8-68928fa5aa5a" />

## CLI / PowerShell

Servy also comes with a [PowerShell module](./Servy-PowerShell-Module) and [CLI commands](./Servy-CLI), enabling full automation and integration into CI/CD pipelines.

### CLI

[CLI commands](./Servy-CLI)

<img alt="servy-cli" src="https://github.com/user-attachments/assets/b47127dd-8e83-4920-acbf-d5bc64ca6f12" />

### PowerShell

[PowerShell module](./Servy-PowerShell-Module)

<img alt="servy-powershell" src="https://github.com/user-attachments/assets/7c3684ee-7337-4967-bf70-d3056a54d8c7" />

## See Also
* [Installation Guide](./Installation-Guide)
* [Usage](./Usage)
* [Servy Desktop App](./Servy-Desktop-App)
* [Servy Manager](./Servy-Manager)
* [Servy CLI](./Servy-CLI)
* [Servy PowerShell Module](./Servy-PowerShell-Module)
* [Examples & Recipes](./Examples-&-Recipes)
* [Export/Import Services](./Export-Import-Services)
* [Service Event Notifications](./Service-Event-Notifications)

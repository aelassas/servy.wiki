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

> [!IMPORTANT]
> **Desktop Interaction and Session 0 Isolation**
>
> Servy can wrap any executable as a native Windows service, including GUI apps as long as they do not require an interactive desktop session. Like all Windows service wrappers (including NSSM and WinSW), Servy processes execute within **Session 0**, which runs in an isolated environment without interactive desktop access.
>
> If you attempt to run a GUI application that requires an interactive desktop as a service, it will fail to start or crash at runtime, often throwing errors such as Access Violation (`0xC0000005`) or Null Pointer Exception. If your application requires an active desktop session, use an alternative automation tool (such as **Windows Task Scheduler** configured to run only when a user is logged on) instead.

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

After a default installation `servy-cli` is on the system **PATH** - see [Installation Guide](./Installation-Guide#add-servy-to-path) for the option that controls this and for the portable package.

## Quick Example

You can manage services using the [desktop app (GUI)](./Servy-Desktop-App), the [CLI](./Servy-CLI), or [PowerShell](./Servy-PowerShell-Module).

Here's a minimal example using the CLI to run a Node.js app as a Windows service. Run it from an elevated PowerShell prompt: installing, starting and stopping a Windows service all require administrator privileges.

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

```powershell
servy-cli start --name="MyService"
```

Or from an **elevated** Command Prompt:

```cmd
sc.exe start MyService
```

Explore more [examples and recipes](./Examples-&-Recipes) for Python, Java, Go, and other popular frameworks.

## Desktop App

The [Servy Desktop App](./Servy-Desktop-App) provides an intuitive graphical interface to configure, install, and manage individual Windows services.

### Service Details

Configure core service properties including name, description, executable path, arguments, working directory, and startup type. See [Servy Desktop App](./Servy-Desktop-App#service-details).

<img alt="servy-config-main" src="https://github.com/user-attachments/assets/ada585ff-1f6a-487f-ac37-4779137dd6b4" />

For more details on CPU affinity, see the [FAQ](./FAQ#how-and-why-should-i-use-cpu-affinity-with-servy).

### Logging

Configure `stdout` and `stderr` log file redirection, size-based and date-based log rotation, and retention policies. See [Logging & Log Rotation](./Logging-&-Log-Rotation).

<img alt="servy-config-logging" src="https://github.com/user-attachments/assets/b79978ec-1740-464d-b9c7-57b2151cc853" />

> [!NOTE]
> Enabling the debug option will record sensitive information in the local log file at `%ProgramData%\Servy\logs\Servy.Service.log`. This behavior only occurs when local logging is enabled, which is the default setting. To maintain security, sensitive data is never recorded in the Windows Event Log or displayed within the CLI and PowerShell module.

For detailed information about logging, check out the [Logging & Log Rotation](./Logging-&-Log-Rotation) documentation.

### Recovery

Configure automated liveness checks, external diagnostic heartbeat pings, and automatic restart behavior. See [Health Monitoring & Recovery](./Health-Monitoring-&-Recovery).

<img alt="servy-config-recovery" src="https://github.com/user-attachments/assets/84c1efba-096c-4573-88e6-5ca5b4c61a4c" />

For detailed information about health monitoring and recovery, check out the [Health Monitoring & Recovery](./Health-Monitoring-&-Recovery) documentation.

### Advanced

Set custom process environment variables and Windows service dependencies. See [Environment Variables](./Environment-Variables) and [Service Dependencies](./Service-Dependencies).

<img alt="servy-config-advanced" src="https://github.com/user-attachments/assets/75aaf4e2-8b6d-4d9f-a3e3-5534dd466961" />

For detailed information about environment variables, check out the [Environment Variables](./Environment-Variables) documentation.

For detailed information about service dependencies, check out the [Service Dependencies](./Service-Dependencies) documentation.

### Log On

Configure service execution accounts including `LocalSystem`, built-in service accounts, domain accounts, and gMSAs. See [Security](./Security).

<img alt="servy-config-logon" src="https://github.com/user-attachments/assets/e1d8e4cd-dcbb-4126-8928-a0428566a6dc" />

You can also run the service under:

* `NT AUTHORITY\NetworkService`
* `NT AUTHORITY\LocalService`
* Passwordless accounts

<img alt="servy-config-logon-builtin-accounts" src="https://github.com/user-attachments/assets/5681b397-6f38-4a19-9754-c5999e670fd7" />

> [!IMPORTANT]
> If the service runs under an account other than Local System, you must run the mandatory hardening script (`Set-ServyExePermissions.ps1 -TargetAccount "domain\user"`) for the service account. It grants the account **Modify** access to `%ProgramData%\Servy` and locks down binary executables to **Read & Execute**, preventing unprivileged binary tampering and local privilege escalation. For script location and execution instructions, see the [Executable Permission Hardening Guide](./Security#executable-permission-hardening-mandatory).

### Pre-Launch

Execute custom initialization scripts or executables before the main service process starts. See [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions).

<img alt="servy-config-pre-launch" src="https://github.com/user-attachments/assets/74dc7d88-60cf-453d-b070-9bf270a42e77" />

For detailed information about the pre-launch hook, check out the [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions) documentation.

### Post-Launch

Run auxiliary tasks immediately after the primary process launches successfully. See [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions).

<img alt="servy-config-post-launch" src="https://github.com/user-attachments/assets/8877dca7-c89f-4285-b5f4-b6ccab17e538" />

For detailed information about the post-launch hook, check out the [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions) documentation.

### Pre-Stop

Run graceful shutdown tasks or resource draining scripts prior to stopping the main service. See [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions).

<img alt="servy-config-pre-stop" src="https://github.com/user-attachments/assets/8b69bf5b-1e74-4d5d-b64f-55635e3cb798" />

For detailed information about the pre-stop hook, check out the [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions) documentation.

### Post-Stop

Execute post-cleanup tasks after the primary service and all child processes have completely exited. See [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions).

<img alt="servy-config-post-stop" src="https://github.com/user-attachments/assets/43eb220c-f38a-41f7-ba36-cba9661a064c" />

For detailed information about the post-stop hook, check out the [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions) documentation.

## Manager App

[Servy Manager](./Servy-Manager) is a central administrative interface to manage, monitor, and inspect all services installed across the system.

### Services

View all registered services, inspect real-time CPU/RAM metrics, and trigger lifecycle actions. See [Servy Manager](./Servy-Manager#services).

<img alt="servy-manager-services" src="https://github.com/user-attachments/assets/bed472ea-35b5-4b78-9f19-3377f2a73342" />

### Performance

Track real-time CPU and memory utilization using live visual performance graphs. See [Servy Manager](./Servy-Manager#performance).

<img alt="servy-manager-performance" src="https://github.com/user-attachments/assets/82ad2034-eb74-49fd-aabd-f68e9bac7394" />

### Console

Stream unified `stdout` and `stderr` console output in real time with live filtering and tailing controls. See [Servy Manager](./Servy-Manager#console).

<img alt="servy-manager-console" src="https://github.com/user-attachments/assets/8734acde-b59c-478c-b4af-797ea99d5884" />

### Dependencies

Inspect full Windows Service Control Manager (SCM) dependency trees with status color coding. See [Servy Manager](./Servy-Manager#dependencies).

<img alt="servy-manager-dependencies" src="https://github.com/user-attachments/assets/9d69b45c-4059-4dd1-86f8-a9a5f9a35427" />

### Logs

Inspect Windows Event Log entries directly within the application viewer. See [Servy Manager](./Servy-Manager#logs).

<img alt="servy-manager-logs" src="https://github.com/user-attachments/assets/53eba82a-a879-4aa6-8af8-68928fa5aa5a" />

## CLI / PowerShell

Servy includes a command-line interface (`servy-cli`) and a [PowerShell module](./Servy-PowerShell-Module) for full automation and CI/CD integration.

### CLI

Execute service operations directly via command-line arguments or configuration files. See [Servy CLI](./Servy-CLI).

<img alt="servy-cli" src="https://github.com/user-attachments/assets/b47127dd-8e83-4920-acbf-d5bc64ca6f12" />

### PowerShell

Manage services natively using PowerShell cmdlets and pipeline objects. See [Servy PowerShell Module](./Servy-PowerShell-Module).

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

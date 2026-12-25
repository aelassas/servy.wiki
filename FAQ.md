## Table of Contents

### [Introduction](#introduction-1)

### [General Overview](#general-overview-1)

1. [What's the use case for Servy?](#whats-the-use-case-for-servy)
1. [Should I run an app as a service or a tray app?](#should-i-run-an-app-as-a-service-or-a-tray-app)
1. [Things that should be a service should already be a service?](#things-that-should-be-a-service-should-already-be-a-service)
1. [Why choose a Windows service instead of building outside the Windows ecosystem?](#why-choose-a-windows-service-instead-of-building-outside-the-windows-ecosystem)

### [Comparisons](#comparisons-1)

1. [Is Servy the same as Windows Task Scheduler?](#is-servy-the-same-as-windows-task-scheduler)
1. [How does Servy compare to sc.exe?](#how-does-servy-compare-to-scexe)
1. [How does Servy compare to NSSM?](#how-does-servy-compare-to-nssm)
1. [How does Servy compare to WinSW?](#how-does-servy-compare-to-winsw)
1. [How does Servy compare to SrvAny?](#how-does-servy-compare-to-srvany)
1. [How does Servy compare to Docker Desktop?](#how-does-servy-compare-to-docker-desktop)
1. [How does Servy compare to Tanuki's wrapper and is it compatible with Waratek RASP?](#how-does-servy-compare-to-tanukis-wrapper-and-is-it-compatible-with-waratek-rasp)
1. [Can Servy replace PM2 for Node.js on Windows?](#can-servy-replace-pm2-for-nodejs-on-windows)
1. [Why not Microsoft.Extensions.Hosting.WindowsServices?](#why-not-microsoftextensionshostingwindowsservices)

### [Technical Configuration](#technical-configuration-1)

1. [What types of applications can Servy run as a service?](#what-types-of-applications-can-servy-run-as-a-service)
1. [How do I run scripts like batch or PowerShell with Servy?](#how-do-i-run-scripts-like-batch-or-powershell-with-servy)
1. [Does Servy support both console apps and GUI apps?](#does-servy-support-both-console-apps-and-gui-apps)
1. [Can I set a custom working directory?](#can-i-set-a-custom-working-directory)
1. [Does Servy support running services under custom user accounts?](#does-servy-support-running-services-under-custom-user-accounts)
1. [How do I update a service configuration?](#how-do-i-update-a-service-configuration)
1. [Can I use Servy in automated deployments (CI/CD)?](#can-i-use-servy-in-automated-deployments-cicd)

### [Service Lifecycle & Hooks](#service-lifecycle--hooks-1)

1. [Does Servy support automatic restarts?](#does-servy-support-automatic-restarts)
1. [What happens if the monitored process crashes?](#what-happens-if-the-monitored-process-crashes)
1. [Does Servy support running a script on service failure?](#does-servy-support-running-a-script-on-service-failure)
1. [What is the pre-launch hook in Servy?](#what-is-the-pre-launch-hook-in-servy)
1. [What happens if the pre-launch hook fails?](#what-happens-if-the-pre-launch-hook-fails)
1. [Can I pass arguments and environment variables to the pre-launch process?](#can-i-pass-arguments-and-environment-variables-to-the-pre-launch-process)
1. [Is the pre-launch hook synchronous or asynchronous?](#is-the-pre-launch-hook-synchronous-or-asynchronous)
1. [What is the post-launch hook in Servy?](#what-is-the-post-launch-hook-in-servy)
1. [When is the post-launch process executed?](#when-is-the-post-launch-process-executed)
1. [What happens if the service stops while the post-launch process is waiting?](#what-happens-if-the-service-stops-while-the-post-launch-process-is-waiting)
1. [Can I pass arguments to the post-launch process?](#can-i-pass-arguments-to-the-post-launch-process)
1. [Can I use post-launch for long-running scripts?](#can-i-use-post-launch-for-long-running-scripts)
1. [What is the difference between a Pre-Stop and a Post-Stop hook?](#what-is-the-difference-between-a-pre-stop-and-a-post-stop-hook)
1. [If the timeout is 0, does the Pre-Stop hook still run?](#if-the-timeout-is-0-does-the-pre-stop-hook-still-run)
1. [What is the danger of a 0-second timeout on a Pre-Stop hook?](#what-is-the-danger-of-a-0-second-timeout-on-a-pre-stop-hook)
1. [Is the service recreated after config change?](#is-the-service-recreated-after-config-change)

### [Logging & Monitoring](#logging--monitoring-1)

1. [Can I capture stdout and stderr logs?](#can-i-capture-stdout-and-stderr-logs)
1. [Is there a way to view service logs in real time?](#is-there-a-way-to-view-service-logs-in-real-time)
1. [Why does my editor show "not authorized" / "Access is denied" for `%ProgramData%\Servy\logs` after opening Servy or Servy Manager?](#why-does-my-editor-show-not-authorized--access-is-denied-for-programdataservylogs-after-opening-servy-or-servy-manager)
1. [Can Servy send notifications or emails on service failures or restarts?](#can-servy-send-notifications-or-emails-on-service-failures-or-restarts)
1. [Does Servy provide CPU and RAM monitoring?](#does-servy-provide-cpu-and-ram-monitoring)
1. [How does Servy Manager cache the state of each service, and how do I change or disable it?](#how-does-servy-manager-cache-the-state-of-each-service-and-how-do-i-change-or-disable-it)
1. [How do I monitor my service using a Heartbeat URL?](#how-do-i-monitor-my-service-using-a-heartbeat-url)
1. [How can I get failure alerts sent to Slack, Microsoft Teams, Phone Call, or WhatsApp?](#how-can-i-get-failure-alerts-sent-to-slack-microsoft-teams-phone-call-or-whatsapp)

### [Shutdown & Process Handling](#shutdown--process-handling-1)

1. [How does Servy stop the app?](#how-does-servy-stop-the-app)
1. [How does Servy prevent zombie processes?](#how-does-servy-prevent-zombie-processes)
1. [Will Java shutdown hooks run when a Servy service running a Java app shuts down?](#will-java-shutdown-hooks-run-when-a-servy-service-running-a-java-app-shuts-down)
1. [Does Servy make requests for additional service shutdown time?](#does-servy-make-requests-for-additional-service-shutdown-time)
1. [When exactly does the Pre-Shutdown signal occur?](#when-exactly-does-the-pre-shutdown-signal-occur)
1. [What happens if the OS shuts down or reboots?](#what-happens-if-the-os-shuts-down-or-reboots)

### [Environment & Compatibility](#environment--compatibility-1)

1. [Why do I need admin privileges?](#why-do-i-need-admin-privileges)
1. [Is Servy compatible with older Windows versions?](#is-servy-compatible-with-older-windows-versions)
1. [Does Servy work on offline servers?](#does-servy-work-on-offline-servers)
1. [Can Servy be used as part of an installer without requiring extra dependencies?](#can-servy-be-used-as-part-of-an-installer-without-requiring-extra-dependencies)
1. [What happens if I uninstall Servy?](#what-happens-if-i-uninstall-servy)

### [Advanced & Specific Scenarios](#advanced--specific-scenarios-1)

1. [Does Servy support environment variables for the wrapped process?](#does-servy-support-environment-variables-for-the-wrapped-process)
1. [Does Servy support service dependencies?](#does-servy-support-service-dependencies)
1. [Does Servy support gMSA and AD log on?](#does-servy-support-gmsa-and-ad-log-on)
1. [Why does Excel COM automation fail when my application runs as a Windows service?](#why-does-excel-com-automation-fail-when-my-application-runs-as-a-windows-service)
1. [Can Servy run OneDrive as a Service using Azure Login?](#can-servy-run-onedrive-as-a-service-using-azure-login)
1. [Does Servy support ClickOnce-like update behavior?](#does-servy-support-clickonce-like-update-behavior)
1. [Can Servy run Windows Update from a PowerShell script as a service?](#can-servy-run-windows-update-from-a-powershell-script-as-a-service)
1. [How and why should I use CPU affinity with Servy?](#how-and-why-should-i-use-cpu-affinity-with-servy)

## Introduction

Welcome to the Servy Frequently Asked Questions guide. Servy is a Windows service wrapper designed to run non-service applications, including those written in Node.js, Python, Go, Java, or .NET, as reliable and first-class Windows services.

Many background applications begin life as simple console processes. In production environments, however, they often require structured lifecycle management such as automatic restarts, graceful shutdowns, and continuous monitoring. Servy bridges the gap between portable application code and the Windows Service Control Manager (SCM) by providing a centralized way to manage logs, environment variables, process health, and recovery behavior without requiring changes to the application itself.

This FAQ covers topics ranging from initial setup and configuration to advanced lifecycle hooks and process tree management.

## General Overview

### What's the use case for Servy?

The main use case is running non-service apps as proper Windows services in a reliable and observable way.

This is useful when you have background apps like web servers, workers, schedulers, or long-running tools written in Node.js, Python, Go, or .NET. For example, an internal REST API, a background job processor, a file watcher that syncs data, a message queue consumer, a local build agent, a monitoring or metrics collector, or an automation tool that needs to run continuously in the background.

These types of applications usually need to start automatically on boot, restart if they crash or stop, run under specific local or domain accounts, expose logs for troubleshooting, and shut down cleanly during reboots or deployments without leaving orphaned processes behind.

Servy is intended for developers, IT administrators, and power users who want more control and visibility than basic service wrappers provide, especially around logging, lifecycle hooks, health checks, and monitoring.

### Should I run an app as a service or a tray app?

Tray apps work well when the app is tied to an interactive user session, but a Windows service addresses a different set of needs. Services are useful when an app must run independently of a logged-in user. They start at system boot and continue running even when no one is signed in, which is important for background workloads or machines accessed over remote sessions.

Services also integrate with SCM (Service Control Manager), which provides predictable startup and shutdown behavior, automatic restart on failure, and consistent handling during system updates or reboots. Tray apps often stop when a user logs out or a session disconnects, while services continue running uninterrupted. This makes them more reliable for long-running processes such as local APIs, background workers, schedulers, or monitoring agents.

Security is another important factor. Services can run under dedicated accounts with limited permissions, which is not always practical for user-session applications. In practice, tray apps make sense for user-facing tools that require interaction, while services are better suited for infrastructure-style workloads that need to operate consistently regardless of who is logged in.

### Things that should be a service should already be a service?

Ideally, anything that is intended to run long term on a server should be implemented as a proper Windows service from the start.

In practice, though, wrappers and service managers exist because real environments are not always ideal. A lot of software that ends up running on Windows Server was not originally written as a service. That includes legacy internal tools, third-party software where the source is not available, cross-platform apps that were designed to run as console processes, and vendor utilities that assume a Linux-style supervisor rather than the Windows Service Control Manager.

This is not limited to any one language. Node.js, Python, Java, Go, and some legacy apps often start life as console applications because that is the most portable and simplest execution model. Rewriting them as native Windows services is not always feasible or cost-effective, especially when the application already works reliably and only needs predictable startup, shutdown, and recovery behavior.

### Why choose a Windows service instead of building outside the Windows ecosystem?

Windows services are still relevant in enterprise, regulated, and on-prem setups where Windows remains the standard. A lot of production workloads are not cloud native and cannot be moved to containers or Linux.

Servy is not about promoting Windows over other platforms. It is about solving a real, recurring problem for teams that already run on Windows and need reliable background processes with proper lifecycle management, logging, and recovery. For those environments, a Windows service is still the correct and supported solution.

## Comparisons

### Is Servy the same as Windows Task Scheduler?

No. While it might be possible to recreate a similar setup using Task Scheduler, you would need to combine several different tools and scripts for process supervision, log rotation, and performance monitoring.

Servy provides a single, centralized platform to install, configure, manage, and monitor your Windows services in real time. Instead of juggling multiple tools, Servy handles process supervision, automatic restarts, live CPU/RAM usage tracking, stdout/stderr log streaming, and failure alerts out of the box.

### How does Servy compare to sc.exe?

`sc.exe` doesn't wrap any app as a service; it only manages binaries already specifically written to communicate with the Windows Service API. If you try to force a regular executable through it, the service will usually time out and fail because it doesn't know how to talk to the Service Control Manager (SCM). Servy acts as that necessary bridge, allowing you to run any app as a service without rewriting a single line of code.

Beyond staying alive, Servy replaces many tools with a single dashboard. Instead of jumping between Task Manager for RAM, Event Viewer for system errors, and raw text files for logs, you get live telemetry and searchable stdout/stderr in one view. It also handles complex lifecycle logic like running cleanup scripts, post-stop hooks, checking dependencies or pre-launch hooks, that `sc.exe` isn't built to handle.

### How does Servy compare to NSSM?

Servy and NSSM let you run any app as a native Windows service, but they solve related but slightly different problems.

Where Servy differs is visibility and day-to-day operations. With Servy you can see what a service is doing in real time, including CPU and RAM usage, live stdout and stderr output, dependency tree, and searchable logs, all from one place. This avoids jumping between Event Viewer, log files, and Task Manager when diagnosing issues.

Servy also treats service lifecycle as a first class concept. It allows running pre-launch, post-launch, pre-stop, and post-stop actions with proper logging, timeouts, and failure handling.

### How does Servy compare to WinSW?

WinSW is a solid tool but lacks some flexibility. It doesn't have a graphical user interface and is primarily an XML-configured wrapper. While WinSW supports setting a working directory, its health check and automatic recovery features are limited compared to Servy. WinSW's restart strategies rely mainly on exit codes but don't provide active health checks (like heartbeat monitoring) or advanced recovery options such as restarting the child process or the entire system after repeated failures.

### How does Servy compare to SrvAny?

For very simple scenarios, SrvAny can be sufficient when the goal is to start a process as a service. The trade-offs tend to appear around the service lifecycle and day-to-day operations. Once clean startup and shutdown behavior, recovery actions, and consistent logging become important, the limitations of SrvAny show. Servy provides the operational control and visibility that SrvAny lacks.

### How does Servy compare to Docker Desktop?

Docker Desktop gives you a visual dashboard for container logs, resource usage, and lifecycle management. Servy provides the same kind of visibility and control for the Windows Service Control Manager, so you don't have to hunt through system tools like Event Viewer or `services.msc` to see if your app is behaving.

The key difference is that while Docker provides an isolated environment (containers), Servy provides observability and control for native processes. It's a good fit for scenarios where you want the Docker-like visibility of live stdout/stderr and resource telemetry, but you need your application to run directly on the host OS with full access to the Windows environment.

### How does Servy compare to Tanuki's wrapper and is it compatible with Waratek RASP?

Tanuki's wrapper is tightly focused on the JVM and Java process lifecycle, often injecting native libraries. Servy is language-agnostic and treats the application as an external executable, staying outside the JVM boundary.

Because Servy does not instrument or modify the JVM, it avoids many compatibility issues with tools like Waratek RASP. As long as the JVM is launched with the correct options, Servy manages the service lifecycle without interfering with internal Java operations.

### Can Servy replace PM2 for Node.js on Windows?

Yes. Servy can replace PM2 on Windows by running `node.exe` directly as a native Windows service. Instead of keeping PM2 alive, your Node.js backend is managed by the Windows Service Control Manager (SCM), which is generally more reliable on Windows.

Where Servy helps most is stability and lifecycle management: native startup and shutdown, predictable restarts, logging, recovery, hooks, environment variables, service dependencies, and resource monitoring. This avoids many of the reliability issues PM2 users encounter on Windows.

If your goal is to keep a Node.js backend running reliably on a Windows server, replacing PM2 with Servy is a straightforward solution.

### Why not Microsoft.Extensions.Hosting.WindowsServices?

`Microsoft.Extensions.Hosting.WindowsServices` is aimed at apps designed to be Windows services from the ground up.

Servy is for the opposite situation: when you already have an app and you can't or don't want to rewrite it. You point Servy to an exe, and it adds practical operational features like logging, restart policies, and lifecycle hooks without changing the application code.

## Technical Configuration

### What types of applications can Servy run as a service?

Servy can run any executable, including Node.js, Python, .NET apps, batch scripts, and PowerShell scripts.

### How do I run scripts like batch or PowerShell with Servy?

Run them via their interpreters (`cmd.exe` or `powershell.exe`) by specifying the interpreter as the executable and the script path as a parameter.

### Does Servy support both console apps and GUI apps?

Yes. While services usually run background tasks, Servy can also host GUI apps as services if needed, though GUI interaction will be limited in service contexts (Session 0). This is generally discouraged by Microsoft and should only be used for legacy or transitional scenarios.

### Can I set a custom working directory?

Yes, Servy allows you to specify the startup directory to avoid path issues common with Windows services.

### Does Servy support running services under custom user accounts?

Yes, you can run a service under LocalSystem, domain accounts, AD, gMSA, or any custom user account with the required permissions.

### How do I update a service configuration?

If a service is already installed, you can update its configuration through Servy Manager. Open the service's configuration, make your changes, and click **Install** to apply them. Finally, restart the service to ensure all changes take effect.

### Can I use Servy in automated deployments (CI/CD)?

Absolutely. Servy provides a CLI and a PowerShell module, making it easy to script service installation and configuration as part of automated workflows.

This makes it suitable for tools like Azure DevOps agents, self-hosted runners, or internal build workers.

## Service Lifecycle & Hooks

### Does Servy support automatic restarts?

Yes, it includes health checks and configurable automatic recovery and restart policies.

### What happens if the monitored process crashes?

Servy executes the configured recovery action (restart service, restart process, restart computer, or none). Independently, an optional failure program can be configured to run after all recovery attempts have failed.

### Does Servy support running a script on service failure?

Yes, Servy provides an optional failure program to run after all recovery attempts have failed (and, when health-monitoring is disabled, when the child process exits with a non-zero code).

### What is the pre-launch hook in Servy?

The pre-launch hook is an optional script or executable that runs before the main service process starts. It can be used to prepare the environment or validate dependencies.

### What happens if the pre-launch hook fails?

If the pre-launch hook exits with an error, Servy stops the service startup to prevent running the main process in an invalid state, unless the **Ignore Failure** option is enabled.

### Can I pass arguments and environment variables to the pre-launch process?

Yes, you can configure both arguments and environment variables for the pre-launch process. Servy expands any environment variables before running the process.

### Is the pre-launch hook synchronous or asynchronous?

The pre-launch hook runs synchronously by default. If the pre-launch timeout is set to `0`, it starts in fire-and-forget mode (asynchronously).

### What is the post-launch hook in Servy?

The post-launch hook is an optional script or executable that runs after the main service process has started successfully and survived the startup health check.

### When is the post-launch process executed?

Servy waits for the service's **Start Timeout** (default 10 seconds, configurable via the Start Timeout setting, `--startTimeout` in the CLI, or `-StartTimeout` in the PowerShell module) to ensure the main process does not exit prematurely. If the process is still alive after that window, the post-launch action is executed asynchronously.

### What happens if the service stops while the post-launch process is waiting?

If the service stops before the post-launch process runs, the wait is canceled and the post-launch process will not run.

### Can I pass arguments to the post-launch process?

Yes, you can configure both arguments and working directory for the post-launch process.

### Can I use post-launch for long-running scripts?

Yes, the post-launch process runs independently of the main service process.

### What is the difference between a Pre-Stop and a Post-Stop hook?
A **Pre-Stop hook** executes *before* the main stop signal (a `Ctrl+C` console control event, `CTRL_C_EVENT`) is sent to the process. It is used for tasks like removing a node from a load balancer or finishing current work. A **Post-Stop hook** runs *after* the process has fully exited, typically used for cleaning up temporary files, releasing locks, or sending final logs.

### If the timeout is 0, does the Pre-Stop hook still run?
Yes, the hook is triggered, but the orchestrator does not block or wait for it to complete. It immediately proceeds to send the stop signal (`Ctrl+C` first, falling back to `TerminateProcess` after the stop timeout) to the main process. This is useful for "notification-only" hooks where you want to log an event but don't need to clean up before the process dies.

### What is the danger of a 0-second timeout on a Pre-Stop hook?
The main risk is race conditions. If your Pre-Stop hook is meant to "drain" traffic or save a state, and the main process exits 10 milliseconds later, the hook will likely be terminated mid-execution. Use a 0 timeout only for non-critical side effects (like sending a "Goodbye" message to a Slack channel).

### Is the service recreated after config change?

No. Servy acts as a service wrapper, where the registered Windows service executable is `Servy.Service.exe`. Servy stores your application path, parameters, working directory, and runtime options in its internal configuration and updates them in place when changed.

Because the Service Control Manager entry is modified in place rather than recreated, the service name remains unchanged. Windows derives the Service SID directly from the service name, so any permissions granted to `NT SERVICE\YourService` on files, folders, or system resources remain completely stable across updates.

The Service SID will only change if you:

* Delete and reinstall (uninstall then install) the service
* Recreate the service under a different name
* Explicitly change the service name

In these cases, Windows generates a new SID, and permissions assigned to the old SID will not carry over.

## Logging & Monitoring

### Can I capture stdout and stderr logs?

Yes, Servy can redirect `stdout/stderr` to log files with automatic rotation based on file size or date. Logs are stored as files and are separate from the Windows Event Log. They can be viewed through the Servy Manager with live tailing.

### Is there a way to view service logs in real time?

Yes. The **Console** tab of Servy Manager streams a service's `stdout` and `stderr` live, after loading recent history, and has a filter box. The **Logs** tab searches the Servy entries in the Windows Event Log by level, date range and keyword; press **F5** to re-run the search. See [Servy Manager](./Servy-Manager#console).

### Why does my editor show "not authorized" / "Access is denied" for `%ProgramData%\Servy\logs` after opening Servy or Servy Manager?

**Cause:**
Servy hardens its vault, `%ProgramData%\Servy` (which holds `db\`, `security\` and `logs\`), so that only `NT AUTHORITY\SYSTEM` and `BUILTIN\Administrators` have access to it. A service account gets nothing on the vault root, `db\`, `security\` or `logs\`: it can only read Servy's binaries and settings files and write in its own service log folder, `logs\services\<ServiceName>\` (see [Executable Permission Hardening](./Security#executable-permission-hardening)).

Because Windows UAC runs desktop apps with a split token, unelevated processes - such as Windows Explorer or a normal VS Code window - do not have the `BUILTIN\Administrators` group enabled. When you open `%ProgramData%\Servy` in Windows Explorer and click **Continue**, Explorer changes the NTFS permissions by adding an explicit `Allow` entry for your personal user account. Every time the Servy Desktop App (`Servy.exe`) or Servy Manager (`Servy.Manager.exe`) starts, and every time an elevated Servy CLI runs `install`, `start`, `restart` or `import`, Servy secures the vault again: it removes every explicit entry for a principal other than `Administrators` and `Local System` from the vault and everything in it, then grants each service account its access again. That removes the entry Explorer added, and an unelevated editor loses access to the log files.

**How to view or live-tail logs reliably:**

1. **Launch a dedicated elevated VS Code instance (recommended if you already have normal VS Code windows open):**
   Open **PowerShell** or **Windows Terminal as Administrator** and run:
   ```powershell
   code --user-data-dir="$env:TEMP\vscode-admin" "$env:ProgramData\Servy\logs"
   ```
   *Why `--user-data-dir` is needed:* VS Code routes new windows to an existing main process per user data directory. If an unelevated VS Code instance is already running, launching `code` without `--user-data-dir` hands the window off to the unelevated instance. Passing a separate directory keeps an isolated elevated instance that keeps its access across Servy restarts. (To open another window in that same elevated instance, pass `-n` with the same `--user-data-dir`.)

2. **Tail logs directly in an elevated PowerShell session:**
   ```powershell
   Get-Content "$env:ProgramData\Servy\logs\Servy.Manager.log" -Wait -Tail 50
   ```
   The other log files in the same folder are `Servy.log` (Desktop App), `Servy.CLI.log` and `Servy.Host.log`. Each service's own logs, `Servy.Service.log` (the service wrapper) and `Servy.Restarter.log`, are under `logs\services\<ServiceName>\`.

3. **Launch another editor as Administrator** (for example, Notepad++ via **Run as administrator**) and open the log file from there.

*(Avoid using Windows Explorer's **Continue** prompt on `%ProgramData%\Servy`: it grants your unelevated user account access to the whole vault, `security\` and `db\` included, until Servy next secures the vault.)*

### Can Servy send notifications or emails on service failures or restarts?

Yes, Servy can generate notifications and send emails when an error occurs, helping you stay informed about service health. See [Service Event Notifications](./Service-Event-Notifications) for more details.

### Does Servy provide CPU and RAM monitoring?

Yes, Servy Manager includes CPU and RAM monitoring accessible in two views:
 * **Services Tab (Grid View):** Provides an overview of resource usage across your configured services in real time.
 * **Performance Tab (Real-Time Graphs):** Displays CPU and RAM usage in real time for detailed monitoring.

Metrics details include:

 * **CPU:** Usage is reported as a percentage of total machine capacity, which aligns with Windows Task Manager's CPU column behavior.
 * **RAM:** Servy reports the process's **committed private memory** (the total unshared memory requested by the service, including memory currently paged to disk).
 * **Process Tree Aggregation:** Servy dynamically aggregates metrics across the entire process tree. This means the reported performance data includes the core wrapped service process as well as all active child and descendant processes spawned by it.

**Note on RAM values:** Operators comparing Servy to Task Manager will notice that Servy's RAM values are generally higher than Task Manager's default "Memory" column. This is intentional. Task Manager defaults to showing the *Private Working Set* (only the memory currently sitting in physical RAM). Because Windows aggressively pages background service memory to disk under pressure, Working Set is an unreliable metric for monitoring background services. Servy uses the Commit Size to ensure you see the true memory footprint of your service, making it much easier to detect memory leaks and actual resource consumption.

### How does Servy Manager cache the state of each service, and how do I change or disable it?

The **Performance**, **Console** and **Dependencies** tabs of [Servy Manager](./Servy-Manager) keep the state of a service in memory when you select another one, so it is there again when you return. Each tab has its own cache and its own limit:

| Tab | Setting | Default | Range | What is cached |
| :--- | :--- | :--- | :--- | :--- |
| **Performance** | `PerformanceMaxCachedServices` | `10` | `0` to `50` | CPU and RAM graphs and values |
| **Console** | `ConsoleMaxPausedServices` | `10` | `0` to `50` | Paused state (log lines, scroll position, selected logs and **Resume** button) |
| **Dependencies** | `DependenciesMaxCachedServices` | `100` | `0` to `1000` | Expanded and collapsed nodes of the dependency tree |

The caches are kept in memory only, so they are empty when Servy Manager starts.

**Change the limits**

Edit the settings file of Servy Manager as an administrator:

* **.NET 10 build:** `%ProgramFiles%\Servy\appsettings.manager.json`
* **.NET Framework 4.8 build:** `Servy.Manager.exe.config`, in the folder where Servy is installed

For example, to keep more graphs and dependency trees, and fewer paused consoles, set these keys in `appsettings.manager.json` and leave the other settings as they are:

```json
{
  "PerformanceMaxCachedServices": 20,
  "ConsoleMaxPausedServices": 5,
  "DependenciesMaxCachedServices": 200
}
```

In `Servy.Manager.exe.config`, the same keys are in the `appSettings` section:

```xml
<appSettings>
  <add key="PerformanceMaxCachedServices" value="20" />
  <add key="ConsoleMaxPausedServices" value="5" />
  <add key="DependenciesMaxCachedServices" value="200" />
</appSettings>
```

**Disable caching**

`0` disables caching completely for that tab: nothing is kept when you select another service. You can set it for one tab or for all of them:

```json
{
  "PerformanceMaxCachedServices": 0,
  "ConsoleMaxPausedServices": 0,
  "DependenciesMaxCachedServices": 0
}
```

Restart Servy Manager after you edit the file, because the settings are read only at startup. See [Manager App Settings](./Advanced-Configuration#manager-app-settings) for how invalid values are handled.

**How the limit works (least recently used)**

The limit `N` is the number of services kept in memory **besides the one on screen**. The service on screen does not count. When you switch from service **A** to service **B**:

1. The state of **A** is saved in the cache, if there is something to keep (for example, the Console tab saves only a paused console).
1. The state of **B** is taken out of the cache and shown, if it is there. This way, returning to a service never evicts it.
1. If the cache now holds more than `N` services, the least recently used one is evicted.

For example, with `ConsoleMaxPausedServices` set to `1` and three running services:

| Step | On screen | Cache after the step |
| :--- | :--- | :--- |
| Pause **1** | **1** (paused) | empty |
| Switch to **2** and pause it | **2** (paused) | **1** |
| Switch to **3** and pause it | **3** (paused) | **2** (**1** is evicted) |
| Go back to **1** | **1** (live, it was evicted) | **3** (**2** is evicted) |
| Go back to **2** | **2** (live, it was evicted) | **3** |
| Go back to **3** | **3** (still paused) | empty |

So `1` is enough to switch back and forth between **2** services without losing either state. To cycle through **3** services, set the limit to at least `2`.

**What is restored, and when it is dropped**

* **Performance:** The graphs and values are shown again, and new samples are added to them. Servy Manager does not collect samples for a service that is not on screen, so the time in between is missing from the graphs. The graphs start again if the service was stopped or restarted in the meantime (it has a new PID).
* **Console:** The scroll position, the selected logs and the **Resume** button come back. Only a paused console is cached; a live one always loads its logs again. The paused state is dropped if the service was stopped or restarted, if the path of one of its logs changed, or if one of its logs was cleared, rotated or deleted, or cannot be opened.
* **Dependencies:** The dependencies are always read again from Windows, and the expanded and collapsed nodes are applied to the current tree. The state of a dependency that no longer exists is dropped.

See [Performance](./Servy-Manager#performance), [Console](./Servy-Manager#console) and [Dependencies](./Servy-Manager#dependencies) for more details about each tab.

### How do I monitor my service using a Heartbeat URL?

Servy includes built-in support for sending HTTP GET heartbeat pings to external monitoring platforms like [healthchecks.io](https://healthchecks.io/) or Uptime Kuma.

Configure these fields in your service settings:

* **Heartbeat URL:** Set your monitoring endpoint (e.g., `https://hc-ping.com/your-uuid`).
* **Heartbeat URL Timeout:** Set the HTTP request timeout between 2 and 30 seconds (default is 10 seconds).
* **Heartbeat URL Flags:** Enable this option to append `/start` when the service starts or becomes healthy again after failed checks, and `/fail` when the process fails (right before any recovery action runs, or when the service stops on an error exit).

When configured, Servy handles pings automatically:
* **Startup:** Sends a GET request to `https://hc-ping.com/your-uuid/start` (if flags are enabled).
* **Healthy Execution:** Sends a GET request to `https://hc-ping.com/your-uuid` on a steady-state health check pass, or to `.../start` if the pass follows one or more failed checks (if flags are enabled).
* **Failure or Crash:** Sends a GET request to `https://hc-ping.com/your-uuid/fail` when a crash occurs or recovery attempts are exhausted (if flags are enabled).

### How can I get failure alerts sent to Slack, Microsoft Teams, Phone Call, or WhatsApp?

Servy relies on out-of-band monitoring services to deliver real-time incident alerts. Point Servy's **Heartbeat URL** to a ping provider like [healthchecks.io](https://healthchecks.io/), which natively connects to downstream notification platforms.

1. Create a check in your monitoring service (e.g., `healthchecks.io`) and copy its unique ping URL.
2. Enter the URL into Servy's **Heartbeat URL** setting and enable **Heartbeat URL Flags**.
3. In your monitoring service dashboard, attach your preferred integration channels.

When Servy sends a `/fail` signal or stops pinging because the host machine went down, the monitoring platform triggers alerts to your configured channels, including:

* **Chat & Collaboration:** Slack, Microsoft Teams, Discord, Telegram, WhatsApp, Signal, Google Chat, Matrix, Mattermost, Rocket.Chat, Zulip.
* **Incident Management & Webhooks:** PagerDuty, Opsgenie, Splunk On-Call, Spike.sh, PagerTree, custom Webhooks.
* **Direct Notifications:** Email, SMS, Phone Call, Pushbullet, Pushover, ntfy, Gotify.
* **Issue & Event Tracking:** GitHub Issues, Trello, Prometheus.

> [!TIP]
> For local or isolated alerting without an external ping service, you can also use Servy's **Failure Program Path** to execute a local script (such as a PowerShell script calling a Slack Webhook) after all recovery attempts fail.

## Shutdown & Process Handling

### How does Servy stop the app?

If the child process is a console app, Servy sends a `Ctrl+C` signal to stop it gracefully. It waits a few seconds (configurable) for the process to exit; if it doesn't, Servy forces a kill. This procedure is repeated for each child process and its descendants recursively.

### How does Servy prevent zombie processes?

Servy tracks the full process tree it creates and manages it explicitly. When a service is stopped or restarted, Servy first attempts a graceful shutdown of the main process by propagating a `Ctrl+C` signal to the main process and all of its descendants, allowing applications to exit cleanly. If the process does not exit within the configured timeout, it is forcefully terminated.

This shutdown procedure is applied recursively to all child processes and their descendants, ensuring no orphaned processes are left behind. Any pre-launch or post-launch processes are also terminated with their entire process trees when the service stops.

As a result, Servy prevents zombie or runaway processes that continue consuming CPU or RAM after the service has been stopped.

### Will Java shutdown hooks run when a Servy service running a Java app shuts down?

Yes. When the service receives a stop request, Servy sends a `Ctrl+C` console control event to the Java process. The JVM interprets this as an interrupt signal, triggers the normal shutdown sequence and executes all registered hooks.

### Does Servy make requests for additional service shutdown time?

Yes. While a service stops, Servy keeps asking the SCM for more time with the standard `RequestAdditionalTime` mechanism for as long as it is still waiting: for a synchronous pre-stop hook, for the child process tree to exit, and for leftover hook processes. Each request is `Timing:ScmAdditionalTimeMs` long (default 15000 ms, see [Advanced Configuration](./Advanced-Configuration)). At startup, Servy asks once for the Start Timeout plus 10 seconds when the Start Timeout is longer than 20 seconds; that 20-second threshold is fixed, not configurable.

### When exactly does the Pre-Shutdown signal occur?

It occurs when the Windows Service Control Manager (SCM) detects that the OS is shutting down or rebooting. It is sent before the standard "Stop" command. Windows waits for services that have registered for Pre-Shutdown to finish before it even begins the standard service shutdown phase. When a system shutdown or reboot is detected, Servy executes a specialized teardown workflow designed to ensure data integrity and a graceful exit.

### What happens if the OS shuts down or reboots?

When a system-level shutdown or reboot is initiated, Servy intercepts the Windows Pre-Shutdown signal, triggering a specialized teardown workflow that prioritizes data integrity. Servy silences the health monitor to prevent redundant recovery attempts and utilizes "Wait Hints" to grant the child process an extended window to flush buffers and commit transactions. This high-priority sequence ensures that even during a reboot, the service orchestrates a graceful departure rather than a forced termination.

## Environment & Compatibility

### Why do I need admin privileges?

Creating and controlling Windows services requires elevated permissions.

### Is Servy compatible with older Windows versions?

The modern build supports **Windows 10 (1809+)**, **Windows 11**, and **Windows Server 2016+**. Legacy systems such as Windows 7 SP1 and Server 2008 R2 are also supported via a dedicated **.NET Framework 4.8 build**. See the [Installation Guide](./Installation-Guide#version-comparison) to choose the right version for your OS.

### Does Servy work on offline servers?

Yes. Servy works fully offline: installation does not require internet access, and there are no external dependencies to download.

### Can Servy be used as part of an installer without requiring extra dependencies?

Yes. The portable `servy-cli.exe` is a single self-contained executable and requires no additional frameworks.

### What happens if I uninstall Servy?

Services installed with Servy remain registered in Windows and working until you explicitly uninstall them. You can remove them safely through Servy Manager or the CLI. The service continues to function because it is a standard SCM-registered service, not dependent on the Servy UI or CLI.

## Advanced & Specific Scenarios

### Does Servy support environment variables for the wrapped process?

Yes, Servy provides full support for environment variables. You can configure these through the Advanced tab in the Servy Desktop App, the `--envVars` option in the Servy CLI, or the `-EnvVars` parameter within the PowerShell module. Furthermore, Servy allows for environment variable expansion within process paths, working directories, and parameters, ensuring your configuration remains dynamic and flexible across different environments.

### Does Servy support service dependencies?

Yes, service dependencies can be managed within the ecosystem. You can define these dependencies via the Advanced tab in the Servy Desktop App, the `--deps` option in the CLI, or the `-Deps` parameter in the PowerShell module. For better oversight, the Servy Manager allows you to visualize these relationships alongside real-time status indicators, where green signifies a running service, red indicates a stopped service, orange warns of a dependency cycle, and an orange warning icon marks a dependency that could not be resolved or accessed (for example a missing service or one the current account cannot query).

### Does Servy support gMSA and AD log on?

Yes, Servy provides support for Group Managed Service Accounts (gMSA) and Active Directory (AD) logons, alongside standard domain and local accounts. It is also compatible with passwordless accounts and built-in Windows service identities such as NetworkService and LocalService. You can configure these credentials within the Log On tab of the Servy Desktop App, by using the `--user` and `--password` options in the CLI, or via the `-User` and `-Password` parameters in the PowerShell module. For gMSA and passwordless accounts, the password field should be left blank, allowing Servy to manage the authentication handshake automatically with the domain controller.

### Why does Excel COM automation fail when my application runs as a Windows service?

This is expected behavior. Microsoft Excel requires an interactive user session. When an application runs as a service, it executes in Session 0, which has no interactive desktop. The recommended approach is to use libraries like Open XML SDK or EPPlus that do not rely on COM.

### Can Servy run OneDrive as a Service using Azure Login?

OneDrive usually requires interactive login, which services cannot perform. However, you can use Servy to run a PowerShell/Graph API script that handles synchronization as a background service.

### Does Servy support ClickOnce-like update behavior?

Yes, in a service-safe way. The recommended approach is to use a **pre-launch hook** that checks for updates before the service starts. This ensures the update happens without file locking or race conditions.

### Can Servy run Windows Update from a PowerShell script as a service?

Yes, it is technically feasible, but you must ensure the script has the required administrative privileges (running under LocalSystem) and handles reboots and idempotency cleanly.

### How and why should I use CPU affinity with Servy?

**Why use CPU affinity?**

By default, the Windows OS scheduler distributes a process across all available logical CPU cores. Setting **CPU Affinity** binds the wrapped process to run on a specific subset of CPU cores. This is particularly useful for:

* **Resource Isolation:** Preventing high-CPU or compute-heavy background services from starving critical system processes or other co-hosted services.
* **Performance Optimization:** Keeping cache-sensitive or single-threaded workloads pinned to dedicated cores to reduce context switching and L1/L2/L3 cache thrashing.
* **Licensing Compliance:** Restricting legacy or proprietary software to a fixed number of licensed cores.

**How to set CPU affinity in Servy**

Servy accepts CPU affinity specifications in **core ranges**, **comma-separated lists**, or **hexadecimal bitmasks**:

* **Core List / Ranges:** `"0-3,8"` (Cores 0, 1, 2, 3, and 8) or `"0,2,4"` (Cores 0, 2, and 4).
* **Hexadecimal Bitmask:** `"0xFF00"` (Pins process to Cores 8 through 15).
* **Universal CPU 0:** `"0"` or `"0x1"` (Pins process to Core 0 across any machine).

#### Example Configurations

##### 1. Servy Desktop App (GUI)
When adding or editing a service in the **Servy Desktop App**:
1. Navigate to the **Main** tab.
2. Locate the **CPU Affinity** field.
3. Enter your desired CPU mask or core list (e.g., `0-3,8`, `0,2,4`, or `0xFF00`).
4. Click **Install** then **Restart**.

##### 2. CLI Usage
```cmd
servy-cli install --name="MyService" --path="C:\Apps\Worker.exe" --cpuAffinity="0-3,8"
```

##### 3. PowerShell Automation Script

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Name        = "MyService"
    Path        = "C:\Apps\Worker.exe"
    CpuAffinity = "0,2,4" # Binds process specifically to Cores 0, 2, and 4
}

Install-ServyService @installParams
```

##### 4. MyService.json Config File

```json
{
  "Name": "MyService",
  "ExecutablePath": "C:\\Apps\\Worker.exe",
  "CpuAffinity": "0xFF00"
}
```

##### 5. MyService.xml Config File

```xml
<ServiceDto>
  <Name>MyService</Name>
  <ExecutablePath>C:\Apps\Worker.exe</ExecutablePath>
  <CpuAffinity>0-3,8</CpuAffinity>
</ServiceDto>
```

#### How the Hexadecimal Bitmask Works

Here is a breakdown of how the hexadecimal bitmask `"0xFF00"` maps to **Cores 8 through 15**, along with the exact step-by-step math behind it.

##### 1. Convert Hexadecimal to Binary

In Windows CPU affinity bitmasks, **each bit position corresponds directly to a CPU core index**:

* **Bit 0** (rightmost bit) → Core 0
* **Bit 1** → Core 1
* ...
* **Bit** *N* → Core $N$

To see which cores are enabled, expand the hexadecimal value `0xFF00` into its 16-bit binary representation (since each hex digit represents 4 bits):

| Hex Digit | `F` | `F` | `0` | `0` |
| --- | --- | --- | --- | --- |
| **Binary** | `1111` | `1111` | `0000` | `0000` |

Putting it together as a 16-bit number:

$$\text{Binary: } 1111\ 1111\ 0000\ 0000_2$$

##### 2. Map Binary Bits to Processor Cores

Aligning the 16 bits with their zero-based core indices from right to left:

```text
Bit Position (Core):  15 14 13 12 11 10  9  8 |  7  6  5  4  3  2  1  0
Binary Bit Value:      1  1  1  1  1  1  1  1 |  0  0  0  0  0  0  0  0
                      |_____________________|   |_____________________|
                         Cores 8 to 15 ON           Cores 0 to 7 OFF
```

* **Bits 0 through 7** are set to `0` $\rightarrow$ Cores 0-7 are **disabled**.
* **Bits 8 through 15** are set to `1` $\rightarrow$ Cores 8-15 are **enabled**.

Because bits 8 through 15 are all `1`, any process configured with this affinity mask is pinned exclusively to execute across **Cores 8, 9, 10, 11, 12, 13, 14, and 15**.

##### 3. Mathematical Calculation

To calculate the bitmask value programmatically, sum the powers of two ($2^k$) for every enabled core index $k$:

$$\text{AffinityMask} = \sum_{k=8}^{15} 2^k$$

```math
\begin{aligned}
\text{AffinityMask} &= 2^8 + 2^9 + 2^{10} + 2^{11} + 2^{12} + 2^{13} + 2^{14} + 2^{15} \\
                    &= 256 + 512 + 1024 + 2048 + 4096 + 8192 + 16384 + 32768 \\
                    &= 65,280_{10}
\end{aligned}
```

Converting decimal $65,280$ to hexadecimal yields `0xFF00`:

* $65,280 / 4096 = \mathbf{15} \rightarrow \mathbf{F}$
* $(65,280 \pmod{4096}) / 256 = \mathbf{15} \rightarrow \mathbf{F}$
* Remaining remainder $= 0 \rightarrow \mathbf{00}$

Result: **`0xFF00`**

## Table of Contents

1. [What's the use case for Servy?](#whats-the-use-case-for-servy)
1. [Is Servy the same as Windows Task Scheduler?](#is-servy-the-same-as-windows-task-scheduler)
1. [How does Servy compare to NSSM?](#how-does-servy-compare-to-nssm)
1. [How does Servy compare to WinSW?](#how-does-servy-compare-to-winsw)
1. [How does Servy compare to SrvAny?](#how-does-servy-compare-to-srvany)
1. [How does Servy compare to Tanuki's wrapper and is it compatible with Waratek RASP?](#how-does-servy-compare-to-tanukis-wrapper-and-is-it-compatible-with-waratek-rasp)
1. [Should I run an app as a service or a tray app?](#should-i-run-an-app-as-a-service-or-a-tray-app)
1. [Things that should be a service should just already be a service?](#things-that-should-be-a-service-should-just-already-be-a-service)
1. [Why not Microsoft.Extensions.Hosting.WindowsServices?](#why-not-microsoftextensionshostingwindowsservices)
1. [Why choose a Windows service instead of building outside the Windows ecosystem?](#why-choose-a-windows-service-instead-of-building-outside-the-windows-ecosystem)
1. [Can Servy be used as part of an installer without requiring extra dependencies?](#can-servy-be-used-as-part-of-an-installer-without-requiring-extra-dependencies)
1. [Why do I need admin privileges?](#why-do-i-need-admin-privileges)
1. [Is Servy compatible with older Windows versions?](#is-servy-compatible-with-older-windows-versions)
1. [Can I capture `stdout` and `stderr` logs?](#can-i-capture-stdout-and-stderr-logs)
1. [What happens if the monitored process crashes?](#what-happens-if-the-monitored-process-crashes)
1. [What types of applications can Servy run as a service?](#what-types-of-applications-can-servy-run-as-a-service)
1. [How do I run scripts like batch or PowerShell with Servy?](#how-do-i-run-scripts-like-batch-or-powershell-with-servy)
1. [Can I set a custom working directory?](#can-i-set-a-custom-working-directory)
1. [Does Servy support automatic restarts?](#does-servy-support-automatic-restarts)
1. [Does Servy support running a script on service failure?](#does-servy-supports-running-a-script-on-service-failure)
1. [What is the pre-launch hook in Servy?](#what-is-the-pre-launch-hook-in-servy)
1. [What happens if the pre-launch hook fails?](#what-happens-if-the-pre-launch-hook-fails)
1. [Can I pass arguments and environment variables to the pre-launch process?](#can-i-pass-arguments-and-environment-variables-to-the-pre-launch-process)
1. [Is the pre-launch hook synchronous or asynchronous?](#is-the-pre-launch-hook-synchronous-or-asynchronous)
1. [What is the post-launch hook in Servy?](#what-is-the-post-launch-hook-in-servy)
1. [When is the post-launch process executed?](#when-is-the-post-launch-process-executed)
1. [What happens if the service stops while the post-launch process is waiting?](#what-happens-if-the-service-stops-while-the-post-launch-process-is-waiting)
1. [Can I pass arguments to the post-launch process?](#can-i-pass-arguments-to-the-post-launch-process)
1. [Can I use post-launch for long-running scripts?](#can-i-use-post-launch-for-long-running-scripts)
1. [Can Servy send notifications or emails on service failures or restarts?](#can-servy-send-notifications-or-emails-on-service-failures-or-restarts)
1. [Does Servy support running services under custom user accounts?](#does-servy-support-running-services-under-custom-user-accounts)
1. [Can I use Servy in automated deployments (CI/CD)?](#can-i-use-servy-in-automated-deployments-cicd)
1. [Is there a way to view service logs in real time?](#is-there-a-way-to-view-service-logs-in-real-time)
1. [How does Servy handle child processes?](#how-does-servy-handle-child-processes)
1. [What happens if I uninstall Servy?](#what-happens-if-i-uninstall-servy)
1. [Does Servy support both console apps and GUI apps?](#does-servy-support-both-console-apps-and-gui-apps)
1. [How do I update a service configuration?](#how-do-i-update-a-service-configuration)
1. [How does Servy stop the app?](#how-does-servy-stop-the-app)
1. [Can Servy run OneDrive as a Service using Azure Login?](#can-servy-run-onedrive-as-a-service-using-azure-login)
1. [Does Servy support ClickOnce-like update behavior?](#does-servy-support-clickonce-like-update-behavior)
1. [Can Servy run Windows Update from a PowerShell script as a service?](#can-servy-run-windows-update-from-a-powershell-script-as-a-service)
1. [Why does Excel COM automation fail when my application runs as a Windows service?](#why-does-excel-com-automation-fail-when-my-application-runs-as-a-windows-service)
1. [Will Java shutdown hooks run when a Servy service running a Java app shuts down?](#will-java-shutdown-hooks-run-when-a-servy-service-running-a-java-app-shuts-down)
1. [Does Servy make requests for additional service shutdown time?](#does-servy-make-requests-for-additional-service-shutdown-time)
1. [Does Servy work on offline servers?](#does-servy-work-on-offline-servers)

## What's the use case for Servy? 

The main use case is running non service apps as proper Windows services in a reliable and observable way.

This is useful when you have background apps like web servers, workers, schedulers, or long running tools written in Node.js, Python, Go, or .NET. For example, an internal REST API, a background job processor, a file watcher that syncs data, a message queue consumer, a local build agent, a monitoring or metrics collector, or an automation tool that needs to run continuously in the background.

These types of applications usually need to start automatically on boot, restart if they crash or hang, run under specific local or domain accounts, expose logs for troubleshooting, and shut down cleanly during reboots or deployments without leaving orphaned processes behind.

Servy is aimed at developers, IT admins, and power users who want more control and visibility than basic service wrappers provide, especially around logging, lifecycle hooks, health checks, and monitoring.

## Is Servy the same as Windows Task Scheduler?  

Not exactly. While Task Scheduler can run tasks at boot, it's not as reliable or fully featured as a proper Windows service manager, which starts at boot, monitors the process, and handles restarts automatically.

Where Servy differs is in intent and ergonomics rather than raw capability. Task Scheduler can be made to behave like a service, but doing so usually requires careful trigger configuration, credential management, recovery logic via additional tasks, and external monitoring. That works, but it’s not its primary design goal.

Servy is purpose-built to manage a single long-running process as a Windows service. It starts at boot, runs under the Service Control Manager, continuously supervises the process, and applies restart, health, logging, and lifecycle rules in one place. Things like log redirection, live log viewing, resource tracking, health checks, dependencies, hooks, and consistent restart behavior are native concepts, not stitched together via events, extra tasks, or manual conventions.

You can monitor CPU and RAM in Task Manager, set priority, trigger on events, and chain steps in Task Scheduler. That is still a collection of system tools working together. Servy's goal is to reduce that surface area and operational overhead, especially on Windows Server machines where apps are expected to behave like first-class services and run unattended for long periods.

The main goal of Servy is to have all of that centralized in a single place, without having to wire together multiple system tools.

## How does Servy compare to NSSM?  

Servy and NSSM let you run any app as a native Windows service, but they solve related but slightly different problems.

Where Servy differs is visibility and day to day operations. With Servy you can see what a service is doing in real time, including CPU and RAM usage, live stdout and stderr output, dependency tree, and searchable logs, all from one place. This avoids jumping between Event Viewer, log files, and Task Manager when diagnosing issues.

Servy also treats service lifecycle as a first class concept. It allows running pre-launch, post-launch, pre-stop, and post-stop actions with proper logging, timeouts, and failure handling. This is useful in real deployments for tasks like preparing configuration, running database migrations, warming up services, or performing cleanup during shutdowns.

Another key difference is process lifecycle handling. Traditional service wrappers like NSSM typically manage only the main process. When a service crashes, hangs, or is stopped, and the application spawns multiple child processes, it is easy for orphaned/zombie processes to remain running and slowly consume CPU or RAM. Servy is designed to manage the full process tree, propagate Ctrl+C to descendant processes, detect unresponsive services, and ensure all child processes are cleaned up correctly over time.

Servy is also built with automation in mind. Alongside the UI, it provides a CLI and a PowerShell module for scripting, CI/CD pipelines, exporting and importing service configurations, and managing services consistently across multiple machines, including support for domain accounts, AD and gMSAs.

## How does Servy compare to WinSW?  

WinSW is a solid tool but lacks some flexibility. It doesn't have a graphical user interface and is primarily an XML-configured Windows service wrapper for running executables as services. While WinSW supports setting a working directory via its `<workingdirectory>` XML element, its health check and automatic recovery features are limited compared to Servy. WinSW's restart strategies rely mainly on exit codes or service failures but don't provide active health checks (like heartbeat monitoring) or advanced recovery options such as restarting the child process or the entire system after repeated failures. Servy adds more granular health monitoring, flexible recovery actions, and a modern UI for easier management, which WinSW lacks.

## How does Servy compare to SrvAny?

For very simple scenarios, a quick and dirty approach can be perfectly acceptable, and SrvAny can be sufficient when the goal is simply to start a process as a service and keep it running.

The trade-offs tend to appear around the service lifecycle and day-to-day operations. Once clean startup and shutdown behavior, recovery actions after failures, consistent logging, or basic monitoring become important, the limitations start to show. At that point, having visibility into CPU and memory usage and a central place to manage and observe these services also becomes more relevant.

So it's less about whether SrvAny works and more about the level of operational control that's expected. For short-lived or low-risk workloads, simplicity can be an advantage. For longer-running services that need predictable behavior, recovery handling, and visibility, more structured solutions are often easier to operate over time.

## How does Servy compare to Tanuki's wrapper and is it compatible with Waratek RASP?


At a high level the goal is similar in that both aim to run non-service apps under the Windows Service Control Manager.

The main difference is in scope and approach. Tanuki’s wrapper is tightly focused on the JVM and Java process lifecycle. It integrates deeply with how Java applications start, stop, and report health. Servy is more general-purpose and language-agnostic. It treats the target application as an external executable and focuses on service lifecycle management rather than application internals.

Servy does not wrap, instrument, or modify the JVM. It does not inject code, alter bytecode, or interfere with Java internals. From Java’s point of view, the application is still started as a normal java.exe process with the same command line arguments, environment variables, and working directory you would use when launching it manually.

Because Waratek RASP operates inside the JVM and hooks into it at startup, the key requirement is that the JVM is launched in a clean and predictable way. Servy’s role is limited to managing the service lifecycle around that process. It starts the JVM, stops it, and restarts it if needed, but it does not change how the JVM initializes itself.

In scenarios where issues occur with RASP tools, the root cause is often a wrapper like Tanuki’s wrapper that injects native libraries, alters the startup sequence, or embeds itself into the JVM process. Servy avoids that class of problems by staying outside the JVM boundary.

That said, compatibility still depends on how Waratek is configured. If Waratek relies on specific JVM options, environment variables, or startup timing, those need to be configured correctly in the service definition, just as they would be for a manual launch or any other supervisor.

So in general, Servy can handle Java apps protected by Waratek RASP, because it treats them as regular executables and does not interfere with JVM internals. As always, testing in your specific environment is the right way to validate it.

## Should I run an app as a service or a tray app?

Tray apps work well when the app is tied to an interactive user session, but a Windows service addresses a different set of needs. Services are useful when an app must run independently of a logged-in user. They start at system boot and continue running even when no one is signed in, which is important for background workloads or machines accessed over remote sessions.

Services also integrate with SCM (Service Control Manager), which provides predictable startup and shutdown behavior, automatic restart on failure, and consistent handling during system updates or reboots. Tray apps often stop when a user logs out or a session disconnects, while services continue running uninterrupted. This makes them more reliable for long-running processes such as local APIs, background workers, schedulers, or monitoring agents.
Security is another important factor. Services can run under dedicated accounts with limited permissions, which is not always practical for user-session applications. In practice, tray apps make sense for user-facing tools that require interaction, while services are better suited for infrastructure-style workloads that need to operate consistently regardless of who is logged in.

Some examples of apps where running as a service is beneficial include local development servers or APIs such as Node.js and .NET applications, automation or scripting tools like Python or PowerShell background jobs, monitoring and logging agents such as Prometheus exporters or Grafana agents, and internal dashboards or proxies that require continuous uptime.

Not all applications are designed to run as tray apps. Many background processes, internal tools, and server-like applications do not have a user interface and are intended to run continuously without interaction. For these types of workloads, running them as a Windows service ensures they start automatically, remain active across user sessions, and can be monitored and managed reliably.

## Things that should be a service should just already be a service?

Ideally, anything that is intended to run long term on a server should be implemented as a proper Windows service from the start.

In practice, though, wrappers and service managers exist because real environments are not always ideal. A lot of software that ends up running on Windows Server was not originally written as a service. That includes legacy internal tools, third-party software where the source is not available, cross-platform apps that were designed to run as console processes, and vendor utilities that assume a Linux-style supervisor rather than the Windows Service Control Manager.

This is not limited to any one language. Node.js, Python, Java, Go, and some legacy apps often start life as console applications because that is the most portable and simplest execution model. Rewriting them as native Windows services is not always feasible or cost-effective, especially when the application already works reliably and only needs predictable startup, shutdown, and recovery behavior.

In those cases, service wrappers like Servy are usually a pragmatic compromise rather than an endorsement of poor development practices. They provide a way to integrate existing executables with the Service Control Manager so they behave correctly during boot, reboots, failures, and maintenance windows.

Service wrappers should not be a substitute for good design when you control the codebase. But they remain useful for legacy systems, third-party binaries, and cross-platform workloads where rewriting is not realistic.

## Why not Microsoft.Extensions.Hosting.WindowsServices?

`Microsoft.Extensions.Hosting.WindowsServices` is aimed at apps that are designed to be Windows services. It works well if you are building a service from scratch or willing to refactor your app to follow the Windows service and hosting lifecycle.

Servy, on the other hand, is for the opposite situation. It is meant for cases where you already have an app and you can't or don't want to rewrite as a Windows service. You point Servy to an exe, set its arguments, and it runs as a managed service without changing the app. On top of that, Servy adds practical operational features like logging, restart and recovery policies, pre-launch and post-launch hooks, environment variables, parameter management, more advanced lifecycle control, and CPU and RAM monitoring.

So Servy is not trying to replace `Microsoft.Extensions.Hosting.WindowsServices`. It is a simpler and more flexible option when the goal is to reliably run existing apps as Windows services with minimal friction, without rewriting them as services and with advanced lifecycle management.

## Why choose a Windows service instead of building outside the Windows ecosystem?

Windows services are still relevant in enterprise, regulated, and on-prem setups where Windows remains the standard. A lot of production workloads are not cloud native and cannot easily be moved to containers or Linux.

Servy is not about promoting Windows over other platforms. It is about solving a real, recurring problem for teams that already run on Windows and need reliable background processes with proper lifecycle management, logging, and recovery. For those environments, a Windows service is still the correct and supported solution.

If someone is starting from scratch and targeting cloud native or cross-platform workloads, there are many great options outside the Windows ecosystem. Servy is for the cases where Windows is a requirement, not a choice.

## Can Servy be used as part of an installer without requiring extra dependencies?

Yes. The portable `servy-cli.exe` is only 38 MB, requires no additional frameworks or libraries, and can be bundled directly with your application. During installation, it can register your application as a Windows service with all of Servy's features, including logging, recovery, pre-launch and post-launch hooks, environment variables, service dependencies, and logon configuration. This makes it a lightweight and fully featured alternative to tools like NSSM, without requiring the user to install anything extra.

In addition, If you want a central place to manage and monitor all services installed by Servy, you can install the desktop app and Servy Manager. Servy Manager allows you to view and filter logs, monitor CPU and RAM usage in real time, and manage services from a single interface.

Finally, Servy is digitally signed with a trusted code signing certificate, making it fully trusted by Windows and security software. SBOMs (Software Bill of Materials) are published on GitHub, so Servy is transparent and auditable. All sensitive data is protected using AES encryption and DPAPI with LocalMachine scope, meaning the data is securely stored on the machine. This gives Servy an advantage over tools like NSSM and other unsigned service wrappers, as it reduces warnings, increases trust, and ensures sensitive information is handled safely.

## Why do I need admin privileges?  
Creating and controlling Windows services requires elevated permissions.

## Is Servy compatible with older Windows versions?  
Yes, Servy supports Windows 7 and later, including all x64 Windows Server editions.

## Can I capture `stdout` and `stderr` logs?  
Yes, Servy can redirect `stdout/stderr` to log files with automatic rotation based on file size or date.

## What happens if the monitored process crashes?  
Servy executes the configured recovery action (restart service, restart process, restart computer, run failure program, or none).

## What types of applications can Servy run as a service?  
Servy can run any executable, including Node.js, Python, .NET apps, batch scripts, and PowerShell scripts.

## How do I run scripts like batch or PowerShell with Servy?  
Run them via their interpreters (cmd.exe or powershell.exe) by specifying the interpreter as the executable and the script path as a parameter.

## Can I set a custom working directory?  
Yes, Servy allows you to specify the startup directory to avoid path issues common with Windows services.

## Does Servy support automatic restarts?  
Yes, it includes health checks and configurable automatic recovery and restart policies.

## Does Servy supports running a script on service failure?  
Yes, Servy provides a script or executable to run when the process fails to start. If health monitoring is disabled, the program will run when the process fails to start. If health monitoring is enabled, the program will only run after all configured recovery action retries have failed.

## What is the pre-launch hook in Servy?  
The pre-launch hook is an optional script or executable that runs before the main service process starts. It can be used to prepare the environment, validate dependencies, or perform setup tasks.

## What happens if the pre-launch hook fails?  
If the pre-launch hook exits with an error, Servy stops the service startup to prevent running the main process in an invalid state unless **Ignore Failure** option is enabled.

## Can I pass arguments and environment variables to the pre-launch process?  
Yes, you can configure both arguments and environment variables for the pre-launch process. Servy expands any environment variables before running the process.

## Is the pre-launch hook synchronous or asynchronous?  
The pre-launch hook runs synchronously. Servy waits for it to finish before starting the main process with a timeout.

If the pre-launch timeout is set to `0`, the pre-launch hooks starts in fire-and-forget mode (asynchronously), the service starts and does not wait for the pre-launch hook to complete.

## What is the post-launch hook in Servy?  
The post-launch hook is an optional script or executable that runs after the main service process has started successfully and survived the startup health check.

## When is the post-launch process executed?  
Servy waits for a configurable timeout (default 10 seconds) to ensure the main process does not exit prematurely. If the process remains alive, the post-launch action is executed asynchronously.

## What happens if the service stops while the post-launch process is waiting?  
Servy uses a cancellation token tied to the service lifecycle. If the service stops before the post-launch process runs, the wait is canceled and the post-launch process will not run.

## Can I pass arguments to the post-launch process?
Yes, you can configure both arguments and working directory for the post-launch process.

## Can I use post-launch for long-running scripts?
Yes, the post-launch process runs independently of the main service process.

## Can Servy send notifications or emails on service failures or restarts?  
Yes, Servy can generate notifications and send emails when an error occurs, helping you stay informed about service health without constantly checking logs.

## Does Servy support running services under custom user accounts?  
Yes, you can run a service under LocalSystem, domain accounts, AD, gMSA, or any custom user account with the required permissions.

## Can I use Servy in automated deployments (CI/CD)?  
Absolutely. Servy provides a CLI and a PowerShell module, making it easy to script service installation and configuration as part of automated workflows.

## Is there a way to view service logs in real time?  
Yes, Servy Manager includes a log viewer with filtering and search, so you can quickly diagnose issues without leaving the app.

## How does Servy handle child processes?  
On .NET 10+, Servy can terminate the entire process tree when stopping or restarting a service. On .NET Framework 4.8, it uses WMI to recursively kill all child processes.

## What happens if I uninstall Servy?  
Services installed with Servy remain registered in Windows until you explicitly uninstall them. You can remove them safely through Servy Manager or CLI.

## Does Servy support both console apps and GUI apps?  
Yes. While services usually run background tasks, Servy can also host GUI apps as services if needed, though GUI interaction will be limited in service contexts.

## How do I update a service configuration?  
If a service is already installed, you can update its configuration, such as description, executable path, user account, and other options, through Servy Manager. Simply open the service's configuration, make your changes, and click Install to apply them. Finally, restart the service to ensure all changes take effect.


## How does Servy stop the app?
If the child process is a console app, Servy sends a `Ctrl+C` signal to stop it gracefully. It waits by default 5 seconds (configurable) for the process to exit; if it doesn't, Servy forces a kill of the entire process tree. If the child process is not a console app, `Ctrl+C` is not sent. Servy attempts a graceful shutdown by closing the app, waits by default 5 seconds, and then forces a kill of the entire process tree if it hasn't exited.

## Can Servy run OneDrive as a Service using Azure Login?

Servy can run any executable as a Windows service, including OneDrive. However, OneDrive usually requires interactive login or OAuth tokens. Running it as a background service under a non-local account may fail, because Windows services cannot perform interactive logins.

But what you can do is to create a PowerShell/Graph API script to handle synchronization and run it as a Windows service with Servy. You can install it for example as follows:
```
servy-cli install `
    --name="OneDriveSyncService" `
    --path="C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" `
    --params="-NoProfile -ExecutionPolicy Bypass -File 'C:\Scripts\SyncOneDrive.ps1'" `
    --startupDir="C:\Scripts" `
    --env="CLIENT_ID=xxxx;CLIENT_SECRET=xxxx;TENANT_ID=xxxx;USER_EMAIL=xxxx" `
    --startupType="Automatic"
```

## Does Servy support ClickOnce-like update behavior?

Servy supports ClickOnce-like update behavior in a service-safe way. Because it controls the full service lifecycle, you can stop the service cleanly, replace or switch binaries, and start it again automatically. This can be driven by a PowerShell script, an external updater, or a pre-launch hook that checks for updates before the service starts.

The recommended approach is to set a pre-launch hook from Servy desktop app/CLI/PowerSell module that checks for updates before the service starts. This ensures the update happens at a safe point, without file locking or race conditions, and without requiring a separate scheduled task or user session.

Servy also exposes both a CLI and a PowerShell module, which makes this straightforward to automate. You can stop the service, update the executable or script that the service runs, and start it again using a few scripted commands. This works the same whether the service runs a compiled binary or a PowerShell script, and it does not require any interactive session.

This approach works reliably in non-interactive environments, starts at boot, and fits well with automation and CI/CD pipelines. In practice, it gives you the same end result people expect from ClickOnce, automatic updates with minimal effort, but implemented in a way that is appropriate for always-running background services rather than desktop applications.

## Can Servy run Windows Update from a PowerShell script as a service?

Yes, it is possible but with caveats.

Servy can run a PowerShell script as a Windows service, so in practice you can use it to host a PowerShell process that periodically checks for Windows Updates, downloads them, and installs them. From Servy’s perspective, this is no different than running any other long-running executable or script. You can configure the working directory, environment variables, execution policy arguments, restart behavior, logging, and dependencies, and let the service run unattended in the background.

The main constraint is not Servy itself but how Windows Update is designed. Windows Update is already implemented as a set of system services such as wuauserv and TrustedInstaller that run with very specific privileges and orchestration rules. A PowerShell script that forces updates is really just a controller that calls into the Windows Update APIs or modules like PSWindowsUpdate. Those operations require administrative privileges and, in many cases, must run under LocalSystem or a highly privileged service account. Servy can run services under LocalSystem, so this requirement can be met.

Another important consideration is service behavior. Windows services should not perform interactive actions or display UI, and Windows Update may trigger reboots. If your PowerShell script installs updates that require a reboot, the machine will restart regardless of the service wrapper. After reboot, Servy will simply restart the service and the script must be written to handle idempotency, resume logic, and post-reboot states cleanly.

In terms of design, the recommended approach is to use Servy to run a long-lived PowerShell service or scheduled loop that periodically checks for updates, or to use a pre-launch or startup hook that runs a PowerShell update script before starting some other dependent service. Servy’s logging and restart controls help here, but the update logic itself should be conservative and well-tested, since forcibly installing updates can conflict with Windows Update policies, WSUS, or enterprise management tools.

So yes, Servy can host and manage a PowerShell-based Windows Update automation service. It is technically feasible and supported by Servy’s model, but you should treat it as an advanced scenario and design the script carefully around Windows Update’s own service model, privilege requirements, and reboot behavior.

# Why does Excel COM automation fail when my application runs as a Windows service?

This behavior is expected and is not a Servy issue. Microsoft Excel is a COM server that requires an interactive user session. When an application runs as a Windows service, it executes in Session 0, which has no interactive desktop. In this environment, Excel cannot initialize its COM components, even if Excel is installed and the service runs under a domain or local user with sufficient permissions.

Microsoft does not support Office automation from Windows services. As a result, Excel COM automation will fail reliably when launched from a service, regardless of configuration changes such as DCOM permissions or service account settings.

To resolve this issue, the recommended approach is to avoid Excel COM automation entirely when running as a service. Instead, generate Excel files using libraries that do not rely on COM, such as Open XML SDK, EPPlus, ClosedXML, or NPOI. These libraries are safe and fully supported in service environments.

If Excel COM automation is strictly required, Servy should not be used to run the application as a Windows service. In this case, run your application in an interactive user session using Task Scheduler or by launching it manually. When the application is not running as a service and executes in an interactive session, Excel COM automation will work as expected.

In summary, Excel COM automation and Windows services are fundamentally incompatible by design. The solution is either to switch to a non COM Excel library or to run the application outside of a service in an interactive execution context.

# Will Java shutdown hooks run when a Servy service running a Java app shuts down?

Yes. When a Java application is run as a Windows service through Servy, Java shutdown hooks are executed when the service is stopped.

When the service receives a stop request, Servy initiates a graceful shutdown of the wrapped process. It does not immediately terminate the JVM. Instead, Servy sends a `CTRL+C` console control event to the Java process. On Windows, the JVM translates this event into a SIGINT signal, which triggers the normal JVM shutdown sequence.

Because the shutdown is graceful, all registered Java shutdown hooks are executed as expected. This is the same behavior you observe when stopping a Java application by pressing `CTRL+C` in a console window. Servy then waits for the JVM to exit cleanly within the configured timeout. Only if the process does not exit in time does Servy fall back to forced termination.

This behavior avoids a common problem seen in some service wrappers that stop services by killing the process directly. In those cases, the JVM exits immediately and shutdown hooks are skipped. Servy was explicitly designed to avoid that issue and to allow Java applications to clean up resources properly during service shutdown.

# Does Servy make requests for additional service shutdown time?

Servy's configurable clean shutdown timeout is internal to Servy and does not override or modify Windows Service Control Manager registry settings such as `WaitToKillServiceTimeout` or `ServicesPipeTimeout`. These values remain fully controlled by Windows and default to 30 seconds unless explicitly changed by a system administrator.

By default, Servy waits 5 seconds for the wrapped process to exit cleanly during a service stop. This timeout is configurable. Increasing it only affects how long Servy itself waits and continues signaling the wrapped process; it does not change Windows' global shutdown behavior.

Regarding additional shutdown time, Servy explicitly requests extra time from the Service Control Manager when the configured stop timeout exceeds 25 seconds, and also when the start timeout exceeds 20 seconds. This is done using the standard `RequestAdditionalTime` mechanism and applies to non-system-shutdown scenarios as well.

## Does Servy work on offline servers?

Yes. Servy works perfectly on offline servers.

Installation does not require internet access and there are no external dependencies to download. Just grab the installer, install, and you’re good to go.

The .NET Framework 4.8 build (servy-x.x-net48-x64-installer.exe) requires .NET Framework 4.8, which is already installed by default on Windows 10+ and Windows Server 2016+.

The recommended option is the .NET 10.0+ build (servy-x.x-x64-installer.exe), which is fully self-contained and does not require any runtime or dependencies at all.

Once installed, Servy runs fully locally and does not rely on any online services.
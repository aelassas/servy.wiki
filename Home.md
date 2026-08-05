# Servy

Servy is a Windows tool that lets you run any executable as a Windows service, with full control over configuration, monitoring, management, and recovery, all via a clean graphical interface, CLI, or PowerShell.

The modern build supports **Windows 10 (1809+)**, **Windows 11**, and **Windows Server 2016+**. Legacy systems such as Windows 7 SP1 and Server 2008 R2 are also supported via a dedicated **.NET Framework 4.8 build**. See the [Installation Guide](./Installation-Guide#version-comparison) to choose the right version for your OS.

> [!TIP]
> Use the sidebar to browse installation guides, configuration options, and more.

## Key Benefits

* **Universal application wrapper:** Run any executable as a Windows service, including Node.js, Python, .NET, Java, Go, Rust, PHP, or Ruby applications.
* **Centralized service management:** Quickly monitor and manage all Servy services with Servy Manager.
* **Custom working directory:** Ensure apps behave correctly even if they rely on relative paths, config files, or local assets.
* **Health checks and automatic recovery:** Keep services running reliably with configurable restart policies and auto-restarts.
* **Pre-launch scripts:** Execute tasks like fetching secrets or preparing configs before starting the main service.
* **Post-launch scripts:** Run scripts automatically after the application starts successfully.
* **Pre-stop and post-stop hooks:** Run scripts before and after the application stops.
* **Modern, user-friendly UI:** Track CPU & RAM usage, logs, and real-time status for all services.
* **Live console output:** Preview service `stdout` and `stderr` streams in real time within Servy Console.
* **Full CLI and PowerShell support:** Automate service management in scripts, CI/CD pipelines, or batch deployments.
* **Flexible service configuration:** Set service name, description, startup type, priority, CPU affinity, environment variables, dependencies, and parameters.
* **Versatile account credentials:** Run services as Local System, local or domain accounts, Active Directory accounts, or gMSAs.
* **Logging and log rotation:** Redirect `stdout` and `stderr` to log files with automatic size-based and date-based rotations.
* **Lifecycle and process safety:** Prevent orphaned and zombie processes with improved process tree management and resource cleanup.
* **Broad compatibility:** Native support for **x64 and ARM64** architectures on the modern (.NET 10.0+) build, and x64 on the legacy (.NET Framework 4.8) build.

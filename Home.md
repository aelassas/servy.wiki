# Servy

Servy is a Windows tool that lets you run any executable as a Windows service, with full control over configuration, monitoring, management, and recovery, all via a clean graphical interface, CLI, or PowerShell.

The modern build supports **Windows 10 (1809+)**, **Windows 11**, and **Windows Server 2016+**. Legacy systems such as Windows 7 SP1 and Windows Server 2008 R2 are also supported via a dedicated **.NET Framework 4.8 build**. See the [Installation Guide](./Installation-Guide#version-comparison) to choose the right version for your OS.

> [!TIP]
> Use the sidebar to browse installation guides, configuration options, and more.

## Key Benefits

* **Run any executable as a Windows service:** Works with Node.js, Python, .NET, Java, Go, Rust, PHP, and Ruby applications.
* **Manage services from one place:** Monitor and control them through the desktop app, CLI, or PowerShell.
* **Control startup behavior:** Set a working directory, dependencies, environment variables, and startup parameters.
* **Recover automatically:** Use heartbeat checks, restart policies, and service-health monitoring to keep apps running.
* **Add lifecycle hooks:** Run pre-launch, post-launch, pre-stop, and post-stop tasks when needed.
* **Track runtime health and logs:** View CPU/RAM usage, live console output, and rotated log files.
* **Use flexible service identities:** Run under Local System, local/domain accounts, Active Directory accounts, or gMSAs.
* **Support modern and legacy Windows:** Native x64 and ARM64 support on the modern build, with x64 support on the .NET Framework 4.8 build.


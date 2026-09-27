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

## Why Use a Windows Service Wrapper?

Standard desktop and console applications (written in Node.js, Python, Java, Go, .NET, Rust, etc.) are built to run inside an active, interactive user session. In production environments, this introduces critical operational risks:

* **Logging off stops the app:** When a user logs out of Windows, the OS terminates all processes running in that user session.
* **Boot requires manual login:** If the server reboots (due to Windows updates or power outages), applications won't start until someone manually logs back in.
* **No automatic failure recovery:** If an app crashes, encounters an unhandled exception, or hangs, Windows will not automatically restart it.
* **Unmanaged logs disk fill-up:** Long-running background console scripts continuously print output, eventually filling up disks or locking log files if unmanaged.

A **Windows Service Wrapper** acts as a bridge between the Windows Service Control Manager (SCM) and standard executables or scripts. It allows any program to natively register, start, and run silently as a Windows Service without requiring source code modifications.

## Core Problems Servy Solves

While basic legacy wrappers (like NSSM or WinSW) solve the initial problem of hosting an executable as a service, Servy goes further to address real-world operational challenges:

| Problem | How Servy Solves It |
| :--- | :--- |
| **User Logoff & Reboot Downtime** | Runs applications silently in Session 0 at boot before any user logs in, ensuring 24/7 availability. |
| **Silent App Crashes & Hangs** | Continuously monitors process health and performs automated restarts, heartbeat pings, or recovery actions. |
| **Orphaned / Zombie Processes** | Cleanly terminates nested process trees (e.g., worker child processes spawned by Node/Python) when a service stops. |
| **Disk Space Exhaustion** | Captures stdout/stderr with built-in automatic size-based and date-based log rotation. |
| **Lack of Observability** | Provides real-time CPU/RAM usage graphs, live stdout/stderr console streaming, and searchable log inspection directly in Servy Manager. |
| **Complex Dependencies & Boot Order** | Executes pre-launch, post-launch, pre-stop, and post-stop hooks with retries and timeouts for complex orchestration. |
| **Security & Account Privilege** | Native support for running under least-privilege accounts, local/domain accounts, Active Directory, and Group Managed Service Accounts (gMSA). |

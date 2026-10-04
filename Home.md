# Servy

Servy is a Windows tool that lets you run any executable as a Windows service, with full control over configuration, monitoring, management, and recovery, all via a clean graphical interface, CLI, or PowerShell.

The modern build supports **Windows 10 (1809+)**, **Windows 11**, and **Windows Server 2016+**. Legacy systems such as Windows 7 SP1 and Windows Server 2008 R2 are also supported via a dedicated **.NET Framework 4.8 build**. See the [Installation Guide](./Installation-Guide#version-comparison) to choose the right version for your OS.

Starting from v10.2, Servy provides enterprise-grade per-service isolation between custom accounts, DPAPI, HKDF & AES-256 HMAC authenticated encryption, and automated vault ACL hardening. All releases feature signed binaries, SBOMs, and continuous vulnerability scanning. See [Security.md](https://github.com/aelassas/servy/wiki/Security) and [Architecture.md](https://github.com/aelassas/servy/wiki/Architecture) for details.

> [!TIP]
> Use the sidebar to browse installation guides, configuration options, and more.

## Why Use a Windows Service Wrapper?

Standard desktop and console applications written in environments like Node.js, Python, Java, Go, .NET, PHP, Ruby, or Rust run inside active, interactive user sessions. In production environments, this introduces critical operational risks:

* **Session Termination:** Logging out of Windows terminates all processes running inside that user session.
* **Reboot Downtime:** Following system updates or power recycling, background applications fail to start until an administrator manually logs in.
* **Unmonitored Crashes:** Unhandled runtime exceptions or silent process hangs leave services offline without automatic recovery.
* **Unmanaged I/O Streams:** Standard console output streams written to disk grow indefinitely, risking disk exhaustion or file locks.

A **Windows Service Wrapper** bridges non-service executables and the Windows Service Control Manager (SCM), allowing standard applications to register, execute, and restart automatically without source code changes.

## Core Problems Servy Solves

Servy addresses both standard service wrapping requirements and advanced operational challenges:

| Operational Problem | How Servy Solves It |
| --- | --- |
| **User Logoff & Reboot Downtime** | Executes binaries silently in Session 0 at system boot before user login across x64 and ARM64 architectures. |
| **Runtime Failures & Silent Crashes** | Provides health checks, heartbeat pings, configurable restart policies, and failure alerts via Windows notifications or email. |
| **Orphaned / Zombie Child Processes** | Handles graceful shutdown via `Ctrl+C` or close-window signals, propagates stop signals to descendant process trees, and cleans up zombie processes. |
| **Unmanaged Logs & Disk Space Exhaustion** | Redirects stdout/stderr streams to disk with automatic size-based and date-based rotation policies. |
| **Lack of System Observability** | Delivers real-time CPU and RAM performance graphs, live console stream previews, dependency tree status indicators, and keyword-searchable log views in Servy Manager. |
| **Complex Startup & Shutdown Workflows** | Executes pre-launch, post-launch, pre-stop, and post-stop hooks with configurable retries, timeouts, and failure handling. |
| **Restricted Process & System Configurations** | Supports custom working directories, startup parameters, environment variable expansions, process priority levels, CPU affinity masking, and service dependencies. |
| **Security & Identity Governance** | Runs under Local System, local or domain user accounts, Active Directory accounts, or Group Managed Service Accounts (gMSAs). |
| **Deployment Automation & Management** | Provides a desktop application, a CLI (`servy-cli`), a PowerShell module, service import/export capabilities, and support for modern and legacy OS platforms (Windows 7 SP1+ and Server 2008 R2+). |

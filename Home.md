# Servy

Servy is a Windows tool that lets you run any executable as a Windows service, with full control over configuration, monitoring, management, and recovery, all via a clean graphical interface, CLI, or PowerShell.

The modern build supports **Windows 10 (1809+)**, **Windows 11**, and **Windows Server 2016+**. Legacy systems such as Windows 7 SP1 and Windows Server 2008 R2 are also supported via a dedicated **.NET Framework 4.8 build**. See the [Installation Guide](./Installation-Guide#version-comparison) to choose the right version for your OS.

Starting from v10.2, Servy provides enterprise-grade per-service isolation between custom accounts, DPAPI, HKDF & AES-256 HMAC authenticated encryption, and automated vault ACL hardening. All releases feature signed binaries, SBOMs, and continuous vulnerability scanning. See [Security.md](https://github.com/aelassas/servy/wiki/Security) and [Architecture.md](https://github.com/aelassas/servy/wiki/Architecture) for details.

> [!TIP]
> Use the sidebar to browse installation guides, configuration options, and more.

## Why Use a Windows Service Wrapper?

Applications written in Node.js, Python, Java, Go, PHP, Ruby, Rust, or similar environments are usually started as ordinary console or desktop programs. They run inside a user session, which causes problems on servers and other unattended machines:

* **Logoff:** When the user logs off, Windows ends all processes in that session, including the application.
* **Reboot:** After a restart, the application does not run until someone logs in and starts it manually.
* **Crashes and hangs:** If the process exits unexpectedly or stops responding, nothing restarts it.
* **Output growth:** If console output is redirected to a file, the file grows without limit unless something rotates it.

A Windows service wrapper registers an ordinary executable with the Windows Service Control Manager (SCM) and runs it as a service. The application then starts at boot, runs without a logged-in user, and is restarted on failure, without any change to its source code.

See [examples and recipes](./Examples-&-Recipes) for real-world usage and configurations across different environments.

## Core Problems Servy Solves

Servy covers the basics of running an executable as a service, plus the operational tasks that usually come with it.

| Problem | How Servy addresses it |
| --- | --- |
| **Application stops at logoff or does not start after reboot** | Runs the application as a Windows service in Session 0. It starts at boot, before any user logs in, on both x64 and ARM64. |
| **Application crashes or hangs** | Monitors the process with health checks and heartbeats, restarts it according to a configurable recovery policy, and sends failure alerts through Windows notifications or email. |
| **Child processes left running after a stop** | Stops the application with a `Ctrl+C` or close-window signal, forwards the stop request to its child processes, and terminates any that remain. |
| **Log files that grow without limit** | Writes stdout and stderr to files and rotates them by size or by date. |
| **Limited visibility into running services** | Servy Manager shows CPU and RAM usage graphs, live console output, the status of service dependencies, and searchable logs. |
| **Setup and cleanup around startup and shutdown** | Runs pre-launch, post-launch, pre-stop, and post-stop programs, with configurable retries, timeouts, and failure handling. |
| **Process and environment settings** | Supports a working directory, startup parameters, environment variables with expansion, process priority, CPU affinity, and service dependencies. |
| **Service accounts and permissions** | Runs services as Local System, a local or domain user, or a Group Managed Service Account (gMSA). |
| **Deployment and management** | Provides a desktop app, a CLI (`servy-cli`), a PowerShell module, and service import and export. It supports current Windows versions as well as Windows 7 SP1 and Windows Server 2008 R2 through the .NET Framework 4.8 build. |


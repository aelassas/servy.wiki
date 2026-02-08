Servy is a Windows service wrapper that allows you to transform any executable, script, or batch file into a robust background service. It bridges the gap between simple console applications and the enterprise-grade management expected from native Windows services.

## Table of Contents

1. [Introduction](#introduction)
1. [Overview](#overview)
   1. [Service Details](#service-details)
   1. [Logging](#logging)
   1. [Recovery](#recovery)
   1. [Advanced](#advanced)
   1. [Log On](#log-on)
   1. [Pre-Launch](#pre-launch)
   1. [Post-Launch](#post-launch)
   1. [Pre-Stop](#pre-stop)
   1. [Post-Stop](#post-stop)
1. [Manager](#manager)
   1. [Services](#services)
   1. [Performance](#performance)
   1. [Console](#console)
   1. [Dependencies](#dependencies)
   1. [Logs](#logs)
1. [Features](#features)
1. [Availability](#availability)
1. [Usage](#usage)
1. [See Also](#see-also)

## Introduction

Servy provides an intuitive interface to run any app as a native Windows service with powerful configuration and management options. By using Servy, you can ensure that your applications start automatically when the system boots, restart following unexpected crashes, and maintain detailed logs without modifying a single line of your application code. 

Whether you are hosting a web server, a background worker, or a database, the Servy Desktop App simplifies the process of deployment and maintenance through a clean, tabbed interface.

## Overview

The following sections illustrate the key components of the Desktop App, showing how you can customize every aspect of your service lifecycle.

### Service Details

This tab lets you configure the main service properties such as name, description, executable path, startup directory, and startup type.

<img alt="main" src="https://github.com/user-attachments/assets/835aab1a-539d-4402-bb1f-8e10d2b9aa01" />

### Logging

This tab lets you configure `stdout` and `stderr` logging, including size-based log rotation, date-based log rotation, the maximum number of rotated log files to retain, and additional options such as enabling debug logs.

<img alt="logging" src="https://github.com/user-attachments/assets/873df716-9e1f-4554-a07d-a7ac7f8ed14b" />

For detailed information about logging, check out the [Logging & Log Rotation](https://github.com/aelassas/servy/wiki/Logging-&-Log-Rotation) documentation.

### Recovery

Here you can set up recovery actions (restart, stop, or run a failure program) to automatically handle process crashes and failed health checks.

<img alt="recovery" src="https://github.com/user-attachments/assets/e8aa4df1-b92c-4c4e-93ea-11c074bde46f" />

For detailed information about health monitoring and recovery, check out the [Health Monitoring & Recovery](https://github.com/aelassas/servy/wiki/Health-Monitoring-&-Recovery) documentation.

### Advanced

The advanced tab provides additional configuration options such as environment variables and service dependencies.

<img alt="advanced" src="https://github.com/user-attachments/assets/75aaf4e2-8b6d-4d9f-a3e3-5534dd466961" />

For detailed information about environment variables, check out the [Environment Variables](https://github.com/aelassas/servy/wiki/Environment-Variables) documentation.

For detailed information about service dependencies, check out the [Service Dependencies](https://github.com/aelassas/servy/wiki/Service-Dependencies) documentation.

### Log On

This tab allows you to configure the service account, including support for local accounts, domain accounts, and gMSA accounts.

Servy securely encrypts stored passwords using AES. For more details, see the [Security](https://github.com/aelassas/servy/wiki/Security) page.

<img alt="logon" src="https://github.com/user-attachments/assets/26373d9d-6f7c-4c4d-bd2d-97c833be6d6f" />

You can also run the service under: 

* `NT AUTHORITY\NetworkService`
* `NT AUTHORITY\LocalService`
* Passwordless accounts

<img alt="logon-networkservice" src="https://github.com/user-attachments/assets/5f907a56-724c-495e-9d52-a4d3a3d169fa" />

> [!IMPORTANT]
> If the service runs under an account other than Local System, `NT AUTHORITY\NetworkService`, or `NT AUTHORITY\LocalService`, make sure > to grant write access to `%ProgramData%\Servy` for the account running the service. 
> 
> If you installed Servy using Scoop and want to run a service under `NT AUTHORITY\NetworkService` or `NT AUTHORITY\LocalService`, you must grant write access to `%ProgramData%\Servy` for that account. This is necessary because Scoop only unpacks Servy and does not execute the installer, which sets the required permissions automatically for `NT AUTHORITY\NetworkService` and `NT AUTHORITY\LocalService`.


### Pre-Launch

Configure an optional pre-launch program that runs before the main service process starts. This can be used to prepare the environment, set up dependencies, or run initialization scripts. By default, the pre-launch hook runs synchronously with a timeout. If it fails, the service won't start unless Ignore Failure is enabled.

Set the timeout to 0 to run the pre-launch hook in fire-and-forget mode. When set to 0, the hook is started and the service is launched immediately without waiting for completion. Use this only for tasks that do not affect the service's ability to start or run correctly. Stdout/Stderr redirection and retries are not available in fire-and-forget mode.

Orphaned fire-and-forget pre-launch hooks are cleaned up when the service stops.

<img alt="servy-config-pre-launch" src="https://github.com/user-attachments/assets/74dc7d88-60cf-453d-b070-9bf270a42e77" />

For detailed information about the pre-launch hook, check out the [Pre‐Launch & Post‐Launch Actions](https://github.com/aelassas/servy/wiki/Pre%E2%80%90Launch-&-Post%E2%80%90Launch-Actions) documentation.

### Post-Launch

Configure an optional post-launch program that runs after the process starts successfully.

<img alt="post-launch" src="https://github.com/user-attachments/assets/8877dca7-c89f-4285-b5f4-b6ccab17e538" />

Orphaned post-launch hooks are cleaned up when the service stops.

For detailed information about the post-launch hook, check out the [Pre‐Launch & Post‐Launch Actions](https://github.com/aelassas/servy/wiki/Pre%E2%80%90Launch-&-Post%E2%80%90Launch-Actions) documentation.

### Pre-Stop

Configure an optional script or executable to run before the main service stops. This can be used for graceful shutdown tasks such as notifying external systems or draining resources. The pre-stop process runs synchronously and extends the service stop timeout while it is running. Set the timeout to 0 to run the pre-stop process in fire-and-forget mode.

<img alt="servy-config-pre-stop" src="https://github.com/user-attachments/assets/8b69bf5b-1e74-4d5d-b64f-55635e3cb798" />

For detailed information about the pre-stop hook, check out the [Pre‐Stop & Post‐Stop Actions](https://github.com/aelassas/servy/wiki/Pre%E2%80%90Stop-&-Post%E2%80%90Stop-Actions) documentation.

### Post-Stop

Configure an optional script or executable to run after the wrapped process and all of its child processes have exited. The post-stop process is started in fire-and-forget mode and does not block service shutdown.

<img alt="servy-config-post-stop" src="https://github.com/user-attachments/assets/43eb220c-f38a-41f7-ba36-cba9661a064c" />

For detailed information about the post-stop hook, check out the [Pre‐Stop & Post‐Stop Actions](https://github.com/aelassas/servy/wiki/Pre%E2%80%90Stop-&-Post%E2%80%90Stop-Actions) documentation.

## Manager

Servy Manager is a utility for Servy that provides a centralized interface to manage all services installed or imported into Servy.

### Services

The Manager provides a central place to view all installed services, their status, CPU and RAM usage in real time, and quick actions (start, stop, restart, install, uninstall, remove, edit, copy PID).

<img alt="servy-gui-services" src="https://github.com/user-attachments/assets/bed472ea-35b5-4b78-9f19-3377f2a73342" />

### Performance

Monitor CPU and RAM usage in real time from the Performance tab with live graphs. This feature allows you to visualize resource consumption and identify performance bottlenecks at a glance.

<img alt="servy-manager-performance-5 3" src="https://github.com/user-attachments/assets/82ad2034-eb74-49fd-aabd-f68e9bac7394" />

### Console

Monitor service `stdout` and `stderr` output in real time from a single, unified console. 

The Console view automatically loads recent log history, continues tailing live output, and keeps both streams ordered by timestamp for accurate troubleshooting.

You can filter logs instantly, pause updates while selecting or copying text, and resume live streaming without losing context.

<img alt="servy-manager-console" src="https://github.com/user-attachments/assets/8734acde-b59c-478c-b4af-797ea99d5884" />

### Dependencies

The Dependencies tab provides a visual representation of a service dependency tree retrieved from the Service Control Manager (SCM). Each dependency is displayed with its current status, where running services are shown in green and stopped services in red. The tree can be refreshed at any time using the Refresh button or by pressing **F5**.

This view is especially useful for understanding startup and shutdown order, diagnosing why a service fails to start, and quickly identifying stopped or missing dependencies that may impact service availability.

<img alt="servy-manager-dependencies" src="https://github.com/user-attachments/assets/9d69b45c-4059-4dd1-86f8-a9a5f9a35427" />

### Logs

Servy writes logs to the Windows Event Log, and its built-in log viewer lets you inspect them in real time directly from the GUI. This is essential for auditing service lifecycle events and internal Servy operations.

<img alt="servy-manager-logs" src="https://github.com/user-attachments/assets/f925182b-fc1e-4334-b19d-b368f11713b2" /> 

## Features

* **Run Anything:** Wrap executables, scripts, or batch files as native Windows services.
* **Smart Recovery:** Automatically restart services or the entire host machine based on custom health monitoring rules.
* **Flexible Lifecycle Hooks:** Execute custom code at every stage (pre-launch, post-launch, pre-stop, and post-stop).
* **Enterprise Logging:** Robust log rotation by size or date with real-time tailing in the Manager console.
* **Secure Credentials:** Encrypted storage of service account passwords using industry-standard AES.
* **Real-time Monitoring:** Integrated CPU and RAM performance tracking.
* **Dependency Mapping:** Visual dependency trees to troubleshoot startup sequences.

## Availability

Servy Desktop App is distributed in multiple editions to cover modern and older systems: 

- .NET 10.0+ (Recommended) 
  - Self-contained installer 
  - Does not require any .NET runtime to be pre-installed

- .NET Framework 4.8 (For older systems) 
  - Standard installer package 
  - Requires .NET Framework 4.8 Runtime 

## Usage

1. **Launch:** Run the Servy Desktop App (Servy.exe).
3. **Configure:** Enter your application path and service details in the "Main" tab.
4. **Options:** Customize your environment variables, logging preferences, and recovery actions in the respective tabs.
5. **Install:** Click the "Install" button to register the service with the Windows Service Control Manager.
6. **Manage:** Use Servy Manager to monitor the performance of your new service and browse logs.

## See Also
* [Servy Overview](./Home) 
* [Usage](./Usage)
* [Servy Manager](./Servy-Manager)
* [Servy CLI](./Servy-CLI)
* [Servy PowerShell Module](./Servy-PowerShell-Module)
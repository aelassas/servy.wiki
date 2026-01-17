## Table of Contents

1. [Introduction](#introduction)
1. [Servy](#servy)
   1. [Service details](#service-details)
   1. [Logging](#logging)
   1. [Recovery](#recovery)
   1. [Advanced](#advanced)
   1. [Log On](#log-on)
   1. [Pre-Launch](#pre-launch)
   1. [Post-Launch](#post-launch)
1. [Manager](#manager)
   1. [Services](#services)
   1. [Performance](#performance)
   1. [Logs](#logs)
1. [CLI / PowerShell](#cli--powershell)
   1. [CLI](#cli)
   1. [PowerShell](#powershell)
1. [See Also](#see-also)

## Introduction

Servy provides a modern and intuitive interface to run any app as a native windows service with powerful configuration and management options.

The following figures illustrate the key parts of the desktop app, Manager app, and CLI/PowerShell integration.

## Servy

### Service details

This tab lets you configure the main service properties such as name, description, executable path, startup directory, and startup type.

<img alt="servy-config-main-4 9" src="https://github.com/user-attachments/assets/2a05eaf1-db13-4be4-b810-e592195ce0a0" />

### Logging

This tab lets you configure `stdout`/`stderr` logging, including size-based log rotation, date-based log rotation, the maximum number of rotated log files to retain, and additional options such as enabling debug logs.

<img alt="servy-config-logging-4 0-2" src="https://github.com/user-attachments/assets/0aa10551-e113-4a54-9ecb-ca56a4c2d681" />

### Recovery

Here you can set up recovery actions (restart, stop, or run a failure program) to automatically handle process crashes and failed health checks.

<img alt="servy-config-recovery-3 2" src="https://github.com/user-attachments/assets/93203dfd-013b-41ee-b48d-9dd8acf58da0" />

### Advanced

The advanced tab provides additional configuration options such as environment variables and service dependencies.

<img alt="servy-config-advanced" src="https://github.com/user-attachments/assets/351905e2-999b-4a77-9f59-255a882d5a20" />

### Log On

This tab allows you to configure the service account, including support for local accounts, domain accounts, and gMSA accounts.

Servy securely encrypts stored passwords using AES. For more details, see the [Security](https://github.com/aelassas/servy/wiki/Security) page.

<img alt="servy-config-logon-3 2-1" src="https://github.com/user-attachments/assets/fd13a041-b368-44c4-9ff4-1b93cbce7491" />

You can also run the service under: 

* `NT AUTHORITY\NetworkService`
* `NT AUTHORITY\LocalService`
* Passwordless accounts

<img alt="servy-config-logon-3 2-2" src="https://github.com/user-attachments/assets/626cac3d-e3d6-4eb3-afde-20b67376910d" />

**Important:** Make sure to grant **write access** on `%ProgramData%\Servy` to whichever account runs the service.

### Pre-Launch

Configure an optional pre-launch program that runs before the main service process starts. This can be used to prepare the environment, set up dependencies, or run initialization scripts.

<img alt="servy-config-pre-launch" src="https://github.com/user-attachments/assets/dcd5bdfb-5a3c-4d9b-b893-947e1c3f4fe0" />

### Post-Launch

Configure an optional post-launch program that runs after the process starts successfully.

<img alt="servy-config-post-launch" src="https://github.com/user-attachments/assets/c5b83f80-d2aa-428a-bbfc-8c4a015a3525" />

## Manager

Servy Manager is a utility for Servy that provides a centralized interface to manage all services installed or imported into Servy.

### Services

The Manager provides a central place to view all installed services, their status, CPU & RAM usage in real time, and quick actions (start, stop, restart, install, uninstall, remove, edit, copy PID).

<img alt="servy-gui-services" src="https://github.com/user-attachments/assets/bed472ea-35b5-4b78-9f19-3377f2a73342" />

<!--
<img alt="servy-manager-services" src="https://github.com/user-attachments/assets/9f4f6e07-e281-4259-90a4-ce9c7ac23293" />  
-->
### Performance

Monitor CPU & RAM usage in real time from the Performance tab with live graphs.

<img alt="servy-manager-performance-5 3" src="https://github.com/user-attachments/assets/82ad2034-eb74-49fd-aabd-f68e9bac7394" />

### Logs

Servy writes logs to the Windows Event Log, and its built-in log viewer lets you inspect them in real time directly from the GUI.

<img alt="servy-manager-logs" src="https://github.com/user-attachments/assets/f925182b-fc1e-4334-b19d-b368f11713b2" />  



## CLI / PowerShell

Servy also comes with a PowerShell module and CLI commands, enabling full automation and integration into CI/CD pipelines.

### CLI

<img alt="servy-cli" src="https://github.com/user-attachments/assets/b47127dd-8e83-4920-acbf-d5bc64ca6f12" />

### PowerShell

<img alt="servy-powershell" src="https://github.com/user-attachments/assets/7c3684ee-7337-4967-bf70-d3056a54d8c7" />


## See Also
* [Installation Guide](./Installation-Guide)
* [Usage](./Usage)
* [Servy Manager](./Servy-Manager)
* [Servy CLI](./Servy-CLI)
* [Servy PowerShell Module](./Servy-PowerShell-Module)

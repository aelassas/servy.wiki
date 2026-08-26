## Table of Contents

1. [Overview](#overview)
   1. [Services Tab](#services-tab)
   1. [Performance Tab](#performance-tab)
   1. [Console Tab](#console-tab)
   1. [Dependencies Tab](#dependencies-tab)
   1. [Logs Tab](#logs-tab)
1. [Features](#features)
1. [Availability](#availability)
1. [Usage](#usage)
1. [Keyboard Shortcuts](#keyboard-shortcuts)
1. [See Also](#see-also)

> [!NOTE]
> If you get a blank screen on remote management tools (like MeshCentral, TeamViewer, or AnyDesk), run the Manager app from an admin command prompt with the following command: `Servy.Manager.exe --force-sr`

## Overview

Servy Manager is a utility for Servy that provides a centralized interface to manage and monitor all services installed or imported into Servy. All services installed by Servy are persisted in a local database, allowing Servy Manager to track and manage them cleanly.

### Services Tab
The Manager provides a central place to view all installed services, their status, CPU & RAM usage in real time, and quick actions (start, stop, restart, install, uninstall, remove, edit, copy PID).

<img alt="servy-manager-services" src="https://github.com/user-attachments/assets/bed472ea-35b5-4b78-9f19-3377f2a73342" />

### Performance Tab
Monitor CPU & RAM usage in real time from the Performance tab with live graphs.

<img alt="servy-manager-performance" src="https://github.com/user-attachments/assets/82ad2034-eb74-49fd-aabd-f68e9bac7394" />

### Console Tab

Monitor service `stdout` and `stderr` logs in real time from a single, unified console.

The Console view automatically loads recent log history, continues tailing live output, and keeps both streams ordered by timestamp for accurate troubleshooting.

You can filter logs instantly, pause updates while selecting or copying text, and resume live streaming without losing context.

<img alt="servy-manager-console" src="https://github.com/user-attachments/assets/8734acde-b59c-478c-b4af-797ea99d5884" />

### Dependencies Tab

The Dependencies tab provides a visual representation of a service dependency tree retrieved from the Service Control Manager (SCM). Each dependency is displayed with its current status, where running services are shown in green, stopped services in red, and cycles in orange. The tree can be refreshed at any time using the Refresh button or by pressing **F5**.

This view is especially useful for understanding startup and shutdown order, diagnosing why a service fails to start, and quickly identifying stopped or missing dependencies that may impact service availability.

<img alt="servy-manager-dependencies" src="https://github.com/user-attachments/assets/9d69b45c-4059-4dd1-86f8-a9a5f9a35427" />

### Logs Tab

Servy writes logs to both the Windows Event Log and log files in `%ProgramData%\Servy\logs`, and its built-in log viewer lets you inspect them in real time directly from the GUI.

<img alt="servy-manager-logs" src="https://github.com/user-attachments/assets/53eba82a-a879-4aa6-8af8-68928fa5aa5a" />

## Features

- Service listing: View all services installed or imported in Servy
- Service control: Start, stop, and restart services
- Service installation: Install services from configuration files, uninstall/remove services
- Export: Save service configuration in XML or JSON
- Import: Import configurations into Servy's database without immediate installation - install them later from the UI
- Configuration editor: Open and edit service configurations
- Search: Quickly find a specific service
- Monitor: Track real-time CPU and RAM usage for services
- Live log tailing: Stream standard output (`stdout`) and standard error (`stderr`) logs in real time
- Dependency tree: Preview and inspect service dependencies
- Logs: Quickly search logs by log level, date and keyword

## Availability

Servy Manager is distributed in multiple editions to cover modern and older systems:

- .NET 10.0+ (Recommended)
  - Self-contained installer
  - Does not require any .NET runtime to be pre-installed

- .NET Framework 4.8 (For older systems)
  - Standard installer package
  - Requires .NET Framework 4.8 Runtime

## Usage

1. Launch Servy Manager (Servy.Manager.exe)
1. Browse the list of services already installed or imported
1. Use the context menu to:
   - Start/stop/restart a service
   - Open/edit a configuration
   - Export a configuration to XML/JSON
   - Import a configuration into the database
   - Copy PID
1. To install a new service, import its configuration and then install it via the UI, or use Servy Desktop App for interactive setup
1. Select a service to inspect its detailed management tabs:
   - **Performance:** View real-time CPU and RAM usage graphs.
   - **Console:** Stream live `stdout` and `stderr` logs in real time.
   - **Dependencies:** Inspect service dependency trees and relationships.
   - **Logs:** Search and filter Servy event log entries and diagnostic history.

## Keyboard Shortcuts

| Shortcut | Where | What it does |
| --- | --- | --- |
| `F5` | Services | Refreshes the full service list. Statuses also refresh automatically. |
| `F5` | Logs | Re-runs the current log search. |
| `F5` | Dependencies | Refreshes the dependency tree. |
| `Ctrl` + `A` | Services | Selects every service in the list. Works even when the search box has focus, where it replaces the usual select-all-text behaviour. |

`F5` has no effect on the Console tab, which streams continuously.

## See Also

- [Overview](./Overview)
- [Usage](./Usage)
- [Servy Desktop App](./Servy-Desktop-App)
- [Servy CLI](./Servy-CLI)
- [Servy PowerShell Module](./Servy-PowerShell-Module)

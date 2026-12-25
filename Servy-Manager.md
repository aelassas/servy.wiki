## Table of Contents

1. [Overview](#overview)
   1. [Services](#services)
   1. [Performance](#performance)
   1. [Console](#console)
   1. [Dependencies](#dependencies)
   1. [Logs](#logs)
1. [Features](#features)
1. [Display Language](#display-language)
1. [Theme](#theme)
1. [Information Messages](#information-messages)
1. [Availability](#availability)
1. [Usage](#usage)
1. [Keyboard Shortcuts](#keyboard-shortcuts)
1. [See Also](#see-also)

> [!NOTE]
> If you get a blank screen on remote management tools (like MeshCentral, TeamViewer, or AnyDesk), run the Manager app from an admin command prompt with the following command: `Servy.Manager.exe --force-sr`

## Overview

Servy Manager is a central administrative application for managing and monitoring services controlled by Servy. It provides real-time visibility into process health, CPU and memory utilization, live stream console output, dependency trees, and system log files; all interacting directly with Servy's local database and runtime state.

### Services

The Manager provides a central place to view all installed services, their status, CPU & RAM usage in real time, and quick actions (start, stop, restart, install, uninstall, remove, edit, copy PID).

<img alt="servy-manager-services" src="https://github.com/user-attachments/assets/bed472ea-35b5-4b78-9f19-3377f2a73342" />

**Start**, **Stop** and **Restart**, and **Start Selected**, **Stop Selected** and **Restart Selected** for several services at once, follow each service's **Preserve service state across system reboots** option (see [Preserve Service State Across System Reboots](./Servy-Desktop-App#preserve-service-state-across-system-reboots)). For a service with the option on, Start and Restart set its configured automatic startup type before the service starts (and **Manual** again if the start fails, but not if it times out while the service is still starting), and Stop sets **Manual** once the service has stopped, so it comes back after a reboot in the state you left it in. Such a service is started even if it was set to **Disabled** outside Servy. The **Startup Type** column shows the live Windows startup type (**Manual** after a stop), while Servy's database keeps the configured automatic type. Starts and stops outside Servy (`services.msc`, `sc.exe`, crashes) do not change the startup type, and a service that another **Automatic** service depends on can still be started at boot.

### Performance

Monitor CPU & RAM usage in real time from the Performance tab with live graphs.

When you select another service, the graphs of the previous one are kept. When you return to it, its CPU and RAM graphs and values are shown again right away, and new samples are added to them. Servy Manager does not collect samples for a service that is not shown, so the time in between is missing from the graphs.

The graphs of up to 10 services are kept in memory by default, besides those of the service that is shown. When there are more, the least recently used one is dropped, and its graphs start again the next time you select it. The `PerformanceMaxCachedServices` setting changes the limit, and `0` disables caching completely (see [Manager App Settings](./Advanced-Configuration#manager-app-settings)).

The graphs of a service start again after it was stopped, restarted (it has a new PID) or uninstalled. For the service that is shown, this is checked at every update. For the other services it is checked when you select them again, so the old graphs can be visible until the first update. Selecting a stopped service does not affect the graphs of the other services.

<img alt="servy-manager-performance" src="https://github.com/user-attachments/assets/82ad2034-eb74-49fd-aabd-f68e9bac7394" />

### Console

Monitor service `stdout` and `stderr` output in real time from a single, unified console.

The Console view automatically loads recent log history, continues tailing live output, and keeps both streams ordered by timestamp for accurate troubleshooting.

You can filter logs instantly, pause updates while selecting or copying text, and resume live streaming without losing context.

The pause belongs to one service. When you select another service while the console is paused, that service shows its own live output, and a return to the paused service brings back its scroll position, selected logs and **Resume** button. **Resume** ends only the pause of the service that is shown, and reloads its logs.

The paused state of up to 10 services is kept in memory by default, besides that of the service that is shown. When there are more, the least recently used one is dropped, and that service opens with live output the next time you select it. The `ConsoleMaxPausedServices` setting changes the limit, and `0` disables caching completely (see [Manager App Settings](./Advanced-Configuration#manager-app-settings)).

The paused state is also dropped, and the **Resume** button disappears, when:

- the service is stopped, restarted (it has a new PID) or uninstalled,
- the path of one of its logs changes,
- one of its logs is cleared, rotated or deleted,
- one of its logs cannot be opened or read, for example because it is locked or access is denied.

The console then shows the live output again, or stays empty if the service is not running. For the service that is shown, this is checked while the console is paused. For the other services it is checked when you select them again.

<img alt="servy-manager-console" src="https://github.com/user-attachments/assets/8734acde-b59c-478c-b4af-797ea99d5884" />

### Dependencies

The Dependencies tab provides a visual representation of a service dependency tree retrieved from the Service Control Manager (SCM). Each dependency is displayed with its current status: a green gear for a running service, a red gear for a service that is not running, an orange circular-arrows icon for a dependency that already appears higher in the same branch (a cycle, where the branch stops), and an orange warning icon for a dependency that could not be resolved or accessed, for example a missing service or one the current account cannot query. An unavailable node shows the error in place of the service's display name. The tree can be refreshed at any time using the Refresh button or by pressing **F5**.

This view is especially useful for understanding startup and shutdown order, diagnosing why a service fails to start, and quickly identifying stopped or missing dependencies that may impact service availability.

When you first select a service, only the top node of its tree is expanded. When you select another service, the expanded and collapsed nodes of the previous one are kept, and they are shown the same way when you return to it. The dependencies themselves are always read again from Windows, so the tree is never out of date: a new dependency starts collapsed, and the state of a dependency that was removed or moved to another branch is dropped. A service that appears in several branches keeps its own state in each branch. Refreshing the tree (`F5`) also keeps the expanded and collapsed nodes, but it opens the top node again.

The state of up to 100 services is kept in memory by default, besides that of the service that is shown. When there are more, the least recently used one is dropped, and its tree opens in the default state the next time you select it. The `DependenciesMaxCachedServices` setting changes the limit, and `0` disables caching completely (see [Manager App Settings](./Advanced-Configuration#manager-app-settings)). The state is not kept after Servy Manager is closed.

<img alt="servy-manager-dependencies" src="https://github.com/user-attachments/assets/9d69b45c-4059-4dd1-86f8-a9a5f9a35427" />

### Logs

The Servy services write their logs to both the Windows Event Log and log files in `%ProgramData%\Servy\logs`. The Logs tab searches the Servy entries in the Windows Event Log by level, date range and keyword; press **F5** to re-run the search. It does not show the log files.

<img alt="servy-manager-logs" src="https://github.com/user-attachments/assets/53eba82a-a879-4aa6-8af8-68928fa5aa5a" />

## Features

- **Service listing:** View all services installed or imported in Servy.
- **Service control:** Start, stop, and restart services.
- **Service installation:** Install services from configuration files, uninstall/remove services.
- **Export:** Save service configuration in XML or JSON.
- **Import:** Import configurations into Servy's database without immediate installation - install them later from the UI.
- **Configuration editor:** Open and edit service configurations.
- **Search:** Quickly find a specific service.
- **Monitor:** Track real-time CPU and RAM usage for services.
- **Live log tailing:** Stream standard output (`stdout`) and standard error (`stderr`) logs in real time.
- **Dependency tree:** Preview and inspect service dependencies.
- **Logs:** Quickly search logs by log level, date, and keyword.

## Display Language

Servy Manager is available in English, French, German, Spanish, Brazilian Portuguese, European Portuguese, Italian, Simplified Chinese, Traditional Chinese, Japanese and Korean. The CLI, the PowerShell module, the log files and the Windows Event Log entries are in English only. The installer is available in the same languages, see [Installer Language](Installation-Guide#installer-language).

Choose the language in one of two ways:

- **Language menu:** pick **Follow system language**, **English**, **Français (French)**, **Deutsch (German)**, **Español (Spanish)**, **Português (Brasil) (Portuguese, Brazil)**, **Português (Portugal) (Portuguese, Portugal)**, **Italiano (Italian)**, **简体中文 (Chinese, Simplified)**, **繁體中文 (Chinese, Traditional)**, **日本語 (Japanese)** or **한국어 (Korean)**. Servy Manager asks for confirmation first, because it restarts to apply the language: any input that is not saved is lost, and any Servy Desktop App windows opened from Servy Manager are closed. Choose **Yes** to save the language and restart, or **No** to keep the current language; nothing is saved then.
- **`--lang` option:** start the app with `Servy.Manager.exe --lang en`, `Servy.Manager.exe --lang fr`, `Servy.Manager.exe --lang de`, `Servy.Manager.exe --lang es`, `Servy.Manager.exe --lang pt-BR`, `Servy.Manager.exe --lang pt-PT`, `Servy.Manager.exe --lang it`, `Servy.Manager.exe --lang zh-CN`, `Servy.Manager.exe --lang zh-TW`, `Servy.Manager.exe --lang ja`, `Servy.Manager.exe --lang ko` or `Servy.Manager.exe --lang system`. A regional culture name selects its language too (`--lang fr-CA`, `--lang de-AT`, `--lang es-MX`, `--lang it-CH`, `--lang ko-KR`); `--lang zh-HK`, `--lang zh-MO` and `--lang zh-Hant` select Traditional Chinese; for Portuguese, `--lang pt` selects Brazilian Portuguese and any other `pt-*` region than `pt-BR` selects European Portuguese. The form `--lang=zh-CN` works too. The option takes precedence over the saved choice and replaces it, so later starts without the option use the same language. It does not restart anything: the app simply starts in that language. An unsupported value is ignored and reported as a warning in `Servy.Manager.log`.

The language is shared with the Servy Desktop App: a change made here, from the menu or with `--lang`, is saved for both apps, so they display the same language. If the setting cannot be saved for the other app, a warning is written to the log and only this app changes. The other app picks it up the next time it starts. When this app opens the Servy Desktop App to create or edit a service, it passes the language saved in its own settings with `--lang`, and **Open Manager** in the Desktop App does the same for this app, so the app that opens shows the same language even when the two apps are not in the same folder.

**Follow system language** uses the Windows display language of the signed-in user: a French, German, Spanish, Italian, Simplified Chinese, Japanese or Korean display language gives that language, whatever its region (`fr-FR`, `fr-CA`, `de-DE`, `de-AT`, `de-CH`, `es-ES`, `es-MX`, `es-419`, `ja-JP`, `it-IT`, `it-CH`, `ko-KR`, ...). A Traditional Chinese display language (`zh-TW`, `zh-HK`, `zh-MO`, `zh-Hant`) gives Traditional Chinese, and a Simplified Chinese one (`zh-CN`, `zh-SG`, `zh-Hans`) Simplified Chinese. A Portuguese display language gives Brazilian Portuguese for `pt-BR` and the neutral `pt`, and European Portuguese for `pt-PT` and every other region (`pt-AO`, `pt-MZ`, ...). Any other display language gives English.

The choice is stored in the `Language` setting (`system`, `en`, `zh-CN`, `fr`, `de`, `es`, `ja`, `it`, `pt-PT`, `pt-BR`, `ko` or `zh-TW`) of `appsettings.manager.json` (`Servy.Manager.exe.config` for the .NET Framework 4.8 build), see [Manager App Settings](Advanced-Configuration#manager-app-settings). Changing the language also changes how the CPU and RAM usage and the row count and duration in the status bar are written, for example `1,5 MB` and `1.234` in German. When a language other than `system` is selected, dates, such as those of the date pickers, follow the regional format of that language too, for example `M/d/yyyy` for `en`. With `system`, they keep following the Windows regional format.

## Theme

In the .NET 10 build, Servy Manager can show a light or a dark theme. The .NET Framework 4.8 build keeps its current look and has no **Theme** menu.

Choose the theme from the **Theme** menu, next to the **Language** menu: **System**, **Light** or **Dark**. **System**, the default, follows the Windows app mode (light or dark). When Windows High Contrast is on, it takes precedence over the chosen theme. Message boxes follow this setting. The open, save and folder dialogs, and the error and warning messages the app shows while it starts or after an unexpected error, are Windows dialogs and do not follow it.

Picking a different theme asks for confirmation, because Servy Manager restarts to apply it: any input that is not saved is lost, and any Servy Desktop App windows opened from Servy Manager are closed. If you decline, nothing changes. The theme is shared with the Servy Desktop App: the choice is saved for both apps. If the setting cannot be saved for the other app, a warning is written to the log and only this app changes. If it cannot be saved at all, an error is shown and the theme stays as it was.

The choice is stored in the `Theme` setting (`system`, `light` or `dark`) of `appsettings.manager.json`, see [Manager App Settings](Advanced-Configuration#manager-app-settings).

## Information Messages

By default, Servy Manager shows an information message each time a service state change succeeds: a service was installed, started, stopped or restarted, or a bulk operation on the selected services completed successfully. Each message has to be closed before you continue.

To turn these messages off, uncheck **Settings > Show Info Dialogs** (the **Settings** menu comes after the **Theme** menu, or after the **Language** menu in the .NET Framework 4.8 build). Changing it asks for confirmation, because Servy Manager restarts to apply it: any input that is not saved is lost, and any Servy Desktop App windows opened from Servy Manager are closed. If you decline, nothing changes and the item keeps its check mark as it was. Check the item again to turn the messages back on. Warnings, errors and confirmation prompts are always shown, and so are the other information messages, such as the result of an import or an export.

The setting is shared with the Servy Desktop App: the choice is saved for both apps, and the other app uses it the next time it starts. If the setting cannot be saved for the other app, a warning is written to the log and only this app changes. If it cannot be saved at all, an error is shown and the setting stays as it was.

The choice is stored in the `ShowInfoDialogs` setting (`true` or `false`, default `true`) of `appsettings.manager.json` (`Servy.Manager.exe.config` for the .NET Framework 4.8 build), see [Manager App Settings](Advanced-Configuration#manager-app-settings).

## Availability

Servy Manager is distributed in multiple editions to cover modern and older systems:

- **.NET 10.0+ (Recommended)**
  - Self-contained installer
  - Does not require any .NET runtime to be pre-installed

- **.NET Framework 4.8 (For older systems)**
  - Standard installer package
  - Requires .NET Framework 4.8 Runtime

## Usage

1. Launch Servy Manager (`Servy.Manager.exe`).
1. Browse the list of services already installed or imported.
1. Use the buttons on each row to start, stop or restart a service.
1. Use the row's `⋮` menu to:
   - Install, uninstall or remove a service
   - Open/edit its configuration
   - Export its configuration to XML/JSON
   - Copy its PID
1. To add a service, use the **Import** menu (XML or JSON) to import its configuration into the database, then install it from the row's `⋮` menu, or use the Servy Desktop App for interactive setup. If the executables or startup directories of the configuration do not exist on this machine yet, Install lists those paths and asks whether to install anyway. Click **Yes** to install the service with the paths as they are, or **No** to cancel. Every other check still blocks the install. The service does not start until the files exist: only starting it checks the paths.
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

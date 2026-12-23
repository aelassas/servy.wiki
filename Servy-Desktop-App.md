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
1. [Features](#features)
1. [Display Language](#display-language)
1. [Theme](#theme)
1. [Information Messages](#information-messages)
1. [Window Height](#window-height)
1. [Availability](#availability)
1. [Usage](#usage)
1. [See Also](#see-also)

> [!IMPORTANT]
> **Console UI Compatibility**
> If your app tries to visually update the command prompt (like clearing the screen or moving the cursor), it will crash when running as a background service since services don't have visible windows. To fix this without changing your code, enable the **Enable Console UI** option in the service configuration while installing your service.

## Introduction

Servy is a Windows service wrapper that allows you to transform any executable, script, or batch file into a background service. It bridges the gap between simple console applications and the enterprise-grade management expected from native Windows services.

Servy provides an intuitive interface to run any app as a native Windows service with configuration and management options. By using Servy, you can ensure that your applications start automatically when the system boots, restart following unexpected crashes, and maintain detailed logs without modifying a single line of your application code.

Whether you are hosting a web server, a background worker, or a database, the Servy Desktop App simplifies the process of deployment and maintenance through a clean, tabbed interface.

> [!NOTE]
> If you get a blank screen on remote management tools (like MeshCentral, TeamViewer, or AnyDesk), run the desktop app from an admin command prompt with the following command: `Servy.exe --force-sr`

## Overview

The following sections illustrate the key components of the Desktop App, showing how you can customize every aspect of your service lifecycle.

### Service Details

This tab lets you configure the main service properties such as name, description, executable path, arguments, startup directory, and startup type.

<img alt="servy-config-main" src="https://github.com/user-attachments/assets/4e9eaad9-8303-412d-8700-d235ea16a942" />

For more details on CPU affinity, see the [FAQ](./FAQ#how-and-why-should-i-use-cpu-affinity-with-servy).

#### Preserve Service State Across System Reboots

Check **Preserve service state across system reboots**, directly under **Startup Type**, to have a service come back after a reboot in the state it was last left in through Servy: running if it was running, stopped if it was stopped. While the box is checked, the **Startup Type** combo box is disabled, and the combo box under the box (tooltip: **Startup type applied when the service is started**) selects the automatic startup type the service gets whenever it is started: **Automatic (default)** or **Automatic (delayed start)**. The info button next to it summarizes the rules below.

With the option on, Servy sets the Windows Startup Type of the service as follows:

- **Install:** a new service is created with the **Manual** startup type. Installing over an existing service sets the selected automatic type if the service is running and **Manual** if it is stopped. While it is starting, stopping or paused, its startup type is left unchanged.
- **Start:** sets the selected automatic type before the service is started, and sets **Manual** again if the start fails. A start that times out while the service is still starting keeps the automatic type, because the service can still reach the running state. A service that was set to **Disabled** outside Servy is started the same way instead of being refused.
- **Stop:** sets **Manual** once the service has stopped. A stop that fails or times out leaves the startup type unchanged.
- **Restart:** never sets **Manual** while the service stops, and sets the selected automatic type before it starts again (**Manual** again if that start fails, but not if it times out while the service is still starting). A stopped **Manual** service that you restart therefore ends up running with its automatic type.

If the startup type cannot be changed after a successful start or stop, the operation still succeeds and a warning is written to the log. The same rules apply to Start, Stop and Restart in [Servy Manager](./Servy-Manager), to `servy-cli start`, `stop` and `restart` (see [Servy CLI](./Servy-CLI)), and to `Start-ServyService`, `Stop-ServyService` and `Restart-ServyService` (see [Servy PowerShell Module](./Servy-PowerShell-Module)). With the option off, these actions leave the startup type alone, as before.

Limits of the option:

- **Only Start, Restart and Stop actions initiated through Servy update the Startup Type.** Starting or stopping the service through `services.msc`, `sc.exe` or `net stop`, a crash, an OS shutdown or reboot, the restarts done by recovery actions and the pause during a Servy update all leave it unchanged. After a reboot the service is therefore in the state it was last set to through Servy.
- **The option applies only to this service.** Its dependent services are not changed, and Windows can still start this service at boot if another service set to **Automatic** depends on it. See [Stopped Service Starts Again After Reboot](./Troubleshooting#stopped-service-starts-again-after-reboot).
- **Two startup types are kept.** Servy's database, exports and `servy-cli show` keep the selected automatic type as the service's startup type, while Windows (`services.msc`) shows the live type: the automatic type while the service runs through Servy and **Manual** after a stop through Servy.

### Logging

This tab lets you configure `stdout` and `stderr` logging, including size-based log rotation, date-based log rotation, the maximum number of rotated log files to retain, and additional options such as enabling debug logs.

<img alt="servy-config-logging" src="https://github.com/user-attachments/assets/b79978ec-1740-464d-b9c7-57b2151cc853" />

> [!NOTE]
> Enabling the debug option will record sensitive information in the local log file at `%ProgramData%\Servy\logs\services\<ServiceName>\Servy.Service.log`. This behavior only occurs when local logging is enabled, which is the default setting. Sensitive data is never recorded in the Windows Event Log. The CLI `show` command and `Show-ServyService` mask the encrypted fields by default; `--decrypt` / `-Decrypt` prints the encrypted fields (parameters, environment variables and the heartbeat URL) in clear text (the stored password always stays masked). See [Servy CLI](./Servy-CLI) and [Servy PowerShell Module](./Servy-PowerShell-Module).

For detailed information about logging, check out the [Logging & Log Rotation](./Logging-&-Log-Rotation) documentation.

### Recovery

This tab lets you configure automated health-monitoring and failure-handling behavior. It enables continuous internal liveness checks, optional out-of-band diagnostic pings to external monitoring platforms (e.g., [healthchecks.io](https://healthchecks.io) or [Uptime Kuma](https://github.com/louislam/uptime-kuma) Push Monitors), and customizable recovery actions to keep your application running reliably without manual intervention.

<img alt="servy-config-recovery" src="https://github.com/user-attachments/assets/84c1efba-096c-4573-88e6-5ca5b4c61a4c" />

For detailed information about health monitoring and recovery, check out the [Health Monitoring & Recovery](./Health-Monitoring-&-Recovery) documentation.

### Advanced

The advanced tab provides additional configuration options such as environment variables and service dependencies.

<img alt="servy-config-advanced" src="https://github.com/user-attachments/assets/75aaf4e2-8b6d-4d9f-a3e3-5534dd466961" />

For detailed information about environment variables, check out the [Environment Variables](./Environment-Variables) documentation.

For detailed information about service dependencies, check out the [Service Dependencies](./Service-Dependencies) documentation.

### Log On

This tab allows you to configure the service account, including support for local accounts, domain accounts, and gMSA accounts.

Servy securely encrypts stored passwords using AES. For more details, see the [Security](./Security) page.

<img alt="servy-config-logon" src="https://github.com/user-attachments/assets/ecc48683-9744-4156-aa9e-c40ac9368586" />

You can also run the service under:

- `NT AUTHORITY\NetworkService`
- `NT AUTHORITY\LocalService`
- Passwordless accounts

<img alt="servy-config-logon-builtin-accounts" src="https://github.com/user-attachments/assets/e3470555-b359-4d84-a6f4-e2d16cd76d1b" />

### Pre-Launch

Configure an optional pre-launch program that runs before the main service process starts. This can be used to prepare the environment, set up dependencies, or run initialization scripts. By default, the pre-launch hook runs synchronously with a timeout. If the pre-launch script exits with a non-zero exit code or times out, the service will fail to start unless the **Ignore Failure** option is enabled.

Set the timeout to 0 to run the pre-launch hook in fire-and-forget mode. When set to 0, the hook is started and the service is launched immediately without waiting for completion. Use this only for tasks that do not affect the service's ability to start or run correctly. `stdout`/`stderr` redirection and retries are not available in fire-and-forget mode.

Orphaned fire-and-forget pre-launch hooks are cleaned up when the service stops.

<img alt="servy-config-pre-launch" src="https://github.com/user-attachments/assets/74dc7d88-60cf-453d-b070-9bf270a42e77" />

For detailed information about the pre-launch hook, check out the [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions) documentation.

### Post-Launch

Configure an optional post-launch program that runs after the process starts successfully.

<img alt="servy-config-post-launch" src="https://github.com/user-attachments/assets/8877dca7-c89f-4285-b5f4-b6ccab17e538" />

Orphaned post-launch hooks are cleaned up when the service stops.

For detailed information about the post-launch hook, check out the [Pre-Launch & Post-Launch Actions](./Pre-Launch-&-Post-Launch-Actions) documentation.

### Pre-Stop

Configure an optional script or executable to run before the main service stops. This can be used for graceful shutdown tasks such as notifying external systems or draining resources. The pre-stop process runs synchronously and extends the service stop timeout while it is running. Set the timeout to 0 to run the pre-stop process in fire-and-forget mode.

<img alt="servy-config-pre-stop" src="https://github.com/user-attachments/assets/8b69bf5b-1e74-4d5d-b64f-55635e3cb798" />

For detailed information about the pre-stop hook, check out the [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions) documentation.

### Post-Stop

Configure an optional script or executable to run after the wrapped process and all of its child processes have exited. The post-stop process is started in fire-and-forget mode and does not block service shutdown.

<img alt="servy-config-post-stop" src="https://github.com/user-attachments/assets/43eb220c-f38a-41f7-ba36-cba9661a064c" />

For detailed information about the post-stop hook, check out the [Pre-Stop & Post-Stop Actions](./Pre-Stop-&-Post-Stop-Actions) documentation.

## Features

- **Run Anything:** Wrap executables, scripts, or batch files as native Windows services.
- **Smart Recovery:** Automatically restart services or the entire host machine based on custom health monitoring rules.
- **Flexible Lifecycle Hooks:** Execute custom code at every stage (pre-launch, post-launch, pre-stop, and post-stop).
- **Log Rotation:** Rotate logs by size or date, with real-time tailing in the Manager console.
- **Secure Credentials:** Encrypted storage of service account passwords using industry-standard AES.
- **Real-time Monitoring:** Integrated CPU and RAM performance tracking.
- **Dependency Mapping:** Visual dependency trees to troubleshoot startup sequences.

## Display Language

The Servy Desktop App is available in English, French, German, Spanish, Brazilian Portuguese, European Portuguese, Italian, Simplified Chinese, Traditional Chinese, Japanese and Korean. The CLI, the PowerShell module, the log files and the Windows Event Log entries are in English only. The installer is available in the same languages, see [Installer Language](Installation-Guide#installer-language).

Choose the language in one of two ways:

- **Language menu:** pick **Follow system language**, **English**, **Français (French)**, **Deutsch (German)**, **Español (Spanish)**, **Português (Brasil) (Portuguese, Brazil)**, **Português (Portugal) (Portuguese, Portugal)**, **Italiano (Italian)**, **简体中文 (Chinese, Simplified)**, **繁體中文 (Chinese, Traditional)**, **日本語 (Japanese)** or **한국어 (Korean)**. The Servy Desktop App asks for confirmation first, because it restarts to apply the language and any input that is not saved is lost. Choose **Yes** to save the language and restart, or **No** to keep the current language; nothing is saved then.
- **`--lang` option:** start the app with `Servy.exe --lang en`, `Servy.exe --lang fr`, `Servy.exe --lang de`, `Servy.exe --lang es`, `Servy.exe --lang pt-BR`, `Servy.exe --lang pt-PT`, `Servy.exe --lang it`, `Servy.exe --lang zh-CN`, `Servy.exe --lang zh-TW`, `Servy.exe --lang ja`, `Servy.exe --lang ko` or `Servy.exe --lang system`. A regional culture name selects its language too (`--lang fr-CA`, `--lang de-AT`, `--lang es-MX`, `--lang it-CH`, `--lang ko-KR`); `--lang zh-HK`, `--lang zh-MO` and `--lang zh-Hant` select Traditional Chinese; for Portuguese, `--lang pt` selects Brazilian Portuguese and any other `pt-*` region than `pt-BR` selects European Portuguese. The form `--lang=zh-CN` works too. The option takes precedence over the saved choice and replaces it, so later starts without the option use the same language. It does not restart anything: the app simply starts in that language. An unsupported value is ignored and reported as a warning in `Servy.log`.

The language is shared with Servy Manager: a change made here, from the menu or with `--lang`, is saved for both apps, so they display the same language. If the setting cannot be saved for the other app, a warning is written to the log and only this app changes. The other app picks it up the next time it starts. When Servy Manager opens this app to create or edit a service, it passes the language saved in its own settings with `--lang`, and **Open Manager** here does the same for Servy Manager, so the app that opens shows the same language even when the two apps are not in the same folder.

**Follow system language** uses the Windows display language of the signed-in user: a French, German, Spanish, Italian, Simplified Chinese, Japanese or Korean display language gives that language, whatever its region (`fr-FR`, `fr-CA`, `de-DE`, `de-AT`, `de-CH`, `es-ES`, `es-MX`, `es-419`, `ja-JP`, `it-IT`, `it-CH`, `ko-KR`, ...). A Traditional Chinese display language (`zh-TW`, `zh-HK`, `zh-MO`, `zh-Hant`) gives Traditional Chinese, and a Simplified Chinese one (`zh-CN`, `zh-SG`, `zh-Hans`) Simplified Chinese. A Portuguese display language gives Brazilian Portuguese for `pt-BR` and the neutral `pt`, and European Portuguese for `pt-PT` and every other region (`pt-AO`, `pt-MZ`, ...). Any other display language gives English.

The choice is stored in the `Language` setting (`system`, `en`, `zh-CN`, `fr`, `de`, `es`, `ja`, `it`, `pt-PT`, `pt-BR`, `ko` or `zh-TW`) of `appsettings.desktop.json` (`Servy.exe.config` for the .NET Framework 4.8 build), see [Desktop App Settings](Advanced-Configuration#desktop-app-settings). When a language other than `system` is selected, dates, such as those of a date picker, follow the regional format of that language too, for example `M/d/yyyy` for `en`. With `system`, they keep following the Windows regional format.

## Theme

In the .NET 10 build, the Servy Desktop App can show a light or a dark theme. The .NET Framework 4.8 build keeps its current look and has no **Theme** menu.

Choose the theme from the **Theme** menu, next to the **Language** menu: **System**, **Light** or **Dark**. **System**, the default, follows the Windows app mode (light or dark). When Windows High Contrast is on, it takes precedence over the chosen theme. Message boxes follow this setting. The open, save and folder dialogs, and the error and warning messages the app shows while it starts or after an unexpected error, are Windows dialogs and do not follow it.

Picking a different theme asks for confirmation, because the Servy Desktop App restarts to apply it and any input that is not saved is lost. If you decline, nothing changes. The theme is shared with Servy Manager: the choice is saved for both apps. If the setting cannot be saved for the other app, a warning is written to the log and only this app changes. If it cannot be saved at all, an error is shown and the theme stays as it was.

The choice is stored in the `Theme` setting (`system`, `light` or `dark`) of `appsettings.desktop.json`, see [Desktop App Settings](Advanced-Configuration#desktop-app-settings).

## Information Messages

By default, the Servy Desktop App shows an information message each time a service state change succeeds: a service was installed, removed, started, stopped or restarted. Each message has to be closed before you continue.

To turn these messages off, uncheck **Settings > Show Info Dialogs** (the **Settings** menu comes after the **Theme** menu, or after the **Language** menu in the .NET Framework 4.8 build). Changing it asks for confirmation, because the Servy Desktop App restarts to apply it and any input that is not saved is lost. If you decline, nothing changes and the item keeps its check mark as it was. Check the item again to turn the messages back on. Warnings, errors and confirmation prompts are always shown, and so are the other information messages, such as the result of an import or an export.

The setting is shared with Servy Manager: the choice is saved for both apps, and the other app uses it the next time it starts. If the setting cannot be saved for the other app, a warning is written to the log and only this app changes. If it cannot be saved at all, an error is shown and the setting stays as it was.

The choice is stored in the `ShowInfoDialogs` setting (`true` or `false`, default `true`) of `appsettings.desktop.json` (`Servy.exe.config` for the .NET Framework 4.8 build), see [Desktop App Settings](Advanced-Configuration#desktop-app-settings).

## Window Height

The Servy Desktop App remembers the height of its window: the height is saved shortly after you resize the window and again when you close it, and the next start opens the window at that height. If the window is minimized or maximized when you close it, its normal height is saved. The width of the window is fixed and its position is not saved, so Windows places the window as usual.

At start the saved height is fitted to the usable work area of the monitor, so the window is never taller than the screen without the taskbar, even after a change of monitor or display scaling, and it is moved up if needed to stay inside the work area. On a small work area the minimum height of the window is lowered as well.

- **View > Reset window layout:** forgets the saved height, restores the window if it is minimized or maximized, and gives it the default height for the monitor it is on, centered vertically in the work area. Unless you resize the window afterwards, closing it saves nothing, so the next start uses the default height too.

The height is stored in the `MainWindowHeight` setting of `appsettings.desktop.json` (`Servy.exe.config` for the .NET Framework 4.8 build), see [Desktop App Settings](Advanced-Configuration#desktop-app-settings).

## Availability

Servy Desktop App is distributed in multiple editions to cover modern and older systems:

- **.NET 10.0+ (Recommended)**
  - Self-contained installer
  - Does not require any .NET runtime to be pre-installed

- **.NET Framework 4.8 (For older systems)**
  - Standard installer package
  - Requires .NET Framework 4.8 Runtime

## Usage

1. **Launch:** Run the Servy Desktop App (`Servy.exe`).
1. **Configure:** Enter your application path and service details in the "Service Details" (Main) tab.
1. **Options:** Customize your environment variables, logging preferences, and recovery actions in the respective tabs.
1. **Install:** Click the "Install" button to register the service with the Windows Service Control Manager (SCM). If the executables or startup directories of the configuration do not exist on this machine yet, for example before the binaries are deployed on a new server or a cloned VM, Servy lists those paths and asks whether to install anyway. Click **Yes** to install the service with the paths as they are, or **No** to go back to the form. Every other check still blocks the install. The service does not start until the files exist: only starting it checks the paths.
1. **Manage:** Use Servy Manager to monitor the performance of your new service and browse logs.

## See Also
- [Overview](./Overview)
- [Usage](./Usage)
- [Servy Manager](./Servy-Manager)
- [Servy CLI](./Servy-CLI)
- [Servy PowerShell Module](./Servy-PowerShell-Module)

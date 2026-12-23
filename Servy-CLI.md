## Table of Contents

1. [Introduction](#introduction)
1. [Basic Usage](#basic-usage)
1. [Command Help](#command-help)
1. [Install Command](#install-command)
1. [Show Command](#show-command)
1. [Additional Commands](#additional-commands)
1. [Non-ASCII Characters in the Console](#non-ascii-characters-in-the-console)
1. [Tips](#tips)
1. [See Also](#see-also)

> [!IMPORTANT]
> **Console UI Compatibility**
> If your app tries to visually update the command prompt (like clearing the screen or moving the cursor), it will crash when running as a background service since services don't have visible windows. To fix this without changing your code, enable the `--enableConsoleUI` option in the service configuration while installing your service.

## Introduction

Servy includes a command-line interface (CLI) designed for full scripting, automated deployments, and seamless integration into CI/CD pipelines.

The CLI offers a lightweight, script-friendly alternative to the desktop app, focusing on automation and headless use cases while leveraging the same core service management logic as the desktop application.

After a default installation `servy-cli` is on the system **PATH** - see [Installation Guide](./Installation-Guide#add-servy-to-path) for the option that controls this and for the portable package.

> [!NOTE]
> In servy-cli, the equals sign (`=`) is not supported when using single-character shortcuts (like `-n` or `-p`).

## Basic Usage
To get started, open an elevated Command Prompt or PowerShell window and run:
```text
PS> servy-cli help
Servy.CLI <version>+<commit>
Copyright © 2026 Akram El Assas. All rights reserved.

  install      Install a Windows service.

  uninstall    Uninstall a Windows service.

  start        Start a Windows service.

  stop         Stop a Windows service.

  status       Get the current status of a Windows service. Possible results:
               NotInstalled, Stopped, StartPending, StopPending, Running,
               ContinuePending, PausePending, Paused, Unknown.

  restart      Restart a Windows service.

  export       Export a Servy Windows service configuration to a configuration
               file.

  import       Import a Windows service configuration into the Servy database and
               optionally install the service.

  show         Show a Servy Windows service configuration in a human-readable
               form, or list all services when no name is given.

  help         Display more information on a specific command.

  version      Display version information.
```

## Command Help
For detailed help on any command, append `--help` after the command name. For example, to get help for the `start` command:
```text
PS> servy-cli start --help
Servy.CLI <version>+<commit>
Copyright © 2026 Akram El Assas. All rights reserved.

  -n, --name     Required. Name of the service to start.

  -q, --quiet    Suppress spinner and run in non-interactive mode.

  --help         Display this help screen.

  --version      Display version information.
```

## Install Command
The main command for installing or updating a Windows service is `install`.

**Quick Example**

The following command installs `MyApp.exe` as a Windows service named `MyService`:

```cmd
servy-cli install --name="MyService" --path="C:\path\to\MyApp.exe"
```

**Detailed Usage**

Here is its detailed usage:

```text
PS> servy-cli install --help
Servy.CLI <version>+<commit>
Copyright © 2026 Akram El Assas. All rights reserved.

  -n, --name                      Required. Unique service name to install.

  --displayName                   The human-readable name shown in the Windows
                                  Services console (services.msc). If left empty, the
                                  service name will be used instead.

  -d, --description               Description of the service.

  -p, --path                      Required. Path to the executable process. Supports
                                  environment variable expansion, example:
                                  %JAVA_HOME%\bin\java.exe

  --startupDir                    Startup directory for the process. Supports
                                  environment variable expansion, example:
                                  %PROGRAMDATA%\MyApp

  --params                        Additional parameters for the process. Supports
                                  environment variable expansion, example:
                                  --params="--data %ProgramData%\MyApp --bin
                                  %MY_VAR%\bin". SECURITY WARNING: Use the
                                  SERVY_PROCESS_PARAMETERS environment variable
                                  instead to avoid exposing sensitive parameters in OS
                                  process listings.

  --startupType                   Service startup type. Options: Automatic,
                                  AutomaticDelayedStart, Manual, Disabled. Defaults to
                                  Automatic.

  --preserveServiceState          Preserve the service state across system reboots.
                                  When enabled, starting or restarting the service
                                  through Servy sets its startup type to the one given
                                  by --preservedStartupType, and stopping it through
                                  Servy sets it to Manual, so after a reboot the
                                  service runs only if it was running before. A new
                                  service is installed with the Manual startup type,
                                  and --startupType is not used. Starts and stops from
                                  services.msc or sc.exe, crashes and OS shutdowns
                                  leave the startup type unchanged. Default is false.

  --preservedStartupType          The automatic startup type applied when the service
                                  is started or restarted through Servy while
                                  --preserveServiceState is enabled. Options:
                                  Automatic, AutomaticDelayedStart. Defaults to
                                  Automatic.

  --priority                      Process priority level. Options: Idle, BelowNormal,
                                  Normal, AboveNormal, High, RealTime. Defaults to
                                  Normal.

  -a, --cpuAffinity               Logical CPUs the process may run on (e.g., '0-3,8'
                                  or '0xFF00').

  --startTimeout                  Timeout in seconds to wait for the process to start
                                  successfully before considering the startup as
                                  failed. Must be between 1 and 86400 seconds.
                                  Defaults to 10 seconds.

  --stopTimeout                   Timeout in seconds to wait for the process to exit.
                                  Must be between 1 and 86400 seconds. Defaults to 5
                                  seconds.

  --enableConsoleUI               Enable console user interface for the service. When
                                  enabled, stdout/stderr redirection is disabled.

  --stdout                        Path to stdout log file.

  --stderr                        Path to stderr log file.

  --enableRotation                Deprecated. Enable size-based log rotation. This
                                  option is kept only for backward compatibility. Use
                                  --enableSizeRotation instead.

  --enableSizeRotation            Enable size-based log rotation.

  --rotationSize                  Log rotation size in Megabytes (MB). Must be between
                                  1 and 10240 MB.

  --enableDateRotation            Enable date-based log rotation based on the date
                                  interval specified by --dateRotationType. When both
                                  size-based and date-based rotation are enabled, size
                                  rotation takes precedence.

  --dateRotationType              Date rotation type. Options: Daily, Weekly, Monthly,
                                  None (None disables date-based rotation; use when
                                  only size rotation is desired).

  --maxRotations                  Maximum rotated log files to keep. Must be between 0
                                  and 10000. Set to 0 or leave empty for unlimited.

  --useLocalTimeForRotation       Use local server time for log rotation instead of
                                  UTC. Default is false.

  --debug                         Whether debug logs are enabled. When enabled,
                                  environment variables and process parameters are
                                  recorded in the Servy.Service.log file. Not
                                  recommended for production environments, as these
                                  logs may contain sensitive information.

  --enableHealth                  Enable health monitoring.

  --heartbeatInterval             Heartbeat interval in seconds. Must be between 5 and
                                  86400 seconds. Only used when health monitoring is
                                  enabled.

  --maxFailedChecks               Maximum allowed failed health checks. Must be
                                  between 1 and 100000. Only used when health
                                  monitoring is enabled.

  --recoveryAction                Recovery action on failure. Options: None,
                                  RestartService, RestartProcess, RestartComputer.
                                  RestartService and RestartComputer actions are not
                                  available if the service runs under NT
                                  AUTHORITY\LocalService, NT AUTHORITY\NetworkService,
                                  an IIS AppPool identity (IIS APPPOOL\...), or a user
                                  account without the required privileges. Only used
                                  when health monitoring is enabled.

  --recoveryOnCleanExit           Enable running recovery action even if the process
                                  exits successfully. Default is false. Only used when
                                  health monitoring is enabled.

  --maxRestartAttempts            Maximum restart attempts on failure. Must be between
                                  0 and 100000. Set to 0 for unlimited restart
                                  attempts. Only used when health monitoring is
                                  enabled.

  --heartbeatUrl                  Absolute URL for out-of-band diagnostic heartbeat
                                  pings. Only used when health monitoring is enabled.
                                  SECURITY WARNING: Use the SERVY_HEARTBEAT_URL
                                  environment variable instead to avoid exposing
                                  sensitive parameters in OS process listings.

  --heartbeatUrlTimeoutSeconds    Timeout in seconds for external heartbeat URL
                                  requests. Must be between 2 and 30 seconds. Defaults
                                  to 10 seconds. Only used when health monitoring is
                                  enabled.

  --enableHeartbeatUrlFlags       Append /start and /fail to the heartbeat URL on
                                  service start and failure. Only used when health
                                  monitoring is enabled.

  --failureProgramPath            The failure program path. Configure a script or
                                  executable to run when the wrapped process exits
                                  with a non-zero exit code (recovery disabled) or
                                  after all recovery action retries have failed
                                  (recovery enabled). It is not run when the process
                                  fails to start; that path stops the service.
                                  Supports environment variable expansion, example:
                                  %JAVA_HOME%\bin\java.exe

  --failureProgramStartupDir      Specifies the directory in which the failure program
                                  will start. If not set, defaults to the service
                                  working directory. Supports environment variable
                                  expansion, example: %PROGRAMDATA%\MyApp

  --failureProgramParams          Additional parameters for the failure program.
                                  SECURITY WARNING: Use the
                                  SERVY_FAILURE_PROGRAM_PARAMETERS environment
                                  variable instead to avoid exposing sensitive
                                  parameters in OS process listings.

  --envVars                       Environment variables for the process. Enter
                                  variables in the format varName=varValue separated
                                  by semicolons (;). Use \= to escape '=', \" to
                                  escape '"', \; to escape ';', \\ to escape '\', and
                                  %% to escape '%' (collapses to a single '%').
                                  Supports environment variable expansion, example:
                                  VAR1=%ProgramData%\MyApp; VAR2=%VAR1%\bin. SECURITY
                                  WARNING: Use the SERVY_ENVIRONMENT_VARIABLES
                                  environment variable instead to avoid exposing
                                  sensitive parameters in OS process listings.

  --allowOverriddenRuntimeVars    Allow overriding of protected runtime variables
                                  (e.g., JAVA_HOME, JAVA_OPTS, CATALINA_OPTS) by the
                                  service's environment variables.

  --deps                          Specify one or more Windows service names (not
                                  display names) that this service depends on
                                  separated with semicolons (;). Each service name
                                  must contain only letters, digits, hyphens,
                                  underscores, periods, spaces, and dollar signs ($),
                                  optionally preceded by '+' to reference a load-order
                                  group, and must not exceed 256 characters. Windows
                                  starts stopped dependencies automatically when this
                                  service starts; if a dependency is disabled or fails
                                  to start, this service will not start.

  --user                          The service account username (e.g., .\username,
                                  DOMAIN\username, DOMAIN\gMSA$, or a built-in
                                  identity such as NT AUTHORITY\LocalService, NT
                                  AUTHORITY\NetworkService, NT SERVICE\MyService or
                                  IIS APPPOOL\MyPool). Leave the --password option or
                                  SERVY_PASSWORD environment variable empty for
                                  built-in, virtual and gMSA accounts. If this option
                                  is not set, the service runs under Local System.

  --password                      The service account password. SECURITY WARNING: Use
                                  the SERVY_PASSWORD environment variable instead to
                                  avoid exposing credentials in OS process listings.

  --preLaunchPath                 The pre-launch executable path. Configure an
                                  optional script or executable to run before the main
                                  service starts. This is useful for preparing
                                  configurations, fetching secrets, or other setup
                                  tasks. If the pre-launch script fails, the service
                                  will not start unless you enable
                                  --preLaunchIgnoreFailure. Supports environment
                                  variable expansion, example:
                                  %JAVA_HOME%\bin\java.exe

  --preLaunchStartupDir           Specifies the directory in which the pre-launch
                                  executable will start. If not set, defaults to the
                                  service working directory. Supports environment
                                  variable expansion, example: %PROGRAMDATA%\MyApp

  --preLaunchParams               Additional parameters for the pre-launch executable.
                                  SECURITY WARNING: Use the
                                  SERVY_PRE_LAUNCH_PARAMETERS environment variable
                                  instead to avoid exposing sensitive parameters in OS
                                  process listings.

  --preLaunchEnv                  Environment variables for the pre-launch executable.
                                  Enter variables in the format varName=varValue
                                  separated by semicolons (;). Use \= to escape '=',
                                  \" to escape '"', \; to escape ';', \\ to escape
                                  '\', and %% to escape '%' (collapses to a single
                                  '%'). Supports environment variable expansion,
                                  example: VAR1=%ProgramData%\MyApp; VAR2=%VAR1%\bin.
                                  SECURITY WARNING: Use the
                                  SERVY_PRE_LAUNCH_ENVIRONMENT_VARIABLES environment
                                  variable instead to avoid exposing sensitive
                                  parameters in OS process listings.

  --preLaunchStdout               Path to stdout log file of the pre-launch
                                  executable.

  --preLaunchStderr               Path to stderr log file of the pre-launch
                                  executable.

  --preLaunchTimeout              Timeout for the pre-launch executable. Must be
                                  between 0 and 86400 seconds. Set the timeout to 0 to
                                  run the pre-launch hook in fire-and-forget mode.
                                  When set to 0, the hook is started and the service
                                  is launched immediately without waiting for
                                  completion. Use this only for tasks that do not
                                  affect the service's ability to start or run
                                  correctly. Stdout/Stderr redirection and retries are
                                  not available in fire-and-forget mode.

  --preLaunchRetryAttempts        Number of retry attempts for the pre-launch
                                  executable if it fails. Must be between 0 and
                                  100000.

  --preLaunchIgnoreFailure        Ignore failure and start service even if pre-launch
                                  executable fails.

  --postLaunchPath                The post-launch executable path. Configure an
                                  optional script or executable to run after the
                                  process starts successfully. Supports environment
                                  variable expansion, example:
                                  %JAVA_HOME%\bin\java.exe

  --postLaunchStartupDir          Specifies the directory in which the post-launch
                                  executable will start. If not set, defaults to the
                                  service working directory. Supports environment
                                  variable expansion, example: %PROGRAMDATA%\MyApp

  --postLaunchParams              Additional parameters for the post-launch
                                  executable. SECURITY WARNING: Use the
                                  SERVY_POST_LAUNCH_PARAMETERS environment variable
                                  instead to avoid exposing sensitive parameters in OS
                                  process listings.

  --preStopPath                   The pre-stop executable path. Configure an optional
                                  script or executable to run before the main service
                                  stops. This can be used for graceful shutdown tasks
                                  such as notifying external systems or draining
                                  resources. The pre-stop process runs synchronously
                                  and extends the service stop timeout while it is
                                  running. Set the timeout to 0 to run the pre-stop
                                  process in fire-and-forget mode. Supports
                                  environment variable expansion, example:
                                  %JAVA_HOME%\bin\java.exe

  --preStopStartupDir             Specifies the directory in which the pre-stop
                                  executable will start. If not set, defaults to the
                                  service working directory. Supports environment
                                  variable expansion, example: %PROGRAMDATA%\MyApp

  --preStopParams                 Additional parameters for the pre-stop executable.
                                  SECURITY WARNING: Use the SERVY_PRE_STOP_PARAMETERS
                                  environment variable instead to avoid exposing
                                  sensitive parameters in OS process listings.

  --preStopTimeout                Timeout for the pre-stop executable. Set the timeout
                                  to 0 to run the pre-stop process in fire-and-forget
                                  mode. Must be between 0 and 86400 seconds.

  --preStopLogAsError             Log pre-stop failure as error.

  --postStopPath                  The post-stop executable path. Configure an optional
                                  script or executable to run after the wrapped
                                  process and all of its child processes have exited.
                                  The post-stop process is started in fire-and-forget
                                  mode and does not block service shutdown. Supports
                                  environment variable expansion, example:
                                  %JAVA_HOME%\bin\java.exe

  --postStopStartupDir            Specifies the directory in which the post-stop
                                  executable will start. If not set, defaults to the
                                  service working directory. Supports environment
                                  variable expansion, example: %PROGRAMDATA%\MyApp

  --postStopParams                Additional parameters for the post-stop executable.
                                  SECURITY WARNING: Use the SERVY_POST_STOP_PARAMETERS
                                  environment variable instead to avoid exposing
                                  sensitive parameters in OS process listings.

  -q, --quiet                     Suppress spinner and run in non-interactive mode.

  --help                          Display this help screen.

  --version                       Display version information.
```

> [!NOTE]
> If the value of `--params` in `install` command includes arguments that start with `--`, use an equals sign (=) to prevent parsing issues. Example: `--params="--mode=production --port=7008"` Without the equals sign, the CLI might interpret `--mode` or `--port` as its own options instead of part of the service parameters.

> [!IMPORTANT]
> **Security Best Practice:** Avoid using sensitive flags (e.g., `--password`, `--params`, `--envVars`, `--preLaunchEnv`) in production or scripts. Passing these values as command-line arguments makes them visible to any user or process with access to the Windows Process List or shell history files. Instead, set the corresponding environment variables (e.g., `SERVY_PASSWORD`, `SERVY_PROCESS_PARAMETERS`, `SERVY_ENVIRONMENT_VARIABLES`) before running the install command. See [Security](./Security#6-sensitive-command-line-arguments--service-account-credentials) page for more information.

Below is the **recommended** way to install a service using the secure environment variable fallback pattern:

```powershell
# 1. Set sensitive values in the current process environment
$env:SERVY_PASSWORD              = "your_secret_password"
$env:SERVY_PROCESS_PARAMETERS    = "C:\Apps\App\index.js"
$env:SERVY_ENVIRONMENT_VARIABLES = "ENV_VAR1=VAL1; ENV_VAR2=VAL2;"

# 2. Run the install command without sensitive CLI flags
servy-cli install `
  --name="My NodeJS Service" `
  --description="My NodeJS Server" `
  --path="C:\Program Files\nodejs\node.exe" `
  --startupDir="C:\Apps\App" `
  --startupType="Automatic" `
  --priority="Normal" `
  --stdout="C:\Apps\App\stdout.log" `
  --stderr="C:\Apps\App\stderr.log" `
  --enableSizeRotation `
  --rotationSize=10 `
  --enableHealth `
  --heartbeatInterval=10 `
  --maxFailedChecks=3 `
  --recoveryAction="RestartService" `
  --maxRestartAttempts=5 `
  --deps="MongoDB; MySQL80" `
  --user=".\serviceuser"

# 3. Clear sensitive variables from memory immediately after use
Remove-Item Env:SERVY_PASSWORD
Remove-Item Env:SERVY_PROCESS_PARAMETERS
Remove-Item Env:SERVY_ENVIRONMENT_VARIABLES
```

Below is an example usage of the `install` command:
```powershell
servy-cli install `
  --name="My NodeJS Service" `
  --description="My NodeJS Server" `
  --path="C:\Program Files\nodejs\node.exe" `
  --startupDir="C:\Apps\App" `
  --params="C:\Apps\App\index.js" `
  --startupType="Automatic" `
  --priority="Normal" `
  --stdout="C:\Apps\App\stdout.log" `
  --stderr="C:\Apps\App\stderr.log" `
  --enableSizeRotation `
  --rotationSize=10 `
  --enableHealth `
  --heartbeatInterval=10 `
  --maxFailedChecks=3 `
  --recoveryAction="RestartService" `
  --maxRestartAttempts=5 `
  --envVars="ENV_VAR1=VAL1; ENV_VAR2=VAL2;" `
  --deps="MongoDB; MySQL80"
```

Below is an example usage of the `install` command with a pre-launch script:
```powershell
servy-cli install `
  --name="MyLegacyService" `
  --description="Runs legacy app with dynamic config" `
  --path="C:\Apps\LegacyApp\LegacyApp.exe" `
  --startupDir="C:\Apps\LegacyApp" `
  --params="--mode=production" `
  --preLaunchPath="C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" `
  --preLaunchStartupDir="C:\Scripts" `
  --preLaunchParams="-File C:\Scripts\GenerateConfig.ps1 -VaultUrl https://vault.example.com -SecretName AppSecrets" `
  --preLaunchEnv="ENV=production;CONFIG_MODE=strict" `
  --preLaunchStdout="C:\Logs\prelaunch_stdout.log" `
  --preLaunchStderr="C:\Logs\prelaunch_stderr.log" `
  --preLaunchTimeout=60 `
  --preLaunchRetryAttempts=2 `
  --preLaunchIgnoreFailure `
  --enableHealth `
  --heartbeatInterval=30 `
  --maxFailedChecks=3 `
  --recoveryAction="RestartService" `
  --maxRestartAttempts=5 `
  --stdout="C:\Logs\service_stdout.log" `
  --stderr="C:\Logs\service_stderr.log" `
  --enableSizeRotation `
  --rotationSize=10
```

For more details on CPU affinity, see the [FAQ](./FAQ#how-and-why-should-i-use-cpu-affinity-with-servy).

## Show Command
The `show` command prints the service configuration held in Servy's database in a form meant to be read rather than parsed. It is the human-readable counterpart of [`export`](./Export-Import-Services), which writes the same records as XML or JSON.

`show` requires Administrator privileges: the records live under `%ProgramData%\Servy` and describe how privileged processes are launched.

> [!NOTE]
> **Encrypted fields are masked by default.** Servy encrypts ten columns at rest - the four parameter fields, both pre/post-stop parameter fields, both environment-variable fields, the heartbeat URL, and the password. `show` prints each of them as `********` unless you ask for the values, and without `--decrypt` it does not even decrypt them, so the plaintext is never produced. A masked row still tells you the field is set: an unset column is left out entirely.
>
> **`--decrypt` (`-d`) reveals nine of the ten.** The stored password is the exception and stays masked even with the flag, exactly as an exported XML or JSON file never contains it.
>
> `--decrypt` requires `--name`. The all-services list renders none of the encrypted columns, so there is nothing there to reveal.

```text
PS> servy-cli show --help
Servy.CLI <version>+<commit>
Copyright © 2026 Akram El Assas. All rights reserved.

  -n, --name      Name of the service to show. When omitted, all services are
                  listed.

  -s, --search    Filter the service list by a keyword matched against the
                  service name or description. Cannot be combined with --name.

  -d, --decrypt   Show the encrypted fields (parameters, environment variables
                  and the heartbeat URL) in clear text instead of masked.
                  Requires --name. The stored password stays masked.

  -q, --quiet     Suppress spinner and run in non-interactive mode.

  --help          Display this help screen.

  --version       Display version information.
```

### One service

Pass `--name` (or `-n`) to print every stored setting of a single service, grouped by category. The service name comes first, then its live status and process id, then the rest. A category whose section trigger or path is unconfigured is omitted entirely, so features or hooks you never configured cost no screen space. Categories with active feature triggers (such as `Logs`, `Recovery`, and the hook sections) render all of their rows, displaying `-` for unset fields. The categories built only from optional paths and values: `Logs` (when stdout/stderr are blank), `Recovery` (when health monitoring is disabled), `Failure Program`, `Pre-Launch`, `Post-Launch`, `Pre-Stop` and `Post-Stop`, are omitted when inactive. Every on/off setting reads `Yes` or `No`; `Status`, `Startup Type`, `Preserved Startup Type`, `Priority`, `Rotation Period` and `Recovery` are printed as invariant enum names that are never localized, so they stay safe to parse. `Status` uses the same tokens the [`status`](#additional-commands) command prints.

```text
PS> servy-cli show -n telegraf
Name                            : telegraf
Status                          : Running
Pid                             : 7312
Display Name                    : Telegraf Agent
Description                     : Metrics collection agent
Startup Type                    : AutomaticDelayedStart
Preserve Service State          : No
Preserved Startup Type          : Automatic
Priority                        : Normal
Executable                      : C:\Program Files\telegraf\telegraf.exe
Startup Dir                     : C:\Program Files\telegraf
Parameters                      : ********

Account
  Local System                  : No
  User Account                  : .\telegraf-svc
  Password                      : ********

Logs
  Stdout                        : C:\Program Files\telegraf\log\out.log
  Stderr                        : C:\Program Files\telegraf\log\err.log
  Active Stdout                 : -
  Active Stderr                 : -
  Size Rotation                 : Yes
  Rotation Size                 : 10 MB
  Date Rotation                 : Yes
  Rotation Period               : Daily
  Max Files                     : 7
  Local Time                    : No

Timeouts
  Start                         : 10s
  Stop                          : 5s

Environment
  Environment Variables         : ********
  Allow Overridden Runtime Vars : Yes

Other
  Console UI                    : No
  Debug Logs                    : No
```

Pass `--decrypt` (or `-d`) to read the masked fields. Only run it when you actually need the values, and treat the output the way you would treat an export file:

```text
PS> servy-cli show -n telegraf --decrypt
Name                            : telegraf
Status                          : Running
Pid                             : 7312
Display Name                    : Telegraf Agent
Description                     : Metrics collection agent
Startup Type                    : AutomaticDelayedStart
Preserve Service State          : No
Preserved Startup Type          : Automatic
Priority                        : Normal
Executable                      : C:\Program Files\telegraf\telegraf.exe
Startup Dir                     : C:\Program Files\telegraf
Parameters                      : --config telegraf.conf --config-directory telegraf.d

Account
  Local System                  : No
  User Account                  : .\telegraf-svc
  Password                      : ********

Logs
  Stdout                        : C:\Program Files\telegraf\log\out.log
  Stderr                        : C:\Program Files\telegraf\log\err.log
  Active Stdout                 : -
  Active Stderr                 : -
  Size Rotation                 : Yes
  Rotation Size                 : 10 MB
  Date Rotation                 : Yes
  Rotation Period               : Daily
  Max Files                     : 7
  Local Time                    : No

Timeouts
  Start                         : 10s
  Stop                          : 5s

Environment
  Environment Variables         : API_TOKEN=9f3c1a; API_HOST=example.internal
  Allow Overridden Runtime Vars : Yes

Other
  Console UI                    : No
  Debug Logs                    : No
```

The categories are `Account`, `Logs`, `Timeouts`, `Recovery`, `Failure Program`, `Environment`, `Pre-Launch`, `Post-Launch`, `Pre-Stop`, `Post-Stop` and `Other`.

When the named service is not in the database the command fails with `The specified service was not found.` and a non-zero exit code.

### All services
With no `--name`, `show` lists every service in the database, one line each:

```text
PS> servy-cli show
NAME          DISPLAY NAME      DESCRIPTION               STARTUP TYPE           STATUS   PID
------------  ----------------  ------------------------  ---------------------  -------  ----
backup-agent  Backup Agent      Nightly backup job        Manual                 Stopped  -
nginx         Nginx Web Server  Reverse proxy             Automatic              Running  4188
telegraf      Telegraf Agent    Metrics collection agent  AutomaticDelayedStart  Running  7312

3 service(s).
```

Use `--search` (or `-s`) to narrow the list by a keyword matched against the service name or description - the same search the [Servy Manager](./Servy-Manager) list uses:

```text
PS> servy-cli show --search backup
NAME          DISPLAY NAME  DESCRIPTION         STARTUP TYPE  STATUS   PID
------------  ------------  ------------------  ------------  -------  ---
backup-agent  Backup Agent  Nightly backup job  Manual        Stopped  -

1 service(s).
```

`--search` narrows the list, so it cannot be combined with `--name`. When nothing matches, the command prints `No services found.` and succeeds.

> [!NOTE]
> A dash (`-`) in any field means the value is not set. The `STATUS` column reports `NotInstalled` for a service that is in Servy's database but no longer registered with the Windows Service Control Manager, and `Unknown` for one that is registered but whose status cannot be read. Status and startup-type values are invariant enum names that are never localized, so they stay safe to parse in scripts; the status values are the same tokens the [`status`](#additional-commands) command prints.

## Additional Commands
* `uninstall`: Uninstall an existing service by name. A Windows service that is not in Servy's database is removed only if it runs a Servy service executable; any other service is refused and left untouched.
* `start`: Start a Windows service by name.
* `stop`: Stop a Windows service by name.
* `restart`: Restart a Windows service by name.
* `status`: Get a Windows service status by name.
* `export`: Export a Servy Windows service configuration to a configuration file.
* `import`: Import a Windows service configuration into Servy's database and optionally install it. Pass `--skipPathValidation` to import a configuration whose executables or startup directories do not exist on this machine yet; see [Export/Import Services](./Export-Import-Services#cli-1).
* `show`: Show a Servy Windows service configuration in a human-readable form, or list all services when no name is given. Encrypted fields are masked unless `--decrypt` is passed.
* `--version`: Show CLI version (it's a global flag).

For a service installed with `--preserveServiceState`, `start` and `restart` set the startup type given by `--preservedStartupType` before the service starts and set it back to `Manual` if the start fails (a start that times out while the service is still starting keeps the automatic type), and `stop` sets `Manual` once the service has stopped (a stop that fails or times out leaves it unchanged). `restart` never sets `Manual` in its stop phase. `start` and `restart` also start such a service when it was set to `Disabled` outside Servy, which they refuse for any other service. Starts and stops through `services.msc` or `sc.exe`, and crashes, leave the startup type unchanged, and the option does not change dependent services. See [Preserve Service State Across System Reboots](./Servy-Desktop-App#preserve-service-state-across-system-reboots).

## Non-ASCII Characters in the Console

Since v11.2, when its standard output or standard error is redirected (to a file, a pipe or the [PowerShell Module](./Servy-PowerShell-Module)), `servy-cli` writes that stream as UTF-8 without a BOM, so non-ASCII text such as Chinese, Japanese or Korean service names and descriptions arrives intact.

When `servy-cli` writes directly to an interactive PowerShell or Command Prompt window, Windows uses the console's active output code page, typically an OEM code page such as 437 or 850 on Western locales, and characters outside that code page are displayed as `?`. `servy-cli` does not change `Console.OutputEncoding` itself, because changing the code page from a child process changes it for the whole parent terminal session and can crash legacy consoles.

**Windows 10 and Windows 11:** switch the session's console output to UTF-8 before running `servy-cli`:

* PowerShell (can also be added to `$PROFILE`):
  ```powershell
  [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
  ```
* Command Prompt (`cmd.exe`):
  ```bat
  chcp 65001
  ```

> [!WARNING]
> **Windows 7:** do not set `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8` or run `chcp 65001` in a Windows 7 `conhost.exe` console window. Legacy `conhost.exe` and .NET Framework 2.0/3.5 (`powershell.exe` 2.0) have known bugs under code page `65001` that can crash the console window when writing multi-byte CJK characters.

Safe alternatives on Windows 7:

* Run PowerShell commands in **Windows PowerShell ISE**, which uses a WPF output pane rather than `conhost.exe` and renders Unicode characters without changing `[Console]::OutputEncoding`.
* Redirect the output to a file, which is written as UTF-8 without a BOM, and open the file in a UTF-8 editor:
  ```text
  servy-cli show -n "My Service" > status.txt
  ```
* Read service properties into PowerShell variables with the [PowerShell Module](./Servy-PowerShell-Module), which keeps the text as UTF-8 in memory, or manage services through [Servy Manager](./Servy-Manager) or the [Servy Desktop App](./Servy-Desktop-App).

## Tips
* Always run the CLI with Administrator privileges when executing commands that modify Windows services.
* Use the `--help` flag with any command to display detailed usage information and available options.
* When automating with scripts or CI/CD pipelines, rely on the CLI's exit codes: `0` indicates success, any other value indicates failure.
* Ensure that log file paths are writable by the user account under which the service runs to avoid permission issues.

## See Also
* [PowerShell Module](./Servy-PowerShell-Module)
* [Servy Automation & CI/CD](./Servy-Automation-&-CI-CD)
* [Examples & Recipes](./Examples-&-Recipes)
* [Export/Import Services](./Export-Import-Services)

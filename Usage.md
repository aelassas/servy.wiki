## Table of Contents

1. [Running an Executable as a Service](#running-an-executable-as-a-service)
1. [Pre-Launch/Post-Launch Script Execution](#pre-launchpost-launch-script-execution)
1. [Pre-Stop/Post-Stop Script Execution](#pre-stoppost-stop-script-execution)
1. [Export/Import Services](#exportimport-services)
1. [Managing Services](#managing-services)

## Running an Executable as a Service

**Important:** If the service runs under an account other than Local System, `NT AUTHORITY\NetworkService`, or `NT AUTHORITY\LocalService`, make sure to grant write access to `%ProgramData%\Servy` for the account running the service. 

**Important:** If you installed Servy using Scoop and want to run a service under `NT AUTHORITY\NetworkService` or `NT AUTHORITY\LocalService`, you must grant write access to `%ProgramData%\Servy` for that account. This is necessary because Scoop only unpacks Servy and does not execute the installer, which sets the required permissions automatically for `NT AUTHORITY\NetworkService` and `NT AUTHORITY\LocalService`.

**Note:** All process paths and startup/working directories support system-level environment variable expansion. Variables must be visible to the service account (e.g. `%JAVA_HOME%\bin\java.exe`).

1. Open **Servy**.  
2. Fill in the service details:  
   - **Service Name** – required  
   - **Service Display Name** – optional (The human-readable name shown in the Windows Services console (services.msc). If left empty, the service name will be used instead.)
   - **Description** – optional  
   - **Startup Type** – optional  
   - **Process Path** – required (path to executable)  
   - **Startup Directory** – optional (defaults to executable's directory)  
   - **Process Parameters** – optional  
   - **Process Priority** – optional  
   - **Start Timeout** – optional  (The timeout in seconds to wait for the process to start successfully before considering the startup as failed. Default is 10 seconds. Must be a number greater than or equal to 1.)
   - **Stop Timeout** – optional  (The timeout in seconds to wait for the process to exit. Default is 5 seconds. Must be a number greater than or equal to 1.)
   - **Stdout/Stderr File Paths** – optional logging with size rotation  
   - **Enable size-based Rotation** - optional (flag)
   - **Rotation Size** - optional log rotation size in Megabytes. Must be greater than 1 (1 MB).
   - **Enable date-based Rotation** - optional (flag)
   - **Date Rotation Interval** - optional (Daily, Weekly, Monthly)
   - **Max Rotations** - optional. Maximum rotated log files to retain. Set to `0` for unlimited.
   - **Enable Debug logs** - optional (When enabled, environment variables and process parameters are recorded in the Windows Event Log. Not recommended for production environments, as these logs may contain sensitive information.)
   - **Heartbeat Interval** – optional (default: 30s)  
   - **Max Failed Checks** – optional (default: 3)  
   - **Recovery Action** – optional (Restart Service, Restart Process, Restart Computer, None)  
   - **Max Restart Attempts** – optional (default: 3)
   - **Failure Program Path** – optional failure program to run when process fails to start
   - **Failure Startup Directory** – optional failure program startup directory
   - **Failure Program Parameters** – optional failure program parameters
   - **Environment Variables** – optional (environment variables for the process. Enter variables in the format `varName=varValue`, one per line or separated by semicolons `;`. Use `\=` to escape `=`, `\"` to escape `"`, `\;` to escape `;` and `\\` to escape `\`. Supports environment variable expansion, example: `VAR1=%ProgramData%\MyApp; VAR2=%VAR1%\bin`)  
   - **Service Dependencies** - optional (one or more Windows service names (not display names) that this service depends on. Enter each service name on a new line or separate them with semicolons `;`)  
   - **User Account** - optional (the account under which the service will run, e.g. `.\username`, `DOMAIN\username`, or `DOMAIN\gMSA$`)  
   - **Password** - optional (password for the specified account)  
3. Click **Install** to register the service.  
4. Start/Stop/Restart the service from Servy, `services.msc`, or any service manager.


## Pre-Launch/Post-Launch Script Execution

Servy supports running an optional script or executable before the main service starts. This can be used for tasks like:

- Preparing or generating configuration files  
- Fetching secrets or credentials dynamically  
- Running any setup or initialization required before the main process  

Additionally, Servy supports running an optional script or executable after the process starts successfully. This can be used for tasks such as:

- Initializing dependent services or processes
- Running database migrations or setup scripts
- Sending notifications or logging startup events
- Performing environment-specific configuration

For detailed configuration and examples, see [Pre-Launch & Post-Launch Actions](https://github.com/aelassas/servy/wiki/Pre‐Launch-&-Post‐Launch-Actions).

## Pre-Stop/Post-Stop Script Execution

Servy supports running an optional script or executable before the main service stops. This can be used for tasks such as:

* Gracefully shutting down external dependencies
* Flushing logs or metrics
* Notifying external systems before shutdown

Servy also supports running an optional script or executable after the service process has stopped. This can be used for tasks such as:

* Cleanup operations
* Notifications or alerts
* Post-shutdown automation

For detailed configuration and examples, see [Pre‐Stop & Post‐Stop Actions](https://github.com/aelassas/servy/wiki/Pre‐Stop-&-Post‐Stop-Actions).

## Export/Import Services

Servy allows you to export and import service configurations through both its GUI and CLI.

For detailed instructions, see the full documentation: [Export/Import Services](./Export-Import-Services)

## Managing Services

- **Start/Stop/Restart** the service from the UI or Windows Services tool.  
- **Install/Update/Uninstall** the service from the UI.  
- Real-time monitoring of service status and logs.

For detailed instructions, see the full documentation: [Servy Manager](./Servy-Manager)
## Table of Contents

1. [Overview](#overview)
1. [Why Servy Requires Automated Initialization](#why-servy-requires-automated-initialization)
1. [WiX Toolset (MSI) Integration](#wix-toolset-msi-integration)
1. [Inno Setup Integration](#inno-setup-integration)
1. [Advanced Installer & InstallShield](#advanced-installer--installshield)
1. [Verification & Troubleshooting](#verification--troubleshooting)

## Overview

When packaging software into enterprise installers (such as WiX, Inno Setup, Advanced Installer, or InstallShield), background services are typically installed by writing registry keys or using built-in service tables. 

Legacy wrappers like NSSM are not secure for production environments because NSSM stores service configurations and credentials in plaintext directly in the Windows Registry, where anyone can inspect them. In contrast, Servy protects all service data using DPAPI, HKDF and AES-256 HMAC authenticated encryption, and services execute within a secure, isolated environment.

Servy functions as an enterprise service host rather than a standalone runner script. To maintain production stability, security, and real-time monitoring, services must be installed via the command-line tool (`servy-cli.exe`) during the installation phase and removed during the uninstallation phase.

The `servy-cli.exe` utility provides full access to all available features in Servy, including advanced process execution settings, environment variable management, logging, automated health recovery, pre/post lifecycle hooks, and IPC proxy boundaries.

To include `servy-cli.exe` in your installer package:
- Extract `servy-cli.exe` directly from the modern build portable package (`servy-x.x-x64-portable.7z` or `servy-x.x-arm64-portable.7z`).
- **`servy-cli.exe` is completely self-contained** and does not require any external runtime dependencies or pre-installed frameworks (.NET runtime is embedded), making it ideal for clean, standalone installer distributions.

## Why Servy Requires Automated Initialization

Standard legacy wrappers (like `srvany` or NSSM) rely solely on static registry keys. Servy requires explicit initialization through `servy-cli install`, immediate startup via `servy-cli start`, clean shutdown via `servy-cli stop`, and proper cleanup via `servy-cli uninstall` because it automatically configures:

- **Central Host Windows Service (`Servy`):** Provisions and links the central background management host.
- **Encrypted Vault & SQLite Database:** Sets up local data stores for status tracking, service configuration, and logging metadata.
- **DPAPI & AES-256 Key Material:** Generates isolated, per-service machine/user encryption keys for secret management.
- **Directory & Pipe ACL Hardening:** Applies strict Windows Access Control Lists (ACLs) to the binaries, log paths, and Named Pipe IPC endpoints to prevent unauthorized access or squatting.

Attempting to register or remove `Servy.Service.exe` directly via raw registry writes or static `ServiceInstall` tables bypasses these steps, causing service launch or uninstallation failures.

## WiX Toolset (MSI) Integration

To bundle Servy into a WiX installer without opening command prompt windows for the user, use deferred, elevated **Quiet Execution Custom Actions** (`CAQuietExec` or `WixQuietExec`).

Place `servy-cli.exe` alongside your application binaries, then configure your `.wxs` source file as follows:

```xml
<Wix xmlns="[http://schemas.microsoft.com/wix/2006/wi](http://schemas.microsoft.com/wix/2006/wi)" xmlns:util="[http://schemas.microsoft.com/wix/UtilExtension](http://schemas.microsoft.com/wix/UtilExtension)">

  <Fragment>
    <DirectoryRef Id="INSTALLFOLDER">
      <!-- 1. Define command lines for silent installation, starting, stopping, and uninstallation -->
      
      <!-- Command line to install the service -->
      <SetProperty Before="InstallServyService" Id="InstallServyService" Value="&quot;[INSTALLFOLDER]servy-cli.exe&quot; install --name=&quot;MyService&quot; --path=&quot;[INSTALLFOLDER]myapp.exe&quot; --startupDir=&quot;[INSTALLFOLDER]&quot; --startupType=&quot;Automatic&quot; --params=&quot;--port 8080 --env production&quot;"/>

      <!-- Command line to start the service immediately after registration -->
      <SetProperty Before="StartServyService" Id="StartServyService" Value="&quot;[INSTALLFOLDER]servy-cli.exe&quot; start --name=&quot;MyService&quot;"/>

      <!-- Command line to stop the service prior to unregistration to release file locks -->
      <SetProperty Before="StopServyService" Id="StopServyService" Value="&quot;[INSTALLFOLDER]servy-cli.exe&quot; stop --name=&quot;MyService&quot;"/>

      <!-- Command line to silently unregister and clean up the service on uninstall -->
      <SetProperty Before="UninstallServyService" Id="UninstallServyService" Value="&quot;[INSTALLFOLDER]servy-cli.exe&quot; uninstall --name=&quot;MyService&quot;"/>
    </DirectoryRef>

    <!-- 2. Declare elevated Quiet Execution Custom Actions -->

    <!-- Executed during installation to register the service -->
    <CustomAction BinaryKey="WixCA" DllEntry="CAQuietExec" Execute="deferred" Id="InstallServyService" Impersonate="no" Return="check"/>
    
    <!-- Executed during installation to start the service immediately after registration -->
    <CustomAction BinaryKey="WixCA" DllEntry="CAQuietExec" Execute="deferred" Id="StartServyService" Impersonate="no" Return="ignore"/>
    
    <!-- Executed during uninstallation to stop the service before unregistration -->
    <CustomAction BinaryKey="WixCA" DllEntry="CAQuietExec" Execute="deferred" Id="StopServyService" Impersonate="no" Return="ignore"/>

    <!-- Executed during uninstallation to cleanly unregister the service -->
    <CustomAction BinaryKey="WixCA" DllEntry="CAQuietExec" Execute="deferred" Id="UninstallServyService" Impersonate="no" Return="ignore"/>

    <!-- 3. Sequence execution during install and uninstall -->
    <InstallExecuteSequence>
      <!-- Execute installation and start passes after files are copied to disk -->
      <Custom Action="InstallServyService" After="InstallFiles">NOT Installed AND NOT PATCH</Custom>
      <Custom Action="StartServyService" After="InstallServyService">NOT Installed AND NOT PATCH</Custom>

      <!-- Execute stop and uninstall passes during uninstallation -->
      <Custom Action="StopServyService" Before="UninstallServyService">REMOVE="ALL"</Custom>
      <Custom Action="UninstallServyService" Before="RemoveFiles">REMOVE="ALL"</Custom>
    </InstallExecuteSequence>
  </Fragment>
</Wix>
```

> [!NOTE]
> Setting `Impersonate="no"` ensures the installer executes `servy-cli` with full `LocalSystem` administrative privileges needed to construct DPAPI vaults and start, stop, or unregister Windows services.

## Inno Setup Integration

Inno Setup supports executing administrative commands directly using the `[Run]` and `[UninstallRun]` directives.

Add the following sections to your `.iss` script:

```iss
[Files]
; Include servy-cli binaries in the installation package
Source: "bin\servy-cli.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "bin\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs

[Run]
; Silently register and initialize the service during installation
Filename: "{app}\servy-cli.exe"; \
  Parameters: "install --name=""MyService"" --path=""{app}\myapp.exe"" --startupDir=""{app}"" --startupType=""Automatic"" --params=""--port 8080"""; \
  Flags: runhidden waituntilterminated; \
  StatusMsg: "Registering background service..."

; Silently start the service immediately after registration
Filename: "{app}\servy-cli.exe"; \
  Parameters: "start --name=""MyService"""; \
  Flags: runhidden waituntilterminated; \
  StatusMsg: "Starting background service..."

[UninstallRun]
; Stop the active service process first to release file locks
Filename: "{app}\servy-cli.exe"; \
  Parameters: "stop --name=""MyService"""; \
  Flags: runhidden waituntilterminated; \
  RunOnceId: "StopMyService"

; Silently unregister and clean up the service during uninstallation
Filename: "{app}\servy-cli.exe"; \
  Parameters: "uninstall --name=""MyService"""; \
  Flags: runhidden waituntilterminated; \
  RunOnceId: "UninstallMyService"
```

Using `Flags: runhidden waituntilterminated` ensures that installation and uninstallation wait for complete vault generation and service management tasks without showing console windows to the user.

## Advanced Installer & InstallShield

### Advanced Installer

1. Go to the **Custom Actions** page.
2. Add a new **Launch File** action under `InstallExecuteSequence` -> `Add Resources`.
3. Set **File Path** to `[#servy-cli.exe]`.
4. Set **Command Line** (Installation):
```text
install --name="MyService" --path="[APPDIR]myapp.exe" --startupDir="[APPDIR]" --startupType="Automatic" --params="--port 8080"
```
5. Set **Execution Options** to **Deferred with no impersonation** (to ensure administrative elevation) and check **Hide console window**.
6. Add a second **Launch File** action right after installation to start the service:
   ```text
   # Command line to start the service immediately after install
   start --name="MyService"
   ```
7. Under the `Uninstall` sequence, configure two actions in sequence:
   ```text
   # 1. Stop the active service process
   stop --name="MyService"
   # 2. Silently unregister the service on uninstall
   uninstall --name="MyService"
   ```

### InstallShield

1. Navigate to **Behavior and Logic** -> **Custom Actions and Sequences**.
2. Right-click **Custom Actions** and select **New Executable** -> **Stored in Binary Table** (or Installed with Product).
3. Set **Target** to `[INSTALLDIR]servy-cli.exe`.
4. Set **Command Line Arguments** (Installation):
   ```text
   install --name="MyService" --path="[INSTALLDIR]myapp.exe" --startupDir="[INSTALLDIR]" --startupType="Automatic" --params="--port 8080"
   ```
5. Add a second custom action to start the service:
   ```text
   # Command line to start the service immediately after install
   start --name="MyService"
   ```
6. Set **Command Line Arguments** (Uninstallation sequence):
   ```text
   # Action 1: Stop the service process
   stop --name="MyService"
   # Action 2: Silently unregister the service on uninstall
   uninstall --name="MyService"
   ```
7. Set **In-Script Execution** to **Deferred Execution in System Context**.

## Verification & Troubleshooting

After running your custom installer, verify that setup, startup, and removal succeed cleanly:

1. **Verify SCM Registration & Running State:** Run `sc query MyService` or check `services.msc` to confirm the service is registered and currently in the `RUNNING` state after installation.
2. **Verify Uninstallation:** Uninstall the application via Add/Remove Programs and run `sc query MyService` to ensure the service is completely removed without leaving orphaned entries.
3. **Verify Vault Initialization:** Confirm that the `Servy` Windows service is running and that the local vault files are created in `%ProgramData%\Servy` with appropriate administrative ACLs.
4. **Check for Locked Files (`DELETE_PENDING`):** Ensure `servy-cli stop` is executed prior to `servy-cli uninstall` so the service stops cleanly and binaries in the application folder can be removed without requiring a system reboot.
5. **Review Installer Logs:** If the service fails to register, start, or unregister during MSI installation, run the installer with logging enabled:
   ```cmd
   msiexec /i MySetup.msi /l*v install.log
   ```
   Search `install.log` for `CAQuietExec` or `servy-cli` output to inspect the underlying exit code.

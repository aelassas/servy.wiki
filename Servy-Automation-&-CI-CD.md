## Table of Contents
1. [Introduction](#introduction)
1. [Installation Options](#installation-options)
   1. [Manual Download & Silent Install](#manual-download--silent-install)
   1. [Package Manager Installation](#package-manager-installation)
1. [CLI Usage](#cli-usage)
1. [Jenkins Integration](#jenkins-integration)
1. [TeamCity Integration](#teamcity-integration)
1. [GitHub Actions Integration](#github-actions-integration)
1. [Azure DevOps Integration](#azure-devops-integration)
1. [Automation Best Practices](#automation-best-practices)
1. [References](#references)

## Introduction

Servy is designed for programmatic management, making it ideal for automated environments and CI/CD pipelines.

## Installation Options

### Manual Download & Silent Install
**.NET 10.0+ version (x64)**
```text
https://github.com/aelassas/servy/releases/download/v<version>/servy-<version>-x64-installer.exe
```
**.NET 10.0+ version (ARM64)**
```text
https://github.com/aelassas/servy/releases/download/v<version>/servy-<version>-arm64-installer.exe
```
**.NET Framework 4.8 version (x64)**
```text
https://github.com/aelassas/servy/releases/download/v<version>/servy-<version>-net48-x64-installer.exe
```

**Silent installation commands:**
```cmd
.\servy-<version>-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /CLOSEAPPLICATIONS /NOCANCEL
.\servy-<version>-arm64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /CLOSEAPPLICATIONS /NOCANCEL
.\servy-<version>-net48-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /CLOSEAPPLICATIONS /NOCANCEL
```

**Silent installation commands (CLI only):**
```cmd
.\servy-<version>-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /CLOSEAPPLICATIONS /NOCANCEL /SetupType=custom /Components=install_cli
.\servy-<version>-arm64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /CLOSEAPPLICATIONS /NOCANCEL /SetupType=custom /Components=install_cli
.\servy-<version>-net48-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /CLOSEAPPLICATIONS /NOCANCEL /SetupType=custom /Components=install_cli
```

For further details, check out the [Installation Guide](./Installation-Guide).

### Package Manager Installation
- **WinGet**:
  ```powershell
  winget install --id aelassas.Servy -e --accept-package-agreements --accept-source-agreements --silent
  ```
- **Chocolatey**:
  ```powershell
  choco install -y servy
  ```
- **Scoop**:
  ```powershell
  scoop bucket add extras
  scoop install servy
  ```

- **Patch My PC**:

  Servy is available in the official [Patch My PC catalog](https://patchmypc.com/supported-products/) for enterprise automated deployment and updates via Microsoft Intune and ConfigMgr (SCCM).

> [!NOTE]
> For unattended automated environments and CI/CD pipelines, WinGet commands must explicitly include `--accept-package-agreements --accept-source-agreements --silent` to prevent interactive prompt stalls, alongside `--id aelassas.Servy -e` to pin the package by exact identity rather than performing an ambiguous search.

Once installed, the CLI executable is available at:
```text
%ProgramFiles%\Servy\servy-cli.exe
```

And the PowerShell module is available at:
```text
%ProgramFiles%\Servy\Servy.psm1
```

After a default installation `servy-cli` is on the system **PATH** - see [Installation Guide](./Installation-Guide#add-servy-to-path) for the option that controls this and for the portable package.

## CLI Usage

Servy CLI can manage services programmatically. Typical commands:
```powershell
# Install or update a service
servy-cli install --name="MyApp" --path="C:\MyApp\MyApp.exe" --startupType="Automatic"

# Start a service
servy-cli start --name="MyApp"

# Get a service status
servy-cli status --name="MyApp"

# Stop a service
servy-cli stop --name="MyApp"

# Uninstall a service
servy-cli uninstall --name="MyApp"
```

**Notes:**
- All commands return exit codes suitable for CI/CD pipeline checks.
- See [Automation Best Practices](#automation-best-practices) for idempotency, restart rules, and security guidelines.
- Full CLI documentation is available in the [Servy CLI](./Servy-CLI) reference.
- Full PowerShell module documentation is available in the [Servy PowerShell Module](./Servy-PowerShell-Module) reference.

## Jenkins Integration

1. Install Servy CLI on your Jenkins Windows agent.
2. Add a build step (Execute Windows batch command or PowerShell):
```powershell
# Install or update service
servy-cli install --name="MyApp" --path="C:\MyApp\MyApp.exe" --startupType="Automatic"

# Start the service
servy-cli start --name="MyApp"
```

3. Use exit codes to fail the build if Servy commands fail.

## TeamCity Integration

1. Install Servy CLI on the TeamCity agent.
2. Add a Command Line build step:
```powershell
servy-cli install --name="MyApp" --path="C:\TeamCity\Builds\MyApp.exe" --startupType="Automatic"
servy-cli start --name="MyApp"
```
3. Monitor exit codes to verify success.

## GitHub Actions Integration

Example step for a Windows runner:
```yaml
name: Install MyApp with Servy

on:
  workflow_dispatch:

jobs:
  test-servy:
    runs-on: windows-latest

    steps:
      - name: Install Servy via WinGet
        run: |
          winget install --id aelassas.Servy -e --accept-package-agreements --accept-source-agreements --silent
        shell: powershell

      - name: Verify Servy CLI installed
        run: |
          & "C:\Program Files\Servy\servy-cli.exe" --version --quiet
        shell: powershell

      - name: Install MyApp as a Windows Service
        run: |
          & "C:\Program Files\Servy\servy-cli.exe" install `
            --name="MyApp" `
            --path="C:\MyApp\MyApp.exe" `
            --startupType="Automatic" `
            --startupDir="C:\MyApp"
        shell: powershell

      - name: Start MyApp service
        run: |
          & "C:\Program Files\Servy\servy-cli.exe" start --name="MyApp"
        shell: powershell

      - name: Verify service status
        run: |
          if ((Get-Service -Name MyApp).Status -ne 'Running') { exit 1 }
        shell: powershell
```

## Azure DevOps Integration

1. Add a Windows agent to your pipeline.
2. Add a PowerShell task:
```powershell
servy-cli install --name="MyApp" --path="$(Build.ArtifactStagingDirectory)\MyApp.exe" --startupType="Automatic"
servy-cli start --name="MyApp"
```

3. Use task result codes to fail pipeline on errors.

## Automation Best Practices

- **Idempotency:** Always use the `install` command in your scripts. It safely handles both fresh installs and updates to existing services.
- **Restart Required:** A service restart is necessary for configuration updates to take effect.
- **Security Best Practice:** Avoid using sensitive flags (e.g., `--password`, `--params`, `--envVars`, `--preLaunchEnv`) in production or scripts. Passing these values as command-line arguments makes them visible to any user or process with access to the Windows Process List or shell history files. Instead, set the corresponding environment variables (e.g., `SERVY_PASSWORD`, `SERVY_PROCESS_PARAMETERS`, `SERVY_ENVIRONMENT_VARIABLES`) before running the install command. See [Security](./Security#6-sensitive-command-line-arguments--service-account-credentials) page for more information.
- **Health Checks:** `servy-cli status` exits `0` whenever it can read the status, including `Stopped` and `NotInstalled`, so its exit code alone does not prove the service is running. Check the status token it prints last:
  ```powershell
  $status = servy-cli status --name="MyApp" --quiet | Select-Object -Last 1
  if ($status -notmatch '\bRunning$') { Write-Error "MyApp is not running: $status"; exit 1 }
  ```
  The token is invariant (`NotInstalled`, `Stopped`, `StartPending`, `StopPending`, `Running`, `ContinuePending`, `PausePending`, `Paused` or `Unknown`); only the surrounding message is localized.
- **Exit Codes:** Servy CLI returns standard exit codes (`0` for success, non-zero for failure). Ensure your CI/CD platform is configured to fail the build on non-zero returns. A non-zero exit from `status` means the query itself failed, not that the service is down.
- **Shutdown Handling:** For CI/CD environments that use ephemeral runners or auto-scaling groups, ensure your services are installed with **Servy v6.2+** to take advantage of `SERVICE_CONTROL_PRESHUTDOWN` for graceful teardowns.
- **Quote Parameters:** In PowerShell, double-quoted strings expand `$variable` and `$(...)` before the CLI receives them. Use single quotes (`'...'`) when you need the CLI to receive the literal `$`/`` ` ``/`"` characters - for example: `--params='Set-Item Env:Foo "$bar"'`. Use double quotes when you actually want PowerShell to substitute, e.g. `--path="$env:ProgramFiles\MyApp\app.exe"`.

## References

- [Servy Releases](https://github.com/aelassas/servy/releases)
- [Servy CLI](./Servy-CLI)
- [Servy PowerShell Module](./Servy-PowerShell-Module)

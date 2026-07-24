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
<!--
> [!Important]
> If you face any issues with the CLI in automated or non-interactive environments (e.g., CI/CD, Ansible, WinRM), use `--quiet` or `-q` options to suppress interactive output such as spinners or loading animations.
>
> Starting with Servy v6.4+, the CLI automatically detects when no console is attached. You no longer need to pass `--quiet` manually. The CLI automatically suppresses spinners and console animations in non-interactive sessions (like SYSTEM tasks).
-->

## Installation Options

### Manual Download & Silent Install
**.NET 10 version (x64)**  
```
https://github.com/aelassas/servy/releases/download/v<version>/servy-<version>-x64-installer.exe
```
**.NET 10 version (ARM64)**  
```
https://github.com/aelassas/servy/releases/download/v<version>/servy-<version>-arm64-installer.exe
```
**.NET Framework 4.8 version (x64)**  
```
https://github.com/aelassas/servy/releases/download/v<version>/servy-<version>-net48-x64-installer.exe
```

**Silent installation commands:**  
```
.\servy-<version>-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP-
.\servy-<version>-arm64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP-
.\servy-<version>-net48-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP-
```

**Silent installation commands (CLI only):**  
```
.\servy-<version>-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /SetupType=custom /Components=install_cli
.\servy-<version>-arm64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /SetupType=custom /Components=install_cli
.\servy-<version>-net48-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /SetupType=custom /Components=install_cli
```

For further details, check out the [Installation Guide](./Installation-Guide).

### Package Manager Installation
- **WinGet**:  
```
winget install servy
```
- **Chocolatey**:  
```
choco install -y servy
```
- **Scoop**:  
```
scoop bucket add extras
scoop install innounp
scoop update innounp
scoop install servy
```

Once installed, the CLI executable is available at:  
```
%ProgramFiles%\Servy\servy-cli.exe
```

And the PowerShell module is available at:
```
%ProgramFiles%\Servy\Servy.psm1
```

After installation, the Servy directory is automatically added to the system **PATH** environment variable. This allows you to run `servy-cli` directly from any elevated Command Prompt or PowerShell session.

## CLI Usage

Servy CLI can manage services programmatically. Typical commands:
```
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
- Updates are performed through the `install` command: running install on an existing service automatically updates it.  
- If you apply any update, a service restart is required to apply changes
- All commands return exit codes suitable for CI/CD pipeline checks.  
- Full CLI documentation is available [here](https://github.com/aelassas/servy/wiki/Servy-CLI). 
- Full PowerShell module documentation is available [here](https://github.com/aelassas/servy/wiki/Servy-PowerShell-Module). 

## Jenkins Integration

1. Install Servy CLI on your Jenkins Windows agent.  
2. Add a build step (Execute Windows batch command or PowerShell):
```
# Install or update service
servy-cli install --quiet --name="MyApp" --path="C:\MyApp\MyApp.exe" --startupType="Automatic"

# Start the service
servy-cli start --quiet --name="MyApp"
```

3. Use exit codes to fail the build if Servy commands fail.  

## TeamCity Integration

1. Install Servy CLI on the TeamCity agent.  
2. Add a Command Line build step:
```
servy-cli install --quiet --name="MyApp" --path="C:\TeamCity\Builds\MyApp.exe" --startupType="Automatic"  
servy-cli start --quiet --name="MyApp"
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
            --quiet `
            --name="MyApp" `
            --path="C:\MyApp\MyApp.exe" `
            --startupType="Automatic" `
            --startupDir="C:\MyApp\"
        shell: powershell

      - name: Start MyApp service
        run: |
          & "C:\Program Files\Servy\servy-cli.exe" start --quiet --name "MyApp"
        shell: powershell

      - name: Verify service status
        run: |
          Get-Service -Name MyApp
        shell: powershell
```



## Azure DevOps Integration

1. Add a Windows agent to your pipeline.  
2. Add a PowerShell task:
```
servy-cli install --quiet --name="MyApp" --path="$(Build.ArtifactStagingDirectory)\MyApp.exe" --startupType="Automatic"  
servy-cli start --quiet --name="MyApp"
```

3. Use task result codes to fail pipeline on errors.  

## Automation Best Practices

* **Idempotency:** Always use the `install` command in your scripts. It safely handles both fresh installs and updates to existing services.
* **Apply Changes**: If you apply any update, a service restart is required to apply changes.
* **Security Best Practice:** Avoid using sensitive flags (e.g., `--password`, `--params`, `--envVars`, `--preLaunchEnv`) in production or scripts. Passing these values as command-line arguments makes them visible to any user or process with access to the Windows Process List or shell history files. Instead, set the corresponding environment variables (e.g., `SERVY_PASSWORD`, `SERVY_PROCESS_PARAMETERS`, `SERVY_ENVIRONMENT_VARIABLES`) before running the install command. See [Security](./Security#6-sensitive-command-line-arguments--service-account-credentials) page for more information.
* **Health Checks:** Use `servy-cli status --name="MyApp"` in your pipelines to verify the service reached the "Running" state after a deployment.
* **Exit Codes:** Servy CLI returns standard exit codes (`0` for success, non-zero for failure). Ensure your CI/CD platform is configured to fail the build on non-zero returns.
* **Shutdown Handling:** For CI/CD environments that use ephemeral runners or auto-scaling groups, ensure your services are installed with **Servy v6.2+** to take advantage of `SERVICE_CONTROL_PRESHUTDOWN` for graceful teardowns.
* **Quote Parameters:** In PowerShell, double-quoted strings expand `$variable` and `$(...)` before the CLI receives them. Use single quotes (`'...'`) when you need the CLI to receive the literal `$`/`` ` ``/`"` characters - for example: `--params='Set-Item Env:Foo "$bar"'`. Use double quotes when you actually want PowerShell to substitute, e.g. `--path="$env:ProgramFiles\MyApp\app.exe"`.

## References

- [Servy Releases](https://github.com/aelassas/servy/releases)  
- [Servy CLI](https://github.com/aelassas/servy/wiki/Servy-CLI)
- [Servy PowerShell Module](https://github.com/aelassas/servy/wiki/Servy-PowerShell-Module)

## Table of Contents
1. [Introduction](#introduction)
1. [Installation Options](#1-installation-options)
   1. [Manual Download & Silent Install](#11-manual-download--silent-install)
   1. [Package Manager Installation](#12-package-manager-installation)
1. [CLI Usage](#2-cli-usage)
1. [Jenkins Integration](#3-jenkins-integration)
1. [TeamCity Integration](#4-teamcity-integration)
1. [GitHub Actions Integration](#5-github-actions-integration)
1. [Azure DevOps Integration](#6-azure-devops-integration)
1. [Automation Best Practices](#7-automation-best-practices)
1. [References](#8-references)

## Introduction

Servy can be installed and managed programmatically, making it suitable for automated environments and CI/CD pipelines. This page explains how to integrate Servy with popular automation tools.

**Important:** If you face any issues with the CLI in automated or non-interactive environments (e.g., CI/CD, Ansible, WinRM), use `--quiet` or `-q` options to suppress interactive output such as spinners or loading animations.

## Installation Options

### Manual Download & Silent Install
**.NET 10 version (x64)**  
```
https://github.com/aelassas/servy/releases/download/v1.9/servy-1.9-x64-installer.exe
```
**.NET 4.8 version (x64)**  
```
https://github.com/aelassas/servy/releases/download/v1.9/servy-1.9-net48-x64-installer.exe
```

**Silent installation commands:**  
```
.\servy-2.2-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP-
.\servy-2.2-net48-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP-
```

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
scoop install servy
```

Once installed, the CLI executable is available at:  
```
C:\Program Files\Servy\servy-cli.exe
```

And the PowerShell module is available at:
```
C:\Program Files\Servy\Servy.psm1
```


## CLI Usage

Servy CLI can manage services programmatically. Typical commands:
```
# Install or update a service
servy-cli install --name="MyApp" --path="C:\MyApp\MyApp.exe" --startupType="Automatic"

# Start a service
servy-cli start --name="MyApp"

# Stop a service
servy-cli stop --name="MyApp"

# Uninstall a service
servy-cli uninstall --name="MyApp"
```

**Notes:**  
- Updates are performed through the `install` command: running install on an existing service automatically updates it.  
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

> Note: The CLI executable path is `C:\Program Files\Servy\servy-cli.exe`

## TeamCity Integration

1. Install Servy CLI on the TeamCity agent.  
2. Add a Command Line build step:
```
servy-cli install --quiet --name="MyAp" --path="C:\TeamCity\Builds\MyApp.exe" --startupType="Automatic"  
servy-cli start --quiet --name="MyApp"
```
3. Monitor exit codes to verify success.  

> Note: The CLI executable path is `C:\Program Files\Servy\servy-cli.exe`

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

> Note: The CLI executable path is `C:\Program Files\Servy\servy-cli.exe`

## Azure DevOps Integration

1. Add a Windows agent to your pipeline.  
2. Add a PowerShell task:
```
servy-cli install --quiet --name="MyApp" --path="$(Build.ArtifactStagingDirectory)\MyApp.exe" --startupType="Automatic"  
servy-cli start --quiet --name="MyApp"
```

3. Use task result codes to fail pipeline on errors.  

> Note: The CLI executable path is `C:\Program Files\Servy\servy-cli.exe`

## Automation Best Practices

- Use consistent service names.  
- Log output to a known location for CI/CD pipelines.  
- Use silent install options `/VERYSILENT /NORESTART /SUPPRESSMSGBOXES` in automated environments.  
- Validate exit codes to detect errors.  
- Consider pre-launch scripts or environment variables if needed.  

## References

- [Servy Releases](https://github.com/aelassas/servy/releases)  
- [Servy CLI](https://github.com/aelassas/servy/wiki/Servy-CLI)
- [Servy PowerShell Module](https://github.com/aelassas/servy/wiki/Servy-PowerShell-Module)

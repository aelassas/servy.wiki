## Table of Contents
1. [Introduction](#introduction)
1. [Requirements](#requirements)
   1. [.NET 10.0+ Version](#net-100-version)
   1. [.NET Framework 4.8 Version](#net-framework-48-version)
1. [Installation Options](#installation-options)
   1. [Quick Install](#quick-install)
   1. [Manual Download and Install](#manual-download-and-install)
     1. [Silent Install](#silent-install)
     1. [Silent Uninstall](#silent-uninstall)
1. [Antivirus and Microsoft Defender Exclusion](#antivirus-and-microsoft-defender-exclusion)

## Introduction

Servy is available in two versions to support different Windows environments, ensuring maximum compatibility:
* .NET 10.0+ version (modern systems): `servy-x.x-x64-installer.exe`
* .NET Framework 4.8 version (older systems): `servy-x.x-net48-x64-installer.exe`

<!--
> Servy may be flagged as a Potentially Unwanted Application (PUA) by Microsoft Defender because it manages Windows services. The installer performs only standard installation tasks and does not contain malware, adware, or unwanted software. It passes VirusTotal scans and is published in the Windows Package Manager (WinGet), Chocolatey and Scoop. This is a known false positive. You can safely allow the installation if downloaded from GitHub, WinGet, Chocolatey, or Scoop.
-->

## Requirements

### .NET 10.0+ Version
- Recommended for modern systems and includes the latest features and performance enhancements.
- Published as a self-contained executable and does not require installing the .NET 10.0+ Desktop Runtime separately.
- Supported OS: Windows 10, 11, or Windows Server (x64).

This build may run on Windows 7 SP1 and Windows Server 2008, but it is not designed or supported for these systems and may stop working without notice. Do not use this build on Windows 7 SP1 or Windows Server 2008. For these operating systems, use the .NET Framework 4.8 build instead, as it is officially supported on Windows 7 SP1 and Windows Server 2008 R2.

<!--
- If you choose to install or run the framework-dependent version, you must install the [.NET 10.0 Desktop Runtime](https://dotnet.microsoft.com/en-us/download/dotnet/10.0).
-->

### .NET Framework 4.8 Version
- For older systems that require .NET Framework support.
- Supported OS: Windows 7, 8, 10, 11, or Windows Server (x64).
- Requires installation of the [.NET Framework 4.8 Runtime](https://dotnet.microsoft.com/en-us/download/dotnet-framework/thank-you/net48-web-installer).

**Administrator privileges are required** to install and manage Windows services.

## Installation Options

You have two options to install Servy. Download and install manually or use a package manager such as WinGet, Chocolatey, or Scoop.

### Quick Install

Make sure you have [WinGet](https://learn.microsoft.com/en-us/windows/package-manager/winget/), [Chocolatey](https://chocolatey.org/install), or [Scoop](https://scoop.sh/) installed.

Run one of the following commands as administrator from Command Prompt or PowerShell:

**WinGet**
```powershell
winget install servy
```

**Chocolatey**
```powershell
choco install -y servy
```

**Scoop**
```
scoop bucket add extras
scoop update innounp
scoop install servy
```

### Manual Download and Install
1. [Download the latest release](https://github.com/aelassas/servy/releases/latest).
2. Run the installer (you will be prompted for admin rights).
3. Launch Servy from the Start Menu or desktop shortcut.

#### Silent Install

You can install Servy silently (without any UI) from an administrator command prompt using the following commands:

```powershell
# For .NET 10.0+
.\servy-1.9-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /CLOSEAPPLICATIONS /NOCANCEL

# For .NET Framework 4.8
.\servy-1.9-net48-x64-installer.exe /VERYSILENT /NORESTART /SUPPRESSMSGBOXES /SP- /CLOSEAPPLICATIONS /NOCANCEL
```

Using PowerShell:
```powershell
# For .NET 10.0
Start-Process -FilePath ".\servy-1.9-x64-installer.exe" -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /CLOSEAPPLICATIONS /NOCANCEL' -Verb RunAs -Wait

# For .NET Framework 4.8
Start-Process -FilePath ".\servy-1.9-net48-x64-installer.exe" -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /CLOSEAPPLICATIONS /NOCANCEL' -Verb RunAs -Wait

# Refresh PATH in current session
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine")
```

You need to wait a little while for Servy to finish installing.

If you face any issues, enable logging by adding the following option:
```powershell
/LOG="servy-install.log"
```

**Switches explained:**

| Switch | Description |
|--------|-------------|
| `/VERYSILENT` | Installs completely silently with no wizard or progress windows. |
| `/NORESTART` | Prevents automatic system restart after installation. |
| `/SUPPRESSMSGBOXES` | Suppresses all message boxes, including errors, during installation. |
| `/SP-` | Disables the “This will install...” startup prompt. |
| `/CLOSEAPPLICATIONS` | Asks running apps to close if they block files. |
| `/NOCANCEL` | Prevents the user from canceling the installation. |

#### Silent Uninstall

You can uninstall Servy silently (without any UI) from an administrator command prompt using the following command (PowerShell):
```powershell
# For .NET 10.0+ and .NET Framework 4.8
& "C:\Program Files\Servy\unins000.exe" /VERYSILENT /NORESTART /SUPPRESSMSGBOXES
```

## Antivirus and Microsoft Defender Exclusion

Servy has been reviewed by Microsoft Security Intelligence and is confirmed safe. It performs only standard installation tasks and does not contain malware, adware, or unwanted software. Servy passes VirusTotal scans and is published in the Windows Package Manager (WinGet), Chocolatey, and Scoop. You can safely install it from GitHub, WinGet, Chocolatey, or Scoop.

To ensure smooth operation of the Servy Windows services, it is recommended to add the following folders to your Microsoft Defender or third-party antivirus exclusion list:
```
%ProgramData%\Servy
%ProgramFiles%\Servy
```

This prevents antivirus software from interfering with the execution of service binaries managed by Servy.


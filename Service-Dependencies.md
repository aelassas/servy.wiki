## Table of Contents

1. [Introduction](#introduction)
1. [GUI](#gui)
1. [CLI Option: `--deps`](#cli-option---deps)
1. [CLI Example](#cli-example)
1. [PowerShell Option: `-Deps`](#powershell-option--deps)
1. [PowerShell Example](#powershell-example)
1. [Dependency Tree Visualization](#dependency-tree-visualization)

## Introduction

Servy supports optional service dependencies, allowing a service to start only after one or more other Windows services are running.

Enter each service this service depends on by its service name (not the display name) on a new line or separate them with semicolons (`;`).

This ensures that your service starts in the correct order and avoids errors if required services are not yet running.

Servy always adds its own `Servy` host service to the list, so you never need to enter it; it appears in the dependency tree of every service Servy installs (see [Architecture](./Architecture#servyhost-servy-service)).

## GUI

The advanced tab provides additional configuration options such as service dependencies.

<img alt="servy-config-advanced" src="https://github.com/user-attachments/assets/75aaf4e2-8b6d-4d9f-a3e3-5534dd466961" />

## CLI Option: `--deps`

The `--deps` command-line option lets you specify one or more Windows service dependencies when installing a service via the CLI.
* **Syntax:** `--deps="Service1; Service2; Service3"`
* Windows starts the listed services first (automatic-start dependencies are started on demand); if any dependency fails to start or is disabled, the service will not start.
* Multiple dependencies can be separated with **semicolons**.
* This is especially useful for applications that rely on databases, message brokers, or other background services.

## CLI Example
```powershell
servy-cli install `
  --name="MyNodeService" `
  --description="My NodeJS Server" `
  --path="C:\Program Files\nodejs\node.exe" `
  --startupDir="C:\Apps\App" `
  --params="C:\Apps\App\index.js" `
  --startupType="Automatic" `
  --deps="MongoDB; MySQL80"
```

## PowerShell Option: `-Deps`

The `-Deps` parameter lets you specify one or more Windows service dependencies when installing a service via PowerShell.
* **Type:** `string` (semicolon-separated list, optional)
* Windows starts the listed services first (Automatic-start dependencies are started on demand); if any dependency fails to start or is disabled, the service will not start.
* Multiple dependencies can be separated with **semicolons**.
* Useful for services that rely on databases, message brokers, or other background services.

## PowerShell Example

```powershell
Import-Module "C:\Program Files\Servy\Servy.psm1" -Force

$installParams = @{
    Name         = "MyNodeService"
    Description  = "My NodeJS Server"
    Path         = "C:\Program Files\nodejs\node.exe"
    StartupDir   = "C:\Apps\App"
    Params       = "C:\Apps\App\index.js"
    StartupType  = "Automatic"

    Deps         = "MongoDB; MySQL80"
}

Install-ServyService @installParams
```

## Dependency Tree Visualization

The Dependencies tab in Servy Manager provides a visual representation of a service dependency tree retrieved from the Service Control Manager (SCM). Each dependency is displayed with its current status: a green gear for a running service, a red gear for a service that is not running, an orange circular-arrows icon for a dependency that already appears higher in the same branch (a cycle, where the branch stops), and an orange warning icon for a dependency that could not be resolved or accessed, for example a missing service or one the current account cannot query. An unavailable node shows the error in place of the service's display name. The tree can be refreshed at any time using the Refresh button or by pressing **F5**.

This view is especially useful for understanding startup and shutdown order, diagnosing why a service fails to start, and quickly identifying stopped or missing dependencies that may impact service availability.

<img alt="servy-manager-dependencies" src="https://github.com/user-attachments/assets/9d69b45c-4059-4dd1-86f8-a9a5f9a35427" />

> [!TIP]
> You can combine service dependencies with pre-launch scripts and health checks to ensure that your service starts reliably in complex environments.

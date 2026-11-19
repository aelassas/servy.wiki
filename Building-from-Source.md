## Table of Contents

1. [Source Code](#source-code)
1. [Build Instructions](#build-instructions)
   1. [Requirements](#requirements)
   1. [Steps](#steps)
   1. [Running the Applications](#running-the-applications)
   1. [Running the Tests](#running-the-tests)

## Source Code

Servy is available in two versions, each maintained in a separate branch:

* **.NET 10.0+ version:** located on the [`main`](https://github.com/aelassas/servy/tree/main) branch
* **.NET Framework 4.8 version:** located on the [`net48`](https://github.com/aelassas/servy/tree/net48) branch

## Build Instructions

### Requirements
To build and run either version locally, you will need:

* Visual Studio 2026 or later
* .NET SDK matching the target version:
  * [.NET 10.0 SDK](https://dotnet.microsoft.com/en-us/download/dotnet/10.0) for the `main` branch. The exact SDK build required is specified in `global.json` at the repository root (`sdk.version`). Because `rollForward` is set to `disable`, you must install that precise SDK version from the [.NET release archives](https://dotnet.microsoft.com/en-us/download/dotnet/10.0).
  * .NET Framework 4.8 Developer Pack (included with Visual Studio) for the `net48` branch. (Not governed by `global.json`).
* [ReportGenerator](https://github.com/danielpalme/ReportGenerator) on the `PATH`, needed only by `tests\test.ps1` to build the HTML coverage report. Install it as a .NET global tool, in the version pinned in `tests\coverage-filters.ps1`:
  `dotnet tool install --global dotnet-reportgenerator-globaltool --version 5.5.10`

> [!NOTE]
> You will need to run Visual Studio as **Administrator** to be able to manage Windows Services.

### Steps
1. Clone the repository:
    ```bash
    git clone https://github.com/aelassas/servy.git
    ```
2. Checkout the desired branch:
    ```bash
    # For .NET 10.0+ version
    git checkout main

    # For .NET Framework 4.8 version
    git checkout net48
    ```
3. Open the `Servy.sln` file in Visual Studio 2026
4. Restore NuGet packages
5. Build the solution

> [!IMPORTANT]
> On `main`, the executable projects (`Servy`, `Servy.CLI`, `Servy.Host`, `Servy.Manager`, `Servy.Restarter`, `Servy.Service`) declare `<RuntimeIdentifiers>win-x64;win-arm64</RuntimeIdentifiers>`; the shared libraries (`Servy.Core`, `Servy.Infrastructure`, `Servy.UI`) do not pin a RID. Select the desired RID (e.g. `win-x64`) when publishing.
>
> On `net48`, **x64** is mandatory because `SourceGear.sqlite3` does not provide an **Any CPU** build.

### Running the Applications
* To run the desktop app: set the startup project to **Servy** and run
* To run the Manager app: set the startup project to **Servy.Manager** and run
* To run the CLI app: set the startup project to **Servy.CLI** and run

### Running the Tests
On `main`, the test runner uses Microsoft.Testing.Platform (MTP) as configured in `global.json`.

* To run the complete test suite (unit tests and integration tests) with code coverage:
    ```powershell
    .\tests\test.ps1
    ```
* To run every test project of the solution (unit and integration tests) without code coverage, via the standard .NET CLI from the repository root. Unlike `test.ps1`, this also runs the tests tagged `Category=Stress`:
    ```powershell
    dotnet test
    ```
* Alternatively, run individual test executables directly:
    ```powershell
    dotnet run --project tests\Servy.Core.UnitTests\Servy.Core.UnitTests.csproj
    ```

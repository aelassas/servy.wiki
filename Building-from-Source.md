## Table of Contents

1. [Source Code](#source-code)
1. [Build Instruction](#build-instruction)
   1. [Requirements](#requirements)
   1. [Steps](#steps)
   1. [Running the applications](#running-the-applications)

## Source Code

Servy is available in two versions, each maintained in a separate branch:

* .NET 10.0+ version: located on the [`main`](https://github.com/aelassas/servy/tree/main) branch
* .NET Framework 4.8 version: located on the [`net48`](https://github.com/aelassas/servy/tree/net48) branch

## Build Instruction

### Requirements
To build and run either version locally, you will need:  

* [Visual Studio 2026](https://visualstudio.microsoft.com/vs/) (Community, Professional, or Enterprise edition) 
* .NET SDK matching the target version:  
  * [.NET 10.0 SDK](https://dotnet.microsoft.com/en-us/download/dotnet/10.0) for the `main` branch  
  * .NET Framework 4.8 Developer Pack (included with Visual Studio) for the `net48` branch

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
3. Open `Servy.sln` file in Visual Studio 2026 
4. Restore NuGet packages
5. Build the solution

**Important:**

For the `net48` version, the build must target the `x64` platform. `Any CPU` is not supported because the `SourceGear.sqlite3` package does not support `Any CPU` builds.

For the `main` version, `Any CPU` builds are fully supported.

### Running the applications
* To run the desktop app: set the startup project to `apps/Servy` and run
* To run the Manager app: set the startup project to `apps/Servy.Manager` and run
* To run the CLI app: set the startup project to `apps/Servy.CLI` and run

**Note:** You will need to run Visual Studio as **Administrator** to be able to manage Windows Services.

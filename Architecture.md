## Table of Contents

1. [Overview](#overview)
1. [Technology Stack](#technology-stack)
1. [Project Structure](#project-structure)
1. [Architecture Layers](#architecture-layers)
1. [Project Details](#project-details)
1. [Integration Flow](#integration-flow)
1. [Design Patterns](#design-patterns)
1. [Tests](#tests)
1. [Contributing](#contributing)

## Overview

Servy is a Windows application that lets you run any executable as a Windows service through a simple CLI, PowerShell module, or GUI interface. It provides a reliable solution for the latest environments (**Windows 10 1809+**, **Windows 11**, and **Windows Server 2016+**) while maintaining deep compatibility for legacy infrastructure (**Windows 7 SP1**, **Windows 8**, **Windows 8.1**, and **Server 2008 R2+**) via a dedicated **.NET Framework 4.8** build.

Designed as a next-generation alternative to NSSM and WinSW, Servy is built in C# to ensure transparency and modularity. The codebase is strictly organized to separate core logic, service management, and UI layers, making it highly maintainable for future .NET evolutions.

Starting from v10.2, Servy runs a background Windows service of its own, **`Servy`** (`Servy.Host`), under `LocalSystem`. It is the only process that opens the configuration database (`Servy.db`) and the encryption key on behalf of a running service. Each service wrapper (`Servy.Service.exe`) still runs under the service's own account, but it no longer opens the database or the key itself: it asks the `Servy` service over a local named pipe (`SERVY_HOST_IPC_PIPE`) for its own configuration, and to store its runtime state (the PID of the wrapped process, the active `stdout`/`stderr` log paths, the stop timeout in effect) and its restart attempts counter. The `Servy` service answers a request about a service only to the process the Service Control Manager runs that service in, or to an administrator, so a service account can reach only its own configuration and runtime state. Each wrapper writes its own log to its own folder, `logs\services\<ServiceName>\`. Every service Servy installs depends on the `Servy` service, which the Desktop App, Servy Manager and `servy-cli` install and start when needed. See [Security](./Security#the-servy-trust-boundary) for the full trust model.

Servy is available in two versions, each maintained in a separate branch:

* **.NET 10.0+ version:** located on the [`main`](https://github.com/aelassas/servy/tree/main) branch
* **.NET Framework 4.8 version:** located on the [`net48`](https://github.com/aelassas/servy/tree/net48) branch

## Technology Stack

### Core Technologies
* **Modern Build:** .NET 10.0+ (Primary framework for current Windows 10 (1809+) / 11 / Server 2016+).
* **Legacy Build:** .NET Framework 4.8 (Maintained for compatibility with Windows 7 SP1 / 8 / 8.1 / Server 2008 R2+).
* **WPF (Windows Presentation Foundation):** Powers the desktop app and Servy Manager interfaces.
* **Windows API:** Direct integration for service lifecycle and ACL management.

### Development & Automation
* **C#:** Primary language for core and UI development.
* **PowerShell:** High-level automation via the `Servy` module.
* **Inno Setup:** Used to generate signed, production-ready installers.

### System Requirements

| Requirement | Modern Build (Default) | Legacy Build (net48) |
| :--- | :--- | :--- |
| **Operating System** | Windows 10 (1809+) / 11 / Server 2016+ | Windows 7 SP1 / 8 / 8.1 / Server 2008 R2+ |
| **Runtime** | Included - self-contained (no separate install) | .NET Framework 4.8 |
| **Architecture** | x64 / ARM64 | x64 |
| **Privileges** | Administrator | Administrator |

## Project Structure

The Servy solution consists of nine main projects:

```mermaid
flowchart LR
    SLN["Servy.sln"]

    subgraph Apps ["Applications"]
        P1["Servy<br/>WPF Application"]
        P2["Servy.Manager<br/>WPF Application"]
        P3["Servy.CLI<br/>Console Application"]
    end

    subgraph Libraries ["Libraries"]
        P4["Servy.UI<br/>WPF Class Library"]
        P5["Servy.Core<br/>Class Library"]
        P6["Servy.Infrastructure<br/>Class Library"]
    end

    subgraph Services ["Windows Services and Utilities"]
        P7["Servy.Host<br/>Windows Service"]
        P8["Servy.Service<br/>Windows Service"]
        P9["Servy.Restarter<br/>Console Application"]
    end

    SLN --> Apps
    SLN --> Libraries
    SLN --> Services
```

| Project | Type | Description |
|---------|------|-------------|
| **Servy** | WPF Application | Main user interface for service configuration and management |
| **Servy.Manager** | WPF Application | Main user interface for managing and monitoring installed services |
| **Servy.UI** | WPF Class Library | Shared components, services and WPF utilities |
| **Servy.CLI** | Console Application | Main CLI for service configuration and management |
| **Servy.Core** | Class Library | Shared functionality, utilities, and data models |
| **Servy.Infrastructure** | Class Library | Data access, persistence, and integration with external systems (e.g., SQLite database) |
| **Servy.Host** | Windows Service | The `Servy` service (`LocalSystem`): serves each service wrapper its own configuration and runtime state over a local named pipe, so service accounts never open the database or the encryption key |
| **Servy.Service** | Windows Service | Windows Service executable that wraps target processes |
| **Servy.Restarter** | Console Application | Service restart utility |

## Architecture Layers

Servy follows Clean Architecture principles, separating responsibilities into distinct tiers for clarity, maintainability, and testability:

```text
┌───────────────────────────────────┐
│                                   │
│         Presentation Layer        │
│                                   │
│    (Servy Apps - GUI & CLI)       │
│ Handles user interaction, input,  │
│ and output. Communicates with the │
│ business logic layer.             │
│                                   │
├───────────────────────────────────┤
│                                   │
│        Business Logic Layer       │
│                                   │
│            (Servy.Core)           │
│ Implements the core functionality,│
│ workflows, and service management │
│ rules, independent of UI.         │
│                                   │
├───────────────────────────────────┤
│                                   │
│       Infrastructure Layer        │
│                                   │
│     (Servy.Infrastructure)        │
│ Provides data persistence, access │
│ to the SQLite database, and       │
│ external system integration.      │
│                                   │
├───────────────────────────────────┤
│                                   │
│            Host Layer             │
│                                   │
│            (Servy.Host)           │
│ The Servy service (LocalSystem).  │
│ The only process that opens the   │
│ database and the encryption key   │
│ for running services. Serves each │
│ wrapper its own data over a local │
│ named pipe.                       │
│                                   │
├─────────────── IPC ───────────────┤
│                                   │
│           Service Layer           │
│                                   │
│          (Servy.Service)          │
│ A Windows Service host that runs  │
│ configured apps in the background,│
│ monitors them, and applies health │
│ checks and restart policies. Runs │
│ under the service's own account   │
│ and reads its configuration from  │
│ Servy.Host, never from the        │
│ database.                         │
│                                   │
└───────────────────────────────────┘
```

The diagram above represents Servy's layered architecture following Clean Architecture principles. At the center is the Core layer (`Servy.Core`), which contains the domain entities (`Service`), abstractions/interfaces (`IServiceRepository`, `IServiceManager`), XML/JSON serialization, and data encryption. External services and APIs are referenced here, following the dependency inversion principle. This layer is independent of external dependencies, ensuring business logic remains decoupled and testable.

```mermaid
flowchart TB
    subgraph Infrastructure ["Servy.Infrastructure"]
        A[ServiceRepository Implementation]
    end

    subgraph Core ["Servy.Core"]
        B[IServiceRepository]
        C[Xml/Json Serialization Services]
        D[SecureData Service]
        E[Service Domain]
        F[IServiceManager]
    end

    subgraph Application ["Application / Orchestrator"]
        G[ServiceCommands]
    end

    subgraph Host ["Servy.Host (Servy service, LocalSystem)"]
        H[Named pipe listener]
        I[Caller authorization]
    end

    subgraph Wrapper ["Servy.Service (service account)"]
        J[Service wrapper]
    end

    subgraph IPC ["Servy.Core.NamedPipes"]
        K[INamedPipesService / NamedPipesService]
    end

    %% Dependencies
    A --> B
    A --> C
    A --> D
    G --> E
    G --> F
    G --> B
    H --> I
    I --> B
    J --> K
    K -. "SERVY_HOST_IPC_PIPE" .-> H
```

The Infrastructure layer (`Servy.Infrastructure`) implements the Core interfaces, providing concrete functionality like database persistence (`ServiceRepository`).

Starting from v10.2, the Host layer (`Servy.Host`) is the only consumer of that persistence among the processes that run as services. It references `Servy.Core` and `Servy.Infrastructure`, opens `Servy.db` and the encryption key at startup, and answers the service wrappers over the named pipe. The Service layer (`Servy.Service`) references `Servy.Core` only: it reaches its configuration and runtime state through `INamedPipesService` (`Servy.Core.NamedPipes`), which sends each request to the `Servy` service instead of querying the database. The Desktop App, Servy Manager and the CLI still open the database directly, as administrators.

The Application or Orchestrator layer coordinates domain operations, calling repositories and services, without containing business rules itself. In Clean Architecture terms, dependencies point inwards toward the Core, ensuring the inner domain remains stable even as infrastructure changes.

This separation allows for flexible testing, easier maintenance, and adaptability, as the domain logic does not rely on concrete implementations or frameworks.

## Project Details

### Servy (Desktop App)

The main WPF application provides a user interface for creating and managing Windows services. The application is built using the MVVM (Model-View-ViewModel) design pattern to ensure clean separation of concerns and maintainable code architecture.

**Key Responsibilities:**
* Provide user-friendly WPF interface for service configuration
* Handle user input validation
* Communicate with Windows Service Control Manager
* Manage service installation, uninstallation, and configuration
* Handle UAC elevation requests

**Key Features:**
* Service name & description configuration
* Startup type selection (Automatic, AutomaticDelayedStart, Manual, Disabled)
* Process priority settings (Idle to Real Time)
* CPU affinity
* Custom working directory and parameters
* Output redirection with log rotation
* Health checks and automatic service recovery
* Environment variables
* Service dependencies
* Pre-launch and post-launch hooks
* Pre-stop and post-stop hooks
* Admin privilege management

### Servy Manager

Servy Manager is the graphical interface for managing Windows services created with Servy. It provides an intuitive and centralized way to install, configure, and control services while persisting all configurations in a local database. Unlike directly working with the Windows Service Control Manager (SCM), Servy Manager adds a layer of convenience, advanced features, and structured service management.

**Key Responsibilities:**
* Persist service information in a local database to maintain a consistent view of installed and imported services
* Provide a user-friendly interface for managing the lifecycle of services (install, edit, start, stop, restart, copy PID, uninstall, remove)
* Allow service configurations to be imported into the database without requiring immediate installation
* Offer tools for viewing and editing service configurations directly within the application
* Integrate with logging to make monitoring and troubleshooting services faster and more efficient

**Key Features:**
* Service listing: View all services installed or imported in Servy
* Service control: Start, stop, and restart services from the UI
* Service installation: Install services from configuration files, uninstall or remove them when no longer needed
* Export: Save service configurations in XML or JSON format
* Import: Add service configurations to the database without installing them immediately
* Configuration editor: Open and edit service configurations directly from the interface
* Search: Quickly locate services by name or properties
* Performance: Monitor CPU and RAM service usage with live performance graphs
* Console: Preview service stdout and stderr output in real-time
* Dependencies: Preview Service Dependencies
* Logs: Browse service logs with advanced filtering by log level, date, and keyword

### Servy CLI (CLI)

The Servy CLI provides a text-based interface for advanced users and automation scenarios to create, configure, and manage Windows services. It complements the main WPF application by enabling scripting, CI/CD integration, and headless usage.

**Key Responsibilities:**
* Configure Windows services via command-line parameters and scripts
* Install, uninstall, start, stop, and query services without UI
* Support all service settings (name, description, startup type, priority, working directory, parameters)
* Manage output redirection and log rotation programmatically
* Request UAC elevation when required
* Return meaningful exit codes for scripting automation and error handling

**Key Features:**
* Full service lifecycle management (install, uninstall, start, stop)
* Service configuration (name, description, startup type: Automatic/AutomaticDelayedStart/Manual/Disabled)
* Process priority adjustment (Idle to Real Time)
* CPU affinity
* Custom working directory and command-line parameters
* `stdout`/`stderr` redirection with log rotation options
* Health monitoring and automatic service recovery triggers
* Environment variables
* Service dependencies
* Pre-launch and post-launch hooks
* Pre-stop and post-stop hooks
* Export/Import service configurations
* Designed for scripting, CI/CD pipelines, and remote management
* Admin privilege detection and elevation support

**Note:**
The CLI is designed as a lightweight, script-friendly alternative to the WPF interface, focusing on automation and headless scenarios while sharing core service management logic with the GUI application.

### Servy.UI
Acts as the shared UI infrastructure and component library. It provides the "glue" that allows `Servy` (Desktop App) and `Servy.Manager` (Manager App) to share a consistent architecture, behavior, and visual style.

**Key Responsibilities:**
* **AppBootstrapper:** Orchestrates the application lifecycle and manages the `CancellationTokenSource` for application shutdown. Dependency injection (DI) registration is done by each application's `App` class, which passes the services it needs to the bootstrapper.
* **MVVM Infrastructure:** Provides the foundational implementations for the Model-View-ViewModel pattern, including `ViewModelBase`, `RelayCommand`, and `AsyncCommand`, which reports `CanExecute` as `false` while it is running so a command cannot be started twice.
* **WPF Services:** Contains shared abstractions for UI-specific interactions that cannot live in the Core library, such as `IFileDialogService` (File/Save dialogs), `IMessageBoxService` (modal prompts), `IHelpService`, `ICursorService`, and `IUiDispatcher` (UI-thread marshalling).
* **Value Converters:** Hosts `InverseBooleanConverter`, the one converter both apps share. The Manager's display converters (CPU and RAM usage, localized status, startup type, PID and log level) live in `Servy.Manager/Converters`.
* **Design-Time Mocking:** Provides design-time data providers that allow XAML designers to visualize complex layouts without requiring a live connection to the Service Control Manager (SCM) or the SQLite database.

### Servy.Core (Core Library)

Shared library containing common functionality used across all projects.

**Key Responsibilities:**
* Implement common utilities and helper classes
* Define interfaces and contracts

**Core Components:**
* `ServiceManager` - Provides methods to install, uninstall, start, stop, restart, and update Windows services.
* `ServiceControllerWrapper` - Defines an abstraction for controlling and monitoring the status of a Windows service.
* `NativeMethods` - Provides a comprehensive collection of Win32 API definitions, structures, and constants for Windows Service management, process lifecycle control, and security rights.
* `WindowsServiceApi` - Provides an abstraction for invoking native Windows Service API functions.
* `Win32ErrorProvider` - Provides access to the last Win32 error code.
* `RotatingStreamWriter` - Writes text to a file with automatic log rotation based on file size or date.
* `SecureData` - Provides thread-safe authenticated encryption (Encrypt-then-MAC).
* `SecurityHelper` - Provides utility methods for managing filesystem security and Access Control Lists (ACLs).
* `ServiceValidationRules` - Provides centralized validation logic for service configurations across all Servy components.
* `PathSecurityGuard` - Provides a centralized static security gate used to evaluate, resolve, and sanitize filesystem paths.
* `ImportGuard` - Provides the shared import-side gate for configuration files: path security, size threshold, and content read from the validated stream.

### Servy.Infrastructure (Infrastructure layer)

The **Infrastructure Layer** is implemented in the `Servy.Infrastructure` project. It is responsible for all **data persistence and retrieval operations**.

#### Responsibilities

* **Database Access** - Interacts with Servy's SQLite database (`Servy.db` by default in `%ProgramData%\Servy\db\`).
* **Data Persistence** - Reads and writes service configurations (including each service's log paths and rotation settings) and the schema version. Service logs themselves are written to files and to the Windows Event Log, not to the database.

#### Dapper ORM

Servy.Infrastructure uses [Dapper](https://github.com/DapperLib/Dapper), a lightweight Object-Relational Mapper (ORM) for .NET, to map database rows to strongly-typed C# objects.

**Key benefits of using Dapper in Servy:**

* **Performance** - Minimal overhead compared to raw ADO.NET, making it suitable for high-frequency queries.
* **Simplicity** - Allows writing SQL directly for clarity and control.
* **Type Safety** - Automatically maps query results to Servy's DTOs and entity classes.

#### Usage Pattern

1. **Define SQL Queries** - Queries are written explicitly in the repository classes.
2. **Execute with Dapper** - `IDbConnection` is used with Dapper's extension methods such as `Query<T>()` and `Execute()`.
3. **Return Mapped Objects** - Results are returned as DTOs to the Business Logic Layer (`Servy.Core`).
```cs
public virtual async Task<ServiceDto?> GetByNameAsync(
    string? name,
    bool decrypt = true,
    CancellationToken cancellationToken = default)
{
    if (string.IsNullOrWhiteSpace(name)) return null;

    string sql = $"SELECT * FROM {SqlConstants.ServicesTableName} WHERE Name = @Name COLLATE UNICODE_NOCASE;";
    var dto = await ResolveByNameAsync<ServiceDto?>(sql, name, cancellationToken: cancellationToken);

    if (decrypt) SafeDecrypt(dto);
    return dto;
}

private Task<T?> ResolveByNameAsync<T>(
    string sql,
    string name,
    CancellationToken cancellationToken)
{
    return ResolveWithLegacyFallbackAsync(
        sql: sql,
        queryExecutor: (executedSql, parameters) => _dapper.QuerySingleOrDefaultAsync<T>(executedSql, parameters, cancellationToken: cancellationToken),
        name: name,
        fallbackEvaluationPredicate: result => EqualityComparer<T?>.Default.Equals(result, default),
        cancellationToken: cancellationToken
    );
}

private static async Task<T?> ResolveWithLegacyFallbackAsync<T>(
    string sql,
    Func<string, object, Task<T?>> queryExecutor,
    string name,
    Func<T?, bool> fallbackEvaluationPredicate,
    CancellationToken cancellationToken)
{
    cancellationToken.ThrowIfCancellationRequested();

    var result = await queryExecutor(sql, new { Name = name.Trim() });

    // Legacy rows (Servy <= 8.3) stored Name with whitespace verbatim.
    if (fallbackEvaluationPredicate(result) && name != name.Trim())
    {
        cancellationToken.ThrowIfCancellationRequested();
        result = await queryExecutor(sql, new { Name = name });
    }

    return result;
}
```
**Note:** `Name` lookups query with the trimmed name first, then fall back to the verbatim name so legacy rows (Servy <= 8.3, stored untrimmed) are still found.

By keeping all persistence logic in `Servy.Infrastructure`, Servy maintains **separation of concerns**, ensuring that higher layers (Core, CLI, GUI) remain independent of the underlying storage mechanism.

### Servy.Service (Windows Service)

Windows Service executable that wraps and manages target processes.

**Key Responsibilities:**
* Act as Windows Service host
* Launch and manage target executables
* Handle process monitoring and restart logic
* Redirect `stdout`/`stderr` with rotation
* Apply process priority, CPU affinity and working directory settings
* Health checks and automatic service recovery
* Run pre-launch and post-launch hooks
* Run pre-stop and post-stop hooks
* Handle service lifecycle operations
* Prevent orphaned/zombie processes and ensure resource cleanup

**Service Lifecycle:**
1. **OnStart** - Load configuration (since v10.2, from the `Servy` service over the named pipe), start target process, register `SERVICE_ACCEPT_PRESHUTDOWN` with SCM.
2. **OnCustomCommand(SERVICE_CONTROL_PRESHUTDOWN)** - High-priority teardown for OS reboot/shutdown (extended SCM wait hint).
3. **OnShutdown** - Final shutdown notification (short OS-controlled window).
4. **OnStop** - Standard SCM stop.

For more information, check out the [Shutdown & Teardown](./Shutdown-&-Teardown) documentation.

### Servy.Host (Servy Service)

Background Windows service, added in v10.2, registered as **`Servy`** (display name `Servy`) and running as `LocalSystem`. It is the only Servy process that opens `Servy.db` and the encryption key on behalf of the service wrappers, which talk to it over a local named pipe, `\\.\pipe\SERVY_HOST_IPC_PIPE`. The .NET Framework 4.8 build names its executable `Servy.Host.Net48.exe`.

**Key Responsibilities:**
* **Data Access on Behalf of the Wrappers:** At construction it loads `appsettings.host.json`, applies the SQLite CVE-2025-6965 mitigation check, and opens the data stack (`AppDbContext`, `ProtectedKeyProvider`, `SecureData`, `ServiceRepository`). Opening it runs the database migrations, including the import of the legacy `recovery\` restart counters, before any wrapper can ask for them.
* **Named Pipe Listener:** `OnStart` builds the pipe's DACL, then starts several listener instances in the background, so services starting together at boot never queue behind one connection. Each connection carries one request, has a bounded time to complete, and is closed after the answer. A request is read before its caller is identified, so it is limited to 256 KB and read into a buffer that grows only as its bytes arrive: a connection that announces a request and stalls holds a few kilobytes.
* **Request Handling:** Serves four per-service actions: `GetByName` (the service's decrypted configuration, with the account password removed), `UpdateRuntimeState` (PID, active `stdout`/`stderr` paths, previous stop timeout), `GetRestartAttempts` and `UpdateRestartAttempts`. The configuration itself is never written through the pipe.
* **Caller Authorization:** A request about a service is answered only when the caller is an administrator (or `LocalSystem`), or when the caller's process ID (`GetNamedPipeClientProcessId`) is the process ID the Service Control Manager reports for that service. Requests from another computer are refused.
* **Pipe Access Control:** The pipe instances are created with `PIPE_REJECT_REMOTE_CLIENTS` (`LocalPipeServer`) and a protected DACL (`ServyHostPipeSecurity`): Full Control for `SYSTEM` and `Administrators`, and Read/Write only for the accounts the installed services run under. An administrator rebuilds the DACL with the `RefreshPipeAccess` action, which `ServiceManager` sends whenever a service is installed, moved to another account, uninstalled or removed, so the change applies without restarting the `Servy` service. The first instance the host creates after it starts is created with `FILE_FLAG_FIRST_PIPE_INSTANCE`; when that is refused because the name is already held (another process holds it, or a client still holds an instance of a previous host), the host logs a warning and creates the instance without the flag, so it keeps serving next to the other instances.

**Server Verification (client side):** Before writing a request, `NamedPipesService` checks through `ServyHostServerVerifier` that the server end of the pipe is owned by the process the Service Control Manager reports for the `Servy` service, so another process cannot squat the pipe name and serve a forged configuration.

**Installation:** The Inno Setup installer does not register the service. The Desktop App, Servy Manager and `servy-cli` extract `Servy.Host.exe` into `%ProgramData%\Servy` and call `ServyHostInstaller.EnsureInstalledAndRunningAsync`, which creates the service when it is missing (Automatic start, `LocalSystem`), points it at their own executable when it runs another one, and starts it. `ServyHostInstaller.EnsureServicesDependOnHostAsync` adds the dependency on `Servy` to services installed by an older version, and `ServiceManager` adds it to every service it installs. The name `Servy` is reserved and cannot be used for a user service. The uninstaller removes the `Servy` service only when no Servy-managed service remains.

**Logging:** The host writes `Servy.Host.log` to `%ProgramData%\Servy\logs\`. Each wrapper writes `Servy.Service.log` (and its restarter `Servy.Restarter.log`) to its own folder, `logs\services\<ServiceName>\`.

For the trust model this enforces, see [The Servy Trust Boundary](./Security#the-servy-trust-boundary).

### Servy.Restarter (Restart Manager)

Out-of-process utility component dedicated to orchestrating service restarts. A running Windows service cannot safely manage its own stop-and-start cycle through the Service Control Manager (SCM), so `ServiceHelper.RestartService` launches `Servy.Restarter.exe` as an independent process to handle the lifecycle transition cleanly without deadlocking.

**Key Responsibilities:**
* **Out-of-Process Execution:** Takes the target service name and optional log directory override via command-line arguments (`args[0]` and `args[1]`), decoupling the restart sequence from the stopping service wrapper.
* **SCM Lifecycle Orchestration:** Drives the SCM through Servy.Core's `IServiceControllerWrapper` (the `ServiceControllerWrapper` adapter over `System.ServiceProcess.ServiceController`), behind the `IServiceRestarter` interface, to issue stop commands, wait for complete service teardown, and execute a fresh start.
* **Bootstrapping:** Initializes an isolated event-log source, loads `appsettings.restarter.json` (configuring properties like `RestartTimeoutSeconds`), and sets up dedicated service-scoped logging. It then asks the Service Control Manager for the service's executable and refuses a service that does not run a Servy wrapper (`Servy.Service.exe` or `Servy.Service.CLI.exe`).
* **Exit Code Signaling:** Returns a non-zero exit code to report failure back to `ServiceHelper` if the service fails to transition within the configured timeout threshold.
* **Bounded Lifespan:** Operates under a strict execution window - the service wrapper (`Servy.Service.exe`) force-kills the restarter if the orchestration exceeds 240 seconds.

## Integration Flow

```mermaid
sequenceDiagram
    participant User
    participant WPF as Servy WPF App
    participant Core as Servy.Core
    participant SCM as Windows SCM
    participant Host as Servy.Host
    participant Service as Servy.Service
    participant Target as Target Process
    participant Restarter as Servy.Restarter

    WPF->>SCM: Install and start the Servy service if needed
    SCM->>Host: OnStart()
    Host->>Host: Build pipe DACL and start listeners
    User->>WPF: Configure service
    WPF->>Core: Validate configuration
    Core->>WPF: Validation result
    WPF->>SCM: Install service (depends on Servy)
    SCM->>Service: Create service entry
    WPF->>Host: RefreshPipeAccess (custom account)
    WPF->>SCM: Start service
    SCM->>Service: OnStart()
    Service->>Host: GetByName over SERVY_HOST_IPC_PIPE
    Host->>SCM: Process ID of the service
    Host->>Host: Authorize caller, read Servy.db
    Host-->>Service: Own configuration, without the password
    Service->>Target: Start process
    Service->>Host: UpdateRuntimeState (PID, log paths)
    Service->>Service: Begin monitoring
    Service->>Service: Health check
    Note over Target: Process runs
    Service->>Service: Failure detected
    Service->>Host: GetRestartAttempts / UpdateRestartAttempts
    Service->>Target: Restart process
    Service->>Restarter: Restart service
```

Since v10.2, every exchange between `Servy.Service` and the database goes through `Servy.Host`. The wrapper never opens `Servy.db` or the encryption key, and the host answers it only about its own service.

## Design Patterns

The Servy architecture makes use of several design patterns.

Servy uses **MVVM** to separate the UI (View) from the business logic (Model) through ViewModels. This pattern is used heavily in both the Servy UI and the Servy Manager projects, especially for data binding and command handling.

The **Factory Method** pattern appears in many parts of the system. It is used to create instances of interfaces such as `IServiceControllerWrapper`, `IProcessWrapper`, `IStreamWriter`, `ITimer`, and the various Dapper-based repository objects. This helps keep client code decoupled from the actual implementations.

The **Adapter** pattern is used in multiple places to wrap system classes or internal utilities. For example, `ServiceControllerWrapper` adapts `System.ServiceProcess.ServiceController` to `IServiceControllerWrapper`. `RotatingStreamWriterAdapter` wraps `Servy.Core.IO.RotatingStreamWriter` behind the `IStreamWriter` interface. `TimerAdapter` adapts `System.Timers.Timer` to `ITimer`. The Dapper repositories also act as adapters by mapping raw SQL queries to strongly-typed DTOs.

The **Strategy** pattern is used throughout the `Service` class. It depends on interfaces like `IServyLogger`, `IProcessFactory`, `IStreamWriterFactory`, `ITimerFactory`, and `IPathValidator`, each representing a different strategy for logging, process creation, stream writing, timing, or path validation. These strategies can be swapped at runtime. The Dapper repositories also use different query strategies depending on the data operation being performed.

The architecture applies the **Observer** pattern as well. The `IProcessWrapper` interface defines events such as `OutputDataReceived`, `ErrorDataReceived`, and `Exited`, allowing other components to observe and react to changes in process state.

Servy employs **Dependency Injection** across many parts of the codebase. Constructors for classes like `ServiceManager`, `ServiceCommands`, `Service`, and repository classes take interfaces as parameters, promoting loose coupling and making the system easier to test. This approach is used across the `Servy.Core`, `Servy.Service`, `Servy.Host`, `Servy.Infrastructure`, and `Servy` projects. In `Servy.Host`, the machine-touching startup calls (event source, configuration, SQLite version check, data stack, Service Control Manager API, pipe caller identification) sit behind the `IServiceBootstrapEnvironment` seam, so the host's constructor can be tested without a real machine setup.

Finally, the **Repository** pattern provides a clean abstraction over the SQLite database. Dapper queries and commands are wrapped inside repository classes, so the Core and Host layers operate on strongly-typed objects without needing to know any SQL details.

Starting from v10.2, the service wrapper and the host follow a **Client-Server** model over a local named pipe. `INamedPipesService` acts as a **Proxy** for the data the wrapper needs: `GetByName`, `UpdateRuntimeState`, `GetRestartAttemptsAsync` and `UpdateRestartAttemptsAsync` mirror repository operations, but `NamedPipesService` serializes each call into an `IpcRequestDto`, sends it to the `Servy` service and returns the `IpcResponseDto` it gets back. On the server side, `Servy.Host` dispatches each request by its action name (a **Command**-style message), and only after an authorization check, so the access policy lives in one place (`IsAuthorized`) rather than in every caller.

## Tests
Servy's stability and reliability are ensured through a comprehensive suite of unit and integration tests. These test projects prevent regressions and provide the confidence needed to introduce new features or refactor existing logic.

| Project | Description |
| --- | --- |
| **Servy.UnitTests** | Tests for the main user interface used to configure and manage services. |
| **Servy.Manager.UnitTests** | Tests for the interface that manages and monitors installed services. |
| **Servy.UI.UnitTests** | Tests for shared UI components, helper services, and WPF utilities. |
| **Servy.CLI.UnitTests** | Tests for the command-line interface used for service automation and scripting. |
| **Servy.Core.UnitTests** | Tests for the shared logic, utilities, and data models used across the whole project. |
| **Servy.Infrastructure.UnitTests** | Tests for data access, persistence, and SQLite database integrations. |
| **Servy.Service.UnitTests** | Tests for the Windows service executable that wraps and runs target applications. |
| **Servy.Restarter.UnitTests** | Tests for the utility responsible for performing service restarts. |
| **Servy.Host.UnitTests** | Tests for the `Servy` service: request handling, caller authorization, pipe DACL rebuilds, and the bootstrap seam. |
| **Servy.Core.IntegrationTests** | Integration tests focusing on the interaction between core logic and external system dependencies. |
| **Servy.Infrastructure.IntegrationTests** | Integration tests for data persistence against a real SQLite database (schema initialization and Dapper execution). |
| **Servy.Service.IntegrationTests** | Integration tests for the full service lifecycle and process management behaviors. |
| **Servy.Host.IntegrationTests** | Integration tests that run the `Servy` service's named pipe listener for real (production pipe instances with the host's DACL, a SQLite repository, and the production `NamedPipesService` client); skipped when the run is not elevated. |
| **Servy.UI.IntegrationTests** | Integration tests for UI workflow orchestration and navigation logic. |
| **Servy.CLI.IntegrationTests** | Integration tests for the command-line interface against real CLI process execution. |
| **Servy.Testing** | A shared utility project containing common test utilities used by all other test projects. |

### Continuous Integration and Coverage

Every push to `main` and every pull request against `main` triggers the automated test workflow (`test.yml`) via GitHub Actions across an x64 and ARM64 matrix, alongside a manual `workflow_dispatch` entry point. Pull requests are additionally gated by `build.yml` (compilation) and `security.yml` (vulnerable-package scan). Coverage is uploaded only from pushes to `main` (and from manual runs that opt in), never from pull requests. Code coverage is measured across the solution's production projects - covering core libraries, infrastructure modules, UI components, and service wrappers - while excluding dedicated test suites (`-*.UnitTests;-*.IntegrationTests;-Servy.Testing`).

The workflow integrates with Codecov and Coveralls to provide a historical view of test health and coverage trends based on the primary x64 execution matrix node as the codebase evolves. This CI/CD pipeline ensures that merged changes are continuously validated against the project's quality baseline, maintaining the stability and reliability expected of the platform.

## Contributing

This architecture documentation is part of the open-source Servy project. Contributions to improve the documentation or codebase are welcome through GitHub issues and pull requests.

For more information about using Servy, see the main [README](https://github.com/aelassas/servy/blob/main/README.md) file.

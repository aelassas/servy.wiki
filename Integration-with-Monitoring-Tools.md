## Table of Contents

1. [Introduction](#introduction)
1. [Supported Integrations](#supported-integrations)
1. [CLI Example: Integrating with CI/CD Pipeline](#cli-example-integrating-with-cicd-pipeline)
1. [Heartbeat URL & Out-of-Band Pings](#heartbeat-url--out-of-band-pings)
   1. [Configuration Parameters](#configuration-parameters)
   1. [Operational Execution Rules](#operational-execution-rules)
   1. [Integrating with Healthchecks.io](#integrating-with-healthchecksio)

## Introduction

Servy can be integrated with external monitoring and automation tools to streamline service management, alerting, and CI/CD workflows. This allows you to track service health, logs, and lifecycle events in enterprise environments.

## Supported Integrations

- **Healthchecks.io & Uptime Monitoring Services (Uptime Kuma, Pingdom, Better Stack)**
  - Transmit asynchronous HTTP GET pings over out-of-band channels directly to your monitoring endpoint.
  - Automatically report service startup, healthy periodic checks, and failure/recovery signals using extended lifecycle flags (`/start`, `/fail`).

- **Jenkins, TeamCity, Azure DevOps, GitHub Actions**  
  - Use the **Servy CLI** to install, start, stop, or uninstall services as part of your CI/CD pipelines.  
  - Automate deployment of services with pre-launch scripts, environment variables, and dependencies.  
  - See the full guide: [Servy Automation & CI/CD](https://github.com/aelassas/servy/wiki/Servy-Automation-&-CI-CD)

- **Prometheus & Grafana**  
  - Health check events are written in **Windows Event Viewer**, which can be scraped or exported for monitoring.  
  - Example log entries:  
    ```
    [MyApp] Health monitoring started.
    [MyApp] Health check failed (1/3).
    [MyApp] Health check failed (2/3).
    [MyApp] Health check failed (3/3). Initiating recovery.
    [MyApp] Started child process with PID: 17852
    ```
  - You can use these events to visualize uptime, restart counts, and service health in Grafana or other dashboards.

- **Alerting Tools**  
  - Servy supports [Service Event Notifications](https://github.com/aelassas/servy/wiki/Service-Event-Notifications) for Windows toast notifications and email alerts when a service fails.  
  - This ensures users or administrators are immediately notified without constantly monitoring the service.  
  - For custom alerting, you can trigger scripts that integrate with Slack, Teams, or other messaging platforms.

- **Windows Event Viewer / SIEM**  
  - All important service events are logged in Windows Event Viewer.  
  - Integrate with SIEM tools (Splunk, ELK, Graylog) for centralized log aggregation and alerting.

## CLI Example: Integrating with CI/CD Pipeline

```powershell
.\servy-cli install `
  --name="MyNodeApp" `
  --description="Node.js API Service" `
  --path="C:\Program Files\nodejs\node.exe" `
  --startupDir="C:\Apps\MyNodeApp" `
  --params="C:\Apps\MyNodeApp\server.js" `
  --startupType="Automatic" `
  --enableHealth `
  --heartbeatInterval="10" `
  --maxFailedChecks="3" `
  --recoveryAction="RestartService" `
  --stdout="C:\Logs\MyNodeApp_stdout.log" `
  --stderr="C:\Logs\MyNodeApp_stderr.log" `
  --enableSizeRotation `
  --rotationSize="10"
```

**Tip:** Use Servy CLI in your CI/CD scripts to deploy services reliably, monitor their health, and integrate with enterprise monitoring and alerting tools.

For alerts, see [Service Event Notifications](./Service-Event-Notifications).

## Heartbeat URL & Out-of-Band Pings

Servy allows services to send out-of-band diagnostic heartbeat pings to external uptime and health monitoring platforms (such as [healthchecks.io](https://healthchecks.io/), Uptime Kuma, or Pingdom) via HTTP/HTTPS GET requests.

### Configuration Parameters

* **Heartbeat URL**: Optional string. An absolute HTTP/HTTPS URL (e.g., `https://hc-ping.com/your-uuid`) used for sending out-of-band diagnostic heartbeat pings to external monitoring services.
* **Heartbeat URL Timeout**: Optional integer, default is `10` seconds (range: `2`–`30` seconds). Maximum request context timeout for external heartbeat URL HTTP GET pings.
* **Heartbeat URL Flags**: Optional switch/boolean. Enables extended operational lifecycle state tracking flags (`/start`, `/fail`) appended to the Heartbeat URL. When enabled, Servy appends `/start` when the service starts up and `/fail` if recovery fails or a process crash occurs.

### Operational Execution Rules

When `HeartbeatUrl` is configured and health monitoring is enabled, Servy transmits asynchronous HTTP GET pings to the configured external endpoint according to the following rules:

* **Service Lifecycle Start:** Inside the startup sequence, if extended flags are enabled (`EnableHeartbeatUrlFlags`), Servy appends `/start` to the `HeartbeatUrl` and fires `EmitHeartbeatPing(HeartbeatUrl + "/start", timeout)` (e.g., `https://hc-ping.com/your-uuid/start`).
* **Health Check Loop Pass:** Whenever an internal health check executes successfully and detects a healthy running process, Servy pings the exact base `HeartbeatUrl` and fires `EmitHeartbeatPing(HeartbeatUrl, timeout)` (e.g., `https://hc-ping.com/your-uuid`).
* **Health Check Loop Fail / Process Crash:** Right before triggering configured recovery actions, upon process crash, or when all restart attempt quotas have been exhausted, if extended flags are enabled (`EnableHeartbeatUrlFlags`), Servy appends `/fail` to the `HeartbeatUrl` and fires `EmitHeartbeatPing(HeartbeatUrl + "/fail", timeout)` (e.g., `https://hc-ping.com/your-uuid/fail`).

### Integrating with Healthchecks.io

To integrate a Servy-managed Windows service with [healthchecks.io](https://healthchecks.io/):

1. **Create a Check in Healthchecks.io:**
   - Set the check interval to match or slightly exceed your Servy `--heartbeatInterval` (e.g., every 60 seconds with a 20-second grace period).
   - Copy your check's unique ping URL (e.g., `https://hc-ping.com/5f8c8d82-3d2d-4b82-9f0a-123456789abc`).

2. **Configure Servy with CLI Flags:**
   ```powershell
   .\servy-cli install `
     --name="MyWorkerService" `
     --path="C:\Services\MyWorker.exe" `
     --enableHealth `
     --heartbeatInterval="60" `
     --maxFailedChecks="3" `
     --recoveryAction="RestartService" `
     --heartbeatUrl="https://hc-ping.com/5f8c8d82-3d2d-4b82-9f0a-123456789abc" `
     --heartbeatUrlTimeoutSeconds="10" `
     --enableHeartbeatUrlFlags
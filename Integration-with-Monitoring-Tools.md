## Table of Contents

1. [Introduction](#introduction)
1. [Supported Integrations](#supported-integrations)
1. [CLI Example: Integrating with CI/CD Pipeline](#cli-example-integrating-with-cicd-pipeline)


## Introduction

Servy can be integrated with external monitoring and automation tools to streamline service management, alerting, and CI/CD workflows. This allows you to track service health, logs, and lifecycle events in enterprise environments.

## Supported Integrations

- **Jenkins, TeamCity, Azure DevOps, GitHub Actions**  
  - Use the **Servy CLI** to install, start, stop, or uninstall services as part of your CI/CD pipelines.  
  - Automate deployment of services with pre-launch scripts, environment variables, and dependencies.  
  - See the full guide: [Servy Automation & CI/CD](https://github.com/aelassas/servy/wiki/Servy-Automation-&-CI-CD)

- **Prometheus & Grafana**  
  - Health check events are written in **Windows Event Viewer**, which can be scraped or exported for monitoring.  
  - Example log entries:  
    ```
    [MyApp] Health monitoring started.
    [MyApp] Recovery enabled, child process exited. Restart logic expected.
    [MyApp] Health check failed (1/1). Child process is not running.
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

For alerts, see [Service Event Notifications](https://github.com/aelassas/servy/wiki/Service-Event-Notifications).

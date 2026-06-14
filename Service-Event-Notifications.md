## Table of Contents

1.  [Introduction](#introduction)
2.  [Requirements](#requirements)
3.  [Setup Toast Notifications via Task Scheduler](#setup-toast-notifications-via-task-scheduler)
4.  [Manual Notification (Optional)](#manual-notification-optional)
5.  [Email Notifications](#email-notifications)
6.  [Limitations](#limitations)
7.  [Tips](#tips)
8.  [Troubleshooting](#troubleshooting)

## Introduction

Servy can notify users when a managed service fails by showing interactive Windows toast notifications or sending an email. This allows administrators to be immediately aware of service crashes or health check failures without constantly monitoring the application interface.

## Requirements

### Common
* Servy must be installed and running.
* Access to the Windows Application Event Log.
* PowerShell execution policy must allow running scripts. If restricted, run `Set-ExecutionPolicy RemoteSigned` from an elevated session.

### For Toast notifications (`ServyFailureNotification.ps1`)
* Windows 10 or 11, Windows Server 2016+
* PowerShell 5.1+ (Windows Runtime toast APIs)

### For Email notifications (`ServyFailureEmail.ps1`)
* Windows 7 SP1+ / Windows Server 2008 R2+
* PowerShell 5.1+ (`Get-WinEvent`)
* SMTP relay reachable from the host

## Setup Toast Notifications via Task Scheduler

1.  Install Servy as usual.
2.  Ensure the notification script exists at:
    ```text
    %ProgramFiles%\Servy\taskschd\ServyFailureNotification.ps1 
    ```
3.  Import the Scheduled Task:
      * Open **Task Scheduler**.
      * Click **Import Task…** from the right-hand Actions pane.
      * Navigate to and select:
        ```text
        %ProgramFiles%\Servy\taskschd\ServyFailureNotification.xml
        ```
      * In the **General Tab**:
          * Ensure **"Run only when user is logged on"** is selected (Toasts cannot render if the user is not logged into an active desktop session).
          * Check **"Run with highest privileges"** to ensure the script has permission to read the Event Log.

Once configured, Windows will automatically trigger this task whenever Servy writes a new Error event to the Application log.

> [!IMPORTANT]
> If you are using the portable version of Servy, you must edit `ServyFailureNotification.xml` and replace `{SERVY_INSTALL_PATH}` with the absolute path to the directory containing your Servy executable.

## Manual Notification (Optional)

You can test or run the notification script manually in a PowerShell window:
```powershell
& "C:\Program Files\Servy\taskschd\ServyFailureNotification.ps1"
```

The script will automatically parse the Event Log for the latest Servy errors and display a toast containing the service name and the specific error message.

## Email Notifications

For server environments where users may not have an active desktop session, Servy can be configured to send email notifications.

1.  Install Servy as usual.

2.  Configure your SMTP settings by editing `%ProgramFiles%\Servy\taskschd\smtp-config.xml`:

    ```xml
    <?xml version="1.0" encoding="UTF-8"?>
        <SmtpConfig>
        <Server>smtp.example.com</Server>
        <Port>587</Port>
        <UseSsl>true</UseSsl>
        <TimeoutMs>30000</TimeoutMs>
        <From>servy.notifications@example.com</From>
        <To>admin1@example.com;admin2@example.com</To>
    </SmtpConfig>
    ```

3.  To avoid hardcoding passwords in plaintext, the email script requires an encrypted XML credential file. Open PowerShell as Administrator and run the following block:

    ```powershell
    $targetDir = "C:\Program Files\Servy\taskschd"
    cd $targetDir
    $cred = Get-Credential
    $cred | Export-Clixml -Path (Join-Path $targetDir "smtp-cred.xml")
    ```

> [!IMPORTANT]
> **CRITICAL SECURITY NOTE:** Windows encrypts this XML file using the Data Protection API (DPAPI). This means the file can **only be decrypted by the exact user account that created it**. You must run the `Get-Credential` command while logged in as the same user account that will run the Scheduled Task. If the task runs as `SYSTEM`, you must generate the credentials as `SYSTEM`.

### Generating credentials as SYSTEM

If your Scheduled Task runs as `NT AUTHORITY\SYSTEM` (the default for "Run whether user is logged on or not" + "Run with highest privileges"), you must generate `smtp-cred.xml` from a SYSTEM-context PowerShell session. The recommended approach is via [PsExec](https://learn.microsoft.com/sysinternals/downloads/psexec):

```powershell
# From an elevated admin prompt, after downloading PsExec:
psexec.exe -i -s powershell.exe

# In the new SYSTEM-context window (verify with: whoami → "nt authority\system"):
$targetDir = "C:\Program Files\Servy\taskschd"
$cred = Get-Credential
$cred | Export-Clixml -Path (Join-Path $targetDir "smtp-cred.xml")
```

If you cannot use PsExec, change the Scheduled Task to run under a dedicated service account instead - that account can then generate `smtp-cred.xml` from its own logon session.

4.  Import the Scheduled Task:

      * Open **Task Scheduler**.
      * Click **Import Task…**
      * Select:
        ```text
        %ProgramFiles%\Servy\taskschd\ServyFailureEmail.xml
        ```
      * In the **General Tab**:
          * Select **"Run whether user is logged on or not"**.
          * Check **"Run with highest privileges"**.
          * Ensure the user specified in the security options matches the user who generated `smtp-cred.xml` in Step 3.

> [!IMPORTANT]
> If you are using the portable version of Servy, you must edit `ServyFailureEmail.xml` and replace `{SERVY_INSTALL_PATH}` with the absolute path to the directory containing your Servy executable.

## Limitations

* **Interactive Session Required:** Toast notifications operate strictly in the user context (Session 1+). They will not appear if the task is run as `SYSTEM` (Session 0) or if the user is completely logged out.
* **Event Log Dependency:** The Task Scheduler triggers are bound to the Windows Event Log. Notifications will only fire for events logged specifically by the "Servy" source with an Error level.
* **Credential Portability:** The `smtp-cred.xml` file cannot be copied to another machine or used by another user account without being regenerated.

## Tips

* **State Tracking:** The PowerShell scripts maintain a `.dat` timestamp file (e.g., `last-processed-toast.dat`) in the `taskschd` directory to ensure they do not send duplicate alerts for the same error. If you need to test the notification pipeline, delete this file. **Note:** Only the single most recent error will be processed on the next run; older unread errors will be dropped to prevent alert floods. To replay history, set the file's contents to a timestamp older than the events you want to see (in ISO 8601 `o` format, e.g. `2026-01-01T00:00:00.0000000Z`).
* **Customization:** You can safely edit the `.ps1` scripts to customize the toast notification titles, icons, or email HTML bodies to fit your organization's monitoring standards.
* **Defense in Depth:** Combine both Toast and Email notifications. Toasts are great for developers working locally, while emails ensure server administrators never miss an alert.

## Troubleshooting

* **Symptom:** Emails are never sent, and the fallback log (`ServyFailureEmail.log`) shows `"Key not valid for use in specified state"` or a similar `CryptographicException`.
  * **Cause:** This indicates the `smtp-cred.xml` credential file was encrypted by a different Windows account than the Scheduled Task's Run-As identity. 
  * **Fix:** Refer to the [Generating credentials as SYSTEM](#generating-credentials-as-system) section to regenerate the credential file using the exact user context configured in the task.
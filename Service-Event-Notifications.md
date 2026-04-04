## Table of Contents

1. [Introduction](#introduction)
1. [Requirements](#requirements)
1. [Setup Toast Notifications via Task Scheduler](#setup-toast-notifications-via-task-scheduler)
1. [Manual Notification (Optional)](#manual-notification-optional)
1. [Email Notifications](#email-notifications)
1. [Limitations](#limitations)
1. [Tips](#tips)

## Introduction

Servy can notify users when a managed service fails by showing Windows toast notifications or sending an email. This allows users to be immediately aware of service failures without constantly monitoring the application.

## Requirements

- Windows 10 or 11, Windows Server  
- User must be **logged in** for toast notifications to appear  
- Servy must be installed  
- PowerShell execution policy allows running scripts (`RemoteSigned` or `Bypass`)  

## Setup Toast Notifications via Task Scheduler

1. Install Servy as usual  
1. Ensure the notification script exists:  
   ```
   %ProgramFiles%\Servy\taskschd\ServyFailureNotification.ps1
   ```
   This script shows toast notifications for service failures  
1. Import the Scheduled Task:  
   - Open Task Scheduler  
   - Click **Import Task…** 
   - Select: 
   ```
   %ProgramFiles%\Servy\taskschd\ServyFailureNotification.xml
   ``` 

Once configured, whenever Servy writes an Error event to the Application log, Windows will trigger the task and the user will see a toast notification.

## Manual Notification (Optional)

You can also run the notification script manually in a PowerShell window:

`%ProgramFiles%\Servy\taskschd\ServyFailureNotification.ps1`

The script will automatically detect the **latest Servy error event** and show a toast with the **service name** and **error message**.

## Email Notifications

For environments where users may not be logged in, Servy can be configured to send **email notifications** on service failures:  

- This requires setting up SMTP settings in Servy  
- Email notifications are reliable even when no user is logged in  

To setup email notifications in case of service failures, proceed as follows:

1. Install Servy as usual  
1. Ensure the email notification script exists and configure your SMTP settings:  
   ```
   %ProgramFiles%\Servy\taskschd\ServyFailureEmail.ps1
   ```
   This script sends an email in case of service failures.
   To configure your SMTP settings, open this script file, set your SMTP settings:
   ```powershell
    # ---------------------------------------------------------------
    # IMPORTANT: These are placeholder values. Replace them before use.
    # For production environments, consider using encrypted credentials:
    #   $cred = Get-Credential
    #   $cred | Export-Clixml "C:\Secure\smtp-cred.xml"
    # Then load with:
    #   $cred = Import-Clixml "C:\Secure\smtp-cred.xml"
    # ---------------------------------------------------------------
    $smtpServer = "smtp.example.com"
    $smtpPort   = 587
    $smtpUser   = "username@example.com"
    $smtpPass   = "password"
    $from       = "servy.notifications@example.com"
    $to         = "admin@example.com"
   ```
   Make sure your SMTP settings are working, save and close the script file.
1. Import the Scheduled Task:  
   - Open Task Scheduler  
   - Click **Import Task…** 
   - Select: 
   ```
   %ProgramFiles%\Servy\taskschd\ServyFailureEmail.xml
   ```
   In General Tab:
    * Select Run whether user is logged on or not
    * Check Run with highest privileges if needed

Once configured, whenever Servy writes an Error event to the Application log, Windows will send an email notification.

## Limitations

- Interactive session required: Toast notifications only appear if the user is logged in  
- Task Scheduler: Must be set to "Run only when user is logged on" for toast notifications
- Event Log dependency: Notifications trigger only on Servy Error events (Level=2) written to the Application log  

## Tips

- You can **customize the toast script** if you want different titles or messages  
- Keep the PowerShell script paths consistent with the Scheduled Task  
- Combine with email notifications for maximum reliability

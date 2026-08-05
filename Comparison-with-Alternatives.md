## Table of Contents

1. [Introduction](#introduction)
1. [Comparison Table](#comparison-table)

## Introduction

When it comes to running applications as Windows services, the most common tools are NSSM, WinSW, and now Servy:

* NSSM: lightweight but dated, providing only basic service wrapping functionality.
* WinSW: XML-driven and widely used in Jenkins, but not actively maintained and lacks modern management features.
* Servy: a modern open-source alternative designed for professional use. It offers a real-time GUI, a full-featured CLI and PowerShell module for automation and scripting, advanced `stdout`/`stderr` logging with rotation, health monitoring with automatic recovery, service event notifications via Windows toast or email, support for pre-launch scripts, service dependencies, and seamless integration into CI/CD pipelines.

Servy provides both the flexibility for advanced users and the simplicity for those who prefer graphical management, making it a complete and reliable solution for running and monitoring Windows services.

## Comparison Table

The table below shows a comparison of Servy, NSSM and WinSW.

Feature | Servy | NSSM | WinSW
-- | -- | -- | --
GUI Management | ✅ Real-time monitoring and config | ⚪ Basic installer GUI | ❌ No GUI
CLI / Automation | ✅ PowerShell, CLI and CI/CD support | ✅ CLI | ✅ CLI only
Pre/Post Launch Hooks | ✅ Advanced with retries and timeouts | ❌ | ⚪ Basic
Pre/Post Stop Hooks | ✅ Advanced pulsed cleanup | ❌ | ❌
Performance Tracking | ✅ Real-time CPU and RAM graphs | ❌ | ❌
Service Accounts | ✅ System, Domain, AD, and gMSA support | ⚪ Limited | ⚪ Limited
Logging and Rotation | ✅ Advanced size and date rotation | ⚪ Basic | ⚪ Basic
Live Console Preview | ✅ Real-time stdout and stderr streaming | ❌ | ❌
Dependencies Preview | ✅ Advanced with statuses | ❌ | ❌
Process Tree Safety | ✅ Graceful Stop, Ctrl+C, Force Kill | ⚪ Basic | ⚪ Basic
Zombie Prevention | ✅ Recursive tree cleanup | ❌ | ❌
Health and Recovery | ✅ Built-in monitoring and auto-restart | ❌ | ⚪ Limited
Heartbeat Ping URL | ✅ Out-of-band pings with `/start` & `/fail` flags | ❌ | ❌
Notifications | ✅ Windows OS alerts and Email | ❌ | ❌
Config Portability | ✅ Export and Import (XML/JSON) | ❌ | ❌
Actively Maintained | ✅ Yes | ❌ No (Inactive) | ❌ No (Inactive)


Servy is designed for professionals who need reliable, monitored, and fully configurable Windows services, combining a GUI, CLI, logging, notifications, and advanced lifecycle management. NSSM and WinSW are suitable for lightweight service wrapping, but lack monitoring, alerts, and professional-grade management features.

* NSSM: lightweight, but unmaintained and limited in features.
* WinSW: open-source, not actively maintained, relies on XML configs and lacks monitoring or GUI.

Servy fills the gap by providing a modern, free, open-source alternative with both developer and enterprise-grade features.

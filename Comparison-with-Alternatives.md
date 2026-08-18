## Table of Contents

1. [Introduction](#introduction)
1. [Comparison Table](#comparison-table)

## Introduction

When it comes to running applications as Windows services, the most common tools are NSSM, WinSW, and now Servy:

* NSSM: lightweight but dated, providing only basic service wrapping functionality.
* WinSW: XML-driven and widely used in Jenkins, but not actively maintained and lacks modern management features.
* Servy: an open-source alternative providing a real-time GUI, full CLI and PowerShell modules, advanced `stdout`/`stderr` log rotation, automated health recovery, and event notifications.

Servy provides the flexibility that advanced users expect while remaining straightforward for those who prefer a graphical UI. It is a practical option for running and monitoring Windows services with a full set of management and monitoring features.

## Comparison Table

The table below shows a comparison of Servy, NSSM and WinSW.

| Feature | Servy | NSSM | WinSW |
| -- | -- | -- | -- |
| GUI Management | ✅ Real-time monitoring and config | ⚪ Basic installer GUI | ❌ No GUI |
| CLI / Automation | ✅ PowerShell, CLI and CI/CD support | ✅ CLI | ✅ CLI only |
| Pre/Post Launch Hooks | ✅ Advanced with retries and timeouts | ❌ | ⚪ Basic |
| Pre/Post Stop Hooks | ✅ Advanced pulsed cleanup | ❌ | ❌ |
| Performance Tracking | ✅ Real-time CPU and RAM graphs | ❌ | ❌ |
| CPU Affinity| ✅ Advanced | ❌ | ❌ |
| Service Accounts | ✅ System, Domain, AD, and gMSA support | ⚪ Limited | ⚪ Limited |
| Logging and Rotation | ✅ Advanced size and date rotation | ⚪ Basic | ⚪ Basic |
| Live Console Preview | ✅ Real-time stdout and stderr streaming | ❌ | ❌ |
| Dependencies Preview | ✅ Advanced with statuses | ❌ | ❌ |
| Process Tree Safety | ✅ Graceful Stop, Ctrl+C, Force Kill | ⚪ Basic | ⚪ Basic |
| Zombie Prevention | ✅ Recursive tree cleanup | ❌ | ❌ |
| Health and Recovery | ✅ Built-in monitoring and auto-restart | ❌ | ⚪ Limited |
| Heartbeat Ping URL | ✅ Out-of-band pings with `/start` & `/fail` flags | ❌ | ❌ |
| Notifications | ✅ Windows OS alerts and Email | ❌ | ❌ |
| Config Portability | ✅ Export and Import (XML/JSON) | ❌ | ❌ |
| Actively Maintained | ✅ Yes | ❌ No (Inactive) | ❌ No (Inactive) |

Servy is designed for teams that need reliable, monitored, and configurable Windows services. It combines a GUI, CLI, logging, notifications, and lifecycle management in one tool. NSSM and WinSW are still useful for lightweight service wrapping, but they do not offer the same level of operational visibility or management features.

* NSSM: lightweight, but unmaintained and limited in features.
* WinSW: open-source, not actively maintained, relies on XML configs and lacks monitoring or GUI.

Servy fills the gap by providing a modern, free, open-source alternative with both developer and enterprise-grade features.

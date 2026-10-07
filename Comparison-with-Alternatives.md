## Table of Contents

1. [Introduction](#introduction)
1. [Comparison Table](#comparison-table)

## Introduction

When it comes to running applications as Windows services, the most common tools are NSSM, WinSW, and now Servy:

* NSSM: lightweight but dated, providing only basic service wrapping functionality.
* WinSW: open-source and XML-driven, widely used in Jenkins, but not actively maintained and lacks modern management features.
* Servy: an open-source alternative providing a real-time GUI, full CLI and PowerShell modules, advanced `stdout`/`stderr` log rotation, automated health recovery, and event notifications.

Servy provides the flexibility that advanced users expect while remaining straightforward for those who prefer a graphical UI. It is a practical option for running and monitoring Windows services with a full set of management and monitoring features.

## Comparison Table

The table below shows a comparison of Servy, NSSM and WinSW.

Starting with v10.2, Servy provides enterprise-grade per-service isolation between custom accounts, machine-bound DPAPI and AES-256 authenticated encryption, and automated ACL and DACL hardening. All releases feature signed binaries, SBOMs, and continuous vulnerability scanning.

**Legend:** ✅ Full Support &nbsp;·&nbsp; ⚪ Partial / Basic Support &nbsp;·&nbsp; ❌ Not Supported

| Feature | Servy | NSSM | WinSW |
| --- | --- | --- | --- |
| GUI Management | ✅ Real-time monitoring and config | ⚪ Basic installer GUI | ❌ No GUI |
| CLI / Automation | ✅ PowerShell, CLI and CI/CD support | ✅ CLI | ✅ CLI only |
| Per-Service Security Isolation | ✅ 100% IPC proxy boundary | ❌ Shared trust boundary | ❌ Shared trust boundary |
| Encrypted Credentials & Configs | ✅ DPAPI, HKDF & AES-256 HMAC | ❌ Plaintext in registry | ⚪ Basic DPAPI in XML |
| Automated Directory & Binary Hardening | ✅ Zero-touch ACL & DACL rules | ❌ Inherits OS defaults | ❌ Manual ACLs required |
| Isolated Per-Service Log Folders | ✅ Isolated subfolders per service | ❌ Shared log paths | ❌ Shared log paths |
| Supply Chain Verification | ✅ Signed, SBOM & VirusTotal scanned | ❌ Unsigned / No SBOM | ⚪ Signed binaries |
| Pre/Post Launch Hooks | ✅ Advanced with retries and timeouts | ❌ No support | ⚪ Basic |
| Pre/Post Stop Hooks | ✅ Advanced pulsed cleanup | ❌ No support | ❌ No support |
| Performance Tracking | ✅ Real-time CPU and RAM graphs | ❌ No support | ❌ No support |
| CPU Affinity | ✅ Advanced | ❌ No support | ❌ No support |
| Service Accounts | ✅ System, Domain, AD, and gMSA support | ⚪ Limited | ⚪ Limited |
| Logging and Rotation | ✅ Advanced size and date rotation | ⚪ Basic | ⚪ Basic |
| Live Console Preview | ✅ Real-time stdout and stderr streaming | ❌ No support | ❌ No support |
| Dependencies Preview | ✅ Advanced with statuses | ❌ No support | ❌ No support |
| Process Tree Safety | ✅ Graceful Stop, Ctrl+C, Force Kill | ⚪ Basic | ⚪ Basic |
| Zombie Prevention | ✅ Recursive tree cleanup | ❌ No support | ❌ No support |
| Health and Recovery | ✅ Built-in monitoring and auto-restart | ❌ No support | ⚪ Limited |
| Heartbeat Ping URL | ✅ Out-of-band pings with `/start` & `/fail` flags | ❌ No support | ❌ No support |
| Notifications | ✅ Windows OS alerts, Email and WhatsApp | ❌ No support | ❌ No support |
| Config Portability | ✅ Export and Import (XML/JSON) | ❌ No support | ❌ No support |
| Actively Maintained | ✅ Yes | ❌ No (Inactive) | ❌ No (Inactive) |

Servy is designed for teams that need reliable, monitored, and configurable Windows services. It combines a GUI, CLI, logging, notifications, and lifecycle management in one tool. NSSM and WinSW are still useful for lightweight service wrapping, but they do not offer the same level of operational visibility or management features.

Servy fills the gap by providing a modern, free, open-source alternative with both developer and enterprise-grade features.

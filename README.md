# CertHorizon: Windows certificate expiry horizon scanner

> Ops teams get blindsided by expired local certificates that only surface during an outage. CertHorizon walks Windows certificate stores, classifies certificates by days remaining, extracts SAN DNS names, and returns CI-friendly exit codes before expiry becomes an incident.

**Stack:** PowerShell

**Status:** v0.13.0 development checkpoint (2024-08-30)

## Recent checkpoints
- v0.8.0 (2022-10-11): support JSON and CSV report formats in CLI
- v0.9.0 (2022-10-16): capture add alarm exit codes and NoFail switch for automation implementation notes in DEVLOG
- v0.10.0 (2023-12-19): add alarm exit codes and NoFail switch for automation
- v0.11.0 (2024-08-22): introduce CriticalDays horizon tier across module and CLI
- v0.12.0 (2024-08-24): record document CLI options with comment-based help for operators implementation notes in DEVLOG
- v0.13.0 (2024-08-30): refine document CLI options with comment-based help for operators implementation notes in DEVLOG

## Next milestone
- v0.14.0: document CLI options with comment-based help for operators

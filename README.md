# CertHorizon: Windows certificate expiry horizon scanner

> Ops teams get blindsided by expired local certificates that only surface during an outage. CertHorizon walks Windows certificate stores, classifies certificates by days remaining, extracts SAN DNS names, and returns CI-friendly exit codes before expiry becomes an incident.

**Stack:** PowerShell

**Status:** v0.16.0 development checkpoint (2025-11-11)

## Recent checkpoints
- v0.11.0 (2024-08-22): introduce CriticalDays horizon tier across module and CLI
- v0.12.0 (2024-08-24): record document CLI options with comment-based help for operators implementation notes in DEVLOG
- v0.13.0 (2024-08-30): refine document CLI options with comment-based help for operators implementation notes in DEVLOG
- v0.14.0 (2025-10-22): document CLI options with comment-based help for operators
- v0.15.0 (2025-10-26): polish add Pester-free certificate expiry assertions using self-signed certs implementation notes in DEVLOG
- v0.16.0 (2025-11-11): expand add Pester-free certificate expiry assertions using self-signed certs implementation notes in DEVLOG

## Next milestone
- v0.17.0: add Pester-free certificate expiry assertions using self-signed certs

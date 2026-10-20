# CertHorizon: Windows certificate expiry horizon scanner

> Ops teams get blindsided by expired local certificates that only surface during an outage. CertHorizon walks Windows certificate stores, classifies certificates by days remaining, extracts SAN DNS names, and returns CI-friendly exit codes before expiry becomes an incident.

**Stack:** PowerShell

**Status:** v0.19.0 development checkpoint (2026-10-20)

## Recent checkpoints
- v0.14.0 (2025-10-22): document CLI options with comment-based help for operators
- v0.15.0 (2025-10-26): polish add Pester-free certificate expiry assertions using self-signed certs implementation notes in DEVLOG
- v0.16.0 (2025-11-11): expand add Pester-free certificate expiry assertions using self-signed certs implementation notes in DEVLOG
- v0.17.0 (2026-09-27): add Pester-free certificate expiry assertions using self-signed certs
- v0.18.0 (2026-10-17): normalize, dedupe, and ordinal-sort SAN DNS names with extension guard
- v0.19.0 (2026-10-20): summarize extend tests for deduped sorted SANs, critical overrides, and wider horizons implementation...

## Next milestone
- v0.20.0: extend tests for deduped sorted SANs, critical overrides, and wider horizons

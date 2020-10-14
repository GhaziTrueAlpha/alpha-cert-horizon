# CertHorizon: Windows certificate expiry horizon scanner

> Ops teams get blindsided by expired local certificates that only surface during an outage. CertHorizon walks Windows certificate stores, classifies certificates by days remaining, extracts SAN DNS names, and returns CI-friendly exit codes before expiry becomes an incident.

**Stack:** PowerShell

**Status:** v0.5.0 development checkpoint (2020-10-14)

## Recent checkpoints
- v0.1.0 (2019-11-04): bootstrap CertHorizon module with SAN DNS name extraction
- v0.2.0 (2020-07-26): add ConvertTo-CertRow row projection with basic expiry classification
- v0.3.0 (2020-08-06): outline walk certificate store roots and aggregate expiry rows implementation notes in DEVLOG
- v0.4.0 (2020-10-03): walk certificate store roots and aggregate expiry rows
- v0.5.0 (2020-10-14): tighten add CertHorizon CLI entrypoint with sorted table output implementation notes in DEVLOG

## Next milestone
- v0.6.0: add CertHorizon CLI entrypoint with sorted table output

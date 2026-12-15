# CertHorizon: Windows certificate expiry horizon scanner

Ops teams get blindsided by expired local certificates that only surface during an outage. CertHorizon walks Windows certificate stores, classifies certificates by days remaining, extracts SAN DNS names, and returns CI-friendly exit codes before expiry becomes an incident.

**Stack:** PowerShell  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Enumerates LocalMachine and CurrentUser stores including nested certificate stores
- Classifies certificates as Pending, Expired, Critical, Warning, or Ok with configurable horizons
- Emits table, JSON, or CSV output with subject, issuer, SAN DNS names, and days left
- Exit codes 2 (expired) and 1 (critical) for scheduled-task or pipeline alerting

## Quick start
```bash
pwsh ./CertHorizon.ps1 -ThresholdDays 21 -Format Json; pwsh ./tests/CertHorizon.Tests.ps1
```

## Project layout
- `CHANGELOG.md`
- `CertHorizon.ps1`
- `LICENSE`
- `README.md`
- `VERSION`
- `docs/DEVLOG.md`
- `src/CertHorizon.psm1`
- `tests/CertHorizon.Tests.ps1`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders

# Progress

Legend: [x] done · [ ] to do · `NEEDS-MAC` needs Xcode or a device to verify · `CI` verified only by CI

## M0 Repo and scaffolding
- [x] Repo layout, `.gitignore`, README
- [x] HANDOFF, PROGRESS, ARCHITECTURE, DECISIONS, SUPERPROMPT docs
- [x] CI workflow (LogLensKit `swift test` on Linux)
- [x] LogLensKit models: `SecurityAlert`, `Severity`, `RemediationStep`, `Tenant`, `Device`, `RiskReport`, `DataSource`
- [x] `APIClient` protocol + `MockAPIClient` + fixtures (`MockData`)
- [x] UK formatting + plain-English helpers
- [ ] `swift test` green — `CI` (written on Windows with no Swift toolchain; first run is in GitHub Actions)
- [ ] Repo visibility: superprompt says private, repo appears public — Everald to decide

## M1 iOS shell on mock data
- [ ] XcodeGen project, tab bar, design system, mock data
- [ ] Builds in CI (macOS runner)
- [ ] `NEEDS-MAC` run on simulator; check dark mode and Dynamic Type

## M2 Alerts feed and detail
- [ ] Filters, pull to refresh, detail screen, step completion, resolve/snooze, Get expert help stub, SwiftData cache

## M3 Weekly risk report
## M4 Backend MVP
## M5 Wire iOS to backend
## M6 Onboarding and Microsoft 365 connect
## M7 Push notifications
## M8 MSP mode
## M9 Trial and billing UI
## M10 Hardening and TestFlight (`NEEDS-MAC`)

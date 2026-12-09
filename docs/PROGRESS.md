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

## M1 iOS shell on mock data (merged, PR #1)
- [x] XcodeGen `project.yml`, Makefile, Swift 6 strict concurrency
- [x] Tab bar: Alerts, Report, Devices, Settings, all on `MockAPIClient`
- [x] Design system: accent, spacing, severity colours/badges, risk band colours, shared `LoadableView` (loading / error + retry / empty)
- [x] Report: risk gauge, 5-week trend (Swift Charts), top risks, Cyber Essentials hints
- [x] Settings: business picker (groundwork for M8), plan + monthly cost, connected services status
- [x] App unit tests (`AppModelTests`), SwiftUI previews on every screen
- [x] Builds and tests pass in CI (macOS runner) — `CI`
- [ ] `NEEDS-MAC` or TestFlight device: check dark mode, Dynamic Type (AX5), VoiceOver labels

## M2 Alerts feed and detail
- [x] Filter by status and severity, "no alerts match" state, pull to refresh
- [x] Alert detail in the plain-English format (what happened, why it matters, how sure we are, do this now, technical details)
- [x] Step completion, mark as resolved, remind me later (1 hour / tomorrow 09:00 / 1 week), reopen
- [x] "Get expert help" stub
- [x] Open-alert count on the Alerts tab
- [x] Tests: `AlertActionsTests` (LogLensKit), `AlertsStoreTests` (app)
- [ ] SwiftData offline cache and offline banner — moved to M5 (see DECISIONS)

## M3 Weekly risk report
## M4 Backend MVP
## M5 Wire iOS to backend
## M6 Onboarding and Microsoft 365 connect
## M7 Push notifications
## M8 MSP mode
## M9 Trial and billing UI
## M10 Hardening and TestFlight
- [x] App icon (`tools/make_icon.py`), privacy manifest, export-compliance key
- [x] App Store Connect record, bundle ID, `testflight.yml` workflow, internal group "LogLens testers"
- [ ] Accessibility audit, App Store privacy labels, data retention settings

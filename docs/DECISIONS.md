# Decisions (ADR log)

| Date | Decision | Why |
|---|---|---|
| 2026-11-26 | Use repo `Everaldtah/LOGLENS-` instead of `Everaldtah/loglens`. | Repo already created by Everald and named in the session request. Note: it was readable without auth, so it appears to be **public**; the superprompt asks for private. Everald to confirm/change visibility. |
| 2026-11-26 | Alert model is named `SecurityAlert`, not `Alert`. | `Alert` clashes with `SwiftUI.Alert` in every view that imports both modules. |
| 2026-11-26 | Fixtures for the Swift package live in Swift code (`MockData.swift`), not JSON resources. | Avoids `Bundle.module` differences between Linux and Apple platforms; deterministic and type-checked. `fixtures/` at repo root will hold raw log events for backend rule tests (M4). |
| 2026-11-26 | UK date formatting is done manually with a Europe/London `Calendar`, not `DateFormatter`. | Deterministic output across macOS/iOS/Linux and safe under Swift 6 strict concurrency. |
| 2026-11-26 | Tests use XCTest. | Runs everywhere `swift test` runs, including the Linux CI container. |
| 2026-11-26 | On a failed refresh, screens keep showing the last loaded data instead of an error. | Avoids wiping a useful list when offline. M2 adds an "offline / last updated" banner so the user still knows. |
| 2026-11-26 | Business picker lives in Settings for now. | Lets the mock data for 3 tenants be explored; replaced by the proper tenant switcher in M8. |
| 2026-11-26 | Info.plist is generated (`GENERATE_INFOPLIST_FILE`), no plist file committed. | One less file to keep in sync; XcodeGen settings are the source of truth. |
| 2026-12-09 | Bundle ID is `com.everaldtah.loglens` (was the placeholder `uk.loglens.app`). | Matches Everald's other apps on the same Apple team (`com.everaldtah.*`) and was needed to create the App Store Connect record. It cannot be changed once builds are uploaded. |
| 2026-12-09 | App Store Connect record "LogLens" (id 6845265998, SKU `loglens-ios`, primary language English (U.K.)). | Needed before any TestFlight upload. Created in the App Store Connect website; the API cannot create app records. |
| 2026-12-09 | TestFlight builds are made by GitHub Actions (`testflight.yml`, run by hand), signed automatically with the App Store Connect API key. Build number = workflow run number. | No Mac is needed. Same pipeline as Everald's other apps. |
| 2026-12-09 | Alert edits are shown straight away and rolled back if saving fails (`AlertsStore.save`). | Ticking a step must feel instant; a failed save shows a message and restores the old state. |
| 2026-12-09 | SwiftData offline cache moved from M2 to M5. | With mock data only there is nothing to cache; it is built with `LiveAPIClient`, where it can be tested against real failures. |
| 2026-12-09 | Repo stays public for now. | macOS CI minutes are free on public repos and nothing secret is in the repo (signing keys are GitHub secrets). Everald to decide before backend work (M4). |

# Decisions (ADR log)

| Date | Decision | Why |
|---|---|---|
| 2026-11-26 | Use repo `Everaldtah/LOGLENS-` instead of `Everaldtah/loglens`. | Repo already created by Everald and named in the session request. Note: it was readable without auth, so it appears to be **public**; the superprompt asks for private. Everald to confirm/change visibility. |
| 2026-11-26 | Alert model is named `SecurityAlert`, not `Alert`. | `Alert` clashes with `SwiftUI.Alert` in every view that imports both modules. |
| 2026-11-26 | Fixtures for the Swift package live in Swift code (`MockData.swift`), not JSON resources. | Avoids `Bundle.module` differences between Linux and Apple platforms; deterministic and type-checked. `fixtures/` at repo root will hold raw log events for backend rule tests (M4). |
| 2026-11-26 | UK date formatting is done manually with a Europe/London `Calendar`, not `DateFormatter`. | Deterministic output across macOS/iOS/Linux and safe under Swift 6 strict concurrency. |
| 2026-11-26 | Tests use XCTest. | Runs everywhere `swift test` runs, including the Linux CI container. |
| 2026-11-26 | Info.plist is generated (`GENERATE_INFOPLIST_FILE`), no plist file committed. | One less file to keep in sync; XcodeGen settings are the source of truth. |

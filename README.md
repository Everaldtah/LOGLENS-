# LogLens

Plain-English threat detection for UK small businesses and the MSPs who look after them.

LogLens collects Microsoft 365 / Entra ID and Google Workspace logs, runs detection rules for phishing,
ransomware and account takeover, and turns findings into alerts that say what happened, why it matters
and exactly what to do next.

## Repository layout

| Path | What it is |
|---|---|
| `ios/` | iOS app (SwiftUI, iOS 17+). Project generated with XcodeGen. |
| `packages/LogLensKit/` | Shared Swift package: models, API client, mock data, formatting. Linux-testable. |
| `backend/` | FastAPI + PostgreSQL backend and detection rules (from milestone M4). |
| `fixtures/` | Realistic fake data. Never real customer data. |
| `docs/` | Handoff, progress, architecture and decisions. Start with `docs/HANDOFF.md`. |

## Running each part

### Shared package (any OS with Swift 6)

```sh
swift test --package-path packages/LogLensKit
```

### iOS app (macOS with Xcode 16+)

```sh
brew install xcodegen
cd ios
make gen      # generates LogLens.xcodeproj (not committed)
make build
make test
open LogLens.xcodeproj
```

The app currently runs entirely on mock data (`MockAPIClient`).

### Backend

Arrives in milestone M4. See `docs/PROGRESS.md`.

## Secrets

Never commit secrets. Copy `ios/Secrets.example.xcconfig` to `ios/Secrets.xcconfig` and
`backend/.env.example` to `backend/.env`, then fill them in locally. Both real files are git-ignored.

# Handoff

_Rewritten at the end of every session._

**Session:** 2026-11-26 · Windows laptop (no Swift, Xcode, Python or Docker available)
**Current branch:** `m1-ios-shell` (branched from `main` after the M0 commit)
**Last commit:** see `git log -1` (session handoff commit on `m1-ios-shell`)

## Done this session
- **M0** on `main`: repo layout, docs, `.gitignore`/`.gitattributes`, CI, `LogLensKit` (models, `APIClient`,
  `MockAPIClient`, realistic fixtures for 3 tenants, UK formatting, plain-English helpers) with XCTest suites.
- **M1** on `m1-ios-shell`: XcodeGen project, 4-tab SwiftUI shell on mock data, design system,
  shared loading/error/empty handling, report chart, settings with business picker, app unit tests.
- CI now has a macOS job that generates the project, builds and runs the app tests.

## Half-done / unverified
- **Nothing has been compiled yet.** It was written without a Swift toolchain. GitHub Actions is the first build.
  Expect a small number of compile fixes on the first run.
- `gh` CLI is not installed on this laptop, so no PR has been opened.

## Next 3 steps
1. Check the CI run on both branches; fix any compile or test failures.
2. Open PR `m1-ios-shell` → `main`, squash-merge when green. On the Mac: `cd ios && make gen && open LogLens.xcodeproj`,
   run on simulator, check dark mode and largest Dynamic Type.
3. Start **M2** (branch `m2-alerts-feed`): severity/status filters, alert detail screen in the plain-English format,
   step completion, resolve/snooze, "Get expert help" stub, SwiftData offline cache, offline banner.

## Open questions for Everald
- Repo `Everaldtah/LOGLENS-` appears to be **public**. The superprompt asks for private. Make it private?
- Bundle ID `uk.loglens.app` is a placeholder. Confirm the real one before M7 (push) / M10 (TestFlight).

## Commands you may need
```sh
# This laptop: install GitHub CLI for PRs
winget install --id GitHub.cli -e && gh auth login
# Mac
brew install xcodegen && cd ios && make gen && make test
```

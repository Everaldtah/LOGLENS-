# Handoff

_Rewritten at the end of every session._

**Session:** 2026-12-09 · Windows PC (no Xcode; GitHub Actions is the compiler)
**Current branch:** `main`
**Last commit:** see `git log -1` (session handoff commit)

## Done this session
- **M1** merged (PR #1). **M2** merged (PR #2): alert filters, plain-English detail screen, step completion,
  resolve / remind me later / reopen, "Get expert help" stub, open-alert badge, tests. CI green on Linux and macOS.
- App icon (`tools/make_icon.py`), privacy manifest, export-compliance key.
- Apple: bundle ID `com.everaldtah.loglens`, App Store Connect app **LogLens** (id 6845265998),
  internal TestFlight group "LogLens testers" with Everald as tester.
- **TestFlight build 0.1.0 (1) uploaded and ready for internal testing** (`testflight.yml`, run 48425529565).

## Half-done / unverified
- Not yet opened on a real iPhone. CI ran the unit tests on a simulator only; nobody has looked at the screens.
- Apple warning ITMS-90725 on the upload: built with the iOS 26.2 SDK (Xcode 26.3). Uploads need the iOS 27 SDK
  from April 2027. Not blocking today.

## Next 3 steps
1. Install from TestFlight on the iPhone; check dark mode, largest text size and VoiceOver on Alerts and the detail screen.
2. **M3**: finish the weekly report (actions completed, share as PDF).
3. **M4** backend MVP (FastAPI + Postgres). Needs a decision on hosting first (costs money: ask Everald).

## Open questions for Everald
- Repo is public. Make it private before backend work? (macOS CI minutes are free only while public.)
- Move the TestFlight workflow to an Xcode 27 runner before April 2027.

## Commands you may need
```sh
gh workflow run testflight.yml --ref main -f upload=true    # new TestFlight build (build number = run number)
python tools/make_icon.py                                   # redraw the app icon
```

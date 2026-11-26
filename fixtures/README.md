# Fixtures

Realistic but entirely fake data. Never put real customer logs, names or addresses here.

- IP addresses use documentation ranges only (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`).
- Email domains end in `.example`.
- App-side fixtures (tenants, alerts, reports, devices) live in
  `packages/LogLensKit/Sources/LogLensKit/Mock/MockData.swift` (see DECISIONS.md).
- Raw log events for backend rule tests (LL-001 to LL-008) will be added here in M4.

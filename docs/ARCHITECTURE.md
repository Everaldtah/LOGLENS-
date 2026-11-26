# Architecture

```mermaid
flowchart LR
    subgraph Customer
        M365[Microsoft 365 / Entra ID]
        GWS[Google Workspace]
    end
    subgraph Backend [backend/ - UK/EU region]
        ING[Ingestion workers] --> DB[(PostgreSQL)]
        DB --> RULES[Rule evaluator<br/>rules/*.yaml]
        RULES --> ALERTS[Alert builder<br/>plain-English templates]
        ALERTS --> DB
        API[FastAPI]
        PUSH[APNs sender]
    end
    M365 --> ING
    GWS --> ING
    DB --> API
    ALERTS --> PUSH
    subgraph Apps
        IOS[iOS app]
        MAC[macOS app - later]
        KIT[LogLensKit<br/>models + API client]
    end
    IOS --> KIT
    MAC --> KIT
    KIT -->|HTTPS| API
    PUSH --> IOS
```

## Key points

- **LogLensKit** is the single source of truth for client-side models. Backend Pydantic schemas mirror it
  (M4) and an OpenAPI spec is committed so both sides stay in step.
- **`APIClient` protocol** with `MockAPIClient` (fixtures, now) and `LiveAPIClient` (M5). The app picks one
  at launch from the environment switch (Mock / Local / Production).
- **Offline first:** the app caches alerts and reports in SwiftData (M2) and shows cached data when offline.
- **Plain-English alerts** are produced by deterministic templates on the backend. An optional LLM rewrite
  sits behind a feature flag and only ever sees redacted data.
- **Data minimisation:** only logs needed for detection, short retention, UK/EU hosting.

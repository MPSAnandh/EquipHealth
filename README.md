# EquipHealth

EquipHealth is an independent semiconductor equipment fleet monitoring and health management application designed to transform simulated equipment telemetry into equipment health information, actionable alerts, historical insights, and diagnostic support.

## Project Objectives

- Provide centralized equipment fleet visibility.
- Collect, validate, process, and store simulated equipment telemetry.
- Evaluate equipment health using configurable rules.
- Generate and manage equipment alerts.
- Visualize historical measurements and support diagnostic investigations.
- Provide secure, responsive desktop, tablet, and mobile interfaces.

## Planned Core Capabilities

| Capability | Description |
|---|---|
| Fleet monitoring | Equipment health, connectivity, and active alert summaries |
| Equipment management | Equipment registry, categories, and sensor definitions |
| Telemetry simulation | Independent Java simulator with normal and abnormal scenarios |
| Health evaluation | Configurable deterministic threshold rules |
| Alert management | Alert generation, deduplication, acknowledgement, and resolution |
| Historical analysis | Time-series charts and measurement filtering |
| Security | Session-based authentication and role-based authorization |

## Selected Technology Stack

| Layer | Technology |
|---|---|
| Frontend | Angular, TypeScript, HTML, CSS, Chart.js |
| Backend | Java, Spring Boot |
| Database | MySQL, InnoDB |
| Simulator | Independent Java application |
| Communication | REST-style HTTP JSON APIs, HTTP polling |
| Security | Spring Security, sessions, RBAC |
| Build and delivery | Maven, npm, Docker, GitHub Actions |
| Architecture | Modular monolith |

Exact dependency versions and hosting configuration are subject to compatibility verification.

## Conceptual Architecture

```mermaid
flowchart TD
    U[Authorized users] --> F[Angular frontend]
    F -->|HTTP JSON APIs| B[Spring Boot backend]
    S[Java equipment simulator] -->|Authenticated telemetry| B
    B --> D[(MySQL database)]
```

The frontend and simulator communicate with backend APIs. Neither accesses the database directly.

## Release Roadmap

| Release | Planned scope |
|---|---|
| V1.0 | Core equipment monitoring platform |
| V2.0 | Advanced diagnostics, maintenance, reliability analytics, and server-push updates |
| V3.0 | Statistical anomaly detection and experimental predictive intelligence |
| V4.0 | Industrial communication experiments and distributed fleet monitoring |

## Engineering Documentation

- [Problem Definition](docs/requirements/problem-definition.md)
- [Project Scope](docs/requirements/project-scope.md)
- [Technology Stack and Engineering Standards](docs/architecture/technology-stack.md)

## Implementation Status

The project is in the design stage. The capabilities, architecture, and release roadmap above describe planned implementation, not verified running features. Setup instructions, test evidence, and deployment details will accompany the implemented application.

## Project Boundaries

EquipHealth uses synthetic equipment configurations, measurements, thresholds, and fault scenarios. It does not control physical semiconductor equipment, execute manufacturing recipes, or provide certified industrial safety functions. Diagnostic and predictive results are illustrative, not validated maintenance procedures.

EquipHealth is an independent software project and does not reproduce proprietary manufacturer software or claim affiliation with any semiconductor equipment manufacturer.

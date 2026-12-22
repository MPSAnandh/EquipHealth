# EquipHealth — High-Level Design

| Field | Value |
|---|---|
| Document | EH-HLD-001 · version 0.2 |
| Status | Draft for review · 22 December 2026 |
| Repository path | `docs/architecture/high-level-design.md` |
| Reference snapshot | `139c213` |
| Scope | M01–M25 in one public release, using simulated equipment |
| Governing documents | EH-PS-001 v1.4, EH-TS-001 v1.4, EH-SRS-001 v1.2, EH-US-001 v1.2, EH-RTM-001 v1.2 |

## 1. Purpose

EquipHealth helps an engineer answer three questions. Which simulated equipment needs attention? What changed? What evidence supports the current assessment? The application captures telemetry, evaluates conditions, records alert transitions and presents a time-aligned history. It never controls physical equipment.

The requirements define acceptance. This document proposes implementation boundaries and the flow of one reading. All diagrams and examples describe intended behavior. Test results belong in the release evidence.

## 2. Architectural objectives

- Keep each accepted reading and its effects consistent, including during retries and restarts.
- Distinguish equipment operating state, connectivity and sensor health. Make missing evidence visible.
- Let an engineer trace an alert back to its sensor, rule version and measurement after raw telemetry expires.
- Keep synthetic experiments separate from deterministic alerts and maintenance decisions.

## 3. System context

The browser serves administrators, equipment engineers, maintenance engineers and fleet managers. A separate Java simulator represents two independently authenticated fleet sources. Both may produce readings with the same local identifier. The backend derives the source from a verified identity or a broker-enforced topic assignment.

```mermaid
flowchart TD
    UI["Angular browser client"] -->|HTTPS JSON| API["Spring Boot application"]
    API -->|Authorized SSE| UI
    SIM["Java simulator · sources A and B"] -->|Authenticated HTTP| API
    SIM -->|MQTT QoS 1| MQ["Eclipse Mosquitto"]
    MQ -->|Source-scoped topics| API
    API -->|Transactions and reads| DB[("Private MySQL InnoDB")]
    API -->|Protected metrics and logs| OPS["Operations"]
```

Only the backend accesses application data in MySQL. The browser reads committed state through authorized APIs. The simulator has no human session or administrative access.

## 4. Architecture style

Use a modular monolith. One Spring Boot deployment can coordinate ingestion, health and alerts in one database transaction. Business modules expose application operations and keep their persistence details private. The simulator runs independently so a failed source can be stopped and restarted without taking down the dashboard.

The trade-off is shared backend capacity. Bound ingestion queues and exports, and measure their effect on interactive reads before considering service separation.

## 5. Logical architecture

Transport adapters validate the message format and establish identity. Application services authorize operations and own transaction boundaries. Domain policies decide freshness, thresholds and alert transitions. Persistence adapters implement queries and enforce database invariants. A notification adapter publishes committed changes.

```mermaid
flowchart TD
    HTTP["HTTP adapter"] --> ING["Telemetry ingestion service"]
    MQTT["MQTT adapter"] --> ING
    ING --> REG["Registry and source authorization"]
    ING --> RULES["Connectivity and health policies"]
    RULES --> ALERT["Alert lifecycle"]
    ING --> TX["InnoDB transaction"]
    ALERT --> TX
    TX -->|Commit succeeds| PUSH["Notify authorized clients"]
    TX -->|Failure| FAIL["Rollback and classify failure"]
```

## 6. Module responsibilities

The following groups describe ownership. The module IDs remain the units of requirements traceability.

| Group | Modules | Responsibility |
|---|---|---|
| Fleet experience | M01, M11, M14, M15 | Fleet summaries, filtered details, accessible history and diagnostic timelines |
| Registry and rules | M02, M03, M08 | Stable equipment and sensor identities, units, assignments, versioned thresholds and deactivation |
| Source and ingestion | M04, M05, M24, M25 | Scenario generation, validation, duplicate protection and isolated delivery from two sources |
| Monitoring | M06, M07, M09, M10 | Liveness, health, active conditions, acknowledgement and resolution |
| Access and accountability | M12, M13, M19 | Sessions, role checks, administration and audit search |
| Maintenance and reporting | M16, M17, M18 | Work records, repair intervals, reliability calculations and bounded CSV exports |
| Live updates | M20 | Authorized change notifications, reconnect and polling fallback |
| Experiments | M21, M22, M23 | Statistical scores, model evaluation, version registration and compatible inference |

## 7. Frontend

Angular and TypeScript present the fleet list, equipment details, history, alerts, maintenance and administration. Preserve active filters when returning from an equipment detail view. Show last update, units and quality alongside values. Distinguish loading, empty, unavailable and stale data.

Test at 360, 768 and 1440 CSS pixels with keyboard navigation, visible focus, text status labels and accessible chart summaries. Target applicable WCAG 2.2 AA criteria. Evaluate the component and chart libraries before pinning them.

## 8. Backend

Spring MVC exposes resource-oriented JSON operations. Spring Security establishes browser sessions and protects requests. Use a separate authentication path for simulator submissions. Both transport adapters call the same ingestion operation. Return controlled validation and conflict responses with a correlation ID.

A scheduled operation checks connectivity at least every five seconds. A separate daily process removes expired telemetry in bounded batches. Coordinate scheduled writes with live ingestion so an older state cannot overwrite a newer one.

## 9. Equipment simulator

Generate seeded normal, warning, critical, interruption and recovery sequences. Keep the source identity, reading ID, measurement time and payload stable across retries. Include unit and quality. Send explicit timestamped operating-state messages independently of measurements. Reject invalid or regressive state changes.

Use separate credentials, retry budgets and queues for sources A and B. During an outage of A, continue processing B. Include delayed and conflicting messages as deliberate test fixtures.

## 10. Data and persistence

Use a private MySQL instance with InnoDB with versioned schema migrations. Proposed persistence tools include Spring Data JPA, Hibernate, Connector/J, HikariCP and Flyway, subject to compatibility checks. Separate schema migration privileges from the application's limited runtime privileges.

| Data group | Invariant and access pattern |
|---|---|
| Equipment, types, sensors, sources and assignments | Stable IDs and valid references. Deactivation preserves history and stops new ingestion. |
| Reading identity and telemetry | Enforce uniqueness on authenticated source plus reading ID. Store UTC measurement and receipt times separately. Index history by sensor and measurement time with a stable tie-breaker. |
| Current state | Preserve latest accepted measurement, last fresh receipt, current health, last known health and operating state separately. |
| Thresholds and alerts | Preserve rule identity across versions. Enforce one active condition per equipment sensor and rule. Retain transition history and the evidence needed to explain each alert. |
| Users, roles and audit | Keep human roles separate from machine identities. Keep searchable audit events append-only for at least 90 days. |
| Maintenance and models | Store explicit observation and repair intervals. Preserve model provenance and evaluation results separately from operational rules. |

**Proposed concurrency design.** Serialize state transitions for the affected equipment using a consistent lock order. Enforce reading identity with a unique key. Maintain an active-condition record keyed by sensor and rule, linked to a durable alert history. Resolve by closing the alert and removing its active entry atomically. Validate contention and rollback behavior in integration tests.

## 11. Communication

| Channel | Contract |
|---|---|
| Browser HTTPS | Session-authenticated JSON reads and authorized mutations with CSRF protection |
| Simulator HTTP | Scoped credentials, stable reading IDs, explicit acceptance, replay, conflict or rejection outcomes |
| MQTT | Authenticated Mosquitto, source-scoped publish permissions and QoS 1. Translate to the same reading model as HTTP. |
| Server-sent events (SSE) | Authorized change hints after commit. Clients fetch current state through the read API. |

Define paths, schemas, topic names and error codes in the API design. Measure HTTP request latency separately from MQTT publish-to-commit time.

## 12. Telemetry processing

1. Authenticate the source and check equipment assignment. Validate message structure and identify the reading.
2. For a retained identity, compare its original payload before applying the retention cutoff. Identical replay succeeds without side effects. A changed payload conflicts.
3. For a new identity, validate active references, value, unit, quality and time. Reject non-finite values, incompatible units, timestamps over 30 seconds ahead and readings older than seven days.
4. Within one transaction, recheck mutable constraints, protect uniqueness and store the reading. On a concurrent uniqueness conflict, roll back and compare against the committed winner before classifying the replay.
5. Retain valid delayed history without regressing current state or refreshing liveness. Reject conflicting values at the same sensor timestamp. Retain distinct equal-time, equal-value readings without changing current state.
6. Apply eligible state, health, alert and audit changes atomically. Commit before success or notification. Roll back all related changes on failure.

After retained identities expire, indefinite replay detection is outside the guarantee.

## 13. Connectivity and health

Use UTC server receipt time for liveness. A fresh measurement is at most 15 seconds old at receipt, subject to the future-time tolerance. Fresh BAD data may show communication but cannot establish healthy operation. Delayed and duplicate messages never refresh liveness.

| Time since last fresh communication | Connectivity |
|---|---|
| No fresh communication received yet | UNKNOWN |
| 15 seconds or less | CONNECTED |
| More than 15 seconds | DISCONNECTED |

Evaluate connectivity at least every five seconds (RULE-03). Preserve the last known health separately when current health is UNKNOWN. Track operating state independently.

Apply the first matching rule below (RULE-04). Required sensors are active sensors explicitly marked as required.

| Condition in priority order | Current equipment health |
|---|---|
| Equipment is not CONNECTED or has no required sensors | UNKNOWN |
| A fresh GOOD reading reaches the critical threshold, even if another required sensor is missing | CRITICAL |
| Any required reading is missing, stale or BAD | UNKNOWN |
| A fresh GOOD reading reaches the warning threshold | WARNING |
| All required readings are fresh, GOOD and normal | HEALTHY |

Synthetic defaults are warning at 75 °C and critical at 90 °C for temperature, and warning at 4 mm/s and critical at 8 mm/s for vibration. Thresholds are inclusive. Critical outranks warning. Validate warning below critical. Reevaluate fresh measurements when thresholds change.

**Mixed evidence.** On connected equipment, a fresh GOOD temperature of 85 °C with missing required vibration data gives UNKNOWN equipment health. Keep the temperature warning and its active alert visible. At 90 °C, equipment health is CRITICAL even with vibration missing. Missing data alone never resolves an alert (RULE-05).

## 14. Alert lifecycle

A repeated abnormal condition updates the existing alert. Severity may rise or fall. Acknowledgement records the actor, time and reason while the condition remains active. Valid recovery permits automatic resolution by a system actor or manual resolution by an authorized user once the condition is inactive. Missing data alone cannot establish recovery. Deactivation closes active alerts with an administrative reason. A recurrence after closure opens a new alert.

**First integration scenario** — a connected machine with all other required sensors fresh and normal, using synthetic temperature defaults.

| Input in order | Expected effect |
|---|---|
| Source A, reading 101, 85 °C | Persist one reading and open one WARNING alert |
| Identical replay over the other transport | Return duplicate success with no extra reading, transition or liveness refresh |
| Same source and ID, changed to 95 °C | Reject the conflict and preserve the existing warning |
| Fresh reading 102, 95 °C | Escalate the same alert to CRITICAL |
| No fresh readings for over 15 seconds | At the next evaluation, show DISCONNECTED and UNKNOWN. Preserve the alert. |
| Fresh reading 103, 65 °C, other required sensors refreshed | Apply valid recovery and record the resolution transition |

## 15. Access and audit

All four human roles may read fleet and history and access reports within their permissions. Enforce permissions on the server and deny unassigned operations.

| Role | Additional authority |
|---|---|
| Administrator | Configure equipment, rules, users and roles. Manage alerts and maintenance. Search audit events. Protect the last administrator. |
| Equipment engineer | Acknowledge and resolve eligible alerts. Read maintenance records. |
| Maintenance engineer | Handle eligible alerts and manage maintenance work. |
| Fleet manager | Read permitted data only. |

Use secure HttpOnly session cookies, a 30-minute idle timeout, logout and invalidation on account disablement or role change. Plan password hashing, protected bootstrap and resets, rate limits and secret injection. Record allowed and denied sensitive actions with actor, time, target and outcome. Exclude credentials and tokens. Record denials independently of rolled-back business changes.

## 16. Live updates

Poll every five seconds as the initial and fallback path. After a successful commit, send a scoped SSE notification to authorized users. Bound per-client memory, close expired sessions and recover from disconnections by fetching the current API state. A missed notification cannot invalidate a committed reading. Choose heartbeat and buffer limits before implementing streaming.

## 17. Diagnostics, maintenance and analytics

- Align alert transitions with sensor history in UTC. Show gaps, supporting evidence and uncertainty. Avoid claiming a root cause from correlation alone.
- Permit PLANNED work to move to IN_PROGRESS or CANCELLED, then IN_PROGRESS to COMPLETED or CANCELLED. Record actors, times and observations. Compute MTBF, MTTR and observed availability from explicit non-overlapping intervals. Report unavailable results for zero denominators.
- Calculate the online Z-score from the previous 60 eligible GOOD samples for the sensor, excluding the candidate and delayed data. Use population standard deviation. Mark insufficient history, zero variance or stale/BAD input as non-evaluable.
- Train experimental logistic regression on seeded synthetic scenarios. Split by scenario before fitting preprocessing. Register feature schema, preprocessing, seed, dataset hash, model version, held-out precision, recall, F1, confusion matrix and majority baseline.
- Estimate risk over the next 30 simulated minutes using only available features. Suppress inference for incompatible or missing models and stale or missing inputs. Predictions never initiate equipment control or maintenance.

## 18. Reliability and recovery

The producer's broker acknowledgement covers transport. The consumer records success only after durable commit or records a terminal rejection durably. Verify consumer acknowledgement controls before choosing the MQTT client. Bound retries with backoff. Keep source failures isolated. Exercise database interruption, replay after restart and concurrent duplicates.

Back up daily. Target at most 24 hours of data loss and two hours to restore service. Restore into a separate database, verify representative records and measure actual recovery time.

## 19. Capacity and query bounds

The reference load is 20 machines × 2 sensors ÷ 5 seconds = 8 readings per second. Seven days yield 4,838,400 readings. Allow additional space for daily purge lag, indexes, audit history, backups and logs. Measure storage before selecting hosting.

Run a 30-minute test after warmup with five dashboard users polling every five seconds. Target p95 of at most 500 ms for ingestion and ordinary read APIs, with no unexpected errors or lost acknowledged readings. Repeat locally and on deployment.

Default history to one hour and cap requests at seven days, 100 records per page and 1,000 chart points per series. Document aggregation and preserve gaps and units. Limit authorized CSV exports to 10,000 data rows, escape fields and neutralize formula-leading text.

## 20. Observability

Correlate requests, message deliveries and persistence outcomes. Track input rate, replay and rejection counts, queue depth, ingestion latency, database failures, delayed data and SSE reconnects. Protect operational health and metrics endpoints. Separate operational logs from searchable audit history. Record service interruptions and recovery during the 24-hour demo observation.

## 21. Deployment

Build Angular assets and the Spring Boot application reproducibly. Use Docker and GitHub Actions for build and test automation. A proposed managed deployment serves the browser and API under one HTTPS origin, keeps MySQL private and restricts broker access to authenticated participants. Select hosting after capacity, persistence and cost review.

Test a clean deployment, schema migration, restart persistence, HTTPS access, smoke checks and rollback. Verify backward compatibility before rolling back an application against a migrated database.

## 22. Decisions before implementation

| Decision | Evidence required |
|---|---|
| Java 25 LTS compatibility, Spring Boot version, persistence and migration tools | Reproducible build and clean MySQL migration with distinct runtime and migration accounts |
| Angular dependencies and charting | Locked build and accessible responsive prototype |
| Reading equality, freshness expiry, equal-time metadata and lock order | API contract, controlled-clock tests and concurrent replay tests |
| Queue and retry bounds, MQTT client, SSE heartbeat and buffers | Documented limits and outage tests |
| Synthetic generator, features, split proportions and advanced workload targets | Reproducible experiment plan and defined capacity thresholds before testing |
| Hosting, reverse proxy and persistence | Cost, storage measurements, backup and rollback plan |

## 23. Verification and traceability

Use EH-RTM-001 for individual links. M01–M25 map in order to TC-F-001 through TC-F-025. Match every FR subrequirement to its AC subcheck. Record commit, environment, input, expected result, actual result, pass or fail, redacted evidence, defect and retest.

| Quality requirements | Verification |
|---|---|
| NFR-001, NFR-002 | Load test, latency percentiles, retention boundaries and storage measurements |
| NFR-003, NFR-004, NFR-005 | Security checks and dependency scan, atomic rollback, concurrent retry and restore drill |
| NFR-006, NFR-010 | Keyboard and contrast checks, responsive workflows and resource measurements |
| NFR-007, NFR-008 | Clean build and migration, module review, protected metrics and diagnostic logs |
| NFR-009, NFR-011, NFR-012 | Deployment, rollback, 24-hour observation and automated unit, integration, API and end-to-end evidence |

## 24. Review risks and limitations

- EH-PD-001 section 13 mentions possible later releases. Follow the complete M01–M25 release scope in EH-PS-001 and EH-SRS-001 and reconcile the older wording during documentation review.
- UC-025 uses “Operations engineer”. Treat this as an operational responsibility pending clarification. Grant no additional application role.
- Tests must distinguish a broker receipt from a committed reading and an offline sensor from a recovered one.
- The simulator and experiments provide educational evidence only. No industrial integration, safety certification or real-world prediction accuracy is claimed.

## 25. Revision history

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-12-21 | Initial design for review. Implementation and release evidence remain pending. |
| 0.2 | 2026-12-22 | Separated connectivity from equipment health and clarified how missing sensor data affects warnings and critical readings (RULE-03 to RULE-05). |

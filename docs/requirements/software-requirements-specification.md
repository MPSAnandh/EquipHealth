# EquipHealth — Software Requirements Specification

| Field | Value |
|---|---|
| Document ID | EH-SRS-001 |
| Document Version | 1.2 |
| Document Status | Approved Baseline |
| Related Baseline | EH-PD-001 v1.1; EH-PS-001 v1.4; EH-TS-001 v1.4 |

## 1. Scope and interfaces

All M01–M25 are mandatory for one complete public release. Angular uses HTTP JSON APIs, polling and authorized server push. Spring Boot modular monolith, private MySQL InnoDB and independent authenticated Java simulator remain core. Advanced capabilities use SSE, MQTT/Mosquitto, rolling Z-score and experimental logistic regression; exact dependency versions remain design decisions.

## 2. Functional requirements

### FR-001 — Fleet dashboard (M01)

- **FR-001.01:** The system shall display fleet summary and support filtering by health, connectivity and category.
- **FR-001.02:** The system shall open equipment details.
- **FR-001.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-001, TC-F-001.

### FR-002 — Equipment registry (M02)

- **FR-002.01:** The system shall create, read, update and deactivate equipment with unique stable identifiers.
- **FR-002.02:** The system shall preserve history.
- **FR-002.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-002, TC-F-002.

### FR-003 — Types and sensors (M03)

- **FR-003.01:** The system shall manage equipment categories and sensor definitions, units and equipment associations.
- **FR-003.02:** The system shall prevent incompatible or orphan references.
- **FR-003.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-003, TC-F-003.

### FR-004 — Simulator (M04)

- **FR-004.01:** The system shall run independent configurable Java simulator with normal, warning, critical and interruption scenarios, stable reading IDs and bounded retries.
- **FR-004.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-004, TC-F-004.

### FR-005 — Ingestion (M05)

- **FR-005.01:** The system shall authenticate source.
- **FR-005.02:** The system shall validate identity, schema, finite value, unit, quality and timestamps.
- **FR-005.03:** The system shall persist accepted readings.
- **FR-005.04:** The system shall deduplicate by source and reading ID.
- **FR-005.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-005, TC-F-005.

### FR-006 — Connectivity (M06)

- **FR-006.01:** The system shall track last accepted fresh communication and distinguish UNKNOWN, CONNECTED and DISCONNECTED.
- **FR-006.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-006, TC-F-006.

### FR-007 — Health (M07)

- **FR-007.01:** The system shall evaluate deterministic thresholds and freshness.
- **FR-007.02:** The system shall display health separately from operating state and connectivity.
- **FR-007.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-007, TC-F-007.

### FR-008 — Thresholds (M08)

- **FR-008.01:** The system shall manage versioned warning and critical thresholds per sensor.
- **FR-008.02:** The system shall validate ordering.
- **FR-008.03:** The system shall apply changes to current fresh readings.
- **FR-008.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-008, TC-F-008.

### FR-009 — Alert generation (M09)

- **FR-009.01:** The system shall create one active alert per equipment sensor rule condition.
- **FR-009.02:** The system shall update severity and last occurrence without duplicate active alerts.
- **FR-009.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-009, TC-F-009.

### FR-010 — Alert lifecycle (M10)

- **FR-010.01:** The system shall acknowledge and resolve alerts with actor, timestamp and reason.
- **FR-010.02:** The system shall retain lifecycle history.
- **FR-010.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-010, TC-F-010.

### FR-011 — History and diagnostics (M11)

- **FR-011.01:** The system shall filter historical telemetry by equipment, sensor and UTC time range.
- **FR-011.02:** The system shall show units, quality, gaps and associated alerts.
- **FR-011.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-011, TC-F-011.

### FR-012 — Authentication and authorization (M12)

- **FR-012.01:** The system shall authenticate using server sessions.
- **FR-012.02:** The system shall enforce role permissions server-side.
- **FR-012.03:** The system shall enforce logout, session expiry, CSRF protection and separate simulator credentials.
- **FR-012.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-012, TC-F-012.

### FR-013 — Administration (M13)

- **FR-013.01:** The system shall create and disable users, assign roles, reset credentials securely and manage essential configuration.
- **FR-013.02:** The system shall protect last administrator.
- **FR-013.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-013, TC-F-013.

### FR-014 — Responsive UI (M14)

- **FR-014.01:** The system shall provide desktop, tablet and mobile workflows with semantic controls, keyboard access, readable charts and status text.
- **FR-014.90:** The system shall enforce applicable authorization, validation and bounded resource use for this capability.
- **Verification:** AC-014, TC-F-014.

### FR-015 — Advanced diagnostics (M15)

- **FR-015.01:** The system shall align selected sensor series and alert events on a UTC timeline; display missing intervals.
- **FR-015.02:** The system shall show rule-based diagnostic suggestions with evidence and uncertainty, never causal certainty.
- **FR-015.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-015, TC-F-015.

### FR-016 — Maintenance management (M16)

- **FR-016.01:** The system shall create and assign maintenance records; allow PLANNED to IN_PROGRESS or CANCELLED, and IN_PROGRESS to COMPLETED or CANCELLED.
- **FR-016.02:** The system shall record actor, timestamps, observations and explicit failure/repair intervals.
- **FR-016.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-016, TC-F-016.

### FR-017 — Reliability analytics (M17)

- **FR-017.01:** The system shall calculate MTBF, MTTR and observed availability from explicit non-overlapping observation and repair intervals.
- **FR-017.02:** The system shall show interval, counts and unavailable results for zero denominators.
- **FR-017.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-017, TC-F-017.

### FR-018 — Reports and export (M18)

- **FR-018.01:** The system shall export authorized filtered CSV with UTC timestamps, units and maximum 10000 data rows.
- **FR-018.02:** The system shall escape CSV fields and neutralize spreadsheet formula-leading text.
- **FR-018.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-018, TC-F-018.

### FR-019 — Comprehensive audit (M19)

- **FR-019.01:** The system shall provide paginated append-only audit search by actor, action, target, time and outcome; retain at least 90 days.
- **FR-019.02:** The system shall record security, configuration, alert and maintenance actions without secrets.
- **FR-019.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-019, TC-F-019.

### FR-020 — Server push (M20)

- **FR-020.01:** The system shall deliver authorized SSE state-change notifications after commit; refresh authoritative state on reconnect.
- **FR-020.02:** The system shall bound per-client buffers and disconnect expired sessions; retain polling fallback.
- **FR-020.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-020, TC-F-020.

### FR-021 — Statistical anomaly detection (M21)

- **FR-021.01:** The system shall compute population mean and standard deviation from previous 60 valid GOOD samples for the same sensor; exclude candidate and delayed samples from online scoring.
- **FR-021.02:** The system shall expose configurable absolute Z threshold, score, baseline size and non-evaluable status for insufficient samples, zero variance or stale/BAD input.
- **FR-021.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-021, TC-F-021.

### FR-022 — Predictive maintenance experiments (M22)

- **FR-022.01:** The system shall estimate probability of a synthetic failure within next 30 simulated minutes using compatible versioned model and only features available at prediction time.
- **FR-022.02:** The system shall return unavailable for missing/stale features or missing model; never trigger physical control or automatic maintenance.
- **FR-022.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-022, TC-F-022.

### FR-023 — Machine learning integration (M23)

- **FR-023.01:** The system shall train logistic regression using seeded synthetic scenarios; split by scenario into training, validation and held-out test sets before fitting preprocessing.
- **FR-023.02:** The system shall register model version, feature schema, preprocessing, seed, dataset hash, precision, recall, F1 and confusion matrix; compare majority baseline.
- **FR-023.03:** The system shall reject incompatible artifacts and expose only compatible inference; label results experimental.
- **FR-023.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-023, TC-F-023.

### FR-024 — Industrial protocol experiment (M24)

- **FR-024.01:** The system shall use authenticated MQTT via Eclipse Mosquitto with source-scoped topic permissions and QoS 1; map messages to canonical telemetry.
- **FR-024.02:** The system shall handle reconnect and duplicate delivery without physical control or certification claims.
- **FR-024.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-024, TC-F-024.

### FR-025 — Distributed fleet monitoring (M25)

- **FR-025.01:** The system shall monitor two independently identified simulated fleet sources through asynchronous MQTT ingestion with source identity and correlation IDs.
- **FR-025.02:** The system shall use bounded retry and idempotent consumption; acknowledge successful processing only after durable commit, or durably record terminal rejection.
- **FR-025.03:** The system shall isolate source outages and preserve committed history; handle delayed messages without regressing current state.
- **FR-025.90:** Enforce applicable authorization, validation and bounded resource use.
- **Verification:** AC-025, TC-F-025.

## 3. Business rules — approved principles and derived engineering policies

- **RULE-01 Identity and time:** stable equipment/sensor identifiers; UTC instants; reading identity scoped to authenticated source. Identical replay returns successful duplicate outcome without side effects; same ID with different payload returns conflict. Reject timestamps more than 30 seconds in the future or older than retention; accept other delayed readings into history without regressing current state.
- **RULE-02 Data quality:** reject malformed, non-finite, incompatible-unit and unknown-source measurements; valid BAD-quality readings may be retained but not used as healthy evidence. Current sensor state uses latest measured timestamp, with deterministic tie handling by rejecting conflicting equal-time readings for the same sensor.
- **RULE-03 Connectivity:** UNKNOWN before first fresh accepted communication; CONNECTED while last fresh communication age <= 15 seconds; DISCONNECTED afterward. Delayed or duplicate readings do not refresh liveness. Evaluate expiry at least every 5 seconds.
- **RULE-04 Health:** temperature synthetic defaults warning >=75 C, critical >=90 C; vibration warning >=4 mm/s, critical >=8 mm/s. Critical takes precedence over warning; otherwise missing, stale or BAD required sensor yields UNKNOWN; HEALTHY only when all required sensors are fresh, GOOD and normal. Disconnected equipment has UNKNOWN current health, retaining last known health separately. Operating state is independent.
- **RULE-05 Alerts:** one active alert per sensor and rule condition; severity may escalate or de-escalate with valid readings; acknowledge does not resolve; valid recovery permits automatic resolution with system actor or authorized manual resolution when condition is no longer active. Missing data does not establish recovery. New abnormal condition after resolution creates new alert. Retain transition history.
- **RULE-06 Configuration:** threshold warning < critical; rule changes versioned and audited, reevaluate fresh data; deactivation stops monitoring and new ingestion for equipment but preserves history. No hard deletion of referenced records in the complete release.
- **RULE-07 History:** default last hour, maximum query range seven days; bounded pages (maximum 100 records) and bounded chart series (maximum 1000 points with documented aggregation); preserve gaps and units.
- **RULE-08 Access:** all four human roles may read fleet/history; equipment and maintenance engineers may acknowledge/resolve alerts; administrator manages equipment, sensors, rules, users and configuration and may perform alert actions; fleet manager read-only. Simulator may ingest only assigned equipment, never human operations. Deny by default.
- **RULE-09 Sessions:** 30-minute idle timeout; invalidate on logout, disablement and role change; generic login errors; secure administrator bootstrap and credential reset without default shared passwords.
- **RULE-10 Audit:** record actor, action, target, time and outcome for security and configuration events and alert transitions; protect audit records from ordinary modification.

## 4. Non-functional requirements (approved targets and verification details)

| ID | Attribute | Acceptance target |
|---|---|---|
| NFR-001 | Performance | Reference workload: 20 equipment, two sensors each, one reading per sensor every 5 seconds (8 readings/s); 5 concurrent dashboard users; 5-second polling; p95 ingestion and ordinary read API latency <= 500 ms over 30 minutes after warmup; no unexpected errors or lost acknowledged readings. Record hardware, versions and dataset; repeat on deployment. |
| NFR-002 | Retention | Retain telemetry for 7 days by measured timestamp; purge expired data in bounded batches daily; preserve alert and administrative history independently; verify expiry and query behavior. At reference rate up to 4,838,400 readings in seven days; measure actual storage before hosting selection. |
| NFR-003 | Security | HTTPS in deployed environment; private DB; password hashing, secure HttpOnly session cookie, CSRF, least privilege, rate limits, secret injection, no committed credentials, dependency scanning; no unresolved critical/high exploitable findings at release. |
| NFR-004 | Reliability | Atomic accepted-reading persistence and resulting health/alert changes; rollback on failure; bounded retries; restart preserves committed data; verify concurrent duplicate requests and database interruption. |
| NFR-005 | Recovery | Daily backup; RPO 24 hours and RTO 2 hours; perform documented restore drill on separate database and verify representative data. |
| NFR-006 | Accessibility | Target WCAG 2.2 AA applicable criteria; keyboard, visible focus, contrast, semantic labels, non-color status cues and text alternatives for charts; manual and automated checks; no certification claim. |
| NFR-007 | Maintainability | Modular monolith, explicit module boundaries, versioned migrations, reproducible dependency versions, consistent errors and code review; automated build and tests pass. |
| NFR-008 | Observability | Structured logs, correlation IDs, protected operational metrics, health/readiness endpoints; no secrets or passwords in logs; verify error diagnosis and service health. |
| NFR-009 | Deployment | Docker build and documented configuration, GitHub Actions build/test, managed cloud HTTPS demo, persistent DB, smoke tests and rollback procedure; verify clean setup. |
| NFR-010 | Usability and resource efficiency | Responsive layouts at 360/768/1440 CSS px, bounded history queries and pagination; loading, empty and error states; record CPU, memory and storage under reference workload and approve hosting capacity before release. |
| NFR-011 | Availability | Demo service health monitored during a 24-hour observation window; record interruptions and recovery; no production SLA claim. |
| NFR-012 | Testability | Automated unit, integration, API and end-to-end critical workflows; trace every FR/NFR to verification evidence; no unresolved release-blocking defects. |


## 5. Additional engineering policies

- Required sensors are active sensors explicitly marked required; equipment with none has UNKNOWN health. A fresh critical reading takes precedence over missing required sensors while connected. BAD readings may refresh communication if fresh but not health evidence. Fresh means measured time within 15 seconds of server receipt, allowing the stated future tolerance; use server receipt for liveness. Older readings do not refresh liveness. Equal-time distinct readings with identical values are retained without changing current state; conflicting values are rejected. Duplicate identity checks precede retention validation for retained identities; after expiry no indefinite deduplication guarantee is made.
- Operating state is supplied by authenticated simulator state messages with UTC timestamp and allowed enum; reject invalid or regressive state updates. No state is inferred from health.
- Maintenance engineers create and transition maintenance records; administrators may perform these actions; fleet managers and equipment engineers read them. All authorized human roles may read reports within their permissions; audit search is administrator-only. Offline model training is an operator task, not a fifth application role.
- Reliability: MTBF = observed operating time / confirmed failures; MTTR = total completed repair duration / completed repairs; availability = observed uptime / eligible observation time. No inference of failures from alerts.
- Threshold edits retain rule identity and version history; reevaluate fresh data. Deactivation closes active alerts with administrative reason, not recovery. Missing data never proves recovery.
- MQTT delivery acknowledgement is not itself proof of application persistence; document broker versus consumer acknowledgement and verify durable processing/replay. REST ingestion remains supported. Use bounded retry with backoff and observable terminal rejection; exact queue limits and transport configuration belong to design.
- Experimental model evaluation reports held-out metrics and majority baseline, with no claimed real-world accuracy or arbitrary minimum F1. Release requires reproducible evaluation, compatible inference and explicit limitations; model quality beyond the synthetic experiment is not asserted.

## 6. Release acceptance

All 25 functional groups and applicable NFRs must pass with recorded evidence. Test both REST and MQTT paths; measure HTTP latency separately from asynchronous publish-to-commit latency. Record advanced workload resource usage and latency; set additional capacity limits during design before performance testing. No results are claimed.

## 7. Design-stage decisions

Exact dependency versions, feature schema, synthetic scenario generator, training split proportions, queue and retry bounds, SSE heartbeat, hosting and advanced workload targets are design-stage decisions. They must be recorded before corresponding implementation and verification. The approved requirements are not evidence of feasibility or completed tests.

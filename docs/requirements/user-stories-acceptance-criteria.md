# EquipHealth — User Stories and Acceptance Criteria

| Field | Value |
|---|---|
| Document ID | EH-US-001 |
| Document Version | 1.2 |
| Document Status | Approved Baseline |
| Related Baseline | EH-PD-001 v1.1; EH-PS-001 v1.4; EH-TS-001 v1.4 |

## 1. Complete acceptance backlog

All checks are planned, not executed.

## US-001 — Fleet dashboard

**Actor:** Equipment engineer, maintenance engineer, fleet manager.

**Need:** View fleet summary, filter by health, connectivity and category; open equipment details.

**AC-001:**

- AC-001.01: Given appropriate fixtures and permissions, exercise the capability and verify: View fleet summary, filter by health, connectivity and category.
- AC-001.02: Given appropriate fixtures and permissions, exercise the capability and verify: open equipment details.
- AC-001.90: Verify negative and boundary behavior: Seed equipment in each state; verify counts, filters, empty state and detail navigation. Verify applicable authorization and resource bounds.

**Trace:** M01, FR-001, UC-001, TC-F-001.

## US-002 — Equipment registry

**Actor:** Administrator.

**Need:** Create, read, update and deactivate equipment with unique stable identifiers; preserve history.

**AC-002:**

- AC-002.01: Given appropriate fixtures and permissions, exercise the capability and verify: Create, read, update and deactivate equipment with unique stable identifiers.
- AC-002.02: Given appropriate fixtures and permissions, exercise the capability and verify: preserve history.
- AC-002.90: Verify negative and boundary behavior: Reject duplicate identifiers; deactivate equipment and verify history remains accessible. Verify applicable authorization and resource bounds.

**Trace:** M02, FR-002, UC-002, TC-F-002.

## US-003 — Types and sensors

**Actor:** Administrator.

**Need:** Manage equipment categories and sensor definitions, units and equipment associations; prevent incompatible or orphan references.

**AC-003:**

- AC-003.01: Given appropriate fixtures and permissions, exercise the capability and verify: Manage equipment categories and sensor definitions, units and equipment associations.
- AC-003.02: Given appropriate fixtures and permissions, exercise the capability and verify: prevent incompatible or orphan references.
- AC-003.90: Verify negative and boundary behavior: Create temperature and vibration sensors; reject invalid associations and unit changes that reinterpret history. Verify applicable authorization and resource bounds.

**Trace:** M03, FR-003, UC-003, TC-F-003.

## US-004 — Simulator

**Actor:** Simulator operator.

**Need:** Run independent configurable Java simulator with normal, warning, critical and interruption scenarios, stable reading IDs and bounded retries.

**AC-004:**

- AC-004.01: Given appropriate fixtures and permissions, exercise the capability and verify: Run independent configurable Java simulator with normal, warning, critical and interruption scenarios, stable reading IDs and bounded retries.
- AC-004.90: Verify negative and boundary behavior: Run seeded scenario; interrupt and resume transmission; retry same ID without duplicate persistence. Verify applicable authorization and resource bounds.

**Trace:** M04, FR-004, UC-004, TC-F-004.

## US-005 — Ingestion

**Actor:** Simulator.

**Need:** Authenticate source; validate identity, schema, finite value, unit, quality and timestamps; persist accepted readings; deduplicate by source and reading ID.

**AC-005:**

- AC-005.01: Given appropriate fixtures and permissions, exercise the capability and verify: Authenticate source.
- AC-005.02: Given appropriate fixtures and permissions, exercise the capability and verify: validate identity, schema, finite value, unit, quality and timestamps.
- AC-005.03: Given appropriate fixtures and permissions, exercise the capability and verify: persist accepted readings.
- AC-005.04: Given appropriate fixtures and permissions, exercise the capability and verify: deduplicate by source and reading ID.
- AC-005.90: Verify negative and boundary behavior: Submit valid, malformed, unauthorized, unknown, duplicate, conflicting and out-of-order readings; verify policy below. Verify applicable authorization and resource bounds.

**Trace:** M05, FR-005, UC-005, TC-F-005.

## US-006 — Connectivity

**Actor:** Equipment engineer.

**Need:** Track last accepted fresh communication and distinguish UNKNOWN, CONNECTED and DISCONNECTED.

**AC-006:**

- AC-006.01: Given appropriate fixtures and permissions, exercise the capability and verify: Track last accepted fresh communication and distinguish UNKNOWN, CONNECTED and DISCONNECTED.
- AC-006.90: Verify negative and boundary behavior: Verify never-seen, fresh, stale and resumed equipment with controlled clock. Verify applicable authorization and resource bounds.

**Trace:** M06, FR-006, UC-006, TC-F-006.

## US-007 — Health

**Actor:** Equipment engineer.

**Need:** Evaluate deterministic thresholds and freshness; display health separately from operating state and connectivity.

**AC-007:**

- AC-007.01: Given appropriate fixtures and permissions, exercise the capability and verify: Evaluate deterministic thresholds and freshness.
- AC-007.02: Given appropriate fixtures and permissions, exercise the capability and verify: display health separately from operating state and connectivity.
- AC-007.90: Verify negative and boundary behavior: Test exact threshold boundaries, bad quality, stale data and mixed critical/missing sensors. Verify applicable authorization and resource bounds.

**Trace:** M07, FR-007, UC-007, TC-F-007.

## US-008 — Thresholds

**Actor:** Administrator.

**Need:** Manage versioned warning and critical thresholds per sensor; validate ordering; apply changes to current fresh readings.

**AC-008:**

- AC-008.01: Given appropriate fixtures and permissions, exercise the capability and verify: Manage versioned warning and critical thresholds per sensor.
- AC-008.02: Given appropriate fixtures and permissions, exercise the capability and verify: validate ordering.
- AC-008.03: Given appropriate fixtures and permissions, exercise the capability and verify: apply changes to current fresh readings.
- AC-008.90: Verify negative and boundary behavior: Reject invalid ordering; change threshold and verify new evaluation and traceability. Verify applicable authorization and resource bounds.

**Trace:** M08, FR-008, UC-008, TC-F-008.

## US-009 — Alert generation

**Actor:** Maintenance engineer.

**Need:** Create one active alert per equipment sensor rule condition; update severity and last occurrence without duplicate active alerts.

**AC-009:**

- AC-009.01: Given appropriate fixtures and permissions, exercise the capability and verify: Create one active alert per equipment sensor rule condition.
- AC-009.02: Given appropriate fixtures and permissions, exercise the capability and verify: update severity and last occurrence without duplicate active alerts.
- AC-009.90: Verify negative and boundary behavior: Send repeated abnormal readings concurrently; verify one active alert and escalation. Verify applicable authorization and resource bounds.

**Trace:** M09, FR-009, UC-009, TC-F-009.

## US-010 — Alert lifecycle

**Actor:** Maintenance engineer.

**Need:** Acknowledge and resolve alerts with actor, timestamp and reason; retain lifecycle history.

**AC-010:**

- AC-010.01: Given appropriate fixtures and permissions, exercise the capability and verify: Acknowledge and resolve alerts with actor, timestamp and reason.
- AC-010.02: Given appropriate fixtures and permissions, exercise the capability and verify: retain lifecycle history.
- AC-010.90: Verify negative and boundary behavior: Verify allowed transitions, unauthorized requests, active-condition resolution rejection and recovery. Verify applicable authorization and resource bounds.

**Trace:** M10, FR-010, UC-010, TC-F-010.

## US-011 — History and diagnostics

**Actor:** Equipment engineer, maintenance engineer, fleet manager.

**Need:** Filter historical telemetry by equipment, sensor and UTC time range; show units, quality, gaps and associated alerts.

**AC-011:**

- AC-011.01: Given appropriate fixtures and permissions, exercise the capability and verify: Filter historical telemetry by equipment, sensor and UTC time range.
- AC-011.02: Given appropriate fixtures and permissions, exercise the capability and verify: show units, quality, gaps and associated alerts.
- AC-011.90: Verify negative and boundary behavior: Compare chart values with stored readings; test empty ranges, bounds, pagination and gaps. Verify applicable authorization and resource bounds.

**Trace:** M11, FR-011, UC-011, TC-F-011.

## US-012 — Authentication and authorization

**Actor:** All human users.

**Need:** Authenticate using server sessions; enforce role permissions server-side; logout, expiry, CSRF and separate simulator credentials.

**AC-012:**

- AC-012.01: Given appropriate fixtures and permissions, exercise the capability and verify: Authenticate using server sessions.
- AC-012.02: Given appropriate fixtures and permissions, exercise the capability and verify: enforce role permissions server-side.
- AC-012.03: Given appropriate fixtures and permissions, exercise the capability and verify: logout, expiry, CSRF and separate simulator credentials.
- AC-012.90: Verify negative and boundary behavior: Test valid and invalid login, session expiry, logout, CSRF, role denial and simulator isolation. Verify applicable authorization and resource bounds.

**Trace:** M12, FR-012, UC-012, TC-F-012.

## US-013 — Administration

**Actor:** Administrator.

**Need:** Create and disable users, assign roles, reset credentials securely and manage essential configuration; protect last administrator.

**AC-013:**

- AC-013.01: Given appropriate fixtures and permissions, exercise the capability and verify: Create and disable users, assign roles, reset credentials securely and manage essential configuration.
- AC-013.02: Given appropriate fixtures and permissions, exercise the capability and verify: protect last administrator.
- AC-013.90: Verify negative and boundary behavior: Verify disabled users cannot continue sessions; reject removal of last active administrator; audit changes. Verify applicable authorization and resource bounds.

**Trace:** M13, FR-013, UC-013, TC-F-013.

## US-014 — Responsive UI

**Actor:** All human users.

**Need:** Provide desktop, tablet and mobile workflows with semantic controls, keyboard access, readable charts and status text.

**AC-014:**

- AC-014.01: Given appropriate fixtures and permissions, exercise the capability and verify: Provide desktop, tablet and mobile workflows with semantic controls, keyboard access, readable charts and status text.
- AC-014.90: Verify negative and boundary behavior: Test 360, 768 and 1440 CSS pixel widths; keyboard navigation, focus, contrast and chart alternatives. Verify applicable authorization and resource bounds.

**Trace:** M14, FR-014, UC-014, TC-F-014.

## US-015 — Advanced diagnostics

**Actor:** Equipment engineer.

**Need:** Align selected sensor series and alert events on a UTC timeline; display missing intervals. Show rule-based diagnostic suggestions with evidence and uncertainty, never causal certainty.

**AC-015:**

- AC-015.01: Seed two sensors and an alert at known instants; verify ordering, units and visible gaps.
- AC-015.02: Seed correlated temperature and vibration excursions; verify evidence links and an insufficient-data outcome when samples are missing.
- AC-015.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M15, FR-015, UC-015, TC-F-015.


## US-016 — Maintenance management

**Actor:** Maintenance engineer.

**Need:** Create and assign maintenance records; allow PLANNED to IN_PROGRESS or CANCELLED, and IN_PROGRESS to COMPLETED or CANCELLED. Record actor, timestamps, observations and explicit failure/repair intervals.

**AC-016:**

- AC-016.01: Create, assign, start and complete a record; reject completion before start and edits to terminal state.
- AC-016.02: Verify transition history and reject end before start; alerts alone must not create failures.
- AC-016.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M16, FR-016, UC-016, TC-F-016.


## US-017 — Reliability analytics

**Actor:** Fleet manager.

**Need:** Calculate MTBF, MTTR and observed availability from explicit non-overlapping observation and repair intervals. Show interval, counts and unavailable results for zero denominators.

**AC-017:**

- AC-017.01: For 100 eligible hours, 90 uptime hours, two failures and two repairs totaling 10 hours, verify MTBF 45h, MTTR 5h, availability 90%.
- AC-017.02: Verify zero failures and zero completed repairs return unavailable respective metrics; reject overlapping intervals.
- AC-017.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M17, FR-017, UC-017, TC-F-017.


## US-018 — Reports and export

**Actor:** Authorized human user.

**Need:** Export authorized filtered CSV with UTC timestamps, units and maximum 10000 data rows. Escape CSV fields and neutralize spreadsheet formula-leading text.

**AC-018:**

- AC-018.01: Export 10000 rows; reject 10001 with a clear narrower-filter instruction, without partial silent truncation.
- AC-018.02: Verify commas, quotes, newlines and text beginning with =,+,-,@ or control whitespace cannot execute as formulas; deny unauthorized export.
- AC-018.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M18, FR-018, UC-018, TC-F-018.


## US-019 — Comprehensive audit

**Actor:** Administrator.

**Need:** Provide paginated append-only audit search by actor, action, target, time and outcome; retain at least 90 days. Record security, configuration, alert and maintenance actions without secrets.

**AC-019:**

- AC-019.01: Create audit events and verify filters, page limit 100 and retention at day 89; ordinary users cannot modify or delete events.
- AC-019.02: Verify successful and denied actions are recorded and passwords/tokens absent.
- AC-019.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M19, FR-019, UC-019, TC-F-019.


## US-020 — Server push

**Actor:** Authorized browser user.

**Need:** Deliver authorized SSE state-change notifications after commit; refresh authoritative state on reconnect. Bound per-client buffers and disconnect expired sessions; retain polling fallback.

**AC-020:**

- AC-020.01: Commit an alert change and observe SSE notification; disconnect, change state, reconnect and verify current API state.
- AC-020.02: Simulate slow client and expired session; verify bounded memory behavior, stream closure and 5-second polling fallback.
- AC-020.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M20, FR-020, UC-020, TC-F-020.


## US-021 — Statistical anomaly detection

**Actor:** Equipment engineer.

**Need:** Compute population mean and standard deviation from previous 60 valid GOOD samples for the same sensor; exclude candidate and delayed samples from online scoring. Expose configurable absolute Z threshold, score, baseline size and non-evaluable status for insufficient samples, zero variance or stale/BAD input.

**AC-021:**

- AC-021.01: With 30 prior values of 0 and 30 of 2, candidate 4 yields mean 1, SD 1, Z 3 and anomaly at default absolute threshold 3.
- AC-021.02: Verify 59 samples, constant baseline, BAD and stale candidates return non-evaluable; threshold boundary is inclusive.
- AC-021.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M21, FR-021, UC-021, TC-F-021.


## US-022 — Predictive maintenance experiments

**Actor:** Maintenance engineer.

**Need:** Estimate probability of a synthetic failure within next 30 simulated minutes using compatible versioned model and only features available at prediction time. Return unavailable for missing/stale features or missing model; never trigger physical control or automatic maintenance.

**AC-022:**

- AC-022.01: Use fixed model and fixture; verify probability in [0,1], horizon, prediction time, model version and experimental label.
- AC-022.02: Remove a required feature and model in separate tests; verify unavailable and no maintenance write.
- AC-022.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M22, FR-022, UC-022, TC-F-022.


## US-023 — Machine learning integration

**Actor:** Authorized developer/operator (offline training).

**Need:** Train logistic regression using seeded synthetic scenarios; split by scenario into training, validation and held-out test sets before fitting preprocessing. Register model version, feature schema, preprocessing, seed, dataset hash, precision, recall, F1 and confusion matrix; compare majority baseline. Reject incompatible artifacts and expose only compatible inference; label results experimental.

**AC-023:**

- AC-023.01: Repeat training with same seed and versions; verify disjoint scenario IDs, deterministic split and metrics within documented numerical tolerance.
- AC-023.02: Verify confusion matrix counts sum to test size, metrics match counts and baseline comparison is reported; test set contains both classes.
- AC-023.03: Load incompatible schema and verify rejection without replacing active model; verify known fixture probability against reference calculation.
- AC-023.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M23, FR-023, UC-023, TC-F-023.


## US-024 — Industrial protocol experiment

**Actor:** Simulator operator.

**Need:** Use authenticated MQTT via Eclipse Mosquitto with source-scoped topic permissions and QoS 1; map messages to canonical telemetry. Handle reconnect and duplicate delivery without physical control or certification claims.

**AC-024:**

- AC-024.01: Publish valid message on assigned topic and verify persisted canonical reading; deny cross-source topic and malformed payload.
- AC-024.02: Disconnect broker, reconnect and replay same reading ID; verify one committed reading and no duplicate alert.
- AC-024.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M24, FR-024, UC-024, TC-F-024.


## US-025 — Distributed fleet monitoring

**Actor:** Operations engineer.

**Need:** Monitor two independently identified simulated fleet sources through asynchronous MQTT ingestion with source identity and correlation IDs. Use bounded retry and idempotent consumption; acknowledge successful processing only after durable commit, or durably record terminal rejection. Isolate source outages and preserve committed history; handle delayed messages without regressing current state.

**AC-025:**

- AC-025.01: Run two sources with distinct credentials and equipment assignments; verify both visible and traceable.
- AC-025.02: Interrupt DB, recover and replay; verify no lost acknowledged valid readings, no duplicate state changes and terminal rejection recorded.
- AC-025.03: Stop source A beyond 15 seconds while B continues; verify A disconnected, B connected, then recover A and replay delayed data without state regression.
- AC-025.90: Verify denied access, invalid inputs and bounded resource use for applicable interfaces.

**Trace:** M25, FR-025, UC-025, TC-F-025.


## 2. Cross-cutting acceptance

Execute NFR-001–012; record environment, expected and actual results, evidence and defect references. All applicable checks must pass before release.

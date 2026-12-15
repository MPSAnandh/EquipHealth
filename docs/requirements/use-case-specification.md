# EquipHealth — Use Case Specification

| Field | Value |
|---|---|
| Document ID | EH-UC-001 |
| Document Version | 1.2 |
| Document Status | Approved Baseline |
| Related Baseline | EH-PD-001 v1.1; EH-PS-001 v1.4; EH-TS-001 v1.4 |

## 1. Actors and common conditions

Human actors require authorized sessions except login; machine actors use scoped credentials. All writes validate input and preserve committed state on rejection.

## UC-001 — Fleet dashboard

**Actor:** Equipment engineer, maintenance engineer, fleet manager.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates fleet dashboard through the appropriate interface.
2. View fleet summary, filter by health, connectivity and category.
3. Open equipment details.

**Alternative and failure flow:** Seed equipment in each state; verify counts, filters, empty state and detail navigation. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-001, AC-001.

## UC-002 — Equipment registry

**Actor:** Administrator.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates equipment registry through the appropriate interface.
2. Create, read, update and deactivate equipment with unique stable identifiers.
3. Preserve history.

**Alternative and failure flow:** Reject duplicate identifiers; deactivate equipment and verify history remains accessible. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-002, AC-002.

## UC-003 — Types and sensors

**Actor:** Administrator.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates types and sensors through the appropriate interface.
2. Manage equipment categories and sensor definitions, units and equipment associations.
3. Prevent incompatible or orphan references.

**Alternative and failure flow:** Create temperature and vibration sensors; reject invalid associations and unit changes that reinterpret history. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-003, AC-003.

## UC-004 — Simulator

**Actor:** Simulator operator.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates simulator through the appropriate interface.
2. Run independent configurable Java simulator with normal, warning, critical and interruption scenarios, stable reading IDs and bounded retries.

**Alternative and failure flow:** Run seeded scenario; interrupt and resume transmission; retry same ID without duplicate persistence. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-004, AC-004.

## UC-005 — Ingestion

**Actor:** Simulator.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates ingestion through the appropriate interface.
2. Authenticate source.
3. Validate identity, schema, finite value, unit, quality and timestamps.
4. Persist accepted readings.
5. Deduplicate by source and reading ID.

**Alternative and failure flow:** Submit valid, malformed, unauthorized, unknown, duplicate, conflicting and out-of-order readings; verify policy below. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-005, AC-005.

## UC-006 — Connectivity

**Actor:** Equipment engineer.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates connectivity through the appropriate interface.
2. Track last accepted fresh communication and distinguish UNKNOWN, CONNECTED and DISCONNECTED.

**Alternative and failure flow:** Verify never-seen, fresh, stale and resumed equipment with controlled clock. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-006, AC-006.

## UC-007 — Health

**Actor:** Equipment engineer.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates health through the appropriate interface.
2. Evaluate deterministic thresholds and freshness.
3. Display health separately from operating state and connectivity.

**Alternative and failure flow:** Test exact threshold boundaries, bad quality, stale data and mixed critical/missing sensors. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-007, AC-007.

## UC-008 — Thresholds

**Actor:** Administrator.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates thresholds through the appropriate interface.
2. Manage versioned warning and critical thresholds per sensor.
3. Validate ordering.
4. Apply changes to current fresh readings.

**Alternative and failure flow:** Reject invalid ordering; change threshold and verify new evaluation and traceability. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-008, AC-008.

## UC-009 — Alert generation

**Actor:** Maintenance engineer.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates alert generation through the appropriate interface.
2. Create one active alert per equipment sensor rule condition.
3. Update severity and last occurrence without duplicate active alerts.

**Alternative and failure flow:** Send repeated abnormal readings concurrently; verify one active alert and escalation. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-009, AC-009.

## UC-010 — Alert lifecycle

**Actor:** Maintenance engineer.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates alert lifecycle through the appropriate interface.
2. Acknowledge and resolve alerts with actor, timestamp and reason.
3. Retain lifecycle history.

**Alternative and failure flow:** Verify allowed transitions, unauthorized requests, active-condition resolution rejection and recovery. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-010, AC-010.

## UC-011 — History and diagnostics

**Actor:** Equipment engineer, maintenance engineer, fleet manager.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates history and diagnostics through the appropriate interface.
2. Filter historical telemetry by equipment, sensor and UTC time range.
3. Show units, quality, gaps and associated alerts.

**Alternative and failure flow:** Compare chart values with stored readings; test empty ranges, bounds, pagination and gaps. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-011, AC-011.

## UC-012 — Authentication and authorization

**Actor:** All human users.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates authentication and authorization through the appropriate interface.
2. Authenticate using server sessions.
3. Enforce role permissions server-side.
4. Logout, expiry, CSRF and separate simulator credentials.

**Alternative and failure flow:** Test valid and invalid login, session expiry, logout, CSRF, role denial and simulator isolation. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-012, AC-012.

## UC-013 — Administration

**Actor:** Administrator.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates administration through the appropriate interface.
2. Create and disable users, assign roles, reset credentials securely and manage essential configuration.
3. Protect last administrator.

**Alternative and failure flow:** Verify disabled users cannot continue sessions; reject removal of last active administrator; audit changes. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-013, AC-013.

## UC-014 — Responsive UI

**Actor:** All human users.

**Preconditions:** Required configuration and test data exist; actor is authorized where applicable.

**Main flow:**

1. Actor initiates responsive ui through the appropriate interface.
2. Provide desktop, tablet and mobile workflows with semantic controls, keyboard access, readable charts and status text.

**Alternative and failure flow:** Test 360, 768 and 1440 CSS pixel widths; keyboard navigation, focus, contrast and chart alternatives. Unauthorized requests are denied; failures are reported without falsely indicating success.

**Postcondition:** Authorized results are observable; rejected operations preserve valid state.

**Trace:** FR-014, AC-014.

## UC-015 — Advanced diagnostics

**Actor:** Equipment engineer.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Align selected sensor series and alert events on a UTC timeline; display missing intervals.
2. Show rule-based diagnostic suggestions with evidence and uncertainty, never causal certainty.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-015; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-015, AC-015.


## UC-016 — Maintenance management

**Actor:** Maintenance engineer.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Create and assign maintenance records; allow PLANNED to IN_PROGRESS or CANCELLED, and IN_PROGRESS to COMPLETED or CANCELLED.
2. Record actor, timestamps, observations and explicit failure/repair intervals.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-016; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-016, AC-016.


## UC-017 — Reliability analytics

**Actor:** Fleet manager.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Calculate MTBF, MTTR and observed availability from explicit non-overlapping observation and repair intervals.
2. Show interval, counts and unavailable results for zero denominators.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-017; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-017, AC-017.


## UC-018 — Reports and export

**Actor:** Authorized human user.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Export authorized filtered CSV with UTC timestamps, units and maximum 10000 data rows.
2. Escape CSV fields and neutralize spreadsheet formula-leading text.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-018; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-018, AC-018.


## UC-019 — Comprehensive audit

**Actor:** Administrator.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Provide paginated append-only audit search by actor, action, target, time and outcome; retain at least 90 days.
2. Record security, configuration, alert and maintenance actions without secrets.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-019; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-019, AC-019.


## UC-020 — Server push

**Actor:** Authorized browser user.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Deliver authorized SSE state-change notifications after commit; refresh authoritative state on reconnect.
2. Bound per-client buffers and disconnect expired sessions; retain polling fallback.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-020; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-020, AC-020.


## UC-021 — Statistical anomaly detection

**Actor:** Equipment engineer.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Compute population mean and standard deviation from previous 60 valid GOOD samples for the same sensor; exclude candidate and delayed samples from online scoring.
2. Expose configurable absolute Z threshold, score, baseline size and non-evaluable status for insufficient samples, zero variance or stale/BAD input.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-021; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-021, AC-021.


## UC-022 — Predictive maintenance experiments

**Actor:** Maintenance engineer.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Estimate probability of a synthetic failure within next 30 simulated minutes using compatible versioned model and only features available at prediction time.
2. Return unavailable for missing/stale features or missing model; never trigger physical control or automatic maintenance.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-022; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-022, AC-022.


## UC-023 — Machine learning integration

**Actor:** Authorized developer/operator (offline training).

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Train logistic regression using seeded synthetic scenarios; split by scenario into training, validation and held-out test sets before fitting preprocessing.
2. Register model version, feature schema, preprocessing, seed, dataset hash, precision, recall, F1 and confusion matrix; compare majority baseline.
3. Reject incompatible artifacts and expose only compatible inference; label results experimental.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-023; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-023, AC-023.


## UC-024 — Industrial protocol experiment

**Actor:** Simulator operator.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Use authenticated MQTT via Eclipse Mosquitto with source-scoped topic permissions and QoS 1; map messages to canonical telemetry.
2. Handle reconnect and duplicate delivery without physical control or certification claims.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-024; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-024, AC-024.


## UC-025 — Distributed fleet monitoring

**Actor:** Operations engineer.

**Preconditions:** Authorized actor or scoped machine identity; required configuration and relevant fixtures exist.

**Main flow:**

1. Monitor two independently identified simulated fleet sources through asynchronous MQTT ingestion with source identity and correlation IDs.
2. Use bounded retry and idempotent consumption; acknowledge successful processing only after durable commit, or durably record terminal rejection.
3. Isolate source outages and preserve committed history; handle delayed messages without regressing current state.

**Alternative and failure flow:** Apply the negative and boundary scenarios in AC-025; reject unauthorized actions, preserve committed state and report unavailable results explicitly.

**Postcondition:** Results or explicit failure outcomes are observable; no unauthorized side effects.

**Trace:** FR-025, AC-025.

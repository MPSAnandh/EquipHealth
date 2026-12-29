# EquipHealth — UI and UX Design

| Field | Value |
|---|---|
| Document | EH-UI-001 · version 0.1 |
| Status | Draft for review · 29 December 2026 |
| Repository path | `docs/ui/ui-design.md` |
| Reference revision | `3736cfa` |
| Requirements | EH-SRS-001 v1.2 |
| High-level design | [EH-HLD-001 v0.2](../architecture/high-level-design.md) |
| Low-level design | [EH-LLD-001 v0.2](../architecture/low-level-design.md) |
| Database design | [EH-DBD-001 v0.3](../database/database-design.md) |
| API design | [EH-API-001 v0.1](../api/api-design.md) |
| Scope | M01–M25 |

## 1. Purpose and scope

This document defines the proposed user interface, navigation,
interaction behaviour and user experience for EquipHealth.

EquipHealth supports monitoring, investigation and maintenance
workflows for simulated semiconductor equipment.

The application must display a visible simulated-equipment label.

The application does not control physical equipment.

The design supports desktop, tablet and mobile workflows.

Implementation, usability evaluation and accessibility verification
remain pending.

## 2. Design objectives

- Make critical equipment conditions easy to identify.
- Preserve measurement accuracy and engineering context.
- Distinguish health, connectivity and operating state.
- Reduce unnecessary navigation during investigation.
- Explain unavailable and uncertain information.
- Prevent accidental administrative changes.
- Support keyboard and touch interaction.
- Preserve authorized user context during navigation.
- Provide consistent feedback for successful and failed actions.

## 3. Users and responsibilities

| Role | Primary responsibilities |
|---|---|
| Administrator | Configuration, equipment, sensors, sources, thresholds, users and audit |
| Equipment Engineer | Equipment monitoring, investigation and eligible alert actions |
| Maintenance Engineer | Investigation, eligible alert actions and maintenance management |
| Fleet Manager | Fleet oversight, authorized reporting and read-only investigation |

All human roles may view authorized fleet information,
telemetry, diagnostics, alerts, maintenance records,
reliability results and experimental analytics.

All human roles may export authorized reports.

Only administrators may manage equipment, sensors,
thresholds, users and system configuration.

Administrators and both engineering roles may acknowledge
and resolve eligible alerts.

Administrators and maintenance engineers may manage
maintenance records.

The fleet manager has read-only application access.

Enforce permissions through backend application services.

Hide unavailable actions and protect direct route access.

Simulator identities have no human interface privileges.

## 4. Frontend architecture

Use the approved frontend technology stack.

| Technology | Responsibility |
|---|---|
| Angular | Application structure and responsive user interface |
| TypeScript | Typed frontend behaviour |
| HTML | Semantic document structure |
| CSS | Layout and presentation |
| Chart.js | Telemetry visualization |
| HTTP JSON APIs | Authorized application queries and operations |
| Server-Sent Events | Authorized change notifications |

The frontend communicates with the Spring Boot backend
through the defined API contracts.

The frontend must never connect directly to MySQL or
the MQTT broker.

Keep domain decisions, authorization, measurement validation
and transaction processing in the backend.

## 5. Information architecture

### 5.1 Primary navigation

| Navigation item | Purpose |
|---|---|
| Fleet | Monitor equipment and investigate current conditions |
| Alerts | Investigate and manage alert lifecycles |
| Maintenance | Review and manage maintenance work |
| Reports | Review reliability and export telemetry |
| Administration | Manage protected configuration and audit information |

Provide a user menu containing identity, assigned role
and sign-out controls.

Display only authorized navigation items.

### 5.2 Proposed browser routes

| Route | Screen |
|---|---|
| `/login` | Sign in |
| `/fleet` | Fleet dashboard |
| `/equipment/:id` | Equipment overview |
| `/equipment/:id/history` | Historical telemetry |
| `/equipment/:id/diagnostics` | Diagnostic investigation |
| `/equipment/:id/reliability` | Reliability analytics |
| `/equipment/:id/experiments` | Experimental analytics |
| `/alerts` | Alert list |
| `/alerts/:id` | Alert investigation |
| `/maintenance` | Maintenance records |
| `/maintenance/:id` | Maintenance details |
| `/reports` | Reporting and export |
| `/admin/equipment` | Equipment administration |
| `/admin/sensors` | Sensor configuration |
| `/admin/thresholds` | Threshold configuration |
| `/admin/sources` | Simulator source management |
| `/admin/users` | User and role management |
| `/admin/configuration` | System configuration |
| `/admin/audit` | Audit search |

These are proposed Angular routes.

Backend API paths remain under `/api/v1`.

## 6. Visual design system

### 6.1 Proposed colour palette

| Purpose | Foreground | Background |
|---|---|---|
| Main content | `#162B3B` | `#FFFFFF` |
| Secondary content | `#44566B` | `#FFFFFF` |
| Primary action | `#FFFFFF` | `#005E73` |
| Healthy | `#17603A` | `#EAF7EF` |
| Warning | `#784200` | `#FFF4D6` |
| Critical | `#A61B29` | `#FDECEE` |
| Unknown | `#48556A` | `#EEF1F5` |

Use `#F5F7FA` as the proposed application canvas colour.

Use visible labels and appropriate symbols alongside colours.

Verify rendered contrast in every supported interaction state.

### 6.2 Typography and spacing

- Use a readable system font stack.
- Use 16 CSS pixels as the proposed default body text size.
- Use a consistent heading hierarchy.
- Use tabular numerals for aligned measurement columns.
- Use spacing increments based on 4 CSS pixels.
- Target comfortable touch controls of at least 44 by 44 CSS pixels.
- Allow text resizing without losing essential content.

### 6.3 Reusable interface components

- Application shell and navigation.
- Page heading and breadcrumb.
- Fleet summary card.
- Health indicator.
- Connectivity indicator.
- Operating-state indicator.
- Sensor value and unit.
- Telemetry chart.
- Accessible measurement table.
- Filter panel.
- Alert timeline.
- Confirmation dialog.
- Form validation summary.
- Loading indicator.
- Empty-state panel.
- Error and retry panel.
- Stale-data notification.
- Pagination controls.
- Experimental-result label.

## 7. Responsive layout

| Viewport | Proposed layout |
|---|---|
| Desktop, 1440 CSS px | Persistent navigation, summary cards, tables and multiple content panels |
| Tablet, 768 CSS px | Collapsible navigation, reduced columns and stacked detail panels |
| Mobile, 360 CSS px | Navigation drawer, single-column layout and compact equipment cards |

Use content-driven breakpoints.

Verify intermediate widths and browser zoom.

Preserve essential information and authorized actions
across all supported devices.

### 7.1 Desktop dashboard layout

Arrange the page in the following order.

1. Application navigation and user controls.
2. Fleet heading, simulated-equipment label and update time.
3. Fleet summary cards.
4. Health, connectivity and category filters.
5. Equipment results.
6. Pagination and refresh feedback.

### 7.2 Mobile dashboard layout

Present summary cards in a compact responsive arrangement.

Place filters inside an accessible expandable panel.

Present each equipment result as a card containing:

- Equipment identifier and name.
- Current health.
- Connectivity.
- Reported operating state.
- Active alert count.
- Last update time.
- Equipment details action.

Avoid hiding essential engineering information on mobile.

## 8. Authentication and session experience — M12

Provide a sign-in screen with labelled credential fields,
a submit action and accessible validation feedback.

Use generic authentication failure messages.

Obtain and submit CSRF protection as required by the API.

Use secure server-managed sessions.

Expire human sessions after 30 minutes of inactivity.

Only authenticated user activity may refresh the inactivity
deadline under the agreed session policy.

Polling, automatic refreshes, SSE traffic and reconnection
must never extend the session.

On logout, expiry, account disablement or role change:

1. Stop protected background requests.
2. Close the event stream.
3. Discard pending protected responses.
4. Clear protected client state.
5. Return the user to the appropriate authentication screen.

Never store passwords or session identifiers in browser
application storage.

## 9. Fleet dashboard — M01, M06, M07 and M14

Use the fleet summary and equipment query APIs.

Display authorized counts for:

- Total equipment.
- Healthy equipment.
- Warning equipment.
- Critical equipment.
- Unknown health.
- Disconnected equipment.

Health counts and connectivity counts represent different
dimensions and must be labelled separately.

Support filtering by health, connectivity and category.

Apply the same authorized selection to summary counts and
equipment results.

Provide a reset-filters action.

Preserve filters, page position and navigation context when
returning from equipment details.

### 9.1 Illustrative equipment results

| Equipment | Health | Connectivity | Operating state | Active alerts |
|---|---|---|---|---:|
| E1 | WARNING | CONNECTED | RUNNING | 1 |
| E2 | HEALTHY | CONNECTED | RUNNING | 0 |
| E3 | UNKNOWN | DISCONNECTED | Last reported RUNNING | 1 |

These rows are illustrative synthetic examples.

Never infer that disconnected equipment has stopped operating.

## 10. Equipment details — M02, M03, M06 and M07

Provide the following sections:

- Overview.
- Sensors.
- History.
- Diagnostics.
- Alerts.
- Maintenance.
- Reliability.
- Experimental analytics.

Display equipment identity and current monitoring status
above the detailed content.

Show separate values for:

- Current equipment health.
- Last known health and timestamp.
- Connectivity.
- Reported operating state and timestamp.
- Last qualifying receipt time.
- Evaluation time.
- Active alert count.

### 10.1 Illustrative sensor evidence

| Sensor | Measurement | Quality | Assessment |
|---|---:|---|---|
| T1 | 85.000000 °C | GOOD | WARNING |
| V1 | 2.000000 mm/s | GOOD | NORMAL |

Show measurement timestamps and applicable threshold
configuration when the user opens sensor details.

### 10.2 Health interpretation

| Condition | Displayed health |
|---|---|
| Connectivity is UNKNOWN or DISCONNECTED, or no active required sensors exist | UNKNOWN |
| Qualifying critical evidence while connected | CRITICAL |
| Missing, stale or BAD required evidence without qualifying critical evidence | UNKNOWN |
| Warning evidence with adequate required evidence | WARNING |
| All required evidence fresh, GOOD and normal | HEALTHY |

Render the authoritative backend assessment.

Preserve individual sensor assessments when overall health
is unknown.

For example, a temperature warning can remain visible while
missing vibration evidence makes overall health unknown.

### 10.3 Measurement presentation

Preserve exact decimal values received from the API.

Provide full precision in measurement details.

A value of `74.999999` may round to `75.00` for presentation.
Show sufficient precision near a threshold to avoid misleading
the user.

Never calculate health or alert eligibility from rounded
display values.

Preserve original units.

Display UTC timestamps with explicit timezone information.

Allow local-time presentation only with clear timezone labels
and access to the original UTC instant.

Keep measurement, receipt and decision timestamps distinguishable.

## 11. Equipment and threshold administration — M02, M03 and M08

Provide administrator-only forms for:

- Equipment registration and editing.
- Equipment category management.
- Sensor registration and association.
- Sensor units and permitted configuration.
- Equipment and sensor deactivation.
- Threshold creation and versioning.

Prevent accidental changes to stable identifiers.

Explain incompatible associations and validation failures.

Display a confirmation before deactivation.

Explain monitoring consequences, administrative alert closure
where applicable and preservation of historical records.

### 11.1 Threshold editor

Display the current and proposed configuration together.

| Sensor | Warning threshold | Critical threshold |
|---|---:|---:|
| Temperature | 75 °C | 90 °C |
| Vibration | 4 mm/s | 8 mm/s |

These are synthetic default examples.

Require warning thresholds to be below critical thresholds.

Submit exact decimal strings and the expected configuration
version.

Preserve previous versions and their effective history.

Explain that a threshold change may reevaluate eligible
fresh measurements.

The change must not create a new measurement or refresh
equipment connectivity.

## 12. Alert management — M09 and M10

Provide alert filtering by equipment, severity, lifecycle
state and applicable time interval.

Display alert identity, equipment, sensor, rule version,
severity, occurrence count and relevant timestamps.

Keep severity separate from lifecycle state.

| Severity | Meaning |
|---|---|
| WARNING | Warning threshold condition |
| CRITICAL | Critical threshold condition |

| Lifecycle | Meaning |
|---|---|
| OPEN | Requires attention |
| ACKNOWLEDGED | Human attention recorded |
| RESOLVED | Resolution recorded |

### 12.1 Alert investigation

1. Open an alert.
2. Inspect supporting sensor evidence.
3. Review applicable threshold versions.
4. Examine occurrence and transition history.
5. Navigate to associated telemetry and diagnostics.
6. Perform an authorized eligible action.

Require a reason for applicable human transitions.

Submit the expected revision.

Acknowledge and resolve are separate operations.

Missing or BAD measurements cannot establish recovery.

Show manual resolution only when valid recovery and
authorization permit it.

Preserve the same alert identity while unresolved.

Under the proposed escalation policy, an acknowledged
warning that becomes critical returns to OPEN.

Confirm the final escalation and resolution policy before
implementation.

A recurring abnormal condition after resolution receives
a new alert identity.

## 13. History and diagnostics — M11 and M15

Allow selection of equipment, sensors and UTC time range.

| Resource | Limit |
|---|---:|
| Default history range | 1 hour |
| Maximum history range | 7 days |
| Maximum records per page | 100 |
| Maximum chart points per series | 1,000 |

Use start-inclusive and end-exclusive UTC intervals.

Use stable cursor-based pagination.

### 13.1 Telemetry charts

Display:

- Measurement values.
- Measurement units.
- UTC time axis.
- Quality indications.
- Missing intervals.
- Associated alert events.
- Applicable threshold context.

Separate incompatible measurement units.

Never connect chart lines across missing intervals.

For dense series, use the proposed bounded minimum and
maximum aggregation across at most 500 time buckets.

Keep original readings accessible through the history table.

Provide keyboard-accessible controls and text alternatives.

### 13.2 Diagnostics

Align selected sensor measurements and alert transitions
on an authorized UTC timeline.

Display each diagnostic suggestion with:

- Supporting observations.
- Related sensor information.
- Applicable rule.
- Related alert identifiers.
- Evidence limitations.
- Uncertainty.

Avoid statements of causal certainty.

## 14. Maintenance management — M16

Provide a maintenance list, detail view and authorized
creation and editing forms.

Display equipment, assignee, status, observations,
timestamps and transition history.

| Current state | Permitted next states |
|---|---|
| PLANNED | IN_PROGRESS, CANCELLED |
| IN_PROGRESS | COMPLETED, CANCELLED |
| COMPLETED | None |
| CANCELLED | None |

Validate lifecycle eligibility through the backend.

Support explicit observation intervals, confirmed failures
and repair intervals.

Record authorized actors and timestamps.

Prevent invalid or conflicting intervals.

An equipment alert alone does not establish a confirmed
equipment failure.

## 15. Reliability and reporting — M17 and M18

Display reliability results with the selected reporting
interval and supporting evidence.

| Metric | Supporting information |
|---|---|
| MTBF | Observed operating time and confirmed failure count |
| MTTR | Completed repair duration and completed repair count |
| Observed availability | Observed uptime and eligible observation time |

Display calculation units and excluded unknown periods.

Show unavailable results with an explanation when a
denominator is zero.

Evaluate each metric independently.

### 15.1 CSV export

Allow authorized filtered telemetry export.

Display the selected equipment, sensors and UTC interval.

Limit exports to 10,000 data rows.

Explain how to narrow an oversized selection.

Preserve measurement units and UTC timestamps.

Require server-side CSV escaping and protection against
spreadsheet formula interpretation.

Reject oversized exports before file transmission.

## 16. Administration and audit — M13 and M19

Provide administrator-only management of:

- User accounts.
- Role assignments.
- Account disablement.
- Protected credential resets.
- Essential application configuration.
- Simulator sources and equipment assignments.

Protect the last administrator from accidental removal
or disablement.

Provide a paginated audit search with filters for actor,
action, target, time and outcome.

Display authorized audit details as read-only records.

Do not expose passwords, machine credentials, tokens or
session identifiers.

## 17. Simulator and ingestion visibility — M04, M05, M24 and M25

The independent Java simulator submits synthetic equipment
information through authorized ingestion mechanisms.

The frontend displays committed application information.

Support investigation of:

- Source identity where authorized.
- Equipment and sensor identity.
- Measurement quality.
- Measurement and receipt times.
- Available processing correlation identifiers.
- Communication interruptions.
- Delayed measurements.

A broker PUBACK confirms the MQTT transport exchange.

Display application acceptance only when supported by
the durable backend outcome.

Duplicate delivery must not create duplicate readings,
refresh connectivity or increment alert occurrences again.

Delayed readings may appear in history without regressing
the current monitoring state.

An interruption affecting source A must not prevent source B
from continuing to update its assigned equipment.

Keep broker credentials and simulator operation outside
the human monitoring interface.

## 18. Live updates — M20

Use authorized Server-Sent Events through the API.

Treat notifications as indications that authorized data
may have changed.

### 18.1 Refresh sequence

1. Retrieve the current authorized snapshot.
2. Establish the event stream.
3. Refresh the snapshot after connection.
4. Receive authorized committed-change notifications.
5. Refresh affected views.
6. Coalesce repeated notifications.
7. Reject superseded responses.

Use five-second polling initially and while the event
stream is unavailable.

Refresh authoritative information after reconnection.

Preserve active filters, keyboard focus and incomplete forms.

Do not overwrite user edits during automatic updates.

### 18.2 Update indicators

| Interface state | Presentation |
|---|---|
| Loading | Progress indicator |
| Live | Live update indicator and last refresh time |
| Polling | Periodic refresh indicator |
| Reconnecting | Reconnection message |
| Stale | Last successful update time and warning |
| Unavailable | Explanation and retry action |

A browser communication failure must not be presented as
proof of equipment disconnection.

## 19. Experimental analytics — M21, M22 and M23

Clearly label experimental results throughout the interface.

### 19.1 Statistical anomaly detection

Display:

- Sensor identity.
- Candidate measurement.
- Baseline sample count.
- Population mean and standard deviation where available.
- Absolute Z-score and configured threshold.
- Evaluation time.
- Evaluation result.

Use the previous 60 eligible GOOD measurements.

Exclude the candidate from its own baseline.

Explain non-evaluable results caused by insufficient samples,
zero variance, stale evidence or BAD input.

### 19.2 Predictive maintenance

Display the estimated probability of a synthetic failure
within the next 30 simulated minutes.

Provide model identity, version, prediction timestamp,
prediction horizon and availability information.

Show an explicit unavailable reason for missing inputs,
stale features or incompatible models.

### 19.3 Model information

Display permitted model metadata including:

- Model version.
- Feature schema.
- Preprocessing version.
- Training seed.
- Dataset hash.
- Held-out evaluation results.
- Precision, recall and F1.
- Confusion matrix.
- Majority baseline comparison.

Keep model training outside the interactive monitoring
application.

Experimental analytics cannot modify deterministic equipment
health, issue physical commands or initiate automatic maintenance.

## 20. Forms and error handling

Use persistent labels, field instructions and accessible
validation messages.

Preserve valid user input after correctable validation errors.

Prevent repeated submissions while an operation is pending.

Show success only after receiving confirmation of the
committed operation.

| HTTP result | User experience |
|---|---|
| 400 | Explain invalid request information |
| 401 | Request authentication when required |
| 403 | Explain access denial or handle CSRF failure appropriately |
| 404 | Explain resource unavailability |
| 409 | Reload current state and request review |
| 413 | Explain request size limits |
| 422 | Identify invalid field values |
| 429 | Explain rate limiting and permitted retry timing |
| 500 | Show a generic failure and correlation ID |
| 503 | Explain temporary service unavailability |

Never automatically repeat a human mutation whose committed
outcome is uncertain.

Retrieve current state before allowing a retry.

Avoid exposing stack traces, database errors and secrets.

Distinguish loading, empty, filtered-empty, stale and failed
states.

## 21. Accessibility and usability

Target applicable WCAG 2.2 AA criteria.

- Provide semantic headings and landmarks.
- Associate labels with form controls.
- Support complete keyboard navigation.
- Provide a visible focus indicator.
- Preserve logical focus order.
- Support dismissal and focus restoration for dialogs.
- Communicate status through text and visual cues.
- Verify text and control contrast.
- Provide accessible chart alternatives.
- Avoid excessive live-region announcements.
- Support text resizing and responsive reflow.
- Respect reduced-motion preferences.
- Provide understandable error recovery instructions.

Perform automated accessibility checks and manual keyboard
and screen-reader verification.

Do not claim accessibility certification.

## 22. Security and privacy considerations

- Use HTTPS in deployed environments.
- Enforce backend authorization for every protected operation.
- Protect browser mutations against CSRF.
- Render untrusted text safely.
- Avoid unsafe HTML insertion.
- Avoid sensitive information in URLs and browser logs.
- Clear protected state after session invalidation.
- Protect administrative operations with explicit confirmation.
- Prevent unauthorized content from remaining visible after logout.
- Never expose database, MQTT or simulator credentials.

## 23. UI acceptance tests

| Test ID | Scenario | Expected outcome |
|---|---|---|
| UI-001 | Valid authorized login | Display permitted navigation and fleet information |
| UI-002 | Invalid login | Display generic authentication failure |
| UI-003 | Fleet filtering | Display matching counts and equipment |
| UI-004 | Return from details | Preserve filters and navigation context |
| UI-005 | Disconnected equipment | Show UNKNOWN current health and last known health |
| UI-006 | Critical evidence with missing sensor | Show CRITICAL while connected |
| UI-007 | Warning evidence with missing required sensor | Show UNKNOWN overall health and preserve warning evidence |
| UI-008 | Measurement close to threshold | Preserve exact assessment and precision context |
| UI-009 | Invalid threshold ordering | Reject submission with understandable feedback |
| UI-010 | Concurrent threshold update | Require review of current configuration |
| UI-011 | Acknowledge an eligible alert | Preserve alert identity and record acknowledgement |
| UI-012 | Resolve without recovery | Prevent invalid resolution |
| UI-013 | Escalate acknowledged warning | Apply confirmed escalation policy |
| UI-014 | Missing telemetry interval | Display a visible chart gap |
| UI-015 | History exceeds seven days | Explain permitted range |
| UI-016 | Unauthorized administrative navigation | Prevent protected access |
| UI-017 | Invalid maintenance transition | Reject operation and preserve committed state |
| UI-018 | Reliability denominator is zero | Display unavailable reason |
| UI-019 | CSV exceeds 10,000 rows | Reject export and explain narrower filters |
| UI-020 | SSE interruption | Continue five-second fallback polling |
| UI-021 | SSE reconnection | Retrieve current authorized snapshot |
| UI-022 | Superseded API response | Preserve latest selected view |
| UI-023 | Session expiry during polling | Stop protected updates and clear protected data |
| UI-024 | Source A interruption | Continue authorized source B monitoring |
| UI-025 | Duplicate MQTT delivery | Preserve previously committed monitoring results |
| UI-026 | Insufficient anomaly baseline | Display non-evaluable reason |
| UI-027 | Incompatible prediction model | Display unavailable experimental result |
| UI-028 | Audit search | Show authorized paginated results without secrets |
| UI-029 | Keyboard-only navigation | Complete essential workflows |
| UI-030 | Mobile viewport | Complete essential workflows at 360 CSS pixels |
| UI-031 | Tablet viewport | Complete essential workflows at 768 CSS pixels |
| UI-032 | Desktop viewport | Complete essential workflows at 1440 CSS pixels |
| UI-033 | Browser communication failure | Distinguish stale browser data from equipment connectivity |
| UI-034 | Uncertain mutation outcome | Check committed state before retry |
| UI-035 | Logout or role change | Remove protected content and terminate live updates |
| UI-036 | Newly registered equipment before its first qualifying communication | Show UNKNOWN connectivity and UNKNOWN current health, with no previous health value |

Record the implementation revision, browser, device or
viewport, test data, expected result, actual result and
supporting evidence for each executed test.

Trace applicable UI tests to functional requirements,
non-functional requirements and API acceptance tests.

## 24. Decisions requiring implementation confirmation

| Area | Required confirmation |
|---|---|
| Visual design | Validate final layouts, typography, colours and component states |
| Navigation | Validate browser routes and authorized navigation behaviour |
| Responsiveness | Verify breakpoints and intermediate viewport sizes |
| Accessibility | Verify keyboard, contrast, reflow and screen-reader behaviour |
| Alert management | Confirm escalation and resolution policies |
| Operating state | Confirm permitted states and transitions |
| API integration | Complete executable schemas and required response fields |
| Live updates | Confirm heartbeat, reconnection and stale-data timing |
| Reporting | Confirm interval boundaries and aggregation presentation |
| Security | Verify session, CSRF and authorization behaviour |
| Performance | Measure rendering, chart and refresh behaviour |
| Testing | Complete automated and manual acceptance verification |

This design covers the user-facing responsibilities and
monitoring implications of all 25 EquipHealth modules.

Detailed screen wireframes, implementation, integration,
accessibility verification and acceptance-test execution
remain pending.

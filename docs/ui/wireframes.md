# EquipHealth - Responsive wireframes

Draft v0.5 | 30 December 2026 | Reference commit 18955f4

[UI and UX design](ui-design.md) and [API design](../api/api-design.md)

## WF-01 - Fleet dashboard

Route: /fleet

Related modules: M01, M06, M07 and M14.

All four human roles can inspect equipment within their authorized scope.
Keep the simulated equipment label visible.

### Layout

Use the Hybrid Engineering dashboard design.

1. Application navigation and user controls.
2. Fleet heading, simulated-equipment label and update status.
3. Last successful refresh time in UTC.
4. Filtered fleet summary.
5. Equipment filters and reset action.
6. Selected equipment evidence and recent telemetry trend.
7. Equipment results and investigation actions.
8. Result count, pagination and refresh feedback.

### Fleet summary

Display the following authorized counts.

- Total equipment.
- Healthy equipment.
- Warning equipment.
- Critical equipment.
- Unknown health.
- Disconnected equipment.

Keep health and connectivity counts separate.

### Equipment filters

| Filter | Default selection | Available selections |
|---|---|---|
| Health | All health statuses | Healthy, Warning, Critical, Unknown |
| Connectivity | All connectivity statuses | Connected, Disconnected, Unknown |
| Category | All categories | Authorized equipment categories from the API |

Support combined filtering and a Reset action.

Retrieve equipment categories dynamically.
Do not restrict the application to illustrative categories.

### Selected equipment evidence

Display a compact investigation panel for the selected equipment.

Include available authorized information covering:

- Equipment identifier and name.
- Current health and connectivity.
- Relevant sensor assessment.
- Measurement value and unit.
- Measurement timestamp in UTC.
- Applicable threshold information.
- Recent bounded telemetry trend.
- Equipment details action.

Use backend assessments for health decisions.

Display missing measurements as unavailable.
Preserve gaps in telemetry charts.
Never present stale measurements as current readings.

Keep detailed historical analysis and diagnostics on their
dedicated screens.

### Equipment results

Display the following information for each equipment item.

- Equipment identifier and name.
- Equipment category.
- Current health.
- Connectivity.
- Reported operating state.
- Last qualifying receipt time.
- Active alert count.
- Equipment details action.

Keep current health, last known health, connectivity and
reported operating state distinct.

Never infer that disconnected equipment has stopped operating.

### Live update behaviour

Display the applicable update state.

- Loading.
- Live.
- Polling.
- Reconnecting.
- Stale.
- Unavailable.

Use authorized Server-Sent Events and the agreed five-second
fallback polling policy.

Preserve active filters, selected equipment and keyboard focus
during automatic refreshes where possible.

### Responsive behaviour

#### Desktop - 1440 CSS px

- Persistent labelled navigation sidebar.
- Horizontal fleet summary.
- Visible filter controls.
- Selected equipment investigation panel.
- Equipment results table.

#### Tablet - 768 CSS px

- Collapsible navigation.
- Responsive summary arrangement.
- Compact filter controls.
- Stacked investigation panels where required.
- Equipment table with essential columns.

#### Mobile - 360 CSS px

- Navigation drawer with an accessible menu button.
- Compact fleet summary.
- Expandable filter panel.
- Single-column equipment cards.
- Accessible selected equipment evidence.
- Touch-friendly investigation actions.

Preserve essential information and authorized actions across
all supported viewport sizes.

Use content-driven breakpoints and verify intermediate widths.

### Interaction and recovery

Apply the same filters to the fleet summary and equipment query.
Reset pagination when filters change.
On return from equipment details, restore filters, page and scroll position.
Restore focus to the selected equipment or the results heading if it has left the list.

Distinguish loading, an empty fleet, no filter matches and a failed request.
Offer Clear filters when no records match. Offer Retry after a failed read.
If refresh fails, label previous results as stale and show the last successful
refresh time. Preserve the last reported equipment connectivity.

### Review scenarios

- UI-003 and UI-004 - Filter by warning, inspect a result and return.
- UI-005 and UI-036 - Distinguish lost contact from no previous contact.
- UI-029 to UI-032 - Check keyboard navigation and all three target widths.
- UI-033 - Verify that a browser outage cannot change equipment connectivity.

## WF-02 - Equipment details

Route: /equipment/:id

Related modules: M02, M03, M06 and M07.

Allow authorized users to investigate individual equipment,
monitor sensor evidence and access related engineering records.

Keep the simulated-equipment label visible.

### Layout

1. Application navigation and user controls.
2. Breadcrumb and return-to-fleet action.
3. Equipment identity and monitoring summary.
4. Current condition and supporting explanation.
5. Equipment investigation navigation.
6. Sensor evidence and measurement details.
7. Recent telemetry charts.
8. Related alerts and investigation actions.
9. Live update status and refresh feedback.

### Equipment identity

Display available authorized information.

- Equipment identifier.
- Equipment name.
- Equipment category.
- Monitoring status.
- Last successful refresh time in UTC.

Preserve equipment identity above the detailed content.

### Equipment condition

Display separate indicators for:

- Current equipment health.
- Last known health and timestamp.
- Equipment connectivity.
- Reported operating state and timestamp.
- Last qualifying communication receipt.
- Health evaluation timestamp.
- Active alert count.

Provide a concise explanation of the current assessment
using available backend evidence.

Never infer equipment operation from connectivity alone.

### Investigation navigation

Provide access to the following sections.

| Section | Purpose |
|---|---|
| Overview | Current equipment condition and monitoring summary |
| Sensors | Sensor readings, quality and threshold evidence |
| History | Historical telemetry investigation |
| Diagnostics | Correlated measurement and alert evidence |
| Alerts | Equipment-specific alert investigation |
| Maintenance | Associated maintenance records |
| Reliability | Equipment reliability calculations |
| Experimental analytics | Anomaly detection and prediction results |

Display only authorized sections and actions.

Preserve the selected equipment context when navigating
between related screens.

### Sensor evidence

Present sensor information using a responsive table
or individual sensor cards.

Include available authorized information.

- Sensor identifier.
- Sensor name or measurement type.
- Latest measurement value.
- Measurement unit.
- Measurement quality.
- Sensor assessment.
- Measurement timestamp.
- Applicable threshold information.
- Evidence freshness.

Provide a sensor selection action to inspect detailed
measurements and recent telemetry.

### Illustrative sensor evidence

| Sensor | Measurement | Quality | Assessment |
|---|---:|---|---|
| T1 - Temperature | 85.000000 °C | GOOD | WARNING |
| V1 - Vibration | 2.000000 mm/s | GOOD | NORMAL |

These measurements are synthetic examples.

Preserve exact decimal values and original measurement units.

Provide access to full measurement precision.

Display sufficient precision near threshold boundaries
to prevent misleading interpretations.

Never calculate equipment health or alert eligibility
from rounded display values.

### Health interpretation

Render the authoritative backend assessment.

| Condition | Current health |
|---|---|
| No qualifying communication yet | UNKNOWN |
| Disconnected equipment | UNKNOWN |
| No active required sensors | UNKNOWN |
| Qualifying critical evidence while connected | CRITICAL |
| Incomplete required evidence without qualifying critical evidence | UNKNOWN |
| Warning evidence with adequate required evidence | WARNING |
| All required evidence fresh, GOOD and normal | HEALTHY |

Preserve individual sensor assessments when overall
equipment health is unknown.

Keep missing, stale and invalid measurements distinguishable.

Never represent missing measurements as zero.

Never resolve an alert solely because sensor evidence
has become unavailable.

### Recent telemetry charts

Provide interactive charts for selected sensors.

Display:

- Measurement values.
- Original measurement units.
- UTC time axis.
- Measurement quality.
- Applicable warning thresholds.
- Applicable critical thresholds.
- Missing measurement intervals.
- Relevant alert events when available.

Support sensor selection and inspection of individual
measurement points.

Provide timestamp, exact value, unit and quality information
when inspecting a measurement.

Keep incompatible measurement units on separate charts.

Preserve visible gaps across missing telemetry intervals.

Use bounded chart data and the agreed API limits.

Provide an accessible measurement table as an alternative
to graphical presentation.

Provide a navigation action to historical telemetry
for extended investigation.

### Threshold information

Display applicable authorized threshold information.

- Warning threshold.
- Critical threshold.
- Measurement unit.
- Applicable threshold version.
- Effective time when available.

Distinguish current threshold configuration from historical
threshold configuration.

Keep threshold modification within the authorized
administration workflow.

### Live update behaviour

Use the agreed Server-Sent Events and fallback polling policy.

Refresh affected authorized information after receiving
committed-change notifications.

Preserve selected equipment, sensor selection, keyboard focus
and investigation context during refreshes.

Discard superseded responses.

Prevent measurements from previously selected equipment
from appearing under another equipment identity.

Display stale-data warnings after unsuccessful refreshes.

Keep browser communication status separate from equipment
connectivity.

### Responsive behaviour

#### Desktop - 1440 CSS px

- Persistent labelled navigation sidebar.
- Equipment heading and breadcrumb.
- Horizontal condition indicators.
- Investigation navigation.
- Sensor evidence table.
- Telemetry charts and supporting panels.
- Related investigation actions.

#### Tablet - 768 CSS px

- Collapsible application navigation.
- Responsive condition indicators.
- Compact investigation navigation.
- Reduced sensor table columns where appropriate.
- Stacked telemetry and investigation panels.

#### Mobile - 360 CSS px

- Accessible navigation drawer.
- Compact equipment identity.
- Single-column investigation layout.
- Responsive condition indicators.
- Individual sensor cards.
- Expandable measurement details.
- Full-width telemetry charts.
- Touch-friendly investigation actions.

Preserve essential engineering information across
all supported viewport sizes.

### Interaction and recovery

Distinguish the following interface conditions.

- Initial loading.
- Equipment unavailable.
- Unauthorized access.
- No configured sensors.
- No qualifying communication.
- Missing measurements.
- Stale measurements.
- Failed data retrieval.
- Interrupted live updates.

Offer Retry for recoverable read failures.

Avoid exposing protected equipment information through
authorization errors.

Restore fleet filters, pagination, scroll position and
keyboard focus when returning to the fleet dashboard.

### Accessibility

Provide visible text labels alongside status colours.

Support keyboard navigation through sensor selections,
investigation controls and measurement details.

Provide meaningful chart descriptions and accessible
measurement tables.

Avoid moving keyboard focus during automatic updates.

### Review scenarios

- UI-004 - Return to the fleet with navigation context preserved.
- UI-005 - Distinguish current health from last known health after disconnection.
- UI-006 - Preserve critical health with qualifying critical evidence.
- UI-007 - Preserve warning evidence when overall health becomes unknown.
- UI-008 - Verify measurement precision near threshold boundaries.
- UI-014 - Preserve visible gaps in telemetry charts.
- UI-020 and UI-021 - Verify fallback polling and reconnection.
- UI-022 - Prevent superseded responses from replacing selected information.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-033 - Distinguish browser communication failure from equipment disconnection.
- UI-036 - Verify newly registered equipment before first contact.

## WF-03 - Historical telemetry

Route: /equipment/:id/history

Related module: M11.

Allow authorized users to investigate historical sensor
measurements, trends and abnormal conditions.

### Layout

1. Application navigation and equipment breadcrumb.
2. Equipment identity and historical telemetry heading.
3. Sensor selection and UTC time-range controls.
4. Interactive telemetry charts.
5. Measurement quality and threshold context.
6. Original measurement records.
7. Pagination and result information.
8. Navigation to related diagnostics and alerts.

### Historical query controls

Provide the following controls.

- Authorized equipment selection.
- Sensor selection.
- Start date and time.
- End date and time.
- Apply filters.
- Reset filters.

Use UTC timestamps with explicit time zone labels.

| Setting | Limit |
|---|---|
| Default time interval | 1 hour |
| Maximum time interval | 7 days |
| Maximum records per page | 100 |
| Maximum chart points per series | 1,000 |

Use start-inclusive and end-exclusive time intervals.

Reject invalid time ranges with understandable feedback.

### Interactive telemetry charts

Display selected measurements against a UTC time axis.

Include:

- Sensor identity.
- Measurement values and units.
- Measurement quality.
- Applicable threshold versions.
- Warning and critical threshold lines.
- Associated alert events.
- Missing measurement intervals.

Provide interactive inspection of individual measurements.

Support accessible sensor selection and time-range changes.

Display incompatible measurement units on separate charts.

Never connect chart lines across missing intervals.

Use the proposed minimum and maximum aggregation for
dense measurement series across at most 500 time buckets.

Distinguish aggregated chart values from original readings.

### Measurement records

Provide a paginated table containing available authorized
measurement information.

- Equipment identifier.
- Sensor identifier.
- Reading identifier.
- Source identifier.
- Measurement timestamp.
- Receipt timestamp.
- Exact measurement value.
- Measurement unit.
- Quality classification.

Preserve original decimal precision and UTC timestamps.

Use stable cursor-based pagination.

Preserve filters and time boundaries across pages.

### Responsive behaviour

- Desktop uses full-width charts and measurement tables.
- Tablet stacks chart panels and reduces secondary columns.
- Mobile uses expandable filters, individual charts and
  accessible measurement cards or tables.

### Interaction and recovery

Distinguish loading, empty results, invalid ranges,
failed requests and unavailable historical information.

Preserve the selected investigation interval during
automatic updates.

Discard responses belonging to superseded queries.

Provide Retry for recoverable read failures.

### Review scenarios

- UI-008 - Preserve precision-sensitive measurement values.
- UI-014 - Display visible gaps in missing telemetry.
- UI-015 - Reject history requests exceeding seven days.
- UI-022 - Prevent superseded results from replacing current results.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- API-033 - Page across equal measurement timestamps without missing or repeating readings.

## WF-04 - Diagnostics

Route: /equipment/:id/diagnostics

Related module: M15.

Allow authorized users to investigate equipment abnormalities
using related telemetry, alert events and diagnostic evidence.

### Layout

1. Equipment identity and investigation heading.
2. Sensor and UTC time-range selection.
3. Equipment condition summary.
4. Aligned measurement charts.
5. Alert and measurement event timeline.
6. Diagnostic observations and suggestions.
7. Supporting evidence and limitations.
8. Related investigation actions.

### Investigation controls

Allow selection of authorized equipment, sensors and
the applicable investigation interval.

Preserve investigation context when navigating from
equipment details, history or alert investigation.

Apply the agreed historical query limits where applicable.

### Aligned measurement charts

Display selected sensor measurements on aligned UTC axes.

Allow comparison of temperature, vibration and other
supported sensor measurements.

Keep incompatible measurement units separate.

Display missing measurements, quality classifications,
threshold context and associated alert events.

Provide access to exact original measurement values.

### Event timeline

Present available authorized events chronologically.

Include relevant events such as:

- Sensor measurements.
- Threshold violations.
- Alert creation.
- Severity escalation.
- Severity reduction.
- Alert acknowledgement.
- Alert resolution.

Keep measurement timestamps and decision timestamps
distinguishable.

Allow selection of an event to inspect supporting evidence.

### Diagnostic suggestions

Display each available diagnostic suggestion with:

- Observation summary.
- Relevant equipment and sensor identifiers.
- Supporting measurements.
- Applicable diagnostic rule.
- Associated alert identifiers.
- Evidence limitations.
- Uncertainty.

Clearly distinguish observed facts from diagnostic
interpretations.

Never present a suggested explanation as a confirmed
mechanical cause.

### Investigation actions

Provide authorized navigation to:

- Equipment overview.
- Historical telemetry.
- Related alert investigation.
- Associated maintenance records.

Preserve selected equipment and investigation context.

### Responsive behaviour

- Desktop supports aligned charts and evidence panels.
- Tablet stacks charts and diagnostic observations.
- Mobile uses single-column charts and expandable
  evidence sections.

### Interaction and recovery

Explain insufficient evidence, unavailable sensors,
missing intervals and failed requests separately.

Do not fabricate diagnostic conclusions when supporting
evidence is unavailable.

### Review scenarios

- Verify alignment of measurements and alert events.
- Verify evidence references for diagnostic suggestions.
- Verify uncertainty and evidence limitations.
- Verify behaviour with incomplete sensor information.
- UI-014 - Preserve missing measurement intervals.
- UI-022 - Preserve the latest investigation selection.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.

## WF-05 - Alert management

Route: /alerts

Related modules: M09 and M10.

Allow authorized users to monitor, filter and investigate
equipment alerts.

### Layout

1. Application navigation and alert heading.
2. Live update indicator and last refresh time.
3. Alert filters.
4. Filtered alert results.
5. Severity and lifecycle indicators.
6. Alert investigation actions.
7. Pagination and refresh feedback.

### Alert filters

| Filter | Default selection | Available selections |
|---|---|---|
| Equipment | All equipment | Authorized equipment |
| Severity | All severities | Warning, Critical |
| Lifecycle | All statuses | Open, Acknowledged, Resolved |
| Opened at (UTC) | All dates | Start-inclusive and end-exclusive interval |

Support combined filtering and a Reset action.

Retrieve equipment selections dynamically.

Reset pagination when filters change.

### Alert results

Display available authorized alert information.

- Alert identifier.
- Equipment identifier and name.
- Sensor identifier.
- Threshold rule identifier.
- Applicable rule version.
- Severity.
- Lifecycle status.
- Occurrence count.
- Opening timestamp.
- Last occurrence timestamp.
- Alert investigation action.

Use stable pagination and the approved API limits.

### Severity indicators

| Severity | Presentation |
|---|---|
| WARNING | Warning label and amber indicator |
| CRITICAL | Critical label and red indicator |

### Lifecycle indicators

| Status | Meaning |
|---|---|
| OPEN | Requires attention |
| ACKNOWLEDGED | Human attention recorded |
| RESOLVED | Resolution recorded |

Keep severity and lifecycle status separate.

Use visible text and accessible symbols alongside colour.

### Alert identity and updates

Preserve the same unresolved alert identity for the same
equipment, sensor and stable threshold-rule combination.

Reflect repeated eligible occurrences without displaying
duplicate active alerts.

Display severity changes using the existing unresolved
alert identity.

Preserve resolved alert history.

Display a new alert identity for a recurring abnormal
condition after resolution.

### Live update behaviour

Use authorized Server-Sent Events and the agreed fallback
polling policy.

Refresh affected information after committed changes.

Preserve filters, pagination and keyboard focus where possible.

Avoid unexpected navigation during automatic updates.

Show stale-data feedback when refresh fails.

### Responsive behaviour

- Desktop uses a filter toolbar and alert results table.
- Tablet uses compact filters and essential alert columns.
- Mobile uses expandable filters and individual alert cards.

Keep alert identity, equipment, sensor, severity,
lifecycle status and investigation action accessible.

### Interaction and recovery

Selecting an alert opens its investigation screen.

Preserve filters, pagination, scroll position and focus
when returning from alert investigation.

Distinguish an empty alert collection from filtered-empty
results, loading and failed requests.

### Review scenarios

- Verify combined equipment and severity filters.
- Verify separate severity and lifecycle indicators.
- Verify repeated occurrences preserve alert identity.
- Verify recurrence after resolution receives a new identity.
- UI-020 and UI-021 - Verify polling fallback and reconnection.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-033 - Distinguish browser communication failure from equipment status.

## WF-06 - Alert investigation

Route: /alerts/:id

Related modules: M09 and M10.

Allow authorized users to investigate alert evidence,
review lifecycle history and perform eligible actions.

### Layout

1. Breadcrumb and return-to-alerts action.
2. Alert identity and condition summary.
3. Equipment and sensor information.
4. Supporting measurement evidence.
5. Applicable threshold configuration.
6. Associated telemetry chart.
7. Occurrence and lifecycle history.
8. Authorized acknowledgement and resolution actions.
9. Related diagnostics and maintenance navigation.

### Alert summary

Display available authorized information.

- Alert identifier.
- Equipment identity.
- Sensor identifier.
- Rule identifier and version.
- Current severity.
- Lifecycle status.
- Occurrence count.
- Opening timestamp.
- Last occurrence timestamp.
- Current revision.

### Supporting evidence

Display the available measurements and threshold evidence
associated with the alert.

Include:

- Exact measurement value.
- Measurement unit.
- Measurement quality.
- Measurement timestamp.
- Applicable warning threshold.
- Applicable critical threshold.
- Relevant threshold version.
- Associated telemetry trend.

Preserve historical threshold context.

Distinguish current equipment health from the individual
sensor alert condition.

### Lifecycle history

Provide a chronological transition timeline.

Display available information for each transition.

- Previous lifecycle state.
- Resulting lifecycle state.
- Severity change where applicable.
- Authorized actor or system actor.
- Transition timestamp.
- Recorded reason.
- Supporting evidence.

Preserve earlier acknowledgements and historical transitions.

### Authorization

| Role | View | Acknowledge | Resolve |
|---|---|---|---|
| Administrator | Yes | Eligible | Eligible |
| Equipment Engineer | Yes | Eligible | Eligible |
| Maintenance Engineer | Yes | Eligible | Eligible |
| Fleet Manager | Yes | No | No |

Apply authorized resource scope and backend permission checks
to every operation.

### Acknowledgement workflow

1. Inspect the current alert and supporting evidence.
2. Select Acknowledge when eligible.
3. Enter the required reason.
4. Review and confirm the action.
5. Submit the expected revision and reason.
6. Display success after committed confirmation.
7. Refresh alert details and transition history.

Acknowledgement records human attention.

Acknowledgement alone cannot establish recovery.

### Resolution workflow

1. Inspect current recovery evidence.
2. Select Resolve when authorized and eligible.
3. Enter the required reason.
4. Review and confirm the action.
5. Submit the expected revision and reason.
6. Display the committed result.
7. Refresh alert details and transition history.

Require valid current recovery evidence for manual resolution.

Missing, stale or BAD measurements cannot establish recovery.

A severity reduction alone cannot establish recovery.

If an abnormal condition returns before manual resolution,
preserve the existing unresolved alert identity.

Refresh the current evidence and prevent resolution while
the abnormal condition remains active.

Recheck recovery eligibility within the backend resolution
transaction.

Disconnection alone cannot establish recovery.

Distinguish administrative closure from measurement-based
recovery.

### Escalation behaviour

Under the proposed escalation policy, an acknowledged
warning that becomes critical returns to OPEN and requires
renewed acknowledgement.

Preserve the existing unresolved alert identity and
previous acknowledgement history.

Repeated measurements of the same severity must not
reset acknowledgement.

Confirm the final escalation and automatic or manual
resolution policy before implementation.

### Concurrency and failure handling

Prevent repeated submissions while an action is pending.

Submit the expected alert revision.

For HTTP 409 conflicts, retrieve the current alert and
require user review before another submission.

When the committed outcome is uncertain, retrieve current
state before permitting another attempt.

Never automatically repeat an uncertain human mutation.

Preserve valid form input after correctable validation errors.

Avoid overwriting incomplete human input during live updates.

### Responsive behaviour

- Desktop uses evidence panels, telemetry charts and timeline.
- Tablet stacks evidence and lifecycle sections.
- Mobile uses single-column details, expandable evidence
  and accessible confirmation controls.

Keep the current severity and lifecycle status visible
during investigation.

### Review scenarios

- UI-011 - Acknowledge an eligible alert.
- UI-012 - Prevent resolution without recovery evidence.
- UI-013 - Verify the confirmed escalation policy.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Verify uncertain mutation outcome handling.
- API-017 - Verify concurrent acknowledgement conflicts.
- API-018 - Reject resolution without recovery evidence.

## WF-07 - Maintenance management

Route: /maintenance

Related module: M16.

Provide an authorized workspace for reviewing, creating,
assigning and tracking equipment maintenance work.

### Layout

1. Application navigation and maintenance heading.
2. Simulated-equipment indicator.
3. Authorized New work action.
4. Maintenance status summary.
5. Equipment and maintenance filters.
6. Maintenance records.
7. Result count, pagination and refresh feedback.

### Access permissions

| Role | View | Create and manage |
|---|---|---|
| Administrator | Yes | Yes |
| Equipment Engineer | Yes | No |
| Maintenance Engineer | Yes | Yes |
| Fleet Manager | Yes | No |

Apply equipment authorization scope to every operation.

Enforce permissions through the backend.

### Maintenance summary

Display authorized counts for the selected filters when
aggregate results are available.

- Planned work.
- Work in progress.
- Completed work.
- Cancelled work.

Keep completed and cancelled records available for review.

Do not calculate fleet-wide totals from a single result page.

### Maintenance filters

| Filter | Default selection | Available selections |
|---|---|---|
| Equipment | All equipment | Authorized equipment |
| Status | All statuses | Planned, In progress, Completed, Cancelled |

Support combined filtering and a Reset action.

Retrieve equipment selections dynamically.

Support assignee filtering when confirmed by the API contract.

Reset pagination whenever filters change.

### Maintenance records

Display the following information.

| Field | Purpose |
|---|---|
| Work ID | Open the maintenance record |
| Equipment | Identify the affected equipment |
| Work description | Explain the maintenance task |
| Assignee | Identify the responsible person |
| Status | Display the current lifecycle state |
| Last updated | Display the latest committed update in UTC |
| Actions | Open details and permitted operations |

Use stable pagination with a maximum of 100 records per page.

Preserve applicable filters and navigation context when
returning from maintenance details.

### Create maintenance work

Provide a labelled creation form containing:

- Authorized equipment selection.
- Work description.
- Eligible assignee.
- Initial observations where applicable.

Display required fields and validation feedback.

Create new work in the PLANNED state.

Prevent duplicate submissions while a request is pending.

Display the assigned work identifier after confirmed creation.

### Interaction and recovery

Distinguish loading, empty results, filtered empty results,
authorization failures and service failures.

Preserve unsaved form input during recoverable errors.

Prevent automatic refresh from overwriting active edits.

Reconcile uncertain submission outcomes before retrying.

### Responsive behaviour

- Desktop uses a summary row, horizontal filters and
  a maintenance results table.
- Tablet uses wrapping filters and prioritized columns.
- Mobile uses stacked filters and maintenance record cards.

Keep work identifiers, equipment, status and permitted
actions accessible at every supported width.

### Review scenarios

- Verify authorized maintenance creation.
- Verify read-only access for Equipment Engineer and Fleet Manager.
- Verify combined filtering and empty results.
- UI-017 - Reject invalid maintenance transitions.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Reconcile uncertain mutation outcomes.

## WF-08 - Maintenance details

Route: /maintenance/:id

Related module: M16.

Display a maintenance record, its supporting evidence,
authorized operations and complete transition history.

### Layout

1. Return to maintenance navigation.
2. Work identifier and equipment identity.
3. Work description and lifecycle status.
4. Assignee and timestamps.
5. Observations and supporting evidence.
6. Authorized editing and transition actions.
7. Failure and repair information.
8. Chronological maintenance history.

### Work information

Display:

- Work identifier.
- Equipment identifier and name.
- Work description.
- Current status.
- Assigned person.
- Recorded observations.
- Creation and update timestamps in UTC.
- Current record revision.

Provide navigation to the related equipment where authorized.

### Maintenance lifecycle

| Current state | Permitted actions |
|---|---|
| PLANNED | Start work, Cancel work |
| IN_PROGRESS | Complete work, Cancel work |
| COMPLETED | Review only |
| CANCELLED | Review only |

Display only actions permitted by the current role
and lifecycle state.

Completed and cancelled records are terminal.

Prevent reopening or editing terminal records.

### Transition confirmation

Display the work identifier, equipment, current state,
proposed state and required reason.

Require explicit confirmation before submission.

Submit the expected record revision where applicable.

Recheck authorization, revision and lifecycle eligibility
through the backend.

Display the new state only after confirmed success.

### Observation intervals

Provide authorized entry and review of:

- Equipment identity.
- Observation category.
- UTC start and end times.
- Supporting observations and provenance.

Reject invalid interval ordering, prohibited overlaps
and contradictory observation states.

Keep unknown observation periods identifiable.

### Confirmed failures

Require explicit failure evidence including the affected
equipment, occurrence time and relevant work information.

An equipment alert alone does not establish a confirmed
equipment failure.

Keep alert evidence and confirmed failures distinguishable.

### Repair intervals

Display the associated work record, repair start,
repair end and completion status.

Validate interval boundaries and supporting evidence.

Prevent double counting repair time within observed
downtime when calculating availability.

### Maintenance history

Present chronological events with:

- Previous state.
- New state.
- Authorized actor.
- UTC timestamp.
- Recorded reason.

Preserve historical transitions.

### Interaction and recovery

When a revision conflict occurs, retrieve the current
committed record and explain the conflict.

Preserve permitted unsaved input for review.

Require the user to review the latest state before
submitting another change.

Reconcile uncertain outcomes before retrying.

### Responsive behaviour

- Desktop uses work details and supporting evidence panels
  with a chronological history.
- Tablet stacks evidence and history sections.
- Mobile uses a single-column layout with accessible
  confirmation controls and expandable supporting evidence.

### Review scenarios

- UI-017 - Prevent invalid lifecycle transitions.
- API-019 - Reject edits to completed maintenance work.
- DB-021 - Reject prohibited observation interval overlaps.
- Verify that an alert alone cannot confirm equipment failure.
- Verify concurrent updates and revision conflicts.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Verify uncertain mutation outcome handling.

## WF-09 - Reliability analytics

Route: /equipment/:id/reliability

Related module: M17.

Allow authorized users to evaluate equipment reliability
using confirmed operational and maintenance evidence.

### Layout

1. Equipment identity and navigation.
2. Reporting interval selection.
3. Reliability metric summaries.
4. Observation coverage visualization.
5. Supporting calculation evidence.
6. Unavailable result explanations.
7. Related maintenance navigation.

### Reporting interval

Display the selected UTC start and end times.

Use start-inclusive and end-exclusive intervals.

Validate the interval before requesting results.

Preserve the selected equipment and interval during review.

### Reliability metrics

| Metric | Calculation | Display unit |
|---|---|---|
| MTBF | Observed operating time / confirmed failures | Hours |
| MTTR | Total completed repair duration / completed repairs | Hours |
| Observed availability | Observed uptime / eligible observation time | Percentage |

Display backend-calculated results.

Preserve the original calculation precision independently
of presentation formatting.

Evaluate each metric independently.

### Observation coverage

Provide a labelled visualization distinguishing:

- Observed uptime.
- Observed downtime.
- Unknown observation periods.

Display the supporting durations alongside the visualization.

Exclude unknown periods from eligible observation time.

Provide an accessible textual alternative.

### Calculation evidence

Display the selected reporting interval and:

- Observed operating duration.
- Confirmed failure count.
- Completed repair count.
- Completed repair duration.
- Eligible observation duration.
- Excluded unknown duration.

Explain the meaning and calculation of each metric.

### Unavailable results

| Condition | Expected presentation |
|---|---|
| No confirmed failures | MTBF unavailable with explanation |
| No completed repairs | MTTR unavailable with explanation |
| No eligible observation time | Availability unavailable with explanation |

Do not substitute zero, infinity or a misleading percentage
for an unavailable result.

Keep independently available metrics visible.

### Review example

For a 120-hour reporting interval:

- Observed uptime is 90 hours.
- Observed downtime is 10 hours.
- Unknown observation time is 20 hours.
- Confirmed failures total 3.
- Completed repairs total 2.
- Completed repair duration totals 6 hours.

Expected results:

- MTBF is 30 hours.
- MTTR is 3 hours.
- Observed availability is 90 percent.

### Interaction and recovery

Distinguish unavailable calculations from failed requests.

Discard responses belonging to superseded reporting queries.

Provide Retry for recoverable failures.

### Responsive behaviour

- Desktop displays three metric summaries in one row.
- Tablet wraps metric summaries and evidence sections.
- Mobile stacks metrics, coverage and calculation evidence.

Keep metric names, values, units and unavailable reasons
visible at every supported width.

### Review scenarios

- Verify calculations using known observation evidence.
- Verify exclusion of unknown observation periods.
- Verify that repair time is counted correctly.
- UI-018 - Explain zero-denominator results.
- API-029 - Verify independent unavailable results.
- UI-022 - Prevent superseded results from replacing current results.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.

## WF-10 - Reports and export

Route: /reports

Related module: M18.

Provide authorized telemetry reporting and CSV export
with explicit selection criteria and resource limits.

### Layout

1. Reports heading.
2. Equipment selection.
3. Sensor selection.
4. UTC reporting interval.
5. Selected report criteria.
6. Export limit information.
7. CSV export action.
8. Progress, completion and error feedback.

### Report selection

| Selection | Behaviour |
|---|---|
| Equipment | Retrieve authorized equipment |
| Sensors | Retrieve applicable authorized sensors |
| Start time | Inclusive UTC boundary |
| End time | Exclusive UTC boundary |
| Format | CSV |

Support valid sensor selections for the selected equipment.

Clear incompatible sensor selections when equipment changes.

Use the history interval defaults for the proposed
telemetry report interface, subject to export contract
confirmation.

Display the selected interval before submission.

### Report preview

Where supported, display representative original readings
for the selected criteria.

Include equipment, sensor, measurement time, value,
unit and quality.

Clearly distinguish preview rows from the complete report.

Do not derive export contents from aggregated chart points.

### CSV export

Request the authorized telemetry CSV endpoint.

Preserve:

- Equipment and sensor identity.
- Original measurement values.
- Measurement units.
- Measurement timestamps in UTC.
- Measurement quality.

Apply authorization and filtering through the backend.

Limit exports to 10,000 data rows excluding the header.

Reject oversized exports before transmitting file content.

Prevent silent truncation.

### Export limit handling

| Selected data rows | Expected behaviour |
|---|---|
| 1 to 9,999 | Permit authorized export |
| 10,000 | Permit authorized export |
| 10,001 or more | Reject export and explain the limit |

When the export limit is exceeded, suggest:

- Selecting fewer sensors.
- Reducing the reporting interval.
- Dividing the request into non-overlapping intervals.

Display a clear empty-results message when no matching
readings are available.

### Security and privacy

Require server-side CSV field escaping.

Protect spreadsheet consumers against formula-leading text.

Exclude passwords, credentials, tokens and unrelated
protected information.

Recheck authorization before transmitting report content.

### Interaction and recovery

Prevent repeated submissions while an export is pending.

Preserve selected criteria after recoverable errors.

Distinguish invalid selections, missing results,
authorization failures, oversized exports and service failures.

Display completion feedback only after successful response
handling.

### Responsive behaviour

- Desktop uses grouped selection controls and a report preview.
- Tablet uses wrapping selection controls and prioritized data.
- Mobile uses stacked inputs and accessible export actions.

Keep the selected equipment, reporting interval and
export limit visible before submission.

### Review scenarios

- Verify authorized filtered CSV export.
- Verify original measurement precision and UTC timestamps.
- Verify correct escaping of CSV fields.
- Verify spreadsheet formula protection.
- Verify the 10,000-row boundary.
- UI-019 - Explain oversized export selections.
- API-020 - Reject oversized exports before transmission.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.

## WF-11 - Equipment administration

Route: /admin/equipment

Related module: M02.

Provide an administrator-only workspace for registering,
editing and deactivating simulated equipment and managing
equipment categories.

### Layout

1. Administration navigation and equipment heading.
2. Simulated-equipment indicator.
3. Register equipment and Manage categories actions.
4. Equipment search and filters.
5. Equipment registry.
6. Selected equipment configuration.
7. Registration and editing forms.
8. Confirmation and operation feedback.

### Access permissions

Restrict equipment administration to administrators.

Protect direct route access and enforce backend permissions.

Prevent unauthorized registry modifications.

### Equipment registry

Display available authorized information.

| Field | Purpose |
|---|---|
| Equipment ID | Stable equipment identity |
| Equipment name | Human-readable equipment name |
| Category | Registered equipment classification |
| Active status | Administrative monitoring eligibility |
| Revision | Concurrent modification control |
| Actions | View, edit and deactivate |

Keep administrative active status separate from equipment
health, connectivity and reported operating state.

Provide equipment search and category filtering using
supported API parameters.

Support stable pagination and a Reset action.

Retrieve equipment categories dynamically.

### Equipment registration

Provide a labelled form containing:

- Stable equipment identifier.
- Equipment display name.
- Registered equipment category.
- Applicable permitted configuration.

Validate required fields, identifier format and category
compatibility.

Preserve identifier case and leading zeros.

Reject duplicate equipment identifiers.

Display the committed equipment identity after successful
registration.

Newly registered equipment without qualifying communication
has UNKNOWN connectivity and UNKNOWN current health.

Do not invent a previous health assessment.

### Equipment editing

Display the existing configuration before editing.

Permit changes only to supported editable fields.

Keep the stable equipment identifier read-only.

Explain changes that would invalidate sensor associations
or historical references.

Preserve readings, alert identities and maintenance history
when the equipment display name changes.

Submit the expected revision where applicable.

### Equipment category management

Provide authorized category creation and editing.

Display category identifiers, names and available definitions.

Prevent duplicate or incompatible definitions.

Protect categories referenced by existing equipment.

Refresh available category selections after committed changes.

### Equipment deactivation

Display a confirmation containing:

- Equipment identifier and name.
- Current administrative status.
- Monitoring consequences.
- Applicable unresolved alert consequences.
- Required administrative reason.

Explain that deactivation stops new ingestion and scheduled
monitoring for the affected equipment.

Close unresolved alerts administratively with a recorded
reason through the backend transaction.

Preserve historical equipment, telemetry, alert and
maintenance references.

Display success only after committed confirmation.

Do not provide unrestricted permanent deletion.

### Interaction and recovery

Distinguish loading, empty results, filtered empty results,
validation failures and service failures.

Preserve valid form input after correctable errors.

Prevent duplicate submissions while changes are pending.

Retrieve current configuration after a revision conflict.

Require user review before resubmission.

Reconcile uncertain outcomes before retrying.

### Responsive behaviour

- Desktop uses an equipment registry table and configuration
  panel.
- Tablet uses prioritized registry columns and stacked forms.
- Mobile uses equipment cards, expandable filters and
  single-column forms.

Keep equipment identity and deactivation consequences
visible during confirmation.

### Review scenarios

- API-007 - Register equipment with a stable identity.
- Verify duplicate equipment identifier rejection.
- Verify dynamic equipment category selection.
- Verify historical references after equipment renaming.
- Verify administrative alert closure after deactivation.
- UI-016 - Prevent unauthorized administration access.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Reconcile uncertain mutation outcomes.
- UI-036 - Verify newly registered equipment before first contact.

## WF-12 - Sensor configuration

Route: /admin/sensors

Related module: M03.

Provide administrator-only registration, configuration,
association and deactivation of equipment sensors.

### Layout

1. Administration navigation and sensor heading.
2. Equipment selection.
3. Sensor registry.
4. Register sensor action.
5. Selected sensor configuration.
6. Measurement and monitoring settings.
7. Related threshold navigation.
8. Confirmation and validation feedback.

### Equipment selection

Retrieve authorized equipment dynamically.

Display the selected equipment identifier, display name,
category and administrative status.

Retrieve sensor definitions for the selected equipment.

Clear incompatible selections when equipment changes.

Discard responses belonging to previously selected equipment.

### Sensor registry

Display available authorized information.

| Field | Purpose |
|---|---|
| Sensor ID | Stable sensor identity |
| Equipment | Associated equipment |
| Measurement type | Quantity measured |
| Comparison unit | Registered measurement unit |
| Required | Participation in required evidence evaluation |
| Active status | Sensor monitoring eligibility |
| Actions | View, edit and deactivate |

Provide navigation to the applicable threshold configuration.

Distinguish administrative status from measurement quality
and current sensor assessment.

### Sensor registration

Provide a labelled form containing:

- Stable sensor identifier.
- Associated equipment.
- Measurement type.
- Registered comparison unit.
- Required sensor setting.
- Applicable permitted measurement configuration.

Validate the equipment association, measurement type,
unit compatibility and applicable measurement range.

Reject duplicate sensor identities and orphan associations.

Prevent registration against incompatible equipment.

### Illustrative sensor configuration

| Sensor | Measurement type | Unit | Required |
|---|---|---|---|
| T1 | Temperature | °C | Yes |
| V1 | Vibration | mm/s | Yes |

These are synthetic examples.

Retrieve supported sensor definitions and permitted units
through confirmed configuration contracts.

Do not restrict future equipment configurations to these
illustrative sensors.

### Measurement units

Preserve registered measurement units.

Require compatibility between sensor definition,
measurement input and threshold comparison unit.

Reject incompatible units with clear validation feedback.

Automatic unit conversion remains deferred.

Prevent historical measurements from being reinterpreted
through an incompatible configuration change.

### Required sensor behaviour

Explain how required sensor configuration affects equipment
health evaluation.

Missing, stale or BAD required evidence may result in
UNKNOWN equipment health.

Preserve qualifying critical evidence according to the
approved health precedence rules.

An equipment item without active required sensors has
UNKNOWN current health.

Use the authoritative backend assessment.

### Sensor editing

Display existing configuration before editing.

Keep the stable sensor identifier read-only.

Permit only supported configuration changes.

Explain incompatible association or unit changes.

Preserve historical readings and referenced threshold
versions.

Apply expected revision checks where applicable.

### Sensor deactivation

Display the affected sensor and associated equipment.

Explain the monitoring and required-evidence consequences.

Explain applicable alert handling according to the
confirmed backend policy.

Require explicit confirmation.

Preserve historical sensor information and readings.

Refresh the committed sensor configuration and affected
equipment assessment after success.

### Interaction and recovery

Display field-level validation errors.

Preserve permitted input after correctable failures.

Prevent duplicate submissions.

Reject stale configuration changes through the backend.

Never silently replace incompatible values.

Distinguish equipment without sensors from a failed
sensor retrieval request.

### Responsive behaviour

- Desktop uses equipment selection, a sensor registry
  and configuration panels.
- Tablet stacks selection and configuration sections.
- Mobile uses individual sensor cards and labelled
  single-column forms.

Keep units, required status and equipment associations
visible during configuration.

### Review scenarios

- API-008 - Reject an incompatible sensor association.
- DB-011 - Reject an invalid sensor-equipment relationship.
- Verify duplicate sensor identifier rejection.
- Verify incompatible unit rejection.
- Verify required sensor configuration consequences.
- Verify historical reading preservation after deactivation.
- UI-016 - Prevent unauthorized administration access.
- UI-022 - Prevent superseded equipment responses.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Verify uncertain mutation outcome handling.

## WF-13 - Threshold configuration

Route: /admin/thresholds

Related module: M08.

Provide administrator-only creation and versioned
configuration of sensor monitoring thresholds.

### Layout

1. Administration navigation and threshold heading.
2. Equipment and sensor selection.
3. Current threshold configuration.
4. Proposed threshold configuration.
5. Current and proposed comparison.
6. Monitoring impact explanation.
7. Version history.
8. Confirmation and operation feedback.

### Equipment and sensor selection

Retrieve authorized equipment and compatible sensor
definitions dynamically.

Display:

- Equipment identifier and name.
- Sensor identifier.
- Measurement type.
- Registered comparison unit.
- Current threshold rule identifier where available.
- Current threshold version where available.

Clear incompatible configuration when selections change.

### Current threshold configuration

Display available authorized information.

| Field | Purpose |
|---|---|
| Rule ID | Stable threshold rule identity |
| Version | Current immutable configuration version |
| Warning limit | Warning condition boundary |
| Critical limit | Critical condition boundary |
| Unit | Registered comparison unit |
| Effective time | Applicable configuration time |
| Author | Authorized configuration actor where available |

Distinguish sensors without a configured rule from failed
configuration requests.

### Illustrative threshold configuration

| Measurement | Warning | Critical | Unit |
|---|---:|---:|---|
| Temperature | 75.000000 | 90.000000 | °C |
| Vibration | 4.000000 | 8.000000 | mm/s |

These are synthetic configuration examples.

### Threshold editor

Provide persistent labels for:

- Warning threshold.
- Critical threshold.
- Registered comparison unit.
- Current version where applicable.
- Proposed configuration.

Keep the registered comparison unit visible.

Require the warning threshold to be strictly below
the critical threshold.

Validate the applicable sensor range and exact decimal
representation.

Submit threshold values as exact decimal strings.

Reject unsupported precision without silent rounding.

Apply the agreed DECIMAL(12,6) representation policy.

Avoid binary floating-point conversion for precision-sensitive
validation and submission.

### Threshold comparison

Display existing and proposed limits together before
confirmation.

Highlight changed values using text and visual indicators.

Explain that warning and critical boundaries are inclusive.

Evaluate critical conditions before warning conditions
through the backend monitoring policy.

Do not derive authoritative monitoring decisions from
rounded display values.

### Threshold creation and versioning

Create a threshold rule when no existing rule applies.

When updating an existing rule:

1. Retrieve the current version.
2. Enter proposed threshold values.
3. Validate the limits and unit.
4. Review current and proposed values.
5. Confirm the configuration change.
6. Submit the expected version.
7. Display the committed configuration.
8. Refresh version history and affected assessments.

Preserve the stable threshold rule identity.

Create a new immutable version for each committed change.

Preserve previously referenced versions.

### Monitoring impact

Explain that eligible fresh measurements may be reevaluated
after a threshold change.

Preserve the original measurement and receipt timestamps.

A threshold change must not:

- Create another measurement.
- Refresh equipment connectivity.
- Count the same measurement again.
- Rewrite historical measurement values.
- Replace previously referenced threshold versions.

When a threshold change modifies an active alert condition,
preserve its unresolved identity according to the approved
alert lifecycle policy.

Record the applied threshold version.

### Version history

Display available historical configurations with:

- Rule identifier.
- Version number.
- Warning threshold.
- Critical threshold.
- Comparison unit.
- Authorized actor.
- Change timestamp in UTC.

Present earlier versions as read-only evidence.

Allow inspection of configuration changes without
modifying historical records.

### Interaction and recovery

Prevent submission when local validation fails.

Preserve the existing committed configuration following
a rejected update.

For a version conflict, retrieve the latest configuration.

Display the current committed values alongside the
preserved proposed input.

Require explicit review before resubmission.

Reconcile uncertain outcomes before retrying.

### Responsive behaviour

- Desktop displays current and proposed configurations
  side by side with version history.
- Tablet stacks comparison panels where necessary.
- Mobile uses labelled current and proposed values with
  expandable version records.

Preserve numerical precision and unit visibility across
supported viewport sizes.

### Review scenarios

- UI-008 - Verify precision-sensitive presentation.
- UI-009 - Reject invalid threshold ordering.
- UI-010 - Require review after concurrent threshold changes.
- API-016 - Reject an outdated threshold version.
- DB-012 - Verify exact decimal precision and boundaries.
- DB-017 - Preserve original receipt time during reevaluation.
- Verify immutable threshold version history.
- Verify that threshold updates do not refresh connectivity.
- UI-016 - Prevent unauthorized administration access.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Verify uncertain mutation outcome handling.

## WF-14 - Simulator source management

Route: /admin/sources

Related modules: M04, M05, M24 and M25.

Provide administrator-only management of registered
simulator identities and authorized equipment assignments.

Keep simulator execution and machine credentials outside
the human monitoring interface.

### Layout

1. Administration navigation and source heading.
2. Registered simulator sources.
3. Register source action.
4. Selected source information.
5. Authorized equipment assignments.
6. Assignment and revocation controls.
7. Available ingestion evidence.
8. Confirmation and operation feedback.

### Source registry

Display available authorized information.

| Field | Purpose |
|---|---|
| Source ID | Stable simulator identity |
| Enabled status | Administrative submission eligibility |
| Assigned equipment | Authorized equipment scope |
| Actions | Review and manage permitted configuration |

Distinguish source enabled status from actual communication
and equipment connectivity.

An enabled source does not guarantee current telemetry.

### Source registration

Provide authorized registration of a stable source identity.

Validate identifier format and uniqueness.

Preserve case and leading zeros.

Keep simulator source identities separate from human
user accounts.

Do not expose machine credentials through registration
results or administrative views.

### Source assignments

Display authorized equipment and existing assignments.

Provide explicit actions to:

- Grant an equipment assignment.
- Review existing assignments.
- Revoke an equipment assignment.

Display the source and equipment identities together
before confirmation.

Prevent invalid assignments and orphan references.

Recheck source authorization and equipment eligibility
through the backend.

Preserve historical readings after assignment revocation.

### Assignment examples

| Source | Equipment | Permission |
|---|---|---|
| source-a | E1 | Submit authorized equipment information |
| source-b | E2 | Submit authorized equipment information |

These assignments are synthetic examples.

Retrieve actual assignments dynamically.

### Source status management

Allow authorized changes to supported source status fields.

Explain the consequences before disabling a source.

Prevent new unauthorized submissions through the backend.

Keep existing historical readings and audit evidence.

Avoid changing the reported equipment operating state
solely because a source becomes unavailable.

### Ingestion evidence

Where supported by the authorized API, display:

- Source identity.
- Equipment identity.
- Sensor identity.
- Measurement timestamp.
- Server receipt timestamp.
- Measurement quality.
- Available processing correlation identifier.
- Confirmed application processing outcome.

Distinguish MQTT transport acknowledgement from durable
application acceptance.

A broker PUBACK alone cannot establish successful
application processing.

Duplicate delivery must not create duplicate measurements,
refresh connectivity or increment alert occurrences again.

Delayed readings may appear in history without regressing
current monitoring state.

### Independent source behaviour

Preserve independent processing for registered sources.

An interruption affecting source A must not prevent
authorized source B submissions.

When a source resumes communication, preserve reading
identity and applicable duplicate-handling rules.

Keep source authorization separate from equipment
connectivity evaluation.

### Security and privacy

Restrict all source administration to authorized
administrators.

Do not expose:

- MQTT passwords.
- Simulator credentials.
- Access tokens.
- Session identifiers.
- Protected connection information.

Do not provide simulator execution or physical equipment
control through this screen.

Protect administrative changes against unauthorized
requests and CSRF.

Preserve required audit evidence.

### Interaction and recovery

Display the committed assignment state after successful
changes.

Prevent repeated submissions while operations are pending.

Retrieve current state after conflicting or uncertain
operations.

Preserve selection context during recoverable errors.

Clear protected information following authorization loss
or session expiry.

### Responsive behaviour

- Desktop displays a source registry and equipment
  assignment panel.
- Tablet uses stacked source and assignment sections.
- Mobile uses individual source cards and expandable
  equipment assignments.

Keep source identity and affected equipment visible
during assignment confirmation.

### Review scenarios

- Verify source registration and duplicate identity rejection.
- Verify assignment grant and revocation.
- Verify historical reading preservation after revocation.
- UI-016 - Prevent unauthorized administration access.
- UI-024 - Verify independent source operation.
- UI-025 - Verify duplicate delivery handling.
- API-024 - Continue source B processing during source A interruption.
- API-025 - Reject unauthorized MQTT publication.
- API-026 - Handle redelivery following consumer restart.
- API-032 - Reject unauthorized equipment submissions.
- DB-010 - Deny replay following source permission revocation.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Verify uncertain mutation outcome handling.
- UI-035 - Clear protected data after logout or role change.

## WF-15 - User and role management

Route: /admin/users

Related module: M13.

Provide administrator-only management of human application
accounts, role assignments and account access.

Keep human accounts separate from simulator identities.

### Layout

1. Administration navigation and user management heading.
2. Create user action.
3. User search and applicable filters.
4. User account registry.
5. Selected account information.
6. Role assignment controls.
7. Account disablement and credential reset actions.
8. Confirmation and operation feedback.

### User account registry

Display authorized account information.

| Field | Purpose |
|---|---|
| User ID | Stable account identity |
| Login identifier | Authentication identity |
| Assigned roles | Current application permissions |
| Account status | Current access eligibility |
| Actions | View and perform permitted administration |

Provide stable pagination.

Distinguish disabled accounts from active accounts.

Preserve historical references to account identities.

Never display stored password hashes, credentials,
session identifiers or authentication tokens.

### Account creation

Provide labelled fields for the account information
required by the confirmed API contract.

Retrieve available application roles dynamically.

Validate required fields and login identifier uniqueness.

Explain the permissions associated with selected roles.

Require explicit confirmation before account creation.

Use the approved protected credential provisioning process.

Never distribute shared default passwords.

### Role management

Support the approved human application roles.

| Role | Responsibilities |
|---|---|
| Administrator | Protected configuration and administration |
| Equipment Engineer | Monitoring and equipment investigation |
| Maintenance Engineer | Investigation and maintenance management |
| Fleet Manager | Authorized read-only investigation and reporting |

Display existing and proposed role assignments together.

Explain the effect of granting or removing privileges.

Require explicit confirmation before changing roles.

Invalidate affected sessions and event streams following
committed role changes.

Enforce current permissions through the backend.

### Last administrator protection

Prevent operations that would remove or disable the last
active administrator.

Explain why a prohibited operation cannot proceed.

Recheck the active administrator count within the backend
transaction.

Ensure concurrent changes cannot bypass this protection.

### Account disablement

Display the affected account and current roles.

Explain that disabling the account prevents further access
and invalidates existing sessions.

Require confirmation before submission.

Preserve historical audit and business references.

Refresh the committed account status after success.

### Credential reset

Provide an authorized protected reset initiation action.

Identify the affected account before confirmation.

Do not reveal existing credentials.

Keep reset secrets outside account lists, audit displays,
browser logs and diagnostic messages.

Display appropriate confirmation after successful initiation.

### Interaction and recovery

Protect administrative operations against CSRF.

Prevent repeated submissions while operations are pending.

Preserve permitted input following validation failures.

Retrieve current account information after revision
conflicts or uncertain outcomes.

Require explicit review before retrying a change.

Record successful changes and denied operations according
to the approved audit policy.

### Responsive behaviour

- Desktop uses an account registry and account details panel.
- Tablet uses prioritized columns and stacked permission forms.
- Mobile uses account cards and single-column administration
  controls.

Keep the affected account identity and authorization
consequences visible during confirmation.

### Review scenarios

- Verify account creation and duplicate login rejection.
- Verify authorized role assignment.
- Verify account disablement and session invalidation.
- Verify protected credential reset initiation.
- API-003 - Reject unauthorized administrative operations.
- API-004 - Reject protected changes without valid CSRF protection.
- API-006 - Preserve the last active administrator.
- API-031 - Invalidate sessions after role changes.
- UI-016 - Prevent unauthorized administration access.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Reconcile uncertain mutation outcomes.
- UI-035 - Clear protected information after access changes.

## WF-16 - System configuration

Route: /admin/configuration

Related module: M13.

Provide an administrator-only interface for reviewing and
changing approved application configuration.

### Layout

1. Administration navigation and configuration heading.
2. Configuration categories.
3. Selected configuration information.
4. Current and proposed values.
5. Validation and operational impact information.
6. Confirmation controls.
7. Committed change feedback.

### Configuration scope

Display only configuration explicitly permitted by the
backend configuration contract.

Organize available settings into meaningful functional
categories.

Keep equipment, sensors, thresholds, simulator sources
and user management within their dedicated screens.

Do not expose unrestricted application properties,
environment variables or infrastructure settings.

### Configuration information

Display available authorized information.

| Field | Purpose |
|---|---|
| Configuration identifier | Stable configuration reference |
| Setting name | Human-readable configuration name |
| Description | Operational purpose |
| Current value | Committed configuration |
| Permitted values | Supported options or validation limits |
| Unit | Applicable measurement or time unit |
| Revision | Concurrent modification control |

Clearly distinguish editable settings from informational
or read-only settings.

### Configuration editing

Provide controls appropriate to the confirmed setting type.

- Numeric input for bounded numerical values.
- Selection controls for supported enumerations.
- Checkboxes or switches for Boolean settings.
- Labelled text fields for permitted textual settings.

Display units, permitted ranges and explanatory guidance.

Validate individual values and applicable relationships
between settings.

Reject unsupported configuration fields.

### Change confirmation

Display current and proposed values together.

Explain the operational consequences of the proposed
configuration change.

Identify any applicable activation requirements supplied
by the confirmed configuration contract.

Require explicit confirmation.

Submit the expected revision where applicable.

Display the newly committed configuration following
successful processing.

Preserve configuration history and required audit evidence
through the backend.

### Security and configuration boundaries

Never expose:

- Database passwords.
- MQTT credentials.
- Simulator credentials.
- Private keys.
- Authentication tokens.
- Session identifiers.
- Protected deployment secrets.

Keep deployment-sensitive and secret configuration within
approved operational management mechanisms.

Prevent unsupported settings from being changed through
direct requests.

### Interaction and recovery

Distinguish loading, unavailable configuration,
validation failures and service failures.

Preserve permitted proposed values after correctable errors.

Retrieve current configuration after a revision conflict.

Explain conflicting changes before allowing resubmission.

Prevent duplicate submissions.

Reconcile uncertain changes before retrying.

### Responsive behaviour

- Desktop uses configuration categories and a settings panel.
- Tablet uses responsive categories and stacked controls.
- Mobile uses expandable settings groups and single-column
  editing forms.

Keep labels, applicable units and validation requirements
visible at every supported width.

### Review scenarios

- Verify administrator-only configuration access.
- Verify permitted and read-only configuration separation.
- Verify invalid value rejection.
- Verify concurrent configuration change handling.
- Verify exclusion of deployment secrets.
- Verify successful change audit recording.
- API-003 - Reject unauthorized administration.
- API-004 - Verify CSRF enforcement.
- UI-016 - Prevent unauthorized direct navigation.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-034 - Reconcile uncertain mutation outcomes.

## WF-17 - Audit search

Route: /admin/audit

Related module: M19.

Provide administrator-only investigation of recorded
application activities and security-relevant events.

### Layout

1. Administration navigation and audit heading.
2. Audit search filters.
3. Applied filter summary.
4. Paginated audit results.
5. Selected audit event details.
6. Result and recovery feedback.

### Audit search filters

Support applicable authorized filters.

| Filter | Purpose |
|---|---|
| Actor | Identify the recorded user, system or available identity |
| Action | Select an operation |
| Target | Identify the affected resource |
| Start time | Inclusive UTC boundary |
| End time | Exclusive UTC boundary |
| Outcome | Select the recorded operation result |

Provide Apply filters and Reset actions.

Validate time boundaries and supported filter values.

Reset pagination when filter criteria change.

Preserve applied filters during event inspection.

### Audit results

Display available authorized information.

- Audit event identifier.
- Actor or available identity.
- Action.
- Target resource.
- Event timestamp in UTC.
- Recorded outcome.
- Correlation identifier.

Use stable cursor-based pagination.

Preserve deterministic ordering when multiple events
share the same timestamp.

Distinguish successful changes from denied operations
and other supported outcomes.

### Audit event details

Display the selected event identity and authorized
supporting information.

Include the recorded actor, operation, target, time,
outcome and correlation identifier.

Provide permitted change information where supported.

Keep correlation identifiers separate from reading
identifiers and session identifiers.

Preserve the original audit event representation.

### Audit integrity

Present audit information as read-only evidence.

Do not provide audit event editing or deletion controls.

Successful audited business changes and their associated
audit records must commit together.

Preserve denied-operation evidence independently of
rolled-back business changes.

Retain audit records for at least 90 days under the
approved retention policy.

### Security and privacy

Restrict audit search to administrators.

Reapply authorization to every query and result page.

Exclude passwords, protected credentials, access tokens,
session secrets and private connection information.

Render recorded text safely.

Avoid exposing database errors, stack traces and internal
implementation details.

### Interaction and recovery

Distinguish empty audit history from unmatched filters.

Preserve permitted filter selections after recoverable
read failures.

Provide Retry for applicable failures.

Discard superseded search responses.

Restore filter context, pagination and focus when returning
from event details.

Clear protected information after authorization loss.

### Responsive behaviour

- Desktop uses a filter toolbar, audit table and event details.
- Tablet uses wrapping filters and expandable event details.
- Mobile uses expandable filters and individual audit cards.

Keep event time, actor, action, target and outcome
accessible without relying on hover interactions.

### Review scenarios

- UI-028 - Search authorized audit history without exposing secrets.
- API-021 - Deny unauthorized audit access.
- Verify actor, action, target, interval and outcome filtering.
- Verify stable pagination across equal event timestamps.
- Verify successful configuration change evidence.
- Verify denied-operation evidence.
- Verify the absence of event editing controls.
- UI-022 - Reject superseded search responses.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.
- UI-035 - Clear protected audit information after access loss.

## WF-18 - Experimental analytics

Route: /equipment/:id/experiments

Related modules: M21, M22 and M23.

Provide authorized investigation of experimental statistical
anomaly detection, synthetic failure predictions and
registered model evaluation evidence.

Clearly label all experimental results.

### Layout

1. Equipment identity and investigation navigation.
2. Experimental analytics label.
3. Sensor selection.
4. Statistical anomaly detection results.
5. Experimental failure prediction.
6. Model information and evaluation evidence.
7. Data limitations and unavailable result explanations.
8. Related telemetry and diagnostic navigation.

### Experimental boundaries

Keep experimental results separate from deterministic
equipment health and threshold-based alerts.

Experimental analytics must never:

- Override authoritative equipment health.
- Create or resolve deterministic alerts.
- Initiate automatic maintenance.
- Execute physical equipment commands.
- Present synthetic predictions as established real-world facts.

Display the limitations of simulated training and
evaluation data.

### Statistical anomaly detection

Display available authorized information.

| Field | Purpose |
|---|---|
| Sensor | Selected measurement source |
| Candidate value | Measurement under evaluation |
| Measurement unit | Registered sensor unit |
| Baseline sample count | Number of eligible prior observations |
| Population mean | Average of the eligible baseline |
| Population standard deviation | Baseline variability |
| Absolute Z-score | Standardized deviation magnitude |
| Configured threshold | Applicable anomaly comparison limit |
| Evaluation time | UTC evaluation timestamp |
| Result | Backend evaluation outcome |

Use the previous 60 eligible GOOD measurements for the
same sensor.

Exclude the candidate from its own baseline.

Skip duplicate and history-only measurements according
to the approved scoring policy.

Display the authoritative backend result.

### Anomaly visualization

Provide an accessible measurement trend where suitable
authorized series data is available.

Distinguish:

- Historical eligible measurements.
- Baseline mean.
- Applicable statistical boundaries.
- Candidate measurement.
- Missing measurement intervals.

Provide an accessible numerical alternative.

Display the calculation evidence supporting the result.

Keep statistical anomaly boundaries distinguishable from
configured equipment warning and critical thresholds.

### Illustrative anomaly evaluation

Use the following synthetic verification example.

- Baseline contains 30 measurements of 9.
- Baseline contains 30 measurements of 11.
- Candidate measurement is 13.
- Population mean is 10.
- Population standard deviation is 1.
- Absolute Z-score is 3.

Apply the confirmed anomaly threshold comparison policy.

Do not calculate an anomaly score from rounded display
values.

### Non-evaluable anomaly results

Explain the applicable reason.

| Condition | Presentation |
|---|---|
| Fewer than 60 eligible prior measurements | Insufficient baseline |
| Zero population standard deviation | Zero baseline variance |
| Stale candidate evidence | Stale measurement |
| BAD candidate quality | Invalid measurement quality |
| Missing required information | Evaluation unavailable |

Do not substitute a zero score for a non-evaluable result.

### Experimental failure prediction

Display the estimated probability of a synthetic equipment
failure within the next 30 simulated minutes.

Include:

- Equipment identifier.
- Experimental result label.
- Estimated failure probability.
- Prediction timestamp in UTC.
- Prediction horizon.
- Model identifier.
- Model version.
- Availability information.

Display probability using an accessible numerical value
and supporting visualization where appropriate.

Avoid presenting a prediction as a confirmed future event.

Do not introduce unsupported probability classifications
or maintenance recommendations.

### Prediction availability

Display explicit unavailable reasons for:

- Missing required features.
- Stale features.
- Missing registered model.
- Incompatible model version.
- Incompatible feature schema.

Keep unavailable predictions distinguishable from a
valid zero probability.

### Model information

Provide authorized access to available model metadata.

| Field | Purpose |
|---|---|
| Model ID | Stable registered model identity |
| Model version | Evaluated model revision |
| Feature schema | Required model inputs |
| Preprocessing version | Applied feature preparation |
| Training seed | Reproducible synthetic scenario generation |
| Dataset hash | Training dataset identification |
| Scenario split | Training, validation and held-out separation |
| Prediction horizon | Applicable simulated prediction interval |

Keep training and model registration outside the
interactive monitoring workflow.

Never expose private model artifacts or training credentials.

### Model evaluation

Present available held-out evaluation evidence.

- Precision.
- Recall.
- F1 score.
- Confusion matrix.
- Majority-class baseline comparison.

Label the evaluation dataset and applicable model version.

Provide accessible tabular alternatives to charts.

Keep model evaluation metrics separate from individual
equipment failure probabilities.

Explain that synthetic evaluation results do not establish
production performance on physical semiconductor equipment.

### Interaction and recovery

Preserve equipment and sensor selection context.

Refresh results through authorized API requests.

Discard results belonging to superseded equipment,
sensor or model selections.

Distinguish insufficient evidence from service failure.

Provide Retry for recoverable requests.

Prevent stale predictions from appearing as current results.

### Responsive behaviour

- Desktop supports separate statistical, prediction
  and model evaluation panels.
- Tablet stacks analytical panels and adapts chart widths.
- Mobile uses single-column summaries, expandable evidence
  and accessible metric tables.

Keep the experimental label, equipment identity, result
availability and prediction horizon visible.

### Review scenarios

- UI-026 - Explain insufficient anomaly baseline.
- UI-027 - Explain incompatible prediction models.
- API-027 - Return an explicit non-evaluable anomaly result.
- API-028 - Return an unavailable prediction reason.
- Verify the 60-sample baseline and candidate exclusion.
- Verify the illustrative Z-score calculation.
- Verify zero variance and BAD measurement handling.
- Verify missing and stale feature handling.
- Verify held-out model evaluation and baseline comparison.
- Verify that experimental analytics cannot change monitoring
  or maintenance state.
- UI-022 - Discard superseded analytical results.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.

## WF-19 - Authentication and sign-in

Route: /login

Related module: M12.

Provide a secure and accessible human authentication
experience for authorized application users.

### Layout

1. EquipHealth application identity.
2. Simulated equipment monitoring description.
3. Sign-in heading.
4. Login identifier field.
5. Password field.
6. Sign-in action.
7. Validation and authentication feedback.

Keep the sign-in interface focused on authentication.

Do not display protected equipment information before
successful authentication.

### Sign-in form

Provide persistent labels for:

- Login identifier.
- Password.

Support standard password manager and browser autofill
behaviour where applicable.

Provide an accessible password visibility control.

Support keyboard submission.

Prevent repeated submissions while authentication
is pending.

Never store passwords or session identifiers in
application-managed browser storage.

### Authentication workflow

1. Obtain the required CSRF protection.
2. Submit the supplied credentials through the session API.
3. Validate authentication through the backend.
4. Establish the authorized server-managed session.
5. Rotate the session identifier after authentication.
6. Obtain fresh CSRF protection.
7. Retrieve the current authorized session information.
8. Display permitted navigation and fleet information.
9. Initialize authorized live updates.

Use the approved Spring Security session architecture.

Use HTTPS and protected session cookies in deployment.

Keep simulator authentication separate from human sign-in.

### Authentication failures

Display a generic authentication failure message for
invalid credentials.

Avoid identifying whether a particular account exists.

Provide appropriate feedback for:

- Missing required fields.
- Authentication failure.
- Rate limiting.
- Temporary service unavailability.
- Communication failure.

Keep submitted passwords out of URLs, browser application
storage, diagnostic messages and logs.

### Authenticated user controls

Display the current authorized user identity and assigned
role information in the application user menu.

Provide an accessible sign-out action.

Display navigation according to current authorization.

Protect restricted routes through backend authorization
and applicable frontend route handling.

### Session inactivity

Expire human sessions after 30 minutes of inactivity.

Only authenticated human activity may refresh the
inactivity deadline under the approved policy.

The following operations must never extend the session:

- Automatic polling.
- Server-Sent Events.
- Background data refreshes.
- Automatic reconnection.
- Stream heartbeats.

Validate activity updates through the backend.

### Session invalidation

Handle the following events:

- Explicit logout.
- Inactivity expiry.
- Account disablement.
- Assigned role changes.
- Confirmed session invalidation.

When authentication is invalidated:

1. Stop protected background requests.
2. Close active event streams.
3. Discard pending protected responses.
4. Clear protected application state.
5. Remove protected content from the interface.
6. Return to the appropriate authentication screen.

Prevent previously retrieved protected information from
reappearing through delayed asynchronous responses.

Provide a generic session-expiry explanation where
appropriate.

### Logout workflow

Submit the protected logout request.

Invalidate the server-managed session.

Clear protected client state and stop live updates.

Obtain fresh CSRF protection before subsequent protected
operations as required by the API.

Return to the sign-in screen.

If logout confirmation is uncertain, remove protected
content locally and communicate the unresolved server
session status appropriately.

### Responsive behaviour

- Desktop uses a focused sign-in panel with clear
  application identification.
- Tablet adapts panel width and form spacing.
- Mobile uses a single-column sign-in form with
  touch-friendly controls.

Support browser zoom, keyboard navigation, visible focus,
password managers and accessible error announcements.

### Review scenarios

- UI-001 - Authenticate and display permitted fleet information.
- UI-002 - Display generic invalid login feedback.
- UI-023 - Expire the session despite background polling.
- UI-035 - Clear protected information after logout or role change.
- API-001 - Establish an authorized server-side session.
- API-002 - Reject invalid credentials using generic feedback.
- API-004 - Reject protected changes without valid CSRF protection.
- API-005 - Verify inactivity expiry with automatic updates.
- API-031 - Invalidate sessions after role changes.
- Verify account disablement and session invalidation.
- Verify protected content removal after logout.
- UI-029 to UI-032 - Verify accessibility and responsive layouts.

## Shared screen behaviour

### Live updates - M20

Apply the approved live update policy to applicable
authenticated monitoring screens.

Use authorized Server-Sent Events and five-second
initial and fallback polling.

### Refresh sequence

1. Retrieve the current authorized snapshot.
2. Establish the authorized event stream.
3. Refresh the snapshot after connection.
4. Receive committed-change notifications.
5. Refresh affected authorized information.
6. Coalesce repeated notifications.
7. Discard superseded responses.
8. Refresh authoritative information after reconnection.

Treat event notifications as change indications.

Retrieve authoritative state through the appropriate
read APIs.

Never display uncommitted business changes.

### Shared update indicators

| State | Presentation |
|---|---|
| Loading | Initial progress feedback |
| Live | Active stream and refresh information |
| Polling | Periodic refresh feedback |
| Reconnecting | Connection recovery feedback |
| Stale | Previous information and last successful refresh time |
| Unavailable | Explanation and applicable retry action |

Preserve active filters, selected records, keyboard focus,
scroll position and incomplete form input where applicable.

Prevent automatic updates from interrupting human edits.

Distinguish browser communication failure from equipment
connectivity loss.

### Shared responsive requirements

Verify all applicable screens at:

- Desktop - 1440 CSS px.
- Tablet - 768 CSS px.
- Mobile - 360 CSS px.
- Intermediate content-driven viewport widths.
- Supported browser zoom levels.

Use persistent desktop navigation, collapsible tablet
navigation and an accessible mobile navigation drawer.

Preserve essential information and authorized actions
across supported devices.

### Shared accessibility requirements

Target applicable WCAG 2.2 AA criteria.

Provide:

- Semantic headings and landmarks.
- Persistent form labels.
- Logical keyboard navigation.
- Visible focus indicators.
- Accessible confirmation dialogs.
- Focus restoration after dialog dismissal.
- Text alternatives for charts.
- Status information independent of colour.
- Responsive text resizing and reflow.
- Reduced-motion support where applicable.

Verify accessibility through automated checks and
manual keyboard and screen-reader testing.

### Shared verification scenarios

- UI-020 - Continue five-second fallback polling.
- UI-021 - Refresh the authorized snapshot after reconnection.
- UI-022 - Prevent superseded response replacement.
- UI-023 - Stop protected updates after session expiry.
- UI-029 to UI-032 - Verify keyboard and responsive workflows.
- UI-033 - Distinguish browser outages from equipment disconnection.
- UI-034 - Reconcile uncertain mutation outcomes.
- UI-035 - Clear protected content following authorization loss.
- API-022 - Refresh committed state after SSE reconnection.
- API-023 - Suppress state-change notifications after rollback.

## Implementation verification

These wireframes define intended screen responsibilities,
information hierarchy, interactions and responsive behaviour.

Validate final typography, colours, icons, spacing, charts,
navigation, component states and responsive layouts during
frontend implementation.

Record the implementation revision, browser, viewport,
test data, expected result, actual result and supporting
evidence for executed acceptance tests.

Complete API integration, authorization verification,
accessibility testing and performance testing before
accepting the implemented application.

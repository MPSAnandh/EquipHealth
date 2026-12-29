# EquipHealth — Database Design

| Field | Value |
|---|---|
| Document | EH-DBD-001 · version 0.3 |
| Status | Draft for review · 29 December 2026 |
| Repository path | `docs/database/database-design.md` |
| Reference revision | `a91c0de` |
| Architecture | [EH-HLD-001 v0.2](../architecture/high-level-design.md) and [EH-LLD-001 v0.2](../architecture/low-level-design.md) |
| Requirements | EH-SRS-001 v1.2 · M01–M25 |
| Database | Private MySQL with InnoDB |

## 1. Purpose and scope

The database must let an engineer trace an alert to the measurement,
rule version and decision that produced it, even after raw telemetry
expires. It must also support current fleet views, reliable retries,
audited administration and reproducible experiments on simulated data.

This draft identifies business entities, their owners and the facts
that must remain consistent. Sections 7 and 8 propose a logical model
and show how normalization affects it.
Section 9 describes the proposed physical design, including data types,
measurement units, keys, integrity constraints and indexes.

## 2. Data ownership

The Spring Boot backend owns access to MySQL. Angular uses authorized
APIs. The Java simulator submits messages through HTTP or MQTT.
Each module writes its own data through its application contract.
Several owners can participate in the same InnoDB transaction.

| Responsibility group | Modules | Records or results | Write responsibility |
|---|---|---|---|
| Fleet experience | M01, M11, M14, M15 | Dashboard, history and diagnostic timelines | `fleet` reads authorized committed facts. Filters, counts and charts are derived views. |
| Registry and rules | M02, M03, M08 | Equipment types, equipment, sensors, sources, assignments, rules and versions | `registry` manages stable identities, associations, units and configuration history. |
| Source and ingestion | M04, M05, M24, M25 | Accepted readings, replay evidence and terminal delivery rejections | `ingestion` persists outcomes. Each simulator source maintains its own ID allocator and retries. |
| Monitoring | M06, M07, M09, M10 | Current equipment state, sensor evidence, alerts, unresolved conditions and transitions | `monitoring` updates current state and preserves lifecycle evidence. |
| Access and accountability | M12, M13, M19 | User accounts, roles, grants, session lifecycle and audit events | `access` controls authorization. `audit` appends audit evidence. Session storage remains a design choice. |
| Maintenance and reporting | M16, M17, M18 | Work records, transitions, observations, failures and repairs | `maintenance` records facts. `reporting` computes metrics and authorized CSV exports. |
| Live updates | M20 | Scoped change hints and temporary connection state | `liveupdates` signals committed changes. On reconnect the client reads an authorized snapshot. |
| Experiments | M21, M22, M23 | Scoring windows, model versions, feature schemas, preprocessing and evaluation evidence | `experiments` owns model provenance and scoring. Ingestion supplies committed eligible readings. |

Ownership determines which module can change a fact. A dashboard
can show a temperature alert while the monitoring module remains
responsible for every change to its lifecycle.

## 3. Entity identities and constraints

An entity has an identity that distinguishes it over time. A candidate
key is a minimal set of attributes that uniquely identifies one record.
The following entries distinguish business keys from fields used only
for searching. The physical design will specify each primary key.

| Entity or lookup | Identity or search fields | Required behavior |
|---|---|---|
| Equipment and sensor | Stable equipment ID and stable sensor ID | Verify the association. Keep history after renaming or deactivating equipment. |
| Source assignment | Source and assigned equipment | Check current permission and sensor membership on delivery. Preserve historical attribution when access changes. |
| Telemetry reading | Authenticated source ID + source-provided reading ID | Enforce one retained reading per key across HTTP and MQTT. Preserve the original payload and server receipt time. |
| Sensor-time lookup | Sensor ID + UTC measurement instant | Allow multiple keys with equal values. Reject conflicting values at that instant, including retained historical instants. |
| Threshold version | Stable rule ID + version | Preserve the limits and unit used in each evaluation. A threshold edit creates a version under the same rule. |
| Alert | Alert ID | Keep the ID through escalation, acknowledgement, de-escalation and a wait for manual resolution. A recurrence after closure gets a new ID. |
| Unresolved condition | Equipment ID + sensor ID + stable rule ID | Allow at most one unresolved alert per combination. Exclude severity and rule version from this key. |
| Alert transition | Alert ID + proposed transition sequence | Preserve each change, actor, decision time, reason and applicable evidence. Retain sufficient evidence independently of raw readings. |

**Why two different checks matter.** Reading identity answers whether
this delivery repeats a known submission. Sensor time answers whether
a different submission contradicts an observation. A unique constraint
on sensor ID and measurement time would reject permitted equal-value
history. A non-unique lookup by those fields still needs a serialized
comparison and insert to prevent concurrent conflicting values.

## 4. Conceptual relationships

The first view traces a measurement from an authorized source to a
sensor. A source assignment connects a source with an equipment item.
At ingestion, verify that the sensor belongs to the assigned equipment.

```mermaid
erDiagram
    TELEMETRY_SOURCE ||--o{ SOURCE_ASSIGNMENT : receives
    EQUIPMENT ||--o{ SOURCE_ASSIGNMENT : permits
    EQUIPMENT ||..o{ SENSOR : has
    SENSOR ||..o{ TELEMETRY_READING : measures
    TELEMETRY_SOURCE ||--o{ TELEMETRY_READING : submits
```

Read the symbols at each end of a relationship. Two bars mean exactly
one. A circle and a crow's foot mean zero or many. One source can submit
many readings. Each accepted reading belongs to exactly one source and
one sensor. An assignment can change without deleting past readings.

A solid line means the parent contributes to the proposed business
identity of the child. A dashed line links independently identified
entities. Both kinds of relationship can be mandatory.

The second view separates durable alert history from the temporary
claim on an unresolved condition.

```mermaid
erDiagram
    SENSOR ||..o{ THRESHOLD_RULE : uses
    THRESHOLD_RULE ||--|{ THRESHOLD_VERSION : preserves
    THRESHOLD_RULE ||..o{ ALERT : governs
    ALERT ||--|{ ALERT_TRANSITION : records
    ALERT ||..o| UNRESOLVED_CONDITION : holds
```

A bar and a crow’s foot mean one or more. A circle and a bar mean
zero or one. A rule has one or more versions. An alert has at least
its opening transition. Each unresolved alert holds one condition
record. A resolved alert holds none. Closing the alert and releasing
its condition must commit together. Earlier alerts for the same
condition remain searchable.

## 5. Worked transaction and verification cases

Assume source A is authorized for equipment E1 and temperature sensor
T1. The synthetic warning and critical limits are 75 °C and 90 °C.
All other required sensors report normally. Each new reading arrives
fresh with GOOD quality. Times are UTC on the same date.

| Step | Delivery | Stored readings for T1 | Expected result |
|---|---|---:|---|
| 1 | HTTP A/101, 10:00:00, 85 °C | 1 | Open warning alert A1. |
| 2 | MQTT A/101, identical payload | 1 | Return duplicate success. Preserve the first receipt and A1's occurrence count. |
| 3 | A/101, 10:00:00, 95 °C | 1 | Reject a changed payload for a retained key. |
| 4 | A/102, 10:00:00, 85 °C | 2 | Keep the additional reading as history only. Do not refresh connectivity. |
| 5 | A/103, 10:00:00, 95 °C | 2 | Reject a conflicting value at the same sensor instant despite the new key. |
| 6 | A/104, 10:00:05, 95 °C | 3 | Escalate A1 to CRITICAL. Keep one unresolved condition. |

For step 6, commit the reading, current state, alert transition and
required audit event together. Publish an authorized update only after
commit. A failure before commit leaves two T1 readings and A1 at WARNING.

Run separate integration tests for concurrent deliveries of one key,
conflicting values under different keys at one instant, and simultaneous
abnormal readings for one condition. Source B may independently use
reading ID 101 for its own authorized equipment.

## 6. Storage boundaries and open decisions

| Area | Design requirement or decision |
|---|---|
| Time and precision | Keep UTC measurement, receipt and decision times separate. Agree exact decimal precision, timestamp resolution and unit conversion with the API before defining columns. |
| Retention | Purge raw readings older than seven days by measurement time in bounded daily batches. Preserve the exact boundary, alert evidence and administrative history. Retain audit events for at least 90 days. |
| Replay and expiry | Check a retained identity before rejecting a replay for age. After the identity and comparison evidence expire, apply new-reading rules. |
| Capacity | At 20 machines × 2 sensors every 5 seconds, expect 8 readings per second and 4,838,400 in seven days. Measure index size, purge lag and storage overhead before sizing the deployment. |
| Read paths | Default to one hour. Bound history queries to seven days, pages to 100 records, charts to 1,000 points per series and authorized CSV exports to 10,000 data rows. |
| Recovery | Plan daily backups, a 24-hour recovery point objective and a two-hour recovery time objective. Verify a restore on a separate database. |
| Policy choices | Confirm equal-time quality handling, alert acknowledgement on escalation, resolution mode, scoring eligibility on restart and the common transaction lock order before the affected implementation. |

These examples define expected outcomes. The physical design must map
each invariant to a constraint, transaction check or both, with a test
that demonstrates the behavior on MySQL.

## 7. Logical data model

A relation groups facts about one subject. Each row has a defined
meaning and a key that distinguishes it from other rows. In the
proposed model, the fields in parentheses identify one row. The
tables below show selected facts and references. The physical design
will specify column types, foreign keys, indexes and migration order.

### 7.1 Registry and configuration

| Relation and key | Facts and references |
|---|---|
| `EquipmentType(typeId)` | Category name and definition shared by equipment of this type. |
| `Equipment(equipmentId)` | Type reference, display name, active flag and revision for concurrent changes. |
| `Sensor(sensorId)` | Equipment reference, measurement kind, comparison unit, required flag and active flag. |
| `TelemetrySource(sourceId)` | Stable machine identity and enabled status. Keep it separate from human accounts. |
| `SourceAssignment(sourceId, equipmentId)` | One current permission to submit for this equipment. Audit changes and preserve earlier readings when permission ends. |
| `ThresholdRule(ruleId)` | Sensor reference and current version. The current version must belong to this rule. |
| `ThresholdVersion(ruleId, version)` | Immutable warning and critical limits, unit, author and change time. Require warning below critical. |

Check the sensor's equipment and the rule's sensor before accepting a
change. Preserve referenced identities and earlier versions. A threshold
edit adds a version, advances the current version and reevaluates fresh
evidence atomically. Preserve the original receipt and measurement times.

### 7.2 Delivery and current state

| Relation and key | Facts and references |
|---|---|
| `TelemetryReading(sourceId, readingId)` | Preserve the accepted equipment and sensor IDs, measured time, exact value, unit, quality and first server receipt time. Preserve the original payload fields used for replay comparison. |
| `DeliveryRejection(rejectionId)` | Terminal outcome, time, reason, correlation ID and available verified identifiers. A malformed message may have no usable reading key. |
| `EquipmentState(equipmentId)` | Last qualifying receipt, connectivity, current health, last known health and its time, reported operating state and its event time. |
| `SensorState(sensorId)` | Latest accepted measurement time for ordering, current evidence identity and snapshot, assessment, evaluation time and applicable rule version. Distinguish missing evidence from a measured value. |

Check access to the submitted target before reading a retained key.
If the key exists, also check access to the stored target before
disclosing a comparison result. A key identifies a submission
across transports. A second key can describe the same observation.
Serialize the sensor-time comparison and insert as one operation.
Keep the sensor-time lookup non-unique. Under EH-LLD-001 §5.24, a later fresh measurement
with the same value can still advance current state.

Current state is a projection maintained with the accepted facts.
A history-only insert cannot replace current evidence or refresh
connectivity. A fresh, in-order BAD sample can demonstrate communication
but cannot prove a threshold breach or recovery. Expiry checks can change
an assessment without inserting a reading. Purging raw data must leave
current state intact and must never make stale evidence fresh again.

### 7.3 Alerts and supporting evidence

| Relation and key | Facts and references |
|---|---|
| `Alert(alertId)` | Equipment, sensor, stable rule, status, severity, opened time, occurrence count, last occurrence time and revision. Keep the condition identity fixed. |
| `UnresolvedCondition(equipmentId, sensorId, ruleId)` | One unique alert ID for this condition. The referenced alert must have the same three identifiers. |
| `AlertTransition(alertId, sequence)` | Operation, previous and resulting status and severity, actor, decision time, reason and correlation ID. Allocate the sequence under the alert's update protection. |
| `AlertEvidence(alertId, sequence, item)` | One evidence item for a transition. Preserve applicable reading key, value, unit, quality, measurement and receipt times, rule ID, version and applied limits. |

Open an alert, claim its condition and record its opening transition
together. A unique condition key prevents two claims. The transaction
must also ensure that every unresolved alert has a matching claim.
Keep the claim through acknowledgement and any wait for manual closure.
Recheck eligibility when resolving. Release the claim in the same
transaction as closure, its transition and audit record. A recurrence
gets a new alert ID. Administrative closure records its actual reason.

Under the proposed occurrence policy, retain the key of the last counted
reading and its measurement time with the alert. A key can be reused
after expiry, so never reconstruct old evidence by key alone. Counting
a new reading and changing severity are separate decisions. A rule edit
can change severity using the same reading without incrementing an
existing alert's count.
A transition may have no measurement, for example an acknowledgement.
No durable evidence may require an expiring raw row to remain present.

### 7.4 Access, maintenance and experiments

| Relation and key | Facts and references |
|---|---|
| `UserAccount(userId)`, `Role(roleId)`, `UserRole(userId, roleId)` | Separate account state, role definition and granted membership. Apply the authorized scope on every operation. Serialize changes affecting the last active administrator. |
| `AuditEvent(eventId)` | Actor or available identity, action, target, UTC time, outcome and correlation ID. Keep successful changes atomic with their audit events. Preserve denials independently. Exclude secrets. |
| `MaintenanceRecord(workId)`, `WorkTransition(workId, sequence)` | Equipment, assignee, current status and revision belong to the work record. Record each change with actor, time, reason and observations. |
| `ObservationInterval(intervalId)` | Equipment, category, UTC bounds and provenance. Exclude unknown time. Reject contradictory states across categories and overlapping periods within one category. Count repair time within observed downtime only once for availability. |
| `ConfirmedFailure(failureId)`, `RepairInterval(repairId)` | Explicit equipment, time and work evidence for a failure or repair. Preserve repair bounds and completion status. An alert alone cannot confirm a failure. |
| `ScoringAdmission(sensorId, ordinal)` | Proposed per-sensor order of eligible readings. Reference one unique reading key from the same sensor. Record the eligibility decision with each accepted reading. |
| `ModelVersion(modelId, version)` | Artifact reference, feature schema, preprocessing, seed, dataset hash, scenario split and prediction horizon. |
| `ModelEvaluation(modelId, version, predictor)` | Held-out counts, confusion matrix, precision, recall and F1 for the model and the majority baseline evaluated on the same scenarios. |

If the proposed scoring restart policy is adopted, record admission in
the ingestion transaction. Rebuild each window from its latest 60
committed, eligible, unexpired admissions in order. Exclude the candidate
from its own baseline. Remove expired admissions with their raw readings.
Keep evaluation evidence independently of the online window.

The simulator owns its reading ID allocator. Session storage remains
open. Invalidate sessions when roles change or an account is disabled.
Derive fleet summaries, diagnostic timelines, reliability metrics
and CSV output from authorized facts. SSE change hints are transient.
After reconnecting, query the current authorized snapshot.

## 8. Normalization and design checks

### 8.1 Worked example

Normalization separates facts so an edit has one authoritative home.
Suppose a spreadsheet stores one row per rule version with the fields
`ruleId`, `version`, `sensorId`, `equipmentId`, `equipmentName`, `warning`,
`critical` and `unit`. The pair `(ruleId, version)` identifies a row.
Changing a machine's current name would require editing every version.
Use the dependencies below to separate facts that change independently.

| Review | Dependency or repeated fact | Design action |
|---|---|---|
| First normal form | A rule can have many versions and an alert can have many transitions. | Give every version and transition its own row. Keep one value per field instead of a list of limits or actors. |
| Second normal form | The rule ID alone identifies its sensor. The limits depend on the whole version key. | Store the sensor reference on `ThresholdRule` and the limits on `ThresholdVersion`. |
| Third normal form | A sensor references equipment. The equipment ID determines the current display name. | Store the equipment reference on `Sensor` and the current name on `Equipment`. Join them for the current view. |

For example, version 1 of R1 has limits of 75 °C and 90 °C. Version 2
changes the warning limit to 80 °C. A decision made under version 1
must still show 75 °C. The snapshot in `AlertEvidence` records what
was applied then. A later rename or threshold change cannot rewrite it.
Validate remaining dependencies when defining the physical schema.

### 8.2 Verification cases for the physical design

| Exercise | Expected result |
|---|---|
| Revoke A's access to E1, then submit its retained E1 key against an assigned E2. | Deny without revealing the stored target. Preserve the original reading. |
| Submit A/101 and A/102 for T1 at the same instant with 85 °C, then A/103 at a later fresh instant with 85 °C. | Store three readings. Only the first and third advance current evidence. |
| Race 85 °C and 95 °C for T1 at the same instant under two new keys. | One value commits. The other conflicts. Only the winner can affect monitoring. |
| Try to claim an alert from a different sensor or attach two claims to one alert. | Reject both inconsistent relationships. Leave no partial writes. |
| Resolve A1, create A2 on recurrence and purge A1's expired raw reading. | A2 alone holds the claim. A1 remains closed with its original decision evidence. |
| Fail just before commit after changing state, evidence and audit data. | Roll back the business changes and their success audit together. Publish no hint. |

Run each exercise with an independent fixture and a controlled clock.
These are expected results. Record the actual MySQL outcomes, including
concurrent execution and rollback, against the implementation revision.

## 9. Physical database design

### 9.1 Measurement values and threshold limits

**Proposed decision.** Use Java `BigDecimal` and MySQL `DECIMAL(12,6)` for
readings and limits. Six fractional digits preserve the tested values.
Six integer digits allow readings above 99.999999. The storage range is
-999999.999999 through 999999.999999. Each sensor has its own valid range.

In MySQL, `FLOAT` changed 74.999999 to 75. `DOUBLE` passed that comparison
but uses approximate values. `DECIMAL(7,5)` rounded the input to 75.00000.

- Parse HTTP and MQTT values directly as decimals. Preserve the original unit.
- Apply `setScale(6, RoundingMode.UNNECESSARY)`, then require `precision() <= 12`.
  Reject values that need rounding or exceed the range.
- Use `compareTo()` for numeric equality. In the same unit, 85 and 85.00 match.
- For fresh GOOD readings in the comparison unit, check critical before warning.
  Both limits are inclusive. Round only for display.

**MySQL 8.4.13 observations.** Each pair tests the value just below a limit
and the limit itself using `CAST` and `>=`. Both pairs returned 0 then 1.

| Sensor | Warning pair | Critical pair |
|---|---|---|
| Temperature (°C) | 74.999999, 75 | 89.999999, 90 |
| Vibration (mm/s) | 3.999999, 4 | 7.999999, 8 |

In JShell 25.0.5.1, 85.0000000 scaled exactly. 85.0000001 required rounding.
1000000 exceeded 12 digits after scaling. Section 9.3 defers unit conversion.
Confirm sensor ranges and API rules. Test database writes and reads during integration.

### 9.2 Timestamp precision and UTC

**Proposed decision.** Use Java `Instant` and MySQL `DATETIME(6)`
with UTC semantics for measurement, receipt and decision times.
Keep these three times separate.

`DATETIME(6)` supports microsecond precision and avoids the MySQL
`TIMESTAMP` upper range limit in 2038. The application must convert
instants to UTC before writing and interpret stored values as UTC
when reading. Configure application database sessions for UTC.

- Require an explicit UTC designator or offset for incoming timestamps.
- Normalize accepted timestamps to UTC before comparison.
- Reject incoming timestamps that cannot be represented exactly at
  microsecond precision. Do not silently round or truncate them.
- Generate server receipt and decision times at microsecond precision.
- Preserve the original receipt time for duplicate submissions.
- Use full supported precision for ordering, freshness, replay,
  conflict detection and retention boundaries.
- Convert UTC instants to the required local time for display.

**MySQL 8.4.13 observations.** Two timestamps ending in .657066 and
.657067 became identical with `DATETIME(3)` but remained distinct
with `DATETIME(6)`. Casting 23:59:59.999500 to `DATETIME(3)` advanced
the result to midnight on the following date.

Confirm the timestamp contract during API design. Verify Java and
MySQL round trips, equivalent offsets, unsupported precision and
date-boundary behavior during integration testing.

### 9.3 Measurement units and conversion policy

**Proposed decision.** Use one registered comparison unit per
sensor. Require incoming measurements and threshold limits to
use that unit during the initial implementation.

| Measurement kind | Comparison unit |
|---|---|
| Temperature | °C |
| Vibration | mm/s |

- Validate the measurement unit against the sensor definition.
- Reject missing, unknown, incompatible or unsupported units.
- Preserve the original accepted value and unit for history,
  replay comparison and alert evidence.
- Use the same unit validation rules for HTTP and MQTT ingestion.
- Compare exact decimal values only in the agreed comparison unit.
- Reject incompatible threshold configurations.
- Prevent unit changes from reinterpreting historical measurements.

Automatic unit conversion is deferred. Future conversion support
must define supported units, conversion formulas, precision,
rounding rules and verification cases before implementation.

Confirm the exact unit codes and validation rules during API design.

### 9.4 Equal-time readings and quality conflicts

**Proposed decision.** Follow EH-LLD-001 Section 5.24. Preserve the
existing monitoring assessment when another valid reading has the
same sensor, UTC measurement instant and numeric value under a
different reading key.

The reading key consists of the authenticated source ID and the
source-provided reading ID. Apply the same identity and comparison
rules across HTTP and MQTT.

| Condition | Required outcome |
|---|---|
| Retained key and identical measurement fields | Return duplicate success. Preserve the original receipt time. |
| Retained key and any changed measurement field, including quality | Reject the payload conflict. |
| Different key, same sensor instant and equal value | Store the additional reading as history only. Preserve its quality. |
| Different key, same sensor instant and different value | Reject the conflicting measurement. |

- Compare exact numeric values in the registered comparison unit.
- Preserve each accepted reading's original quality classification.
- A history-only reading must not replace current sensor evidence,
  refresh connectivity, change equipment health or trigger an
  alert transition or additional occurrence.
- Apply the same rule regardless of whether GOOD or BAD quality
  arrived first.
- Keep the sensor-time lookup non-unique.
- Serialize the sensor-time comparison and insertion to prevent
  concurrent deliveries from accepting conflicting values.

During integration testing, verify both quality arrival orders,
same-key quality changes, conflicting equal-time values, concurrent
submissions and subsequent newer measurements.

### 9.5 Telemetry reading keys and integrity constraints

**Proposed decision.** Use the combination of authenticated source ID
and source-provided reading ID as the composite primary key of
TelemetryReading.

| Constraint or index | Columns | Purpose |
|---|---|---|
| Primary key | sourceId, readingId | Prevent duplicate retained reading identities across HTTP and MQTT. |
| Foreign key | sourceId | Reference an existing telemetry source. |
| Foreign key | equipmentId | Reference existing equipment. |
| Foreign key | sensorId | Reference an existing sensor. |
| Non-unique index | sensorId, measuredAt | Support sensor history and equal-time conflict checks. |

Require non-null source, reading, equipment and sensor identifiers,
measurement time, server receipt time, measurement value, unit and
quality for every accepted reading.

- Verify the source assignment and sensor-equipment association
  during ingestion. Individual foreign keys cannot establish these
  relationships on their own.
- Preserve retained readings when equipment, sensors or sources
  are deactivated.
- Prevent deletion of referenced registry records while their
  dependent readings must remain available.
- Compare the retained payload before reporting duplicate success.
- Serialize equal-time conflict checks and insertion within the
  ingestion transaction.
- Allow separate reading identities to share a sensor and
  measurement instant when their accepted values agree.

During integration testing, verify duplicate identities, invalid
references, incompatible associations, permitted equal-time history,
concurrent conflicting inserts and transaction rollback.

### 9.6 Transaction boundaries, locking and concurrency

**Proposed decision.** Use MySQL InnoDB transactions to preserve
consistency across telemetry ingestion, equipment monitoring,
alert management and audit recording.

Follow EH-LLD-001 Sections 5.17 and 5.25. Use the equipment row
as the common serialization point for changes affecting that
equipment. Access each module's data through its owning repository.

#### 9.6.1 Telemetry ingestion transaction

1. Authenticate the source and capture the original server
   receipt time.
2. Validate the message structure and authorize the submitted
   equipment and sensor.
3. Begin the database transaction.
4. Acquire the equipment row using a locking read
   (`SELECT ... FOR UPDATE`).
5. Recheck mutable permissions and applicable configuration
   under transaction protection.
6. Check the retained source ID and reading ID before applying
   the measurement age cutoff.
7. For a retained identity, authorize the stored target before
   returning duplicate success or a conflict.
8. For a new identity, validate active references, sensor
   membership, measurement value, unit, quality and timestamp.
9. Check equal-time conflicts and sensor measurement ordering.
10. Insert the accepted reading.
11. For eligible measurements, update sensor evidence,
    connectivity, equipment health and alert conditions.
12. Record scoring eligibility, applicable alert transitions,
    supporting evidence and required audit events.
13. Commit all related changes together.
14. Return acceptance and publish authorized state-change
    notifications only after successful commit.

History-only readings must not update monitoring state,
refresh connectivity, increment alert occurrences or enter
the online scoring window.

Use current locking reads for decisions that depend on changes
committed by another transaction while waiting for a lock.

#### 9.6.2 Lock ordering

Coordinate the following operations using the same equipment
locking strategy.

- Telemetry ingestion.
- Source assignment changes.
- Scheduled freshness evaluation.
- Threshold configuration changes.
- Alert acknowledgement and resolution.
- Equipment deactivation.
- Telemetry retention cleanup.

When an operation affects multiple equipment records, acquire
their locks in ascending stable equipment ID order.

Process dependent sensor and condition records in consistent
key order. If additional equipment locks are discovered during
processing, restart with the complete ordered lock set.

Keep transactions short. Perform external network communication
outside database transactions.

#### 9.6.3 Failure and retry handling

| Situation | Required behavior |
|---|---|
| Concurrent duplicate reading | Roll back the losing transaction. Recheck authorization and compare the committed reading in a new transaction. |
| Conflicting equal-time measurement | Reject the conflicting measurement without changing existing evidence. |
| Concurrent alert creation | Recheck the unresolved condition and preserve one active alert identity. |
| Deadlock or lock timeout | Roll back the entire attempt and retry eligible transient failures using bounded backoff. |
| Database failure before commit | Roll back all related business changes and suppress notifications. |
| Uncertain commit outcome | Reconcile using the original reading key and payload before reporting success or retrying. |
| Authorization denied | Preserve required denial evidence independently of rolled-back business changes. |
| Terminal MQTT rejection | Persist the rejection reason and correlation ID before completing consumption. |

Preserve the original reading identity, measurement timestamp,
payload and applicable receipt time during retries.

A broker acknowledgement alone cannot establish successful
database persistence.

### 9.7 Physical keys, relationships and migration order

The following groups refine the logical relations defined
in Section 7.

Use compatible data types and comparison rules for both ends
of every foreign key relationship.

#### 9.7.1 Identifier and column conventions

| Data category | Proposed storage convention |
|---|---|
| External identifiers | Bounded, case-sensitive VARCHAR values |
| Internal event identifiers | Generated BIGINT values |
| Versions and sequences | Positive integer values |
| Measurements and thresholds | DECIMAL(12,6) |
| Measurement, receipt and decision times | DATETIME(6) with UTC semantics |
| Boolean attributes | Non-null boolean-compatible values |
| Status and quality codes | Validated codes with applicable constraints |

Preserve leading zeros in external identifiers. Reject invalid
or padded identifiers before persistence.

Confirm exact identifier lengths and permitted characters
during API design.

#### 9.7.2 Migration dependency groups

| Order | Relations | Required integrity |
|---|---|---|
| 1 | UserAccount, Role, UserRole, AuditEvent | Unique login and role identifiers. Valid account-role associations. Protected audit history. |
| 2 | EquipmentType, Equipment, Sensor, TelemetrySource, SourceAssignment | Stable registry identities, valid associations and source permissions. |
| 3 | ThresholdRule, ThresholdVersion, CurrentThreshold | Immutable rule versions, valid sensor references and one current version per rule. |
| 4 | TelemetryReading, DeliveryRejection | Composite reading identity, validated references and durable rejection evidence. |
| 5 | EquipmentState, SensorState, ScoringAdmission | One current state per entity and ordered eligible scoring admissions. |
| 6 | Alert, UnresolvedCondition | Durable alert identity and one unresolved claim per equipment, sensor and rule. |
| 7 | AlertTransition, AlertEvidence | Ordered transitions and independent decision evidence. |
| 8 | MaintenanceRecord, WorkTransition, ObservationInterval, ConfirmedFailure, RepairInterval | Valid equipment references, work transitions and time intervals. |
| 9 | ModelVersion, ModelEvaluation | Versioned experimental models and reproducible evaluation results. |

Create referenced parent relations before their dependent
relations within each migration group.

#### 9.7.3 Additional integrity constraints

- Enforce a unique equipment ID and sensor ID combination
  on the sensor registry for composite membership references.
- Enforce telemetry membership using the corresponding
  equipment ID and sensor ID foreign key.
- Verify current source assignment during ingestion without
  making historical readings depend on continued permission.
- Require warning thresholds to be lower than critical thresholds.
- Require each current threshold pointer to reference a version
  belonging to the same rule.
- Create the initial rule, version and current pointer in one
  transaction.
- Require each unresolved condition to reference an alert
  belonging to the same equipment, sensor and rule.
- Enforce uniqueness of the alert ID in UnresolvedCondition.
- Require positive transition sequence numbers.
- Preserve historical alert evidence independently of raw
  telemetry retention.
- Require valid observation and repair interval boundaries.
- Prevent contradictory or overlapping observation periods
  through transaction-protected validation.
- Prevent duplicate scoring admission for the same reading.
- Preserve model evaluation results for the exact model version.

The proposed CurrentThreshold relation implements the logical
current-version reference without a circular insertion dependency.

Required business fields must be non-null. Avoid cascading
deletion of historical, audit and decision evidence.

### 9.8 Indexing, pagination and query performance

Create indexes according to verified access patterns.
Measure their effect on both read and write performance.

| Relation | Proposed index columns | Purpose |
|---|---|---|
| TelemetryReading | sourceId, readingId | Primary key and duplicate detection |
| TelemetryReading | sensorId, measuredAt, sourceId, readingId | Sensor history, equal-time comparison and stable pagination |
| TelemetryReading | equipmentId, measuredAt, sensorId, sourceId, readingId | Equipment history and mixed-sensor queries |
| TelemetryReading | measuredAt, sourceId, readingId | Bounded retention cleanup |
| EquipmentState | connectivity, lastQualifyingReceipt, equipmentId | Connectivity evaluation |
| SensorState | expiresAt, sensorId | Scheduled evidence expiry |
| Alert | equipmentId, openedAt, alertId | Equipment alert history |
| UnresolvedCondition | equipmentId, sensorId, ruleId | Unique unresolved condition lookup |
| AlertTransition | alertId, sequence | Ordered alert lifecycle history |
| AuditEvent | eventTime, eventId | Stable audit history pagination |
| MaintenanceRecord | equipmentId, status, workId | Equipment maintenance lookup |
| ScoringAdmission | sensorId, ordinal | Ordered scoring window reconstruction |

The sensor history index extends the non-unique lookup
specified in Section 9.5. Avoid redundant indexes when an
existing index has a suitable leading column sequence.

Confirm final column names and index definitions during
migration implementation.

#### 9.8.1 Query limits

| Query category | Limit |
|---|---|
| Default telemetry interval | 1 hour |
| Maximum telemetry interval | 7 days |
| Maximum page size | 100 records |
| Maximum chart series size | 1,000 points |
| Maximum CSV export | 10,000 data rows |

Use UTC time intervals with an inclusive start and exclusive end.

Use stable ordering for pagination. Include all required
tie-breaking identifiers when continuing from a previous page.

Reapply authorization and filtering rules to every page.

For dense chart data, preserve significant minimum and maximum
measurements and represent missing intervals explicitly.
Keep original measurement values available through history queries.

Reject oversized exports before transmitting CSV content.

#### 9.8.2 Performance verification

Evaluate query execution plans, index usage, write overhead,
database storage, cleanup duration and resource consumption.

Use the reference workload specified in NFR-001.

| Parameter | Reference value |
|---|---|
| Equipment count | 20 |
| Sensors per equipment | 2 |
| Measurement interval | 5 seconds |
| Ingestion rate | 8 readings per second |
| Daily readings | 691,200 |
| Seven-day readings | 4,838,400 |
| Concurrent dashboard users | 5 |
| Dashboard polling interval | 5 seconds |
| Performance measurement duration | 30 minutes after warmup |
| Target p95 ingestion and ordinary read API latency | 500 ms or less |

Verify that the workload produces no unexpected errors
or loss of acknowledged readings.

Include index storage, temporary data and readings awaiting
retention cleanup when estimating deployment capacity.

Record actual measurements locally and repeat the workload
in the deployment environment.

### 9.9 Retention, migrations, backup and recovery

#### 9.9.1 Data retention

| Data category | Retention policy |
|---|---|
| Raw telemetry | Seven days by measurement timestamp |
| Audit events | At least 90 days |
| Alert history and evidence | Preserve independently of raw telemetry |
| Threshold versions | Preserve referenced historical versions |
| Maintenance history | Preserve required operational history |
| Scoring admissions | Remove expired admissions with their raw readings |
| Model evaluation evidence | Preserve for reproducibility |

Run telemetry cleanup daily using bounded transactions.

Calculate a single UTC cutoff at the beginning of each run.
Delete only readings with a measurement timestamp strictly
earlier than the cutoff.

Preserve a reading exactly on the retention boundary.

Exclude expired readings from history queries even if they
are awaiting physical deletion.

Select candidates in stable indexed order. Acquire applicable
equipment locks and recheck eligibility before deletion.

Coordinate cleanup with replay detection so a concurrent
request encounters complete retained evidence or an expired
identity.

Preserve current state, measurement ordering information,
alert evidence and audit records independently.

Retention cleanup must never refresh connectivity, establish
recovery or alter equipment health.

#### 9.9.2 Database migrations

- Maintain version-controlled database migrations.
- Apply migrations in dependency order.
- Keep successfully applied migration versions immutable.
- Use a dedicated migration identity with appropriate privileges.
- Restrict the application database identity to required operations.
- Verify migration execution against an empty database.
- Verify upgrades against a restored previous schema version.
- Inspect partial schema changes before applying corrective migrations.
- Verify compatibility with the planned application rollback procedure.

#### 9.9.3 Backup and recovery

| Recovery requirement | Target |
|---|---|
| Backup frequency | Daily |
| Recovery Point Objective (RPO) | 24 hours |
| Recovery Time Objective (RTO) | 2 hours |
| Restore verification | Separate database environment |

Protect backup access and exclude database credentials
from source control.

Perform a documented restore exercise before release.

Verify representative equipment, sensor definitions, threshold
versions, readings, alert evidence, maintenance history and
audit events after restoration.

Record the backup timestamp, restoration duration, recovered
data, verification results and identified defects.

### 9.10 Database implementation acceptance tests

Use independent test fixtures, controlled clocks and separate
database connections for concurrent execution tests.

| Test ID | Verification scenario | Expected result |
|---|---|---|
| DB-001 | Insert a valid telemetry reading | Store the reading and preserve its original receipt time. |
| DB-002 | Submit an identical reading through HTTP and MQTT | Preserve one reading and one set of business effects. |
| DB-003 | Reuse a retained identity with a changed payload | Reject the conflict and preserve original evidence. |
| DB-004 | Submit distinct keys with equal timestamps and values | Preserve both readings. Only the first eligible observation advances monitoring. |
| DB-005 | Submit conflicting values at the same sensor instant | Reject the conflicting measurement. |
| DB-006 | Submit different quality codes for equal-time, equal-value readings | Preserve both quality codes under distinct keys without replacing the first assessment. |
| DB-007 | Submit concurrent duplicate readings | Commit one reading and prevent duplicate business effects. |
| DB-008 | Submit conflicting concurrent readings under distinct keys | Permit only one winning measurement value. |
| DB-009 | Fail after inserting a reading but before commit | Roll back all related business changes and suppress notifications. |
| DB-010 | Revoke source permission before replay | Deny access without disclosing retained measurement information. |
| DB-011 | Submit an invalid sensor-equipment association | Reject the invalid relationship. |
| DB-012 | Test decimal precision and threshold boundaries | Preserve exact values and reject unsupported precision. |
| DB-013 | Test UTC timestamps and equivalent offsets | Preserve microseconds and compare equivalent instants correctly. |
| DB-014 | Create concurrent alerts for the same condition | Preserve one unresolved claim. |
| DB-015 | Escalate an existing alert | Preserve its alert identity and record the severity transition. |
| DB-016 | Resolve an eligible alert and trigger recurrence | Create a new alert identity for the recurrence. |
| DB-017 | Update a threshold against fresh evidence | Preserve the original receipt and record the applied version. |
| DB-018 | Test retention at the exact cutoff | Preserve the boundary reading and remove older readings. |
| DB-019 | Purge expired telemetry | Preserve historical alerts, audit evidence and current state. |
| DB-020 | Restart the scoring service | Rebuild the window from the latest 60 eligible unexpired admissions, or all available if fewer. |
| DB-021 | Submit overlapping observation intervals | Reject prohibited overlaps without partial writes. |
| DB-022 | Execute database migrations | Verify clean installation and upgrade compatibility. |
| DB-023 | Restore a backup | Verify representative data and recovery objectives. |
| DB-024 | Execute the reference performance workload | Verify latency, resource usage and acknowledged-reading integrity. |
| DB-025 | Race scheduled expiry with telemetry ingestion | Preserve the latest valid evidence and prevent stale state updates. |

Repeat applicable tests for both HTTP and MQTT ingestion.

Record the implementation revision, test environment, input,
expected result, actual result, execution status, defects
and retest evidence.

These acceptance tests define expected behavior. Execution
and verification remain pending until implementation.

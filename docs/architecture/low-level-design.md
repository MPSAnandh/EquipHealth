# EquipHealth — Low-Level Design

| Field | Value |
|---|---|
| Document | EH-LLD-001 · version 0.2 |
| Status | Draft for review · 28 December 2026 |
| Repository path | `docs/architecture/low-level-design.md` |
| Original reference snapshot | `41644f5` |
| Parent design | [EH-HLD-001 v0.2](high-level-design.md) |
| Requirements | EH-SRS-001 v1.2 |
| Scope | M01–M25 using simulated equipment |

## 1. Purpose

This document defines the internal design of EquipHealth.
It translates the high-level architecture and governing
requirements into component responsibilities, interfaces,
data structures, algorithms, state transitions, transaction
boundaries and testable behavior.

The design covers the Angular frontend, Spring Boot backend,
Java equipment simulator and supporting infrastructure.

Implementation decisions remain subject to requirements
traceability, compatibility checks and verification.

## 2. Design principles and module boundaries

### 2.1 Architecture

EquipHealth uses a modular monolith within a single Spring Boot
backend deployment. The Angular frontend and Java equipment
simulator remain separate applications.

Business modules own their responsibilities, domain rules and
persistence details. Cross-module operations use explicitly
defined interfaces.

The application follows the architectural boundaries established
in sections 4–6 of EH-HLD-001.

### 2.2 Design principles

| Principle | Application in EquipHealth |
|---|---|
| Separation of concerns | Separate presentation, transport, application logic, domain rules and persistence. |
| Single responsibility | Give each component a focused responsibility and reason to change. |
| Encapsulation | Keep internal implementation and mutable state private to their owning components. |
| Dependency inversion | Define application-facing interfaces for external infrastructure operations. |
| High cohesion | Group closely related business behavior within the same module. |
| Low coupling | Communicate through explicit contracts and avoid direct access to another module's persistence details. |
| Testability | Isolate business decisions and supply controllable time and external dependencies during tests. |
| Idempotency | Prevent identical telemetry retries from producing duplicate business effects. |
| Atomicity | Commit related reading, health, alert and audit changes together or roll them back together. |

### 2.3 Internal component responsibilities

| Component | Responsibility |
|---|---|
| Transport adapter | Validate message structure, establish identity and translate external requests. |
| Application service | Authorize operations, coordinate modules and manage transaction boundaries. |
| Domain policy | Evaluate business rules and determine valid state transitions. |
| Persistence interface | Define the storage operations required by application logic. |
| Persistence adapter | Implement storage operations and enforce database constraints. |
| Notification adapter | Publish authorized change notifications after successful commit. |

### 2.4 Dependency rules

- The frontend accesses application data through authorized backend APIs.
- HTTP and MQTT telemetry adapters invoke the same ingestion operation.
- Domain policies remain independent of transport and database implementations.
- Business modules expose explicit application operations.
- Persistence details remain private to their owning modules.
- Application services coordinate transactions that span related business changes.
- Notifications occur only after successful transaction commit.
- The simulator uses dedicated machine identities and cannot access MySQL directly.

### 2.5 Design verification

An identical reading submitted through HTTP and MQTT must produce
one persisted reading and one set of eligible business effects.

A duplicate submission must not refresh connectivity, create
another alert transition or repeat the original business changes.

A failed transaction must leave no partially committed business
state. A failed notification must not invalidate a committed reading.

## 3. Package structure and business module organization

### 3.1 Organization strategy

The Spring Boot backend uses a package-by-feature structure
with internal technical layers.

Business capabilities determine the primary package boundaries.
Technical responsibilities determine the internal subpackages.

The design preserves the eight responsibility groups defined
in section 6 of EH-HLD-001 and maintains individual traceability
for all 25 application modules.

### 3.2 Business module mapping

| IDs | HLD responsibility group | Proposed backend packages |
|---|---|---|
| M01, M11, M14, M15 | Fleet experience | `fleet` |
| M02, M03, M08 | Registry and rules | `registry` |
| M04, M05, M24, M25 | Source and ingestion | `ingestion` |
| M06, M07, M09, M10 | Monitoring | `monitoring` |
| M12, M13, M19 | Access and accountability | `access`, `audit` |
| M16, M17, M18 | Maintenance and reporting | `maintenance`, `reporting` |
| M20 | Live updates | `liveupdates` |
| M21, M22, M23 | Experiments | `experiments` |

The mapping identifies the backend responsibilities associated
with each capability. Individual capabilities may also require
frontend, simulator or infrastructure components.

The Angular frontend owns presentation and responsive layouts.
The Java simulator remains a separate application and owns
synthetic scenario generation and telemetry submission.

The backend owns the validation and processing of submitted
telemetry.

### 3.3 Internal package structure

Each business package may contain the following subpackages
according to its responsibilities.

| Subpackage | Responsibility |
|---|---|
| `api` | Public contracts exposed to other business modules |
| `application` | Use cases, orchestration and transaction boundaries |
| `domain` | Business objects, policies, invariants and state transitions |
| `infrastructure` | Persistence implementations and external integrations |
| `web` | HTTP controllers and request-response mapping |

The `api` subpackage defines internal application contracts.
The `web` subpackage provides HTTP transport integration.

Additional transport adapters, including MQTT, belong to
the appropriate owning feature.

### 3.4 Package dependency constraints

- Business modules communicate through explicit public contracts.
- Domain logic remains independent of Spring MVC, MQTT and persistence implementations.
- Application services coordinate domain operations and infrastructure interfaces.
- Infrastructure adapters implement the interfaces required by application logic.
- HTTP controllers delegate business processing to application services.
- Direct access to another module's repositories is prohibited.
- Circular dependencies between business modules are prohibited.
- Shared utilities must have a clear purpose and ownership.
- Package boundaries must be verified through architecture tests and code review.

### 3.5 Example module interaction

The ingestion module receives a validated telemetry command
from an HTTP or MQTT adapter.

It obtains equipment and source assignment information through
the registry module's public contract.

It coordinates eligible connectivity, equipment health and
alert changes through the monitoring module's public contract.

Related persistence operations participate in the same
application transaction.

After a successful commit, the live updates module may notify
authorized clients.

**Proposed configuration workflow.** An application service outside
`registry` and `monitoring` coordinates threshold edits and equipment
deactivation. In one transaction it obtains the equipment lock, invokes
the registry API, passes the resulting snapshot or deactivation command
to the monitoring API and records the audit event. Both modules join
the caller's transaction. The registry never calls back into monitoring.
A failure in either module rolls back the whole change.

### 3.6 Design verification

Verify that all M01–M25 capability identifiers are represented
in the responsibility mapping.

Verify that business modules do not access another module's
internal persistence implementations.

Verify that domain policies can be tested independently of
HTTP servers, MQTT brokers and database connections.

Verify that the backend, frontend and simulator retain their
defined application boundaries.

## 4. Domain model

### 4.1 Domain modeling strategy

The domain model represents the business concepts, identities,
relationships, state transitions and invariants of EquipHealth.

Domain objects express business behavior independently of
transport protocols, user interface components and database
implementation details.

The following model defines the initial domain responsibilities.
Detailed class contracts and persistence mappings are refined
in subsequent design sections.

### 4.2 Core domain objects

| Domain object | Responsibility |
|---|---|
| `Equipment` | Represent a registered simulated machine with a stable identity. |
| `EquipmentType` | Define an equipment classification. |
| `Sensor` | Represent a measurement source associated with equipment. |
| `TelemetrySource` | Represent an independently authenticated telemetry producer. |
| `SourceAssignment` | Define which equipment a source may report for. |
| `TelemetryReading` | Represent an accepted measurement with identity, quality and timestamps. |
| `ThresholdRule` | Define versioned warning and critical thresholds. |
| `EquipmentState` | Maintain connectivity, current health, last known health and operating state separately. |
| `Alert` | Represent an abnormal condition and its lifecycle. |
| `AlertTransition` | Preserve a change in an alert's lifecycle and supporting evidence. |
| `MaintenanceRecord` | Represent scheduled and performed maintenance work. |
| `UserAccount` | Represent a human application user. |
| `Role` | Define assigned application responsibilities and permissions. |
| `AuditEvent` | Preserve evidence of relevant application operations. |
| `ModelVersion` | Represent a registered predictive model and its provenance. |

### 4.3 Value objects

Value objects are defined by their constituent values and
should be immutable.

| Value object | Purpose |
|---|---|
| `EquipmentId` | Identify equipment consistently. |
| `SensorId` | Identify a sensor consistently. |
| `ReadingKey` | Combine authenticated source identity and source-provided reading ID. |
| `Measurement` | Represent a finite numeric value and its measurement unit. |
| `ThresholdRange` | Represent compatible warning and critical limits. |
| `TimeRange` | Represent a validated time interval. |

Measurement time and server receipt time remain separate.

Reading identity is evaluated independently of transport
protocol and server receipt time.

### 4.4 Enumerations

Enumerations constrain domain states to explicitly defined
values.

| Enumeration | Values |
|---|---|
| `ConnectivityStatus` | UNKNOWN, CONNECTED, DISCONNECTED |
| `EquipmentHealth` | UNKNOWN, HEALTHY, WARNING, CRITICAL |
| `AlertSeverity` | WARNING, CRITICAL |
| `MaintenanceStatus` | PLANNED, IN_PROGRESS, COMPLETED, CANCELLED |

Equipment operating state, connectivity, measurement quality
and equipment health remain independent domain concepts.

Additional enumerations must follow the governing requirements
and approved state transition rules.

### 4.5 Core monitoring domain relationships

**Equipment and telemetry relationships**

```mermaid
classDiagram
    direction TB

    Equipment "1" -- "0..*" Sensor : has
    Sensor "1" -- "0..*" TelemetryReading : produces
    TelemetrySource "1" -- "0..*" TelemetryReading : submits
```

**Alert and threshold relationships**

```mermaid
classDiagram
    direction TB

    Sensor "1" -- "0..*" Alert : has
    ThresholdRule "1" -- "0..*" Alert : governs
    Alert "1" *-- "1..*" AlertTransition : records
```

The diagrams represent logical domain relationships.

Cross-module references use stable identities and explicit
contracts. Physical foreign keys and persistence mappings
are defined during database design.

### 4.6 Domain invariants

- Equipment and sensor identities remain stable.
- A source must be authorized for the equipment it reports.
- Numeric measurements must be finite and use compatible units.
- Warning thresholds must remain below critical thresholds.
- Threshold comparisons are inclusive.
- Reading identity consists of the authenticated source and reading ID.
- Identical retained readings must not produce duplicate business effects.
- A changed payload for an existing retained reading identity must be rejected as a conflict.
- Delayed and duplicate readings must not refresh connectivity.
- Missing measurements alone cannot establish recovery.
- At most one unresolved alert may exist per equipment, sensor and stable rule, including while awaiting manual resolution.
- Alert history must retain sufficient evidence after raw telemetry expires.
- Predictive results must never initiate physical equipment control.

### 4.7 Domain verification examples

Assume an authorized source, connected equipment, fresh GOOD
measurements and all other required sensors reporting normally.

Apply the approved synthetic temperature thresholds.

| Input | Expected domain behavior |
|---|---|
| Source A, reading 101, 85 °C | Accept the reading and open a WARNING alert. |
| Identical replay through MQTT | Return duplicate success without additional business effects. |
| Source A, reading 101, changed to 95 °C | Reject the conflicting payload. |
| Source A, fresh reading 102, 95 °C | Escalate the existing alert to CRITICAL. |
| No fresh communication for over 15 seconds | Report DISCONNECTED and UNKNOWN at the next evaluation. Preserve the active alert. |
| Fresh reading 103, 65 °C with all other required sensors refreshed normally | Apply valid recovery and the permitted resolution policy. |

These examples define expected behavior for subsequent unit
and integration tests.

## 5. Detailed class design

### 5.1 Class design conventions

Classes encapsulate state and expose operations that preserve
business invariants.

Domain policies evaluate business decisions independently of
transport protocols and persistence implementations.

Application services coordinate use cases, authorization,
transactions and interactions with other modules.

Interfaces define contracts where implementation independence
or substitution is required.

Value objects should be immutable. Identifiers must remain
stable throughout the lifetime of their associated entities.

The following UML visibility conventions apply.

| Symbol | Visibility |
|---|---|
| `+` | Public |
| `-` | Private |
| `#` | Protected |
| `~` | Package-private |

### 5.2 Connectivity monitoring classes

The connectivity design implements M06, FR-006 and RULE-03.
It supports verification through AC-006 and TC-F-006.

| Class | Proposed package | Responsibility |
|---|---|---|
| `EquipmentState` | `monitoring.domain` | Maintain current equipment state. |
| `ConnectivityStatus` | `monitoring.domain` | Define permitted connectivity states. |
| `ConnectivityPolicy` | `monitoring.domain` | Evaluate connectivity using explicit time inputs. |
| `ConnectivityService` | `monitoring.application` | Coordinate evaluation and transactional state changes. |
| `ConnectivityScheduler` | `monitoring.infrastructure` | Trigger periodic connectivity evaluation. |

### 5.3 Connectivity class diagram

```mermaid
classDiagram
    direction TB

    class ConnectivityStatus {
        <<enumeration>>
        UNKNOWN
        CONNECTED
        DISCONNECTED
    }

    class EquipmentState {
        -EquipmentId equipmentId
        -Instant lastFreshReceiptAt
        -ConnectivityStatus connectivity
        -EquipmentHealth currentHealth
        -EquipmentHealth lastKnownHealth
        +applyConnectivity(ConnectivityStatus status) void
        +getConnectivity() ConnectivityStatus
    }

    class ConnectivityPolicy {
        +evaluate(Optional~Instant~ lastReceipt, Instant evaluatedAt) ConnectivityStatus
    }

    class ConnectivityService {
        +evaluateEquipment(EquipmentId equipmentId) void
    }

    class ConnectivityScheduler {
        +evaluateDueEquipment() void
    }

    ConnectivityScheduler ..> ConnectivityService : invokes
    ConnectivityService ..> ConnectivityPolicy : evaluates
    ConnectivityService ..> EquipmentState : updates
    ConnectivityPolicy ..> ConnectivityStatus : returns
    EquipmentState --> ConnectivityStatus : maintains
```

The diagram shows the connectivity-related subset of equipment
state. Operating state and sensor measurements remain separate.

### 5.4 Connectivity policy contract

| Property | Specification |
|---|---|
| Class | `ConnectivityPolicy` |
| Operation | `evaluate` |
| Input 1 | Optional last qualifying UTC server receipt time |
| Input 2 | Current UTC evaluation time |
| Output | `ConnectivityStatus` |
| Side effects | None |
| External dependencies | None |
| Time complexity | O(1) |
| Auxiliary space complexity | O(1) |

The application service supplies the evaluation time using
a controllable clock.

The domain policy does not obtain the current time directly
or access the database.

### 5.5 Connectivity decision rules

| Condition | Result |
|---|---|
| No qualifying communication has been received | UNKNOWN |
| Elapsed time is at most 15 seconds | CONNECTED |
| Elapsed time exceeds 15 seconds | DISCONNECTED |

Calculate elapsed time using full timestamp precision.

Duplicate and delayed measurements must not refresh the
last qualifying receipt time.

Fresh BAD-quality communication may establish connectivity
without establishing healthy equipment operation.

Evaluate connectivity at least every five seconds.

At each scheduled check, evaluate due sensor expiries even if the
equipment stays CONNECTED. Reload the latest evidence under the same
lock or version check and use one evaluation instant for all sensors.
Retain the time of the last known health when current health becomes
UNKNOWN. A scheduled check that changes no state emits no notification.

When connectivity becomes DISCONNECTED, set current equipment
health to UNKNOWN and preserve the last known health separately.

Disconnection alone must never resolve an active alert.

### 5.6 Transaction and concurrency requirements

The application service coordinates connectivity state changes
within a transaction.

Concurrent telemetry ingestion and scheduled evaluation must
use a consistent equipment-state locking or versioning strategy.

A scheduled evaluation must not overwrite a newer qualifying
receipt or a more recent equipment state.

Publish authorized state-change notifications only after
successful transaction commit.

### 5.7 Connectivity verification scenarios

| Scenario | Expected result |
|---|---|
| Equipment has never communicated | UNKNOWN |
| Last qualifying receipt was 14.999 seconds ago | CONNECTED |
| Last qualifying receipt was exactly 15 seconds ago | CONNECTED |
| Last qualifying receipt was 15.001 seconds ago | DISCONNECTED |
| Duplicate reading arrives during disconnection | Duplicate does not restore connectivity |
| Delayed reading arrives during disconnection | History may be retained without restoring connectivity |
| New qualifying communication arrives | CONNECTED |
| Scheduled evaluation overlaps fresh ingestion | Newer equipment state is preserved |

Use controlled-clock unit tests for decision boundaries and
integration tests for concurrent state updates.

### 5.8 Equipment health and threshold classes

The equipment health design covers M07, FR-007 and RULE-04.
Threshold management covers M08 and FR-008.

Verify equipment health against AC-007 and TC-F-007.
Verify threshold management against AC-008 and TC-F-008.

| Class | Proposed package | Responsibility |
|---|---|---|
| `ThresholdRule` | `registry.domain` | Maintain threshold identity and versioned configuration. |
| `ThresholdRange` | `registry.domain` | Validate compatible warning and critical limits. |
| `ThresholdSnapshot` | `registry.api` | Expose immutable threshold configuration to authorized consumers. |
| `SensorEvidence` | `monitoring.domain` | Represent sensor configuration and current measurement evidence. |
| `SensorAssessment` | `monitoring.domain` | Preserve an individual sensor evaluation result. |
| `SensorEvaluationPolicy` | `monitoring.domain` | Evaluate measurement eligibility, quality and thresholds. |
| `EquipmentHealthPolicy` | `monitoring.domain` | Determine overall equipment health. |
| `HealthEvaluationService` | `monitoring.application` | Coordinate sensor evaluation and equipment state changes. |
| `EquipmentHealth` | `monitoring.domain` | Define permitted equipment health states. |

The registry owns threshold configuration.

The monitoring application service obtains applicable threshold
snapshots through the registry's public contract and supplies
the required values to domain policies.

### 5.9 Equipment health class diagram

```mermaid
classDiagram
    direction TB

    class HealthEvaluationService {
        +evaluateEquipment(EquipmentId id) void
    }

    class SensorEvaluationPolicy {
        +evaluate(SensorEvidence evidence, Instant at) SensorAssessment
    }

    class SensorAssessment {
        -SensorId sensorId
        -boolean required
        -SensorResult result
    }

    class EquipmentHealthPolicy {
        +evaluate(HealthSnapshot snapshot) EquipmentHealth
    }

    class EquipmentHealth {
        <<enumeration>>
        UNKNOWN
        HEALTHY
        WARNING
        CRITICAL
    }

    HealthEvaluationService ..> SensorEvaluationPolicy : invokes
    SensorEvaluationPolicy ..> SensorAssessment : produces
    HealthEvaluationService ..> EquipmentHealthPolicy : invokes
    EquipmentHealthPolicy ..> SensorAssessment : evaluates
    EquipmentHealthPolicy ..> EquipmentHealth : returns
```

A HealthSnapshot contains the current connectivity status
and the applicable sensor assessments for one equipment
instance at a single evaluation time.

### 5.10 Sensor evidence and threshold evaluation

The proposed SensorResult enumeration contains the following
assessment outcomes.

| Result | Meaning |
|---|---|
| NORMAL | Fresh GOOD measurement below the warning threshold. |
| WARNING | Fresh GOOD measurement at or above warning and below critical. |
| CRITICAL | Fresh GOOD measurement at or above critical. |
| MISSING | No applicable measurement is available. |
| STALE | The measurement has exceeded its freshness limit. |
| BAD | Measurement quality prevents reliable health evaluation. |

Sensor assessment outcomes remain separate from the original
measurement quality and equipment connectivity.

**Synthetic threshold defaults**

| Sensor | Warning | Critical | Unit |
|---|---|---|---|
| Temperature | 75 | 90 | °C |
| Vibration | 4 | 8 | mm/s |

Validate measurement units and threshold compatibility.

Reject threshold configurations where the warning threshold
is greater than or equal to the critical threshold.

Evaluate the critical threshold before the warning threshold.

Threshold changes must preserve rule identity, create a
traceable version and trigger reevaluation of fresh evidence.

**Proposed ongoing freshness policy**

A measurement must first qualify as fresh at ingestion under
the timestamp validation rules.

For continuing health evaluation, calculate the proposed
expiry instant as 15 seconds after the earlier of measurement
time and server receipt time.

Evidence remains eligible through the expiry instant and
becomes stale after it.

This prevents delayed measurements and future-dated timestamps
from extending evidence validity beyond the intended window.

Confirm this expiry convention against the governing
requirements before implementation.

### 5.11 Equipment health decision policy

The EquipmentHealthPolicy evaluates a consistent snapshot
of connectivity and sensor assessments.

Apply the first matching condition in priority order.

| Priority | Condition | Equipment health |
|---|---|---|
| 1 | Connectivity is not CONNECTED or no active required sensors exist | UNKNOWN |
| 2 | Qualifying fresh GOOD critical evidence exists | CRITICAL |
| 3 | Any required measurement is missing, stale or BAD | UNKNOWN |
| 4 | Qualifying fresh GOOD warning evidence exists | WARNING |
| 5 | All required measurements are fresh, GOOD and normal | HEALTHY |

Evaluate all relevant sensor evidence before returning UNKNOWN
because of incomplete required measurements.

Preserve individual sensor assessments even when overall
equipment health is UNKNOWN.

Missing, stale or BAD evidence alone cannot establish alert
recovery.

Preserve the last known health separately whenever the current
health becomes UNKNOWN.

Reevaluate health after eligible telemetry ingestion,
evidence expiry, connectivity changes and applicable
threshold configuration changes.

The policy must return the same result regardless of the
order in which sensor assessments are supplied.

**Complexity**

For n applicable sensors, the aggregate health decision
requires O(n) worst-case time and O(1) auxiliary space
when scanning an existing collection of assessments.

### 5.12 Equipment health verification scenarios

Unless stated otherwise, assume connected equipment with
required temperature and vibration sensors reporting fresh
GOOD measurements.

| Temperature | Vibration | Expected health |
|---|---|---|
| 65 °C | 2 mm/s | HEALTHY |
| 74.999 °C | 2 mm/s | HEALTHY |
| 75 °C | 2 mm/s | WARNING |
| 89.999 °C | 2 mm/s | WARNING |
| 90 °C | 2 mm/s | CRITICAL |
| 65 °C | 4 mm/s | WARNING |
| 65 °C | 8 mm/s | CRITICAL |
| 85 °C | Missing | UNKNOWN |
| 90 °C | Missing | CRITICAL |
| 65 °C | BAD | UNKNOWN |
| 95 °C | STALE | CRITICAL |
| Missing | 8 mm/s | CRITICAL |
| 65 °C | STALE | UNKNOWN |

Additional verification requirements include the following.

- Disconnected equipment produces UNKNOWN current health.
- Equipment without required sensors produces UNKNOWN health.
- A BAD-quality critical numeric value cannot establish a critical condition by itself.
- A valid critical condition takes precedence over incomplete required evidence while connected.
- Missing data alone does not resolve an existing alert.
- Threshold changes reevaluate fresh measurements.
- Invalid threshold changes preserve the previous valid configuration.
- Reversing sensor evaluation order produces the same equipment health.
- Concurrent evaluations cannot overwrite newer accepted equipment state.

**Expiry while connected.** At 10:00:00 UTC, temperature is 85 °C
and vibration is normal. Only vibration sends fresh updates after that.
With no clock skew, temperature is still fresh at 10:00:15 under the
proposed policy. At the first check after that boundary, connectivity
remains CONNECTED, current health is UNKNOWN and the temperature alert
remains unresolved. Its count and last occurrence stay unchanged.

Use controlled-clock tests for freshness boundaries and
integration tests for threshold changes, concurrent updates
and persisted state transitions.

### 5.13 Alert generation and lifecycle classes

Alert generation implements M09 and FR-009.

Alert acknowledgement and resolution implement M10 and FR-010.

The design follows RULE-05 and supports verification through
AC-009, AC-010, TC-F-009 and TC-F-010.

| Class | Proposed package | Responsibility |
|---|---|---|
| `Alert` | `monitoring.domain` | Maintain alert identity, severity, status and lifecycle invariants. |
| `AlertConditionKey` | `monitoring.domain` | Identify an equipment, sensor and stable threshold rule combination. |
| `AlertSeverity` | `monitoring.domain` | Define permitted alert severity levels. |
| `AlertStatus` | `monitoring.domain` | Define permitted alert lifecycle states. |
| `AlertEvidence` | `monitoring.domain` | Preserve measurement and threshold evidence supporting a decision. |
| `AlertTransition` | `monitoring.domain` | Record an immutable lifecycle transition. |
| `AlertPolicy` | `monitoring.domain` | Evaluate alert generation, severity changes and recovery eligibility. |
| `AlertDecision` | `monitoring.domain` | Represent the result of an alert policy evaluation. |
| `AlertService` | `monitoring.application` | Coordinate authorization, alert operations and transactional persistence. |

An alert condition is identified by the equipment ID, sensor ID
and stable threshold rule ID.

Severity and threshold version are excluded from condition identity.

A severity change or threshold version change must not create
a duplicate active alert for the same condition.

### 5.14 Alert class diagram

```mermaid
classDiagram
    direction TB

    class AlertService {
        +evaluateCondition(AlertEvidence evidence) void
        +acknowledge(AlertId id, String reason) void
        +resolve(AlertId id, String reason) void
    }

    class AlertPolicy {
        +evaluate(AlertEvidence evidence, Optional~Alert~ alert) AlertDecision
    }

    class Alert {
        -AlertId id
        -AlertConditionKey conditionKey
        -AlertSeverity severity
        -AlertStatus status
        -Instant openedAt
        -Instant lastOccurrenceAt
        +applyDecision(AlertDecision decision) void
        +acknowledge(ActorId actor, Instant at, String reason) void
        +resolve(ActorId actor, Instant at, String reason) void
    }

    class AlertTransition {
        -Instant occurredAt
        -ActorId actor
        -String reason
    }

    class AlertDecision

    class AlertStatus {
        <<enumeration>>
        OPEN
        ACKNOWLEDGED
        RESOLVED
    }

    AlertService ..> AlertPolicy : evaluates
    AlertService ..> Alert : coordinates
    AlertPolicy ..> AlertDecision : produces
    Alert ..> AlertDecision : applies
    Alert --> AlertStatus : maintains
    Alert "1" *-- "1..*" AlertTransition : records
```

The application service obtains the authenticated actor and
current UTC time from trusted application context.

The diagram shows selected attributes and operations.
Detailed evidence and persistence mappings are defined separately.

### 5.15 Alert lifecycle state diagram

```mermaid
stateDiagram-v2
  direction LR

  [*] --> OPEN : Abnormal condition detected

  OPEN --> ACKNOWLEDGED : Acknowledge
  ACKNOWLEDGED --> OPEN : Escalate

  OPEN --> RESOLVED : Permitted resolution
  ACKNOWLEDGED --> RESOLVED : Permitted resolution

  RESOLVED --> [*]
```

The escalation transition requiring renewed acknowledgement
is a proposed design policy pending confirmation.

| Status | Meaning |
|---|---|
| OPEN | An unresolved alert awaiting acknowledgement. |
| ACKNOWLEDGED | An authorized user has recognized the unresolved alert. |
| RESOLVED | The alert lifecycle has been formally closed. |

Acknowledgement does not establish recovery.

Resolution requires valid recovery under the applicable resolution
policy or an explicitly permitted administrative closure.

Equipment deactivation closes unresolved alerts with an
administrative reason and preserves their history.

Administrative closure must remain distinguishable from
measurement-based recovery.

A recurrence after resolution creates a new alert identity.

Resolved alerts must never be reopened.

### 5.16 Alert generation and decision rules

Evaluate alert conditions using eligible individual sensor
assessments and their supporting evidence.

Overall equipment health alone is insufficient to determine
an individual sensor alert.

| Existing alert | Sensor evidence | Required behavior |
|---|---|---|
| None | NORMAL | No alert |
| None | WARNING | Create an OPEN warning alert |
| None | CRITICAL | Create an OPEN critical alert |
| WARNING | WARNING | Update the existing occurrence |
| WARNING | CRITICAL | Escalate the existing alert |
| CRITICAL | CRITICAL | Update the existing occurrence |
| CRITICAL | WARNING | De-escalate the existing alert |
| Unresolved | NORMAL | Evaluate recovery and resolution eligibility |
| Unresolved | MISSING, STALE or BAD | Preserve the unresolved alert |
| RESOLVED only | WARNING or CRITICAL | Create a new alert |

WARNING and CRITICAL in the existing-alert column refer to
the severity of an unresolved alert.

Only eligible fresh GOOD evidence may establish an abnormal
condition or measurement-based recovery.

Duplicate and delayed measurements must not generate duplicate
business effects or regress the current alert state.

**Proposed occurrence accounting.** For one condition, count each
eligible abnormal reading once when it becomes current. Use its
`ReadingKey` as evidence and its `measuredAt` for the last occurrence.
Record the UTC decision time separately. A new abnormal reading for that
sensor advances the occurrence count even when severity stays the same.

An expiry check, a replay or another sensor's reading cannot count old
evidence again. A threshold edit may change severity or open an alert
using fresh evidence. Record the rule version and cause. A newly opened
alert starts with one occurrence. Reclassifying evidence for an existing
alert adds no occurrence. Apply the repeat rows above only to a new
eligible measurement for that condition.

A severity decrease from CRITICAL to WARNING does not establish
recovery.

Preserve the individual sensor alert when overall equipment
health becomes UNKNOWN because another required measurement
is unavailable.

**Proposed acknowledgement policy**

Escalation from an acknowledged WARNING to CRITICAL returns
the alert to OPEN and requires renewed acknowledgement.

Preserve the earlier acknowledgement and its supporting history.

Repeated measurements of the same severity must not reset
acknowledgement.

**Recovery and resolution**

Valid recovery permits automatic resolution by a system actor
or manual resolution by an authorized user when the condition
is inactive.

For manual resolution, recheck current recovery eligibility
within the resolution transaction.

While awaiting manual resolution, retain the unresolved alert
identity. A renewed abnormal condition updates that same alert.

Missing measurements, disconnection and acknowledgement alone
must never establish recovery.

Confirm the applicable automatic or manual resolution policy
before implementation.

### 5.17 Alert transaction and concurrency requirements

Enforce at most one unresolved alert for each equipment,
sensor and stable threshold rule combination.

The proposed persistence design maintains a unique active
condition record linked to durable alert history.

Coordinate concurrent ingestion, threshold reevaluation,
acknowledgement, resolution and equipment deactivation using
a consistent locking or versioning strategy.

The application service must perform the following operations
within the applicable transaction.

1. Validate authorization and operation eligibility.
2. Obtain the current equipment and alert state.
3. Evaluate the applicable evidence and lifecycle rules.
4. Create or update the alert when required.
5. Preserve transition history for lifecycle and severity changes.
6. Record the required audit evidence.
7. Commit the related changes atomically.

When processing telemetry, coordinate applicable reading,
equipment-state, alert and audit changes in the same transaction.

Keep the unique condition record through acknowledgement and any
wait for manual resolution, even when the measured condition is inactive.
Remove it in the transaction that records resolution or administrative
closure. Retain the alert and its transition evidence.

A failed transaction must not leave partially applied business
changes or publish a state-change notification.

Publish authorized notifications only after successful commit.

Preserve denied-operation audit evidence independently of
rolled-back business changes.

**Transition evidence**

Retain the applicable evidence required to explain each transition.

- Alert identity and condition identity.
- Previous and resulting status.
- Previous and resulting severity.
- Actor identity and UTC transition time.
- Transition reason and operation.
- Supporting reading identity, value, unit and quality.
- Measurement and server receipt timestamps.
- Threshold rule identity, version and applicable limits.

Preserve sufficient evidence to explain historical alerts
after the underlying raw telemetry expires.

**Authorization**

Administrators, equipment engineers and maintenance engineers
may perform permitted alert operations.

Fleet managers have read-only access.

Telemetry producers cannot perform human alert operations.

Enforce all operation permissions on the server.

### 5.18 Alert verification scenarios

Assume an authorized telemetry source, an active temperature
sensor and the approved synthetic temperature thresholds.

Unless stated otherwise, measurements are fresh and GOOD.

| Scenario | Expected result |
|---|---|
| Reading 101 arrives at 85 °C | Create one OPEN warning alert A1 |
| Identical reading 101 arrives through another transport | Preserve A1 without duplicate business effects |
| Reading 101 is repeated with a changed value | Reject the conflicting payload |
| Authorized engineer acknowledges A1 | Record actor, time and reason |
| Fresh reading 102 arrives at 95 °C | Escalate A1 to CRITICAL |
| Acknowledged warning escalates under the proposed policy | Return A1 to OPEN and preserve acknowledgement history |
| Another fresh temperature reading remains critical | Advance A1's occurrence count once without creating another alert |
| Vibration updates while the same temperature reading is still current | Preserve A1's count and last occurrence |
| A threshold edit changes A1's severity using the same fresh reading | Record the new severity and rule version without counting a second reading |
| Critical temperature falls to 85 °C | De-escalate A1 to WARNING |
| Required vibration measurement becomes unavailable | Preserve the temperature alert |
| Equipment becomes disconnected | Preserve A1 and report UNKNOWN current health |
| BAD-quality measurement reports 65 °C | Do not establish recovery |
| Fresh GOOD measurement reports 65 °C | Establish recovery eligibility |
| Automatic resolution is applicable | Resolve A1 with a system actor and reason |
| Authorized manual resolution follows valid recovery | Resolve A1 with actor, time and reason |
| Manual resolution is requested while the condition remains abnormal | Reject resolution |
| New abnormal condition occurs after resolution | Create alert A2 and preserve A1 |
| Equipment is deactivated | Close unresolved alerts with an administrative reason |
| Fleet manager attempts acknowledgement | Deny the operation and record the denial |
| Concurrent abnormal readings target the same condition | Preserve one unresolved alert |
| Transaction fails before commit | Roll back related changes and suppress notifications |
| Abnormal condition returns before manual resolution | Preserve the same alert identity and reject resolution while abnormal |

Use separate configurations for automatic and manual resolution.
Run the threshold edit, deactivation, denial, race and rollback cases
on independent fixtures. After recovery in manual mode, submit a new
abnormal reading concurrently with resolution. If the reading commits
first, reject resolution and keep A1. If resolution commits first, open
A2 for the new abnormal reading and preserve A1.

Use unit tests for domain decisions and integration tests
for persistence uniqueness, authorization, concurrency,
rollback and committed notifications.

### 5.19 Telemetry ingestion classes

Telemetry ingestion covers M05 and FR-005. The same operation supports
MQTT delivery (M24, FR-024) and independent sources (M25, FR-025).

Apply RULE-01 and RULE-02 to reading identity, time and quality.
Sections 5.2–5.18 govern connectivity, health and alert decisions.

| Class | Proposed package | Responsibility |
|---|---|---|
| `HttpTelemetryAdapter` | `ingestion.web` | Map an authenticated HTTP request to a command. |
| `MqttTelemetryAdapter` | `ingestion.mqtt` | Map a permitted MQTT delivery to the same command. |
| `TelemetryCommand` | `ingestion.application` | Carry the verified source, reading ID, payload and server receipt time. |
| `TelemetryIngestionService` | `ingestion.application` | Check assignment, coordinate the transaction and return an outcome. |
| `ReadingKey` | `ingestion.domain` | Pair the authenticated source ID with its local reading ID. |
| `ReadingPayload` | `ingestion.domain` | Hold equipment ID, sensor ID, measurement time, value, unit and quality. |
| `TelemetryReading` | `ingestion.domain` | Preserve the accepted key, payload and original receipt time. |
| `ReadingPolicy` | `ingestion.domain` | Compare payloads and classify new measurements by validity, age and order. |
| `ReadingRepository` | `ingestion.application` | Look up keys, compare sensor times and insert accepted readings. |
| `IngestionResult` | `ingestion.application` | Report acceptance, duplicate success, conflict or rejection with a reason. |

Each adapter captures the server receipt time once, before queueing.
The service uses the registry's public contract to check assignments
and invokes monitoring through its application contract. The persistence
adapter implements `ReadingRepository` and enforces key uniqueness.

For each new key, obtain the retained comparison value at the sensor
instant and the latest accepted sensor time. Use indexed lookups under
the same lock or version check as the insert. A key lookup alone
cannot distinguish a conflicting timestamp from a new observation.

### 5.20 Telemetry ingestion class diagram

```mermaid
classDiagram
    direction TB

    class HttpTelemetryAdapter
    class MqttTelemetryAdapter

    class TelemetryIngestionService {
        +ingest(TelemetryCommand input) IngestionResult
    }

    class ReadingPolicy {
        +samePayload(ReadingPayload a, ReadingPayload b) boolean
        +classify(ReadingEvidence evidence) ReadingDecision
    }

    class ReadingRepository {
        <<interface>>
        +find(ReadingKey key) Optional~TelemetryReading~
        +valueAt(SensorId id, Instant at) Optional~Measurement~
        +latestTime(SensorId id) Optional~Instant~
        +insert(TelemetryReading reading) void
    }

    HttpTelemetryAdapter ..> TelemetryIngestionService : invokes
    MqttTelemetryAdapter ..> TelemetryIngestionService : invokes
    TelemetryIngestionService ..> ReadingPolicy : evaluates
    TelemetryIngestionService ..> ReadingRepository : uses
```

`ReadingEvidence` supplies the candidate, applicable sensor configuration,
receipt time and relevant stored measurements. `ReadingDecision` tells the
service to reject, report a conflict, retain history only or evaluate
current state. Both are proposed immutable domain values.

### 5.21 Telemetry ingestion sequence diagram

The adapter represents HTTP or MQTT on each delivery. In this example,
HTTP delivers the first reading and MQTT delivers the retry. Both
deliveries pass the source, structure and assignment checks. Ingestion
rechecks access inside each transaction. The adapter receives an
application outcome. Section 5.25 governs MQTT delivery completion.

```mermaid
sequenceDiagram
    participant A as Adapter
    participant I as Ingestion
    participant D as Database
    participant M as Monitoring

    A->>I: HTTP submits A/101
    I->>D: Begin transaction
    I->>I: Recheck assignment
    I->>D: Check retained key
    D-->>I: No retained reading
    I->>I: Validate and check order
    I->>D: Insert fresh reading
    I->>M: Evaluate current evidence
    M->>D: Save state, alert and audit changes
    I->>D: Commit
    D-->>I: Commit confirmed
    I-->>A: Accepted

    A->>I: MQTT resubmits A/101
    I->>D: Begin retry transaction
    I->>I: Recheck assignment
    I->>D: Look up retained key
    D-->>I: Original payload
    I->>I: Verify target and compare
    I->>D: Finish replay check
    alt Same payload
        I-->>A: Duplicate success
    else Changed payload
        I-->>A: Conflict
    end
```

The database represents persistence operations through each
module's own adapter. All writes for the accepted reading share one
transaction. A history-only reading skips the monitoring call.
Section 5.25 covers concurrent inserts and failures.

### 5.22 Measurement validation rules

Apply the checks in order on both transports. Stop when a check
determines the outcome.

| Step | Check | Required behavior |
|---|---|---|
| 1 | Source identity | Derive the source from verified HTTP credentials or a broker-enforced source topic. Reject any contradictory source claim. |
| 2 | Message structure | Require a reading ID and all payload fields. Reject malformed input or an ambiguous timestamp. |
| 3 | Authorization | Verify the source's current access to the submitted target before looking up a retained reading. |
| 4 | Retained key | For a retained key, verify access to the stored target before disclosing a match or conflict. Apply Section 5.23 before checking the age of a replay. |
| 5 | New reading | Require an active source, equipment and sensor. Check that the sensor belongs to the equipment. |
| 6 | Measurement | Require a finite value, a compatible unit and a recognized quality. |
| 7 | Time and order | Apply Section 5.24 before changing current state. |

A valid `BAD` quality code describes unreliable evidence. A fresh,
in-order `BAD` reading can demonstrate communication. It cannot establish
a threshold breach or recovery. Pass its quality to the sensor policy
so that a previous `GOOD` value cannot mask the new evidence.

### 5.23 Reading identity and duplicate detection

The unique key is `(authenticatedSourceId, readingId)`. Both transports
use the same key space. Compare the payload recorded at first acceptance.

| Stored key | Incoming payload | Outcome |
|---|---|---|
| Absent | Any structurally valid payload | Continue new-reading validation. |
| Present | All measurement fields match | Return duplicate success and preserve the original receipt time. |
| Present | Any measurement field differs | Report a conflict and preserve the original reading. |

A duplicate causes no extra reading, connectivity refresh, alert occurrence,
transition or state-change notification. A different source may reuse the
local ID subject to its own authorization and validation.

**Proposed comparison contract**

- Compare equipment and sensor IDs, UTC measurement instant, numeric value, unit and quality.
- Compare exact decimal values numerically. For example, `85` and `85.0` are equal in the same unit. Do not round to the dashboard display precision.
- Compare timestamps at the precision agreed by the API and database. Reject unsupported precision before comparison to prevent silent truncation.
- Compare unit codes using the registry contract. Preserve the original measurement independently of any conversion used for threshold checks.
- Exclude transport, delivery metadata, correlation ID, server receipt time and JSON field order.

Confirm decimal and timestamp precision during API and database design.
Replay detection applies while the original identity and comparison
evidence remain available. After expiry, apply the new-reading rules.

### 5.24 Timestamp and ordering rules

Use UTC instants. Let `age = receivedAt - measuredAt` for a new reading.
Compare full durations without rounding to whole seconds.

| Age at receipt | Decision |
|---|---|
| Less than −30 seconds | Reject the future timestamp. |
| From −30 seconds through 15 seconds, inclusive | Fresh at receipt. Check sensor ordering. |
| More than 15 seconds through 7 days, inclusive | Delayed. Retain valid history only. |
| More than 7 days | Reject the expired reading. |

For each valid new key, apply rules 1 and 2 only if a retained reading
has the same sensor ID and UTC measurement instant. If no such reading
exists, apply rules 3 and 4.

1. If the stored value differs in the sensor's comparison unit, report a conflict.
2. If the value matches under a different key, retain the distinct reading as history only. Preserve current state.
3. If the reading predates the latest accepted measurement for the sensor, retain it as history only, even if fresh at receipt.
4. Only a fresh first reading or a fresh reading newer than the sensor's latest accepted measurement may advance current monitoring state.

**Proposed equal-time quality rule.** For distinct keys with the same
instant and value but different quality, keep both quality codes in
history and preserve the current assessment. For the same key, a quality
change is a payload conflict. Confirm this rule before implementation.

Use the original qualifying server receipt for connectivity. Never move
that time backwards. Recheck freshness for health and alert evaluation
at the evaluation instant. Queueing and retries cannot extend freshness.
Operating-state messages follow their own timestamp and transition rules.

### 5.25 Telemetry transaction and concurrency requirements

Use one MySQL InnoDB transaction for each accepted reading and its
related business changes. The following lock order is proposed for
integration testing with Section 5.17.

1. Serialize changes for the affected equipment and recheck authorization inside the transaction.
2. Check the retained key before applying the age cutoff. For a new key, recheck active references and configuration, then validate the measurement and check sensor ordering under the same protection.
3. Insert the reading with a database uniqueness constraint on the source ID and reading ID. Preserve distinct equal-time, equal-value readings.
4. For eligible evidence, update connectivity and health, then evaluate sensor alerts. When several conditions are affected, process their stable keys in a consistent order.
5. Save required transitions and audit evidence in the same transaction. Commit before returning acceptance or publishing authorized state changes.

Coordinate ingestion, scheduled expiry, threshold updates, deactivation
and alert operations using the same equipment locking or version checks.
Keep module tables private to their owners.

| Failure or race | Required response |
|---|---|
| Concurrent insert of the same reading key | Roll back the losing transaction. In a fresh transaction, recheck access and compare the committed payload. Return duplicate success or conflict as appropriate. |
| Winner cannot be confirmed | Retry within the configured limit or report a retryable failure. Never assume duplicate success. |
| Write fails before commit | Roll back the reading and related business changes. Suppress notifications. |
| Commit outcome is uncertain | Reconcile using the original key and payload before retrying. Preserve the original receipt when a commit is found. |
| Authorization denied | Record denial evidence independently of any rolled-back business transaction. |

Use authenticated, source-scoped MQTT topics on Eclipse Mosquitto
with QoS 1 and separate asynchronous queues for sources A and B.
A broker acknowledgement confirms transport receipt.
Record successful consumption only after durable acceptance or confirmed
duplicate success. Persist terminal rejection details before completing a
rejected delivery, including a terminal conflict. If that write fails,
leave delivery retryable. Verify consumer acknowledgement controls with
the selected client. Bound retries, use backoff and isolate source queues so
an outage of source A cannot block source B.

Return a correlation ID with controlled HTTP outcomes. Keep credentials
and tokens out of diagnostic and audit records. Define HTTP status codes,
MQTT topics and message schemas in the API design.

**Telemetry retention (NFR-002).** The ingestion module runs a daily
purge in bounded transactions. Capture a UTC cutoff once per run and
delete readings with `measuredAt < cutoff`, where the cutoff is the
run time minus seven days. A sample exactly on the boundary survives.
Use a stable indexed order and recheck eligibility before deletion.
Coordinate purge with replay checks. Classify a retained key using its
complete payload or, once removed, apply the new-key rules. Never
classify a replay using a partially removed record.

Keep alert evidence, audit records, configuration history and current
state independent of raw reading deletion. Exclude expired samples
from history results even when they await the daily purge.

### 5.26 Telemetry ingestion verification scenarios

Verify M05 against AC-005 and TC-F-005, M24 against AC-024 and TC-F-024,
and M25 against AC-025 and TC-F-025. These scenarios specify expected
results for implementation tests.

**One reading across two transports**

Run these steps in order. Source A is authorized. The equipment is
connected, the other required sensors are fresh and normal, and no
temperature alert exists. Use fresh `GOOD` readings and the synthetic
temperature thresholds of 75 °C for warning and 90 °C for critical.

| Step | Input | Expected result |
|---|---|---|
| 1 | HTTP delivers A/101 at 85 °C | Store one reading and open warning alert A1. |
| 2 | MQTT delivers the identical A/101 | Return duplicate success. Preserve the receipt time, A1 and its occurrence count. |
| 3 | A/101 returns with 95 °C | Report conflict. Keep the 85 °C reading and the warning. |
| 4 | A/102 arrives later at 95 °C | Store the second reading and escalate A1 to critical. |

**Independent checks**

Reset the fixture for each row. Use a controlled clock, valid new keys
and increasing sensor times unless the scenario specifies otherwise.
Use the smallest supported timestamp increment for boundary tests.

| Scenario | Expected result |
|---|---|
| Source B uses ID 101 for its own assigned equipment | Evaluate independently of A/101. |
| Source A publishes on B's restricted topic | Deny publication. No reading enters ingestion. |
| Source A submits a reading for unassigned equipment | Deny access without revealing whether the key exists. |
| After losing access to E1, source A reuses its E1 key for assigned equipment E2 | Deny without exposing the stored target or its payload. |
| Required field missing, invalid unit, non-finite value or unknown quality | Reject each invalid input without changing monitoring state. |
| Measurement exactly 30 seconds ahead, then just beyond that limit in a separate run | Accept at the boundary and reject beyond it. |
| Measurement exactly 15 seconds old, then just older in a separate run | The first qualifies as fresh. The second is history only. |
| Measurement exactly 7 days old, then just older in a separate run | Retain the first as history and reject the second. |
| An identical retained reading is replayed after its measurement exceeds 7 days | Return duplicate success before applying the cutoff. |
| Run the daily purge with rows on the cutoff and one tick earlier | Remove only the older row. Preserve its alert evidence and audit events. |
| Replay a reading older than seven days after its key and comparison data are purged | Apply new-key validation and reject the expired reading. |
| A/101 arrives at 10:00:00 UTC and only duplicates follow | At 10:00:15 the equipment is connected. Just after that boundary, evaluation reports disconnected. |
| A fresh reading arrives behind a newer reading | Retain history without regressing state or refreshing connectivity. |
| Different keys have equal sensor times and equal values | Retain both readings. Only the first may advance current state. |
| Different keys have equal sensor times and conflicting values | Reject the conflict, even at an older retained instant. |
| Different keys have equal sensor times and values but different quality | Under the proposed rule, retain both qualities without replacing current evidence. |
| A retained key is replayed with changed quality | Report a payload conflict. |
| Fresh in-order BAD evidence reports 95 °C | Communication may qualify. The value alone cannot establish a critical alert. |
| HTTP and MQTT submit identical readings concurrently | Commit one reading and one set of effects. Return duplicate success to the other delivery. |
| Same key arrives concurrently with two different values | Commit one value. Reject the losing payload as a conflict. |
| Equipment deactivation commits before ingestion rechecks a new reading | Reject the reading and preserve administrative closure. |
| Inject a failure after the alert write and before commit | Roll back all related writes and emit no notification. |
| Consumer restarts after commit but before acknowledgement | Redelivery returns duplicate success without repeating the alert. |
| Recording a terminal MQTT conflict fails | Keep delivery retryable until rejection is durable. |
| Source A exhausts its retry budget | Source B continues processing within its own limits. |

Use unit tests for comparison and time boundaries. Use integration tests
with MySQL for transaction races and rollback. Use HTTP and Mosquitto
tests for authorization, cross-transport replay and recovery after restart.

### 5.27 Equipment registry and configuration lifecycle

M02, M03 and M08 cover equipment, sensor definitions and versioned
thresholds. Apply RULE-06 and the monitoring policies in Sections 5.8–5.18.

The classes and operation names in Sections 5.27–5.33 are proposed.
Each module owns its writes. Other modules use its public operations
and stable identifiers. Authorization, input validation and resource
limits apply to every operation.

| Proposed class | Package | Contract |
|---|---|---|
| `EquipmentService` | `registry.application` | Create, retrieve, update and deactivate equipment while preserving its stable ID. |
| `SensorCatalog` | `registry.domain` | Check category, sensor definition, unit and equipment association before accepting a change. |
| `AssignmentQuery` | `registry.api` | Determine whether a verified source may report for the specified equipment and sensor. |
| `ThresholdService` | `registry.application` | Validate a new range, preserve the rule ID and expose the new version as a `ThresholdSnapshot`. |

Reject duplicate stable IDs, incompatible units and changes that would
leave an orphan reference. Preserve referenced equipment, sensors and
rule versions for historical queries. A display-name change leaves
reading and alert identities intact.

**Threshold edit.** Check the current version and require warning below
critical. On success, record the new version and actor. Reevaluate fresh
evidence using the original measurement and receipt times. A configuration
edit cannot refresh connectivity or create another reading. If the edit
changes the severity of an active condition, preserve its alert ID and
record the rule version used for the transition.

**Deactivation.** Coordinate with Section 5.25 under the same equipment
lock or version check. Stop new ingestion and scheduled monitoring for
that equipment, close unresolved alerts with an administrative reason
and retain their history. Commit these changes with the audit event.
On failure, roll back the entire operation. Notify clients after commit.

### 5.28 Simulator and operating-state messages

M04 supplies the measurements used by M05, M24 and M25. Run the Java
simulator independently of the backend. Each source has its own identity,
equipment assignments, credentials, delivery queue and retry budget.

| Proposed class | Responsibility |
|---|---|
| `ScenarioRunner` | Read a seed, cadence, source assignments and an ordered set of scenario steps. |
| `ReadingGenerator` | Generate a local reading ID, UTC measurement time, value, unit and quality once per measurement. |
| `SourcePublisher` | Deliver an immutable measurement through HTTP or the source's permitted MQTT topic. |
| `RetryPolicy` | Bound retries and backoff per source. Expose exhaustion and terminal rejection for diagnosis. |
| `OperatingStateService` | Validate a separate authenticated state message and retain the latest permitted state and its time. |

The simulator owns scenario generation, publishing and retries.
The backend's `OperatingStateService` validates state changes.

Run normal, warning, critical, interrupted and recovery scenarios.
For two independently authenticated sources, interrupt A while B continues.
On reconnect, retry the original reading with its original ID and payload.
Preserve the correlation information needed to follow each delivery.
Keep the allocator's progress across restarts so that a new measurement
never reuses a retained key from that source.

An operating-state message carries the assigned equipment ID, a permitted
state and a UTC event time. Check authorization and the allowed transition.
Reject invalid or regressive updates. Preserve the last reported state
and its timestamp when communication stops. A missed reading, a health
change or an alert cannot establish that a machine stopped or failed.

### 5.29 Sessions, administration and audit

M12, M13 and M19 apply RULE-08 through RULE-10. The backend derives the
actor from the authenticated context and checks the requested action
and target on every operation. Deny unassigned operations.

| Actor | Permitted operations within scope |
|---|---|
| Administrator | Read fleet, history and reports. Manage equipment, sensors, rules, users, configuration, alerts and maintenance. Search audit events. |
| Equipment engineer | Read fleet, history, reports and maintenance records. Acknowledge and resolve eligible alerts. |
| Maintenance engineer | Read fleet, history and reports. Handle eligible alerts and manage maintenance work. |
| Fleet manager | Read fleet, history, reports and maintenance records. |
| Simulator source | Submit permitted telemetry and state messages for assigned equipment only. |

`Simulator source` is a machine identity. The four human roles retain
their existing scopes. Offline training grants no application role.

**Session lifecycle.** `SessionService` authenticates human users with
server-side sessions and a secure HttpOnly cookie. Use generic login
errors, rate limits, password hashing, protected bootstrap and credential
reset. Never share a default password. Enforce CSRF protection on
session-authenticated changes. Keep simulator credentials separate.

Expire a session after 30 minutes of inactivity. Invalidate sessions on
logout, account disablement or role change. Close associated event
streams. The proposed idle timeout starts at login and resets on
authenticated user actions. Background polls, SSE traffic,
automatic reconnects and automatic snapshot refreshes do not extend the
idle deadline. Check the deadline on requests and close idle streams
even when no events arrive. Verify expiry on an unattended dashboard
while changes continue to arrive.

**Administration.** `UserAdministrationService` creates accounts, assigns
roles, disables accounts and coordinates credential resets. Serialize
changes to the active administrator set. Recheck the count inside the
transaction so concurrent demotions cannot remove the last administrator.

**Audit.** `AuditService` appends security, configuration, alert and
maintenance events with actor, action, target, UTC time, outcome and
correlation ID. Record successful changes alongside their business
transaction. Preserve denials independently of rolled-back changes.
Exclude passwords, tokens and session secrets. Retain records for at
least 90 days. Only administrators may search them, using bounded pages
and filters for actor, action, target, time and outcome.

### 5.30 Fleet queries, history and diagnostics

M01, M11 and M15 read authorized, committed data. Apply RULE-07.

| Proposed operation | Input and result |
|---|---|
| `FleetQuery.search` | Filter by health, connectivity and category. Return a bounded list and counts for the same authorized selection. |
| `EquipmentQuery.details` | Return current health, last known health and time, connectivity, reported operating state and time, sensor evidence and active alerts. |
| `HistoryQuery.read` | Select equipment, sensors and a UTC interval. Return stable pages of readings with original units, quality and associated alerts. |
| `DiagnosticTimeline.align` | Align selected series and alert transitions by UTC instant. Mark gaps and retain links to supporting evidence. |

Use the last hour by default. Limit the range to seven days, a page to
100 records and a chart to 1,000 points per series. The proposed query
contract uses a start-inclusive, end-exclusive interval and orders by
measurement time, source ID and reading ID within a sensor. Use the full
ordering key, including sensor ID for mixed series, when continuing a page.

**Proposed chart aggregation.** For a dense series, partition the selected
interval into at most 500 time buckets. Retain the minimum and maximum
eligible values in time order in each bucket. Emit a single point when
both select the same sample. Carry quality and missing intervals separately
so the chart can break the line across gaps. Preserve original readings
for detail queries. Never use chart aggregates to evaluate alerts.

A diagnostic suggestion records the rule, observations, relevant alert
IDs and uncertainty. For example, a temperature warning during a vibration
data gap can justify checking the vibration sensor. The timeline cannot
establish a mechanical cause.

### 5.31 Responsive views and live updates

M14 and M20 connect the Angular client to the query operations in
Section 5.30. The proposed `FleetViewModel` preserves filters and page
position when the user opens equipment details and returns.

Show loading, empty, error and stale states separately. Display units,
quality and last-update time. Keep current health, connectivity and
operating state in separate labelled fields. Provide keyboard controls,
visible focus, status text and an accessible alternative to every chart.
Check the workflow at 360, 768 and 1440 CSS pixels against the applicable
WCAG 2.2 AA criteria.

```mermaid
sequenceDiagram
    participant B as Angular
    participant A as Read API
    participant E as SSE service
    B->>A: Load current selection
    A-->>B: Authorized snapshot
    B->>E: Subscribe with session
    E-->>B: Stream ready
    B->>A: Refresh after connection
    A-->>B: Latest snapshot
    E-->>B: Committed change
    B->>A: Refresh affected view
    A-->>B: Updated snapshot
```

`ChangePublisher` emits a scoped hint only after a successful commit.
`LiveUpdateService` rechecks access, bounds each client buffer and closes
expired sessions. A failed transaction emits no hint.

Poll every five seconds initially and during stream interruption. On
connection or reconnection, fetch the current authorized snapshot to cover
missed changes. Coalesce repeated hints. Track the current filter selection
and request sequence so that replies for old filters or superseded
requests cannot overwrite the latest view. On session expiry, stop
polling and reconnect attempts, discard pending replies, clear protected
data and require authentication.

### 5.32 Maintenance, reliability and reports

M16, M17 and M18 use explicit maintenance records and observation
intervals. Apply the permissions in Section 5.29.

**Maintenance work.** `MaintenanceService` creates and assigns a work
record to an eligible assignee. `MaintenanceRecord` checks the current
status before each transition. Store the actor, UTC time, observations
and any explicit failure or repair intervals with the audit record.

```mermaid
stateDiagram-v2
    [*] --> PLANNED
    PLANNED --> IN_PROGRESS : Start
    PLANNED --> CANCELLED : Cancel
    IN_PROGRESS --> COMPLETED : Complete
    IN_PROGRESS --> CANCELLED : Cancel
    COMPLETED --> [*]
    CANCELLED --> [*]
```

A completed or cancelled record is terminal. When two users act on the
same version, commit only the first valid transition and ask the other
user to reload the record. An alert alone cannot create a confirmed failure.

**Reliability calculations.** `ReliabilityCalculator` accepts a reporting
interval and explicit observations for one equipment instance. Validate
interval ordering and reject overlapping durations within the same
category. For the proposed calculation, clip durations to the reporting
window. Count each observed instant once. Reject a period marked both
up and down or both operating and under repair. A repair within observed
downtime does not add another interval to the availability denominator.
Exclude unknown periods from eligible observation time.
Return the window, counts, durations, units and an unavailable reason
for each metric whose denominator is zero.

| Metric | Calculation | Example for one observation window |
|---|---|---|
| Mean time between failures (MTBF) | Observed operating time / confirmed failures | 90 h / 3 = 30 h |
| Mean time to repair (MTTR) | Total completed repair duration / completed repairs | 6 h / 2 = 3 h |
| Observed availability | Observed uptime / eligible observation time | 90 h / 100 h = 90% |

**Reports.** `ReportService` reapplies the caller's access scope and
filters before exporting CSV. Include UTC timestamps and units. Escape
fields and neutralize formula-leading text. The proposed export checks
for a 10,001st data row before sending the file. If present, ask the user
to narrow the selection. The header is outside the 10,000-row limit.

### 5.33 Statistical scoring and experimental predictions

M21, M22 and M23 use simulated data. Display experimental results
separately from threshold-based health and alerts. A score or prediction
cannot initiate equipment control or automatic maintenance.

**Online scoring.** `AnomalyScorer` maintains a bounded window for each
sensor. Use the previous 60 eligible GOOD measurements and population
standard deviation. Exclude the candidate from its own baseline.

1. Skip duplicates, delayed readings and other history-only evidence.
2. For stale or BAD input, return a non-evaluable result and leave the window unchanged.
3. For a fresh eligible candidate, compute the score only with 60 prior samples and nonzero variance. Otherwise report the reason.
4. Calculate `z = (value - mean) / populationStandardDeviation`. Return the score, sample count and configured absolute threshold when evaluable.
5. Admit the eligible candidate exactly once for subsequent scores, including during warmup. Evict the oldest value if the window exceeds 60 samples.

**Proposed restart rule.** Persist the scoring eligibility decision and
per-sensor admission order with the accepted reading in the ingestion
transaction. Supply committed eligible samples through the ingestion API.
For a candidate, use only earlier committed admissions for its sensor.
On restart, rebuild from the latest 60 unexpired admissions in order.
Apply the same retention cutoff to a running window.
Report insufficient history until there are 60 eligible prior samples.
Never infer original eligibility from the quality code alone.

The proposed comparison flags `abs(z) >= threshold`. Verify the equality
boundary before adopting it. A rolled-back reading contributes no sample.
Replaying a committed reading adds no second sample. On restart, test
that history-only GOOD readings stay out of the baseline.

**Training and inference.** Offline training is an operator task.
It grants no additional application role.

| Proposed component | Contract |
|---|---|
| `ExperimentRunner` | Generate seeded synthetic scenarios and split by scenario into training, validation and held-out test sets before fitting preprocessing. |
| `ModelRegistry` | Store model version, feature schema, preprocessing, seed, dataset hash and evaluation evidence. Reject incompatible artifacts. |
| `RiskEstimator` | Use features available at the prediction instant to estimate the probability of a synthetic failure in the next 30 simulated minutes. |

Fit preprocessing on training data only. Train logistic regression,
select settings on validation data and evaluate on held-out scenarios.
Store held-out precision, recall, F1 and the confusion matrix with
the model version. Evaluate the training-set majority predictor on
the same held-out scenarios and store its results alongside the model.

Return an unavailable reason for missing or stale features, a missing
model or an incompatible version. Display the prediction time, horizon,
model version and experimental label. Document synthetic-data limitations.

### 5.34 Cross-module verification and open decisions

The following checks connect the proposed classes to EH-SRS-001 v1.2.
Use EH-RTM-001 for subrequirement coverage. Each row gives one example
to verify during implementation. Record actual results separately.

| Module | Requirement | Verification | Expected behavior |
|---|---|---|---|
| M01 | FR-001 | AC-001 / TC-F-001 | Combine category and health filters. Counts and rows use the same selection. |
| M02 | FR-002 | AC-002 / TC-F-002 | Deactivate equipment with an active alert. Preserve history and record administrative closure. |
| M03 | FR-003 | AC-003 / TC-F-003 | Reject an incompatible sensor unit or orphan association without partial changes. |
| M04 | FR-004 | AC-004 / TC-F-004 | Retry a seeded measurement. Preserve its local ID, time and payload. |
| M05 | FR-005 | AC-005 / TC-F-005 | For one sensor and distinct keys, accept a later fresh repeat of 85 °C. Reject 95 °C at the exact instant of the stored 85 °C reading. |
| M06 | FR-006 | AC-006 / TC-F-006 | At exactly 15 seconds remain connected. At the next evaluation beyond 15 seconds report disconnected if no new qualifying receipt exists. |
| M07 | FR-007 | AC-007 / TC-F-007 | With a connected machine and missing required vibration, 85 °C gives UNKNOWN health and 90 °C gives CRITICAL under the synthetic defaults. |
| M08 | FR-008 | AC-008 / TC-F-008 | Change a threshold against fresh data. Preserve the rule ID and record the new version without refreshing connectivity. |
| M09 | FR-009 | AC-009 / TC-F-009 | Concurrent abnormal readings for one condition leave one unresolved alert. |
| M10 | FR-010 | AC-010 / TC-F-010 | A renewed abnormal condition before manual resolution keeps the alert ID and prevents resolution. |
| M11 | FR-011 | AC-011 / TC-F-011 | Page through equal timestamps without losing or repeating rows. Preserve gaps, quality and units. |
| M12 | FR-012 | AC-012 / TC-F-012 | Log out or reach idle expiry. Reject further session use and close its event stream. |
| M13 | FR-013 | AC-013 / TC-F-013 | Attempt simultaneous demotions of the last two administrators. Preserve at least one active administrator. |
| M14 | FR-014 | AC-014 / TC-F-014 | Complete the fleet-to-detail workflow by keyboard at all three widths and return with filters intact. |
| M15 | FR-015 | AC-015 / TC-F-015 | Align a warning and a missing series in UTC. Show the evidence gap and uncertainty. |
| M16 | FR-016 | AC-016 / TC-F-016 | Complete a work record. Reject a later cancellation and preserve the completion history. |
| M17 | FR-017 | AC-017 / TC-F-017 | With no confirmed failures, show MTBF as unavailable. Compute availability independently when observation time is positive. |
| M18 | FR-018 | AC-018 / TC-F-018 | Allow 10,000 authorized data rows. Under the proposed policy, reject 10,001 before sending CSV. |
| M19 | FR-019 | AC-019 / TC-F-019 | Find a denied configuration change by actor and outcome. Deny audit search to a fleet manager. |
| M20 | FR-020 | AC-020 / TC-F-020 | Roll back a state change. Send no hint. Recover a missed committed change by fetching on reconnect. |
| M21 | FR-021 | AC-021 / TC-F-021 | Use 30 values of 9 and 30 of 11. The mean is 10, population standard deviation is 1 and the next value of 13 scores 3. |
| M22 | FR-022 | AC-022 / TC-F-022 | Suppress a prediction when a required feature is stale. Create no work record. |
| M23 | FR-023 | AC-023 / TC-F-023 | Keep each scenario in one split. Reject an artifact with an incompatible feature schema. |
| M24 | FR-024 | AC-024 / TC-F-024 | Replay an HTTP reading via MQTT. Preserve one stored reading and its original receipt time. |
| M25 | FR-025 | AC-025 / TC-F-025 | Interrupt source A. Continue B, then reconnect A without regressing current state. |

**Decisions to record before the affected implementation**

| Area | Decision and evidence |
|---|---|
| Storage and API contracts | Set decimal and timestamp precision, unit comparison and equal-time quality handling. Review the proposed replay access rule. Check round trips and equal-time conflicts. |
| Monitoring | Confirm escalation acknowledgement, recovery mode, occurrence accounting, freshness expiry and lock order. Test concurrent changes with a controlled clock. |
| Sessions and reporting | Confirm the idle activity definition, permitted operating-state transitions and treatment of intervals crossing report boundaries. |
| Delivery and live updates | Choose the MQTT client, queue sizes, retry bounds, SSE heartbeat and buffer limits. Test redelivery, slow clients and independent outages. |
| Experiments | Record the generator, feature schema, scenario split, score threshold, restart rule and advanced workload targets before implementation and evaluation. |
| Build and deployment | Pin compatible dependencies, verify migrations and measure resource use before selecting hosting and recording rollback steps. |

Keep the design checks above separate from release evidence. Record the
revision, environment, input, expected and observed outcomes, defect
and retest for each applicable requirement. The public release covers
M01–M25 and the applicable non-functional requirements.

Check all 78 functional subrequirements, including the 25 checks
ending in `.90` for access, validation and resource limits. Use EH-HLD-001
Section 23 and EH-SRS-001 Section 4 for NFR-001 through NFR-012.
The examples here do not establish release readiness.

# EquipHealth — API Design

| Field | Value |
|---|---|
| Document | EH-API-001 · version 0.1 |
| Status | Draft for review · 29 December 2026 |
| Repository path | `docs/api/api-design.md` |
| Reference revision | `15d8eef` |
| High-level design | [EH-HLD-001 v0.2](../architecture/high-level-design.md) |
| Low-level design | [EH-LLD-001 v0.2](../architecture/low-level-design.md) |
| Database design | [EH-DBD-001 v0.3](../database/database-design.md) |
| Requirements | EH-SRS-001 v1.2 |
| Scope | M01–M25 |
| API version | v1 |

## 1. Purpose and scope

This document defines the proposed external communication
contracts for EquipHealth.

It specifies how the Angular frontend, Spring Boot backend,
independent Java simulator and Eclipse Mosquitto broker
exchange information.

The API supports simulated semiconductor equipment monitoring,
diagnostics, maintenance, reporting and experimental analytics.

The application does not control physical equipment.

The proposed contracts remain subject to implementation,
security review and acceptance testing.

## 2. API architecture

EquipHealth uses resource-oriented HTTP JSON APIs, authenticated
MQTT telemetry ingestion and Server-Sent Events (SSE).

The Spring Boot backend owns application behavior and
database access.

| Consumer | Communication | Purpose |
|---|---|---|
| Angular frontend | HTTPS and JSON | Authorized application operations |
| Angular frontend | HTTPS and SSE | Committed state-change notifications |
| Java simulator | Authenticated HTTPS | Telemetry and operating-state submission |
| Java simulator | Authenticated MQTT | Asynchronous telemetry delivery |
| Spring Boot backend | Private database connection | Persistent application data |

HTTP and MQTT telemetry adapters invoke the same ingestion
application service.

The frontend and simulator must never access MySQL directly.

## 3. API conventions

### 3.1 Base path and versioning

The proposed HTTP API base path is:

`/api/v1`

Use resource-oriented paths, lowercase names and hyphens
between words.

Examples:

- `/api/v1/equipment`
- `/api/v1/readings`
- `/api/v1/alerts`
- `/api/v1/maintenance-records`
- `/api/v1/audit-events`

Use a new major API version for incompatible contract changes.

Maintain compatibility for existing clients when introducing
optional, backward-compatible response fields.

### 3.2 HTTP methods

| Method | Purpose |
|---|---|
| GET | Retrieve authorized resources |
| POST | Create resources or submit domain actions |
| PUT | Create or replace an identified resource where supported |
| PATCH | Update permitted fields of an existing resource |
| DELETE | Remove an eligible resource or terminate a session |

Use explicit deactivation operations to preserve referenced
equipment and historical evidence.

### 3.3 Data representation

| Data category | API representation |
|---|---|
| Standard request body | JSON |
| Standard response body | JSON |
| Character encoding | UTF-8 |
| Measurement value | Exact decimal string |
| Measurement unit | Registered unit code |
| Timestamp | ISO 8601 date-time with explicit UTC or offset |
| Response timestamp | UTC with six fractional digits and Z |
| Identifier | Case-sensitive string |
| Boolean | JSON true or false |
| Version and revision | Positive integer |
| CSV export | text/csv |
| Server-Sent Events | text/event-stream |

Use camelCase JSON property names.

Reject malformed JSON, ambiguous duplicate properties,
unsupported content types and unknown write-command fields.

Do not expose persistence entities directly through the API.
Use explicit request and response DTOs.

### 3.4 Request identification

Assign a correlation ID to every request and delivery attempt.

Return the identifier in the HTTP response header
`X-Correlation-ID` and include it in diagnostic records.

Keep correlation IDs separate from reading identities.

Never include passwords, credentials, session identifiers
or access tokens in diagnostic messages.

## 4. Authentication and authorization

### 4.1 Human authentication

Use Spring Security with server-side sessions.

The browser and API should operate under the same HTTPS
origin in the deployed environment.

- Use Secure and HttpOnly session cookies.
- Configure an appropriate SameSite policy.
- Protect browser state-changing requests against CSRF.
- Rotate the session identifier after authentication.
- Apply password hashing and login rate limits.
- Return generic authentication failure messages.
- Protect administrator bootstrap and credential resets.
- Never distribute a shared default administrator password.

Expire human sessions after 30 minutes of inactivity.

Authenticated user actions may refresh the activity deadline.
Automatic polling, SSE traffic, background refreshes and
automatic reconnection must not extend it.

Invalidate sessions when a user logs out, an account is
disabled or assigned roles change.

Close associated event streams and clear protected client data.

### 4.2 Machine authentication

The simulator uses separate machine credentials.

The proposed HTTP authentication mechanism uses independent,
revocable source credentials transmitted through the
Authorization header over HTTPS.

The MQTT adapter derives source identity from authenticated,
broker-enforced source topic permissions.

Never trust a payload field as proof of source identity.

A simulator source may submit data only for currently
assigned equipment and permitted sensors.

### 4.3 Role-based access control

| Capability | Administrator | Equipment Engineer | Maintenance Engineer | Fleet Manager |
|---|---|---|---|---|
| View fleet and equipment | Yes | Yes | Yes | Yes |
| View telemetry history | Yes | Yes | Yes | Yes |
| View diagnostics | Yes | Yes | Yes | Yes |
| Manage equipment and sensors | Yes | No | No | No |
| Configure thresholds | Yes | No | No | No |
| View alerts | Yes | Yes | Yes | Yes |
| Acknowledge eligible alerts | Yes | Yes | Yes | No |
| Resolve eligible alerts | Yes | Yes | Yes | No |
| View maintenance records | Yes | Yes | Yes | Yes |
| Manage maintenance records | Yes | No | Yes | No |
| View reliability analytics | Yes | Yes | Yes | Yes |
| Export authorized reports | Yes | Yes | Yes | Yes |
| View experimental results | Yes | Yes | Yes | Yes |
| Manage users and roles | Yes | No | No | No |
| Manage system configuration | Yes | No | No | No |
| Search audit events | Yes | No | No | No |

Every permission remains subject to authorized resource scope.

Enforce authorization in backend application services.
Deny unassigned operations by default.

Simulator identities have no human application privileges.
Offline model training grants no application role.

## 5. HTTP endpoint catalogue

All endpoint paths in this section are relative to `/api/v1`.

### 5.1 Authentication and sessions — M12

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /session/csrf | Obtain a CSRF token |
| POST | /session | Authenticate a human user |
| GET | /session | Retrieve the current session summary |
| POST | /session/activity | Record an authenticated user action |
| DELETE | /session | Log out and invalidate the session |

Obtain a fresh CSRF token after authentication and logout
before performing additional protected changes.

Validate activity updates on the server. Automatic background
requests must never invoke the activity operation.

### 5.2 Administration and audit — M13, M19

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /users | Search permitted user accounts |
| POST | /users | Create a user account |
| GET | /users/{userId} | Retrieve account details |
| PATCH | /users/{userId} | Change allowed account fields or roles |
| POST | /users/{userId}/disable | Disable an account |
| POST | /users/{userId}/credential-resets | Initiate a protected credential reset |
| GET | /roles | Retrieve available application roles |
| GET | /configuration | Retrieve permitted configuration |
| PATCH | /configuration/{configurationId} | Update configuration |
| GET | /audit-events | Search authorized audit history |

Restrict these operations to administrators.

Protect the last active administrator against concurrent
disablement or role changes.

Audit successful administrative changes in the same business
transaction. Preserve denied-operation evidence independently.

### 5.3 Equipment registry — M02, M03

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /equipment | Search and filter equipment |
| POST | /equipment | Register equipment |
| GET | /equipment/{equipmentId} | Retrieve equipment details |
| PATCH | /equipment/{equipmentId} | Update permitted equipment fields |
| POST | /equipment/{equipmentId}/deactivate | Deactivate equipment |
| GET | /equipment-types | Retrieve equipment categories |
| POST | /equipment-types | Create an equipment category |
| PATCH | /equipment-types/{typeId} | Update a category |
| GET | /equipment/{equipmentId}/sensors | Retrieve sensor definitions |
| POST | /equipment/{equipmentId}/sensors | Register a sensor |
| GET | /sensors/{sensorId} | Retrieve sensor details |
| PATCH | /sensors/{sensorId} | Update a sensor definition |
| POST | /sensors/{sensorId}/deactivate | Deactivate a sensor |
| GET | /sources | Retrieve registered simulator sources |
| POST | /sources | Register a simulator source |
| PATCH | /sources/{sourceId} | Update source status |
| GET | /sources/{sourceId}/assignments | Retrieve source assignments |
| PUT | /sources/{sourceId}/assignments/{equipmentId} | Grant an assignment |
| DELETE | /sources/{sourceId}/assignments/{equipmentId} | Revoke an assignment |

All registry mutations and source administration require
administrator permission.

Preserve stable identifiers and historical references.
Reject incompatible changes and orphan associations.

Equipment deactivation stops new ingestion and monitoring.
Close unresolved alerts administratively with a recorded reason.

### 5.4 Simulator and telemetry ingestion — M04, M05, M24, M25

| Method | Endpoint | Purpose |
|---|---|---|
| POST | /readings | Submit an authenticated measurement |
| POST | /operating-states | Submit a reported equipment operating state |

Only authorized machine identities may invoke these operations.

The independent Java simulator generates synthetic scenarios,
stable reading IDs, timestamps and bounded retries.

MQTT provides an additional ingestion transport as specified
in Section 8.

### 5.5 Dashboard, connectivity and health — M01, M06, M07, M14

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /fleet/summary | Retrieve filtered fleet counts |
| GET | /equipment | Retrieve the filtered equipment list |
| GET | /equipment/{equipmentId} | Retrieve the equipment snapshot |
| GET | /equipment/{equipmentId}/health | Retrieve health and sensor assessments |
| GET | /equipment/{equipmentId}/connectivity | Retrieve communication status |

Return equipment operating state, connectivity and health
as separate fields.

Use the same authorized filter criteria for dashboard counts
and equipment rows.

The API supports responsive clients through bounded responses,
stable pagination and explicit status information.

### 5.6 Threshold management — M08

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /sensors/{sensorId}/thresholds | Retrieve current threshold configuration |
| POST | /sensors/{sensorId}/thresholds | Create a threshold rule |
| GET | /threshold-rules/{ruleId}/versions | Retrieve threshold version history |
| POST | /threshold-rules/{ruleId}/versions | Create a new threshold version |

Require a registered comparison unit and a warning threshold
strictly below the critical threshold.

Reevaluate applicable fresh evidence when thresholds change.
Preserve original measurement and receipt times.

### 5.7 Alert management — M09, M10

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /alerts | Retrieve filtered alerts |
| GET | /alerts/{alertId} | Retrieve alert details |
| GET | /alerts/{alertId}/transitions | Retrieve lifecycle history |
| POST | /alerts/{alertId}/acknowledgements | Acknowledge an eligible alert |
| POST | /alerts/{alertId}/resolutions | Resolve an eligible alert |

The monitoring service creates alerts internally.

Preserve one unresolved alert per equipment, sensor and
stable threshold-rule combination.

An acknowledgement records human attention.
It cannot establish measurement recovery.

Manual resolution requires valid current recovery evidence.

### 5.8 History and advanced diagnostics — M11, M15

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /equipment/{equipmentId}/history | Retrieve original telemetry |
| GET | /equipment/{equipmentId}/chart-series | Retrieve bounded chart data |
| GET | /equipment/{equipmentId}/diagnostics | Retrieve aligned diagnostic evidence |
| GET | /equipment/{equipmentId}/timeline | Retrieve associated alert and measurement events |

Return measurement units, quality, missing intervals and
UTC timestamps.

Diagnostic suggestions must identify their supporting evidence
and uncertainty. They cannot establish mechanical causation.

### 5.9 Maintenance management — M16

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /maintenance-records | Search maintenance work |
| POST | /maintenance-records | Create maintenance work |
| GET | /maintenance-records/{workId} | Retrieve work details |
| PATCH | /maintenance-records/{workId} | Update assignment and permitted fields |
| POST | /maintenance-records/{workId}/transitions | Submit a lifecycle transition |
| GET | /maintenance-records/{workId}/transitions | Retrieve work history |
| POST | /equipment/{equipmentId}/observations | Record an observation interval |
| POST | /equipment/{equipmentId}/failures | Record a confirmed failure |
| POST | /maintenance-records/{workId}/repairs | Record a repair interval |

Permitted maintenance transitions:

- PLANNED to IN_PROGRESS.
- PLANNED to CANCELLED.
- IN_PROGRESS to COMPLETED.
- IN_PROGRESS to CANCELLED.

COMPLETED and CANCELLED are terminal states.

Require explicit failure and repair evidence.
An equipment alert alone cannot establish a confirmed failure.

### 5.10 Reliability analytics and reports — M17, M18

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /equipment/{equipmentId}/reliability | Retrieve reliability calculations |
| GET | /reports/telemetry.csv | Export authorized telemetry |

Return MTBF, MTTR and observed availability with their
observation interval, counts, units and eligible durations.

Return an unavailable reason when a denominator is zero.

Apply authorization, filtering and export limits before
transmitting CSV content.

### 5.11 Live updates — M20

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /events | Subscribe to authorized SSE notifications |

Use the authenticated browser session.

Publish scoped notifications only after successful database
commit. Fetch authoritative data through the read APIs.

### 5.12 Experimental analytics — M21, M22, M23

| Method | Endpoint | Purpose |
|---|---|---|
| GET | /sensors/{sensorId}/anomaly | Retrieve statistical anomaly results |
| GET | /equipment/{equipmentId}/prediction | Retrieve experimental failure probability |
| GET | /models/{modelId}/versions/{version} | Retrieve permitted model metadata |

Perform training as a controlled offline operation.

Never expose private model artifacts, training credentials
or unrestricted model execution through the public API.

Predictions and anomaly scores cannot initiate automatic
maintenance or physical equipment operations.

## 6. Telemetry request and response contracts

### 6.1 Measurement submission

**Endpoint:** `POST /api/v1/readings`

**Content type:** `application/json`

**Authentication:** Authorized simulator source.

Example request using a controlled test clock:

```json
{
  "readingId": "101",
  "equipmentId": "E1",
  "sensorId": "T1",
  "measuredAt": "2026-12-29T10:00:00.000000Z",
  "value": "85.000000",
  "unit": "°C",
  "quality": "GOOD"
}
```

| Field | Type | Required | Validation |
|---|---|---|---|
| readingId | String | Yes | Stable, source-generated identifier |
| equipmentId | String | Yes | Existing authorized equipment |
| sensorId | String | Yes | Sensor assigned to the equipment |
| measuredAt | String | Yes | Explicit UTC or offset timestamp |
| value | String | Yes | Exact decimal representation |
| unit | String | Yes | Registered sensor comparison unit |
| quality | String | Yes | GOOD or BAD |

Derive the source ID from the authenticated transport.

The proposed identifier format permits ASCII letters,
digits, hyphens and underscores.

Use a maximum of 64 characters for source, equipment and
sensor identifiers and 96 characters for reading IDs.

Require at least one character. Preserve case and leading zeros.

### 6.2 Measurement precision

Apply the database design decisions in Sections 9.1–9.3
of EH-DBD-001.

- Use Java BigDecimal for exact measurement values.
- Accept decimal strings without exponent notation.
- Reject whitespace, grouping separators and non-finite values.
- Bound the decimal input string to 64 characters.
- Require exact representation at six fractional digits.
- Reject values that require rounding.
- Require at most 12 digits after exact scaling.
- Enforce the registered sensor range.
- Preserve the original measurement unit.

Use DECIMAL(12,6) for persistent measurements.

| Input | Expected outcome |
|---|---|
| "85" | Accept when within the sensor range |
| "85.0" | Numerically equal to 85 |
| "85.0000000" | Accept through exact scaling |
| "85.0000001" | Reject unsupported precision |
| "1000000" | Reject storage range overflow |

Temperature uses °C and vibration uses mm/s.

Automatic unit conversion remains deferred.

### 6.3 Timestamp validation

Normalize incoming timestamps to UTC.

Require an instant exactly representable at microsecond
precision and within the supported database range.

Preserve separate measurement, receipt and decision times.

For a new reading, calculate age as the original server
receipt time minus the measurement time.

| Measurement age | Decision |
|---|---|
| Less than −30 seconds | Reject future measurement |
| −30 seconds through 15 seconds inclusive | Fresh at receipt |
| More than 15 seconds through 7 days inclusive | History only |
| More than 7 days | Reject expired measurement |

Apply retained-key replay checks before rejecting a
measurement for age.

Freshness alone cannot override sensor ordering rules.

For continuing health evaluation, use the proposed expiry
instant of 15 seconds after the earlier of measurement time
and original receipt time.

Evaluate full timestamp precision.

### 6.4 Successful acceptance

**HTTP status:** `201 Created`

```json
{
  "outcome": "ACCEPTED_CURRENT",
  "readingId": "101",
  "firstReceivedAt": "2026-12-29T10:00:01.000000Z",
  "correlationId": "attempt-01"
}
```

Use ACCEPTED_HISTORY for a valid history-only reading.

Return acceptance only after successful database commit.

### 6.5 Duplicate acceptance

**HTTP status:** `200 OK`

```json
{
  "outcome": "DUPLICATE",
  "readingId": "101",
  "firstReceivedAt": "2026-12-29T10:00:01.000000Z",
  "correlationId": "attempt-02"
}
```

Preserve the original receipt time.

Do not create another reading, alert occurrence, monitoring
update or scoring admission.

### 6.6 Conflicting submission

**HTTP status:** `409 Conflict`

```json
{
  "code": "READING_CONFLICT",
  "message": "The reading conflicts with an accepted measurement.",
  "correlationId": "attempt-03"
}
```

Preserve the original accepted measurement.

### 6.7 Operating-state submission

**Endpoint:** `POST /api/v1/operating-states`

Proposed request:

```json
{
  "equipmentId": "E1",
  "state": "RUNNING",
  "occurredAt": "2026-12-29T10:00:05.000000Z"
}
```

Validate the authenticated source, equipment assignment,
permitted operating state, event time and state transition.

Reject regressive events.

Preserve the last reported operating state and its timestamp
during communication interruptions.

Confirm the full operating-state vocabulary and transition
matrix before implementation.

## 7. Idempotency and concurrency

### 7.1 Reading identity

The unique reading identity consists of:

`(authenticatedSourceId, readingId)`

Use the same identity across HTTP and MQTT.

Compare the following measurement fields.

- Equipment ID.
- Sensor ID.
- UTC measurement instant.
- Exact numeric value.
- Measurement unit.
- Quality.

Exclude transport, correlation ID, JSON property order,
delivery attempts and server receipt time from payload equality.

### 7.2 Duplicate and conflict rules

| Condition | Outcome |
|---|---|
| Same retained identity and equivalent payload | Duplicate success |
| Same retained identity and changed measurement field | Conflict |
| Different key, same sensor instant and equal value | History only |
| Different key, same sensor instant and different value | Conflict |
| Different key, earlier measurement instant | History only when otherwise valid |
| Different key, later eligible fresh measurement | Advance monitoring |

Check retained sensor-time conflicts before accepting
an out-of-order measurement as history.

Preserve both quality classifications for distinct equal-time,
equal-value readings. Preserve the existing assessment.

Verify current authorization for both submitted and stored
targets before disclosing retained-key outcomes.

### 7.3 Concurrent updates

Use an expected revision for mutable resources subject to
concurrent human updates.

Example acknowledgement request:

```json
{
  "expectedRevision": 3,
  "reason": "Temperature warning investigated."
}
```

The backend derives actor identity and decision time.

Recheck authorization, revision and lifecycle eligibility
inside the transaction.

Return HTTP 409 when a concurrent change invalidates
the submitted revision.

Require the client to refresh the resource before retrying.

### 7.4 Retry behavior

Retry only eligible transient failures.

Preserve the original reading ID, timestamp, value and payload.

Use bounded retries and backoff.

Reconcile uncertain commit outcomes before reporting success.

Never automatically repeat a human mutation with an
uncertain result without checking the committed state.

## 8. MQTT communication contract

### 8.1 Broker integration

Use Eclipse Mosquitto with authenticated source identities,
source-scoped topic permissions and QoS 1.

Use protected broker communication for deployment.

The proposed application topic is:

`equiphealth/v1/sources/{sourceId}/readings`

Examples:

- `equiphealth/v1/sources/A/readings`
- `equiphealth/v1/sources/B/readings`

These application topics are separate from the preliminary
laboratory topic `equiphealth/test/temperature`.

### 8.2 Topic authorization

| Identity | Permission |
|---|---|
| Source A | Publish only to its assigned reading topic |
| Source B | Publish only to its assigned reading topic |
| Backend ingestion consumer | Subscribe to authorized source topics |
| Unauthenticated client | Denied |

Use unique client identities and independent credentials.

Prevent unauthorized cross-source publication.

Do not use retained telemetry messages.

### 8.3 Payload and delivery

Use the measurement JSON contract in Section 6.1.

Generate the reading identity and measurement timestamp
once at the source.

Preserve the original payload across retries and reconnects.

The MQTT adapter maps each authorized topic to its verified
source identity and invokes the shared ingestion service.

A broker PUBACK confirms the transport exchange.
Application processing requires a durable database outcome.

Complete consumption only after:

- Successful durable acceptance.
- Confirmed duplicate success.
- Durable recording of a terminal rejection.

Keep delivery retryable when the required durable write fails.

Use independent bounded processing queues for source A and B.
A failure affecting one source must not block the other.

Confirm MQTT client acknowledgement controls, reconnect
behavior, queue capacities and retry budgets before implementation.

HTTP status codes apply to HTTP operations. MQTT processing
records equivalent application outcomes internally.

## 9. Fleet and monitoring response contracts

### 9.1 Equipment snapshot

**Endpoint:** `GET /api/v1/equipment/E1`

Illustrative response with all required evidence fresh:

```json
{
  "equipmentId": "E1",
  "displayName": "Simulated Equipment 01",
  "connectivity": "CONNECTED",
  "health": "WARNING",
  "lastKnownHealth": "WARNING",
  "lastKnownHealthAt": "2026-12-29T10:00:01.000000Z",
  "operatingState": "RUNNING",
  "operatingStateAt": "2026-12-29T09:59:50.000000Z",
  "lastQualifyingReceipt": "2026-12-29T10:00:01.000000Z",
  "evaluatedAt": "2026-12-29T10:00:01.000000Z",
  "activeAlertCount": 1,
  "sensors": [
    {
      "sensorId": "T1",
      "value": "85.000000",
      "unit": "°C",
      "quality": "GOOD",
      "assessment": "WARNING",
      "measuredAt": "2026-12-29T10:00:00.000000Z"
    },
    {
      "sensorId": "V1",
      "value": "2.000000",
      "unit": "mm/s",
      "quality": "GOOD",
      "assessment": "NORMAL",
      "measuredAt": "2026-12-29T10:00:00.000000Z"
    }
  ]
}
```

Expose applicable threshold versions and alert references
through the corresponding authorized resources.

### 9.2 Connectivity values

| Value | Meaning |
|---|---|
| UNKNOWN | No qualifying communication yet |
| CONNECTED | Last qualifying receipt is at most 15 seconds old |
| DISCONNECTED | Last qualifying receipt exceeds 15 seconds |

Evaluate connectivity and due sensor expiries at least
every five seconds.

### 9.3 Equipment health values

| Value | Meaning |
|---|---|
| HEALTHY | Required sensor evidence is fresh, GOOD and normal |
| WARNING | Warning evidence exists with adequate required evidence |
| CRITICAL | Qualifying critical evidence exists |
| UNKNOWN | Current health cannot be established |

Apply the precedence rules in EH-LLD-001 Section 5.11.

Disconnected equipment has UNKNOWN current health.
Preserve the last known health and its timestamp separately.

Missing or BAD evidence alone must never resolve an alert.

### 9.4 Threshold configuration

Example threshold version request:

```json
{
  "expectedVersion": 1,
  "warning": "75.000000",
  "critical": "90.000000",
  "unit": "°C"
}
```

Create a new immutable version when the configuration changes.

Reevaluate eligible evidence without refreshing communication
or counting the same measurement again.

### 9.5 Alert response

Illustrative alert resource:

```json
{
  "alertId": "A1",
  "equipmentId": "E1",
  "sensorId": "T1",
  "ruleId": "R1",
  "ruleVersion": 1,
  "status": "OPEN",
  "severity": "WARNING",
  "occurrenceCount": 1,
  "revision": 1,
  "openedAt": "2026-12-29T10:00:01.000000Z",
  "lastOccurrenceAt": "2026-12-29T10:00:00.000000Z"
}
```

Supported lifecycle states are OPEN, ACKNOWLEDGED and RESOLVED.

Supported severities are WARNING and CRITICAL.

Under the proposed escalation policy, an acknowledged warning
that escalates to critical returns to OPEN and requires renewed
acknowledgement.

Preserve alert identity and transition history throughout
the unresolved lifecycle.

## 10. Filtering, sorting and pagination

### 10.1 Filtering

Example fleet query:

`GET /api/v1/equipment?health=WARNING&connectivity=CONNECTED`

Example history query:

`GET /api/v1/equipment/E1/history?sensorId=T1&from=2026-12-29T09:00:00Z&to=2026-12-29T10:00:00Z&limit=100`

Support applicable filters for:

- Equipment category.
- Equipment health.
- Connectivity.
- Sensor identity.
- Alert status and severity.
- Maintenance status.
- UTC time interval.
- Audit actor, action, target and outcome.

Validate filter fields and permitted sort options.

### 10.2 Pagination

Use stable cursor-based pagination for large and
continuously updated result sets.

Example response:

```json
{
  "items": [
    {
      "equipmentId": "E1",
      "health": "WARNING",
      "connectivity": "CONNECTED"
    }
  ],
  "nextCursor": null
}
```

Preserve all required ordering fields in the cursor.

For one sensor, order telemetry by measurement time,
source ID and reading ID.

For mixed sensor history, include sensor ID in the ordering.

Reapply authorization, original filters and time bounds
on every page.

Reject invalid or incompatible cursors.

### 10.3 Resource limits

| Resource | Limit |
|---|---|
| Default history interval | 1 hour |
| Maximum history interval | 7 days |
| Maximum records per page | 100 |
| Maximum chart points per series | 1,000 |
| Maximum CSV data rows | 10,000 |
| Initial and fallback polling interval | 5 seconds |
| Human session inactivity timeout | 30 minutes |

Use start-inclusive and end-exclusive UTC intervals.

Preserve original measurements independently of chart aggregation.

Reject oversized exports before transmitting file content.
Escape CSV fields and neutralize spreadsheet formula-leading text.

## 11. Standard response and error handling

### 11.1 HTTP status codes

| Status | Application use |
|---|---|
| 200 OK | Successful retrieval, update or confirmed duplicate |
| 201 Created | Successful creation or new accepted reading |
| 204 No Content | Successful operation without a response body |
| 400 Bad Request | Malformed request or missing required structure |
| 401 Unauthorized | Missing or invalid authentication |
| 403 Forbidden | Authenticated operation denied or CSRF failure |
| 404 Not Found | Requested resource unavailable within authorized scope |
| 405 Method Not Allowed | Unsupported HTTP method for a resource |
| 409 Conflict | Reading conflict, revision conflict or invalid transition |
| 413 Content Too Large | Request exceeds the configured body limit |
| 415 Unsupported Media Type | Unsupported request representation |
| 422 Unprocessable Content | Semantically invalid measurement or input |
| 429 Too Many Requests | Rate limit exceeded |
| 500 Internal Server Error | Unexpected application failure |
| 503 Service Unavailable | Temporary dependency or capacity failure |

### 11.2 Standard error contract

Example validation failure:

```json
{
  "code": "INVALID_MEASUREMENT",
  "message": "The supplied measurement is invalid.",
  "correlationId": "attempt-04",
  "errors": [
    {
      "field": "value",
      "code": "UNSUPPORTED_PRECISION"
    }
  ]
}
```

Use stable application error codes.

| Error code | Meaning |
|---|---|
| INVALID_REQUEST | Request structure is invalid |
| UNAUTHENTICATED | Authentication is required |
| FORBIDDEN | Requested operation is prohibited |
| RESOURCE_NOT_FOUND | Resource is unavailable |
| INVALID_MEASUREMENT | Measurement validation failed |
| UNSUPPORTED_PRECISION | Exact storage precision is unsupported |
| INVALID_UNIT | Measurement unit is unsupported |
| INVALID_TIMESTAMP | Timestamp validation failed |
| READING_CONFLICT | Submission contradicts retained evidence |
| REVISION_CONFLICT | Resource was changed by another operation |
| INVALID_TRANSITION | Requested lifecycle transition is invalid |
| EXPORT_LIMIT_EXCEEDED | Export selection exceeds the permitted size |
| RATE_LIMITED | Resource usage limit exceeded |
| RETRY_LATER | Temporary processing failure |
| INTERNAL_ERROR | Unexpected server error |

Never return database errors, internal exception traces,
credentials or private implementation details.

Omit sensitive field details from authorization failures.

## 12. Server-Sent Events

**Endpoint:** `GET /api/v1/events`

**Content type:** `text/event-stream`

Example event:

```text
event: equipment-changed
data: {"equipmentId":"E1","revision":12}

```

Proposed notification types:

- equipment-changed
- connectivity-changed
- health-changed
- alert-changed
- maintenance-changed
- configuration-changed

Publish authorized change hints after successful commit.

The browser retrieves current information through the
appropriate authorized read endpoint.

Bound each client buffer and coalesce repeated notifications.

Refresh the current snapshot after connection or reconnection.

Use five-second polling while the stream is unavailable.

Close streams on session expiration, logout, account disablement
or role changes.

Discard superseded responses and clear protected browser data
when the session expires.

Confirm heartbeat intervals, buffer sizes and slow-client
handling through implementation tests.

## 13. Reliability and experimental analytics

### 13.1 Reliability metrics

Return the applicable UTC reporting window, eligible observation
time, operating time, failure count, completed repair count,
repair duration and calculation units.

Calculate the following metrics.

- MTBF = observed operating time / confirmed failures.
- MTTR = completed repair duration / completed repairs.
- Observed availability = observed uptime / eligible observation time.

Exclude unknown periods and prevent double counting.

Return null with an explicit unavailable reason when a
denominator is zero.

### 13.2 Statistical anomaly detection

Use the previous 60 eligible GOOD measurements for the
same sensor.

Exclude the candidate measurement from its own baseline.

Return the applicable score, threshold, baseline size,
evaluation instant and evaluability status.

Report insufficient history, zero variance and stale or
BAD evidence explicitly.

### 13.3 Predictive maintenance

Return the experimental failure probability for the next
30 simulated minutes using a compatible registered model.

Include the model ID, model version, prediction time,
prediction horizon and experimental label.

Return an unavailable reason for missing features,
stale features or an incompatible or missing model.

Do not allow predictions to directly modify equipment health,
alert lifecycle or maintenance status.

### 13.4 Model metadata

Preserve the following evaluation information.

- Model identifier and version.
- Feature schema and preprocessing version.
- Synthetic scenario generation seed.
- Dataset hash and scenario split.
- Held-out precision, recall and F1.
- Confusion matrix.
- Majority baseline evaluation.

Expose only permitted metadata to authorized application users.

## 14. API security and operational requirements

- Require HTTPS in the deployed environment.
- Protect simulator credentials independently.
- Enforce authorization on every operation and target.
- Validate request bodies, identifiers and query parameters.
- Reject unsupported content types.
- Apply bounded request sizes and rate limits.
- Protect browser mutations against CSRF.
- Prevent sensitive response caching.
- Keep credentials and secrets out of URLs.
- Use parameterized persistence operations.
- Restrict cross-origin access.
- Protect administrative operations.
- Record required audit events.
- Exclude secrets from logs and error responses.
- Expose protected operational metrics and health information.
- Record correlation IDs and processing duration.
- Measure HTTP response latency and MQTT publish-to-commit
  latency separately.

## 15. API acceptance tests

Use controlled timestamps, independent fixtures and
authorized test identities.

| Test ID | Scenario | Expected result |
|---|---|---|
| API-001 | Valid human login | Create a protected server-side session. |
| API-002 | Invalid credentials | Return a generic authentication failure. |
| API-003 | Unauthorized administrative operation | Deny access and preserve required audit evidence. |
| API-004 | Missing CSRF token on a protected mutation | Reject the operation. |
| API-005 | Idle dashboard receiving background updates | Expire the session after 30 minutes without user activity. |
| API-006 | Concurrent demotion of administrators | Preserve at least one active administrator. |
| API-007 | Register valid equipment | Create a stable equipment identity. |
| API-008 | Register an incompatible sensor | Reject the invalid association. |
| API-009 | Submit a valid fresh reading | Commit the measurement and applicable business effects. |
| API-010 | Replay an HTTP reading using MQTT | Preserve one reading and its original receipt. |
| API-011 | Reuse a retained reading identity with a different value | Return a conflict. |
| API-012 | Submit equal-time measurements with distinct keys | Preserve equal values and reject conflicting values. |
| API-013 | Submit unsupported decimal precision | Reject input without rounding. |
| API-014 | Submit equivalent timestamps with different offsets | Compare the same UTC instant correctly. |
| API-015 | Submit a delayed measurement within retention | Store history without regressing monitoring state. |
| API-016 | Change a threshold using an outdated version | Return a revision conflict. |
| API-017 | Submit concurrent alert acknowledgements | Apply one valid transition and reject stale changes. |
| API-018 | Resolve an alert without recovery evidence | Reject the operation. |
| API-019 | Attempt to edit completed maintenance work | Reject the invalid change. |
| API-020 | Request more than 10,000 CSV data rows | Reject before transmitting the file. |
| API-021 | Request unauthorized audit history | Deny access. |
| API-022 | Disconnect and reconnect an SSE client | Refresh the authorized snapshot. |
| API-023 | Roll back a database transaction | Publish no state-change notification. |
| API-024 | Interrupt simulator source A | Continue processing authorized source B. |
| API-025 | Publish on another source's restricted topic | Deny publication. |
| API-026 | Restart the MQTT consumer after commit | Handle redelivery without duplicate effects. |
| API-027 | Request anomaly detection with insufficient evidence | Return an explicit non-evaluable result. |
| API-028 | Request prediction with an incompatible model | Return an unavailable reason. |
| API-029 | Request reliability metrics with zero denominators | Return explicit unavailable results. |
| API-030 | Submit an expired timestamp under a new reading key | Reject the measurement. |
| API-031 | Change an account's role during an active session | Invalidate existing sessions and event streams. |
| API-032 | Submit a reading for unauthorized equipment | Deny access without exposing retained data. |
| API-033 | Request history across equal measurement timestamps | Preserve stable pagination without duplicate rows. |
| API-034 | Submit a regressive operating-state message | Reject the update and preserve the latest state. |
| API-035 | Perform concurrent conflicting telemetry submissions | Commit only the permitted measurement outcome. |

These scenarios supplement the requirements traceability
matrix and database acceptance tests.

Record the implementation revision, environment, request,
expected response, observed response, database outcome,
defect and retest evidence.

## 16. Decisions requiring implementation confirmation

| Area | Required confirmation |
|---|---|
| API specification | Complete executable OpenAPI schemas for HTTP requests and responses |
| Authentication | Confirm machine credential issuance, rotation and revocation |
| Measurement validation | Confirm sensor ranges and accepted unit codes |
| Operating state | Finalize permitted state values and transitions |
| Alert lifecycle | Confirm escalation acknowledgement and resolution policy |
| Concurrency | Validate revision handling and transaction ordering |
| MQTT | Select compatible client and verify acknowledgement control |
| Resource protection | Set body limits, queue capacities, retry budgets and rate limits |
| SSE | Configure heartbeat, buffering and connection limits |
| Reporting | Confirm interval-boundary and aggregation behavior |
| Security | Verify cookie, CSRF, origin and deployment configuration |
| Performance | Validate response latency and resource utilization |

These decisions must be resolved before implementing the
affected features or accepting their release evidence.

The API design covers all 25 EquipHealth modules. Actual API
implementation, executable schemas and integration verification
remain pending.

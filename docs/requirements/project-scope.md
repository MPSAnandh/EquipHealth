# EquipHealth — Project Scope

## Document Information

| Property | Value |
|---|---|
| Project Name | EquipHealth |
| Document ID | EH-PS-001 |
| Document Version | 1.4 |
| Document Status | Approved Baseline |
| Related Document | EH-PD-001 — Problem Definition |
| Application Domain | Semiconductor Equipment Monitoring and Health Management |

## Delivery strategy

All M01–M25 are required for one complete public release. Functional groups 1–4 are internal dependency milestones, not separate public release commitments. References to initial or later implementation describe sequencing only. The complete acceptance baseline is EH-SRS-001 and EH-US-001. Experimental protocol, ML and distributed capabilities retain their non-production boundaries. Core modular monolith, Java simulator, Angular, MySQL and session security remain unchanged. Approved advanced choices: SSE, MQTT with Eclipse Mosquitto, two simulated fleet sources, rolling 60-sample Z-score and experimental logistic regression with a 30-minute simulated horizon. Exact dependencies and implementation design remain pending.

## 1. Introduction

This document defines the functional boundaries, planned capabilities, release scope, deliverables, assumptions, constraints, and exclusions of EquipHealth.

EquipHealth is an independent semiconductor equipment fleet monitoring and health management application designed to demonstrate professional full-stack software engineering through simulated industrial equipment monitoring workflows.

The application will be developed incrementally, beginning with a deployable core monitoring platform and progressing toward advanced diagnostics, analytics, and industrial integration experiments.

## 2. Project Vision

To develop a secure, reliable, maintainable, responsive, and extensible equipment fleet monitoring application that transforms simulated equipment telemetry into meaningful equipment health information, actionable alerts, historical insights, and diagnostic support.

The project aims to demonstrate software engineering practices relevant to industrial monitoring and semiconductor equipment applications without reproducing proprietary software or claiming production readiness for physical industrial equipment.

## 3. Project Objectives

The project scope supports the objectives established in EH-PD-001.

| Objective ID | Objective |
|---|---|
| OBJ-001 | Centralized equipment fleet visibility |
| OBJ-002 | Near-real-time telemetry processing |
| OBJ-003 | Abnormal equipment condition detection using configurable health rules |
| OBJ-004 | Actionable alert management |
| OBJ-005 | Historical telemetry storage and visualization |
| OBJ-006 | Equipment diagnostic support |
| OBJ-007 | Data integrity, quality, and traceability |
| OBJ-008 | Secure authentication and authorization |
| OBJ-009 | Responsive multi-device accessibility |
| OBJ-010 | Maintainable and extensible architecture |
| OBJ-011 | Professional engineering and delivery practices |
| OBJ-012 | Reproducible application deployment |

### 3.1 Objective-to-Module Traceability

| Objective | Related modules |
|---|---|
| OBJ-001 | M01, M02, M03 |
| OBJ-002 | M04, M05, M06, M20 |
| OBJ-003 | M07, M08, M21 |
| OBJ-004 | M09, M10 |
| OBJ-005 | M05, M11, M18 |
| OBJ-006 | M11, M15, M16, M17, M22, M23 |
| OBJ-007 | M05, M06, M09, M10, M19 |
| OBJ-008 | M12, M13; authorization across protected modules |
| OBJ-009 | M14 |
| OBJ-010 | All modules; M24–M25 extend the architecture |
| OBJ-011 | Cross-cutting engineering practices |
| OBJ-012 | Cross-cutting deployment practices |

Mappings span functional groups and do not imply that all modules must be implemented simultaneously.

## 4. Application Domain Scope

### 4.1 Supported Equipment Categories

The application may represent simulated equipment from the following categories:

- Inspection equipment
- Metrology equipment
- Etching equipment
- Deposition equipment
- Lithography equipment
- Ion implantation equipment
- Chemical mechanical planarization equipment
- Thermal processing equipment
- Other configurable semiconductor equipment categories

Equipment categories represent synthetic monitoring configurations rather than validated models of specific commercial equipment.

### 4.2 Equipment Information Hierarchy

The conceptual monitoring hierarchy consists of:

    Equipment Fleet
        |
        +-- Equipment
              |
              +-- Subsystem
                    |
                    +-- Sensor
                          |
                          +-- Telemetry Reading

Detailed subsystem modeling will be introduced incrementally. The core implementation milestone will support the equipment and sensor relationships necessary for core monitoring.

### 4.3 Supported Telemetry Categories

The application architecture will accommodate configurable measurement categories, including:

- Temperature
- Vibration
- Pressure
- Vacuum level
- Gas flow
- Electrical current
- Voltage
- Power consumption
- Cooling system measurements
- Other equipment-specific measurements

The initial implementation will prioritize temperature and vibration measurements. Additional measurement types will be introduced according to validated requirements.

### 4.4 Equipment Status Dimensions

Equipment information will distinguish the following independent dimensions:

| Dimension | Proposed Values |
|---|---|
| Operating State | IDLE, RUNNING, MAINTENANCE, FAULT, UNKNOWN |
| Connectivity State | CONNECTED, DISCONNECTED, UNKNOWN |
| Health Status | HEALTHY, WARNING, CRITICAL, UNKNOWN |
| Data Quality | GOOD, BAD, and additional classifications when required |
| Alert Severity | WARNING, CRITICAL |
| Alert Lifecycle | OPEN, ACKNOWLEDGED, RESOLVED |

Connectivity, operating state, data quality, health status, and alert lifecycle must not be treated as interchangeable concepts.

Missing or invalid data must not be interpreted as evidence that equipment is healthy.

Detailed health aggregation rules, state transitions, and data-quality policies will be defined during requirements engineering.

## 5. Target Users and External Actors

| Actor | Primary Responsibilities |
|---|---|
| Equipment Engineer | Monitor equipment conditions, inspect telemetry, and investigate abnormalities. |
| Maintenance Engineer | Review alerts, investigate equipment issues, and support maintenance workflows. |
| Fleet Manager | Review fleet-wide health, equipment availability, and operational trends. |
| System Administrator | Manage application users, access permissions, and system configuration. |
| Equipment Simulator | Generate and transmit synthetic equipment telemetry and operating scenarios. |

The equipment simulator is an external software actor rather than a human user.

The detailed permissions associated with each human user role will be defined in the Software Requirements Specification.

## 6. System Boundary

The EquipHealth project includes the monitoring application and its independent simulator. The monitoring application boundary contains the frontend, backend, and database; the simulator is an external actor to that application but remains within the overall project boundary.

The project consists of the following principal software elements:

1. Responsive frontend application.
2. Backend application and business modules.
3. Relational database.
4. Independent equipment telemetry simulator.
5. Application communication interfaces.
6. Security and access-control mechanisms.
7. Testing and deployment infrastructure.
8. Application monitoring and operational documentation.

The frontend will communicate with the backend through application APIs.

The backend will process business operations and interact with the database.

The equipment simulator will communicate with the backend through a dedicated authenticated telemetry ingestion interface.

Neither the frontend nor the simulator will directly access the application database.

## 7. Functional Scope and Release Roadmap

The project uses stable module identifiers to support requirements traceability and incremental development.

### 7.1 Functional Group 1 — Core Equipment Monitoring Platform

#### M01 — Fleet Monitoring Dashboard

Provide a centralized overview of registered equipment, equipment health classifications, connectivity information, and active alerts.

#### M02 — Equipment Registry and Management

Support authorized creation, retrieval, modification, and controlled removal or deactivation of equipment records.

Equipment records will include identifiers, names, categories, and relevant configuration information.

Historical data preservation and deletion policies will be established during database design and requirements engineering.

#### M03 — Equipment Type and Sensor Management

Maintain equipment categories, sensor definitions, measurement types, units, and associations between equipment and sensors.

#### M04 — Equipment Telemetry Simulator

Generate synthetic equipment telemetry using configurable equipment identities, measurement intervals, normal operating conditions, abnormal conditions, and communication interruption scenarios.

The simulator will operate independently of the backend application.

#### M05 — Telemetry Ingestion and Validation

Receive, authenticate, validate, and process equipment telemetry.

The application will address malformed measurements, invalid values, unknown equipment or sensors, duplicate readings, missing information, and delayed or out-of-order data according to defined policies.

#### M06 — Equipment Connectivity Monitoring

Track equipment communication status using received telemetry or heartbeat information.

Detect stale or unavailable equipment information without incorrectly classifying unavailable equipment as healthy.

#### M07 — Equipment Health Evaluation

Evaluate valid equipment measurements against configured health rules.

Determine equipment health classifications while considering measurement quality, availability, and applicable aggregation policies.

Health evaluation will initially use deterministic rules rather than machine learning.

#### M08 — Threshold Rule Management

Support configurable measurement thresholds and associated warning or critical conditions.

Threshold configurations will be synthetic and must not be presented as validated industrial operating limits.

#### M09 — Alert Generation and Deduplication

Generate equipment alerts when defined abnormal conditions occur.

Prevent unnecessary duplicate alerts and maintain traceability between alerts and their originating conditions.

#### M10 — Alert Acknowledgement and Resolution

Support structured alert lifecycle management, including acknowledgement and resolution.

Acknowledgement indicates that an alert has been recognized. It does not establish that the underlying equipment condition has been corrected.

#### M11 — Historical Telemetry Visualization

Store and retrieve historical telemetry.

Provide suitable time-series visualizations and filtering capabilities to support equipment behavior analysis and basic diagnostic investigation.

#### M12 — Authentication and Authorization

Provide secure user authentication, session management, role-based access control, and protected application operations.

Simulator authentication will be managed separately from human user authentication.

#### M13 — Basic System Administration

Provide authorized management of application users, roles, and essential configuration information.

#### M14 — Responsive User Interface

Provide accessible and responsive interfaces for desktop, tablet, and mobile devices.

The application will prioritize clear information presentation, consistent interaction patterns, readable charts, and usable monitoring workflows.

### 7.2 Functional Group 2 — Advanced Equipment Intelligence

#### M15 — Advanced Equipment Diagnostics

Provide enhanced diagnostic investigation capabilities, including related measurements, subsystem context, event timelines, and rule-based diagnostic suggestions.

#### M16 — Maintenance Management

Maintain equipment maintenance records, maintenance activities, observations, and condition-based maintenance workflows.

#### M17 — Equipment Reliability Analytics

Provide equipment reliability and availability indicators where sufficient supporting data exists.

Potential indicators include mean time between failures, mean time to repair, and equipment availability.

#### M18 — Reports and Data Export

Provide structured reports and authorized export of selected equipment information, historical telemetry, and alert records.

#### M19 — Comprehensive Audit Management

Expand application audit capabilities to support detailed activity tracking, configuration history, and administrative investigation.

Essential security logging and traceability will already be required in Group 1.

#### M20 — Real-Time Server-Push Updates

Introduce server-push communication using an appropriate technology such as Server-Sent Events or WebSocket.

The core monitoring milestone will use HTTP polling unless requirements and design review establish a justified alternative.

### 7.3 Functional Group 3 — Predictive Intelligence

#### M21 — Statistical Anomaly Detection

Explore statistical methods for identifying unusual equipment measurement patterns.

#### M22 — Predictive Maintenance Experiments

Investigate methods for estimating future equipment maintenance needs using synthetic or appropriately licensed datasets.

Predictive results will be experimental and will not be represented as validated industrial maintenance decisions.

#### M23 — Machine Learning Integration

Explore machine learning models, model evaluation, inference integration, and appropriate monitoring of experimental predictions.

### 7.4 Functional Group 4 — Industrial Integration and Distributed Systems

#### M24 — Industrial Protocol Integration

Explore simulated or controlled laboratory integration with relevant industrial communication protocols.

Potential areas include SECS/GEM, HSMS, OPC UA, Modbus, and MQTT.

Protocol selection will depend on available resources, specifications, licensing, and engineering requirements.

No industrial protocol compliance or certification is claimed.

#### M25 — Distributed Fleet Monitoring

Explore distributed processing, asynchronous communication, service decomposition, scalability, and distributed observability.

The application will initially use a modular monolith. Distributed architecture will be introduced only when justified by engineering objectives.

## 8. Cross-Cutting Engineering Scope

The following engineering responsibilities apply across the application modules.

| Engineering Area | Scope |
|---|---|
| Software Architecture | Modular design, separation of concerns, and defined component boundaries |
| Data Integrity | Validation, constraints, transaction management, and duplicate protection |
| Security | Authentication, authorization, secure configuration, and vulnerability prevention |
| Error Handling | Consistent error responses and controlled failure behavior |
| Testing | Unit, integration, API, end-to-end, security, and performance testing as applicable |
| Performance | Efficient processing, database queries, and frontend rendering |
| Accessibility | Semantic interfaces, readable content, keyboard navigation, and appropriate accessibility practices |
| Observability | Application logging, health checks, and operational metrics |
| Documentation | Requirements, architecture, APIs, database design, testing, and deployment |
| Version Control | Git-based development and repository history |
| Continuous Integration | Automated build and test workflows |
| Deployment | Reproducible container-based deployment |
| Maintenance | Configuration management, troubleshooting, backup, and recovery procedures |

Essential cross-cutting capabilities apply from the first implementation milestone.

## 9. Non-Functional Scope

The application will address the following quality attributes:

- Functional correctness
- Reliability
- Availability
- Performance efficiency
- Security
- Usability
- Accessibility
- Maintainability
- Modularity
- Extensibility
- Testability
- Observability
- Recoverability
- Data integrity
- Deployment reproducibility
- Resource efficiency

Measurable non-functional requirements, test environments, workloads, and acceptance thresholds will be established during requirements engineering.

## 10. Technology and Architecture Baseline

| Layer | Selected Baseline |
|---|---|
| Programming Language | Java |
| Backend Framework | Spring Boot |
| Frontend Framework | Angular |
| Frontend Language | TypeScript |
| Database | MySQL with InnoDB |
| Application Architecture | Modular Monolith |
| Simulator | Independent Java application |
| API Style | Resource-oriented HTTP JSON APIs (REST-style) |
| Data Interchange | JSON |
| Initial Dashboard Updates | HTTP Polling |
| Application Security | Spring Security |
| Human User Authentication | Secure session-based authentication |
| Authorization | Role-Based Access Control |
| Backend Build | Maven |
| Data Visualization | Chart.js |
| Version Control | Git |
| Repository Hosting | GitHub |
| Containerization | Docker |
| Continuous Integration and Delivery | GitHub Actions |
| Deployment | Managed cloud deployment |
| Text Encoding | UTF-8 |

Detailed technology selection, supporting libraries, alternative technologies, compatibility requirements, and future technology options will be documented in the technology-stack document.

Exact dependency versions and the cloud hosting provider will be finalized after compatibility and deployment feasibility checks.

## 11. Project Deliverables

### 11.1 Engineering Documentation

- Problem definition document
- Project scope document
- Technology stack document
- Software Requirements Specification
- Requirements traceability information
- High-level design document
- Low-level design documentation
- Architecture diagrams
- Database design and data dictionary
- API specifications
- UI/UX designs
- Architecture decision records
- Security documentation
- Testing documentation
- Deployment documentation
- Operational and maintenance documentation

### 11.2 Software Deliverables

- Spring Boot backend application
- Angular frontend application
- Independent Java equipment simulator
- MySQL database schema and migrations
- Automated test suites
- Application configuration templates
- Container build definitions
- Deployment configuration
- Continuous integration workflows

### 11.3 Demonstration Deliverables

- Organized GitHub repository
- Project README and setup instructions
- Demonstrable application environment
- Synthetic equipment monitoring scenarios
- Equipment health and alert demonstrations
- API documentation
- Verified test results
- Architecture and implementation explanations
- Application demonstration recording or walkthrough

## 12. Out-of-Scope Capabilities

The following capabilities are excluded from the complete application:

- Physical semiconductor equipment control
- Equipment command execution
- Manufacturing recipe execution
- Safety interlock control
- Certified industrial safety functions
- Wafer defect detection algorithms
- Optical or electron-beam inspection algorithms
- Semiconductor manufacturing execution system replacement
- Direct production equipment integration
- Proprietary manufacturer software reproduction
- Unauthorized access to industrial systems
- Guaranteed prediction of physical equipment failures
- Claims of industrial protocol compliance or safety certification

Advanced analytics and industrial communication experiments are included in the complete delivery without changing the project's independent and non-production nature.

## 13. Assumptions

- Initial equipment telemetry will be generated using synthetic data.
- The application will not require access to physical semiconductor equipment.
- Equipment configurations and thresholds will be illustrative.
- Target user workflows represent hypothetical industrial monitoring scenarios.
- Application development will proceed incrementally.
- Technologies will be selected based on compatibility, maintainability, engineering suitability, and project requirements.
- Advanced capabilities will be introduced after the core platform is stable.

## 14. Constraints

- Available development time and infrastructure resources.
- Database storage capacity and telemetry retention requirements.
- Cloud deployment availability and operating costs.
- Technology and dependency compatibility.
- Security and privacy requirements.
- Lack of proprietary industrial datasets and internal equipment specifications.
- Limitations of synthetic data for diagnostic and predictive validation.
- The requirement to preserve a maintainable and understandable architecture.

## 15. Project Risks and Mitigation

| Risk ID | Risk | Proposed Mitigation |
|---|---|---|
| RSK-001 | Uncontrolled scope expansion | Internal milestone planning and formal scope review |
| RSK-002 | Excessive architectural complexity | Begin with a modular monolith |
| RSK-003 | Technology incompatibility | Verify supported versions before implementation |
| RSK-004 | Excessive telemetry storage growth | Define workloads, retention, indexing, and storage policies |
| RSK-005 | Invalid or duplicate telemetry | Implement validation and idempotency mechanisms |
| RSK-006 | Excessive alert generation | Implement deduplication and appropriate alert policies |
| RSK-007 | Security vulnerabilities | Apply secure development practices and security testing |
| RSK-008 | Deployment resource limitations | Validate infrastructure requirements and deployment costs |
| RSK-009 | Insufficient test coverage | Establish requirements-based testing and automated verification |
| RSK-010 | Misinterpretation of synthetic diagnostic results | Clearly communicate simulation assumptions and limitations |
| RSK-011 | Loss of application data | Define backup, recovery, and persistence procedures |
| RSK-012 | Incomplete documentation | Maintain documentation alongside implementation |

Risk priorities, ownership, and detailed mitigation actions will be refined as development progresses.

## 16. Scope Acceptance Criteria

The core monitoring milestone will be considered complete when the following conditions have been verified:

1. Authorized users can access the application.
2. Equipment and sensor information can be managed according to defined permissions.
3. The independent simulator can generate and transmit valid telemetry.
4. The backend can authenticate, validate, process, and persist supported telemetry.
5. Equipment connectivity and health information are displayed correctly.
6. Defined abnormal conditions generate appropriate alerts.
7. Duplicate alert and telemetry scenarios are handled according to requirements.
8. Authorized users can acknowledge and resolve alerts.
9. Historical equipment telemetry can be retrieved and visualized.
10. Essential invalid-data and communication-failure scenarios are handled.
11. The application provides responsive desktop, tablet, and mobile interfaces.
12. Critical security and functional test cases pass.
13. Application setup and deployment are reproducible.
14. A demonstrable deployed application environment is available.
15. Relevant engineering documentation is complete and consistent with implementation.
16. Authorized administrators can manage users and roles according to defined permissions.
17. Authorized users can manage threshold rules and verify their effect on health evaluation.
18. Defined performance, retention, backup, and recovery acceptance criteria are satisfied.

Detailed and measurable acceptance criteria will be maintained in the Software Requirements Specification and associated test documentation.

## 17. Scope Change Management

Changes to the project scope must be evaluated before implementation.

Each proposed change should identify:

- The requested capability or modification.
- The reason for the change.
- Related problems, objectives, and requirements.
- Affected application modules.
- Architecture and database implications.
- Security and performance implications.
- Testing and documentation implications.
- Development effort and deployment impact.
- Proposed release assignment.

Approved changes will be reflected in the relevant documentation and version-controlled repository history.

Existing module identifiers should remain stable to preserve traceability.

## 18. Definition of Done

A software capability is considered complete when:

- Its requirements and acceptance criteria are defined.
- Its implementation satisfies the approved requirements.
- Relevant edge cases and failure scenarios are addressed.
- Security and data integrity considerations are evaluated.
- Appropriate automated tests are implemented and pass.
- Relevant performance considerations are evaluated.
- Documentation is updated.
- Changes are reviewed and committed to version control.
- The capability can be demonstrated and explained.

Release-level completion additionally requires successful integration, deployment, and verification of the applicable release acceptance criteria.

## 19. Conclusion

EquipHealth will be developed as an independent, incremental, and professionally engineered semiconductor equipment monitoring application.

Core monitoring is the first internal milestone; advanced management, analytics and distributed experiments are mandatory for the complete public release.

The defined scope provides the foundation for requirements engineering, technology selection, system architecture, implementation, testing, and deployment.

## 20. Revision History

| Version | Description |
|---|---|
| 1.0 | Initial project scope prepared for review. |
| 1.1 | Refined technical terminology, consistency, and documentation organization. |
| 1.2 | Refined API terminology and technology governance. |

| 1.3 | Align all 25 modules to one complete public delivery target; retain internal implementation sequence. |


Revision 1.4 synchronizes the complete delivery baseline and approved advanced technology choices.

# EquipHealth — Technology Stack and Engineering Standards

## Document Information

| Property | Value |
|---|---|
| Project Name | EquipHealth |
| Document ID | EH-TS-001 |
| Document Version | 1.4 |
| Document Status | Approved Baseline |
| Related Documents | EH-PD-001, EH-PS-001 |
| Application Domain | Semiconductor Equipment Monitoring and Health Management |

## Delivery strategy

All M01–M25 are required for one complete public release. Functional groups 1–4 are internal dependency milestones, not separate public release commitments. References to initial or later implementation describe sequencing only. The complete acceptance baseline is EH-SRS-001 and EH-US-001. Experimental protocol, ML and distributed capabilities retain their non-production boundaries. Core modular monolith, Java simulator, Angular, MySQL and session security remain unchanged. Approved advanced choices: SSE, MQTT with Eclipse Mosquitto, two simulated fleet sources, rolling 60-sample Z-score and experimental logistic regression with a 30-minute simulated horizon. Exact dependencies and implementation design remain pending.

## 1. Introduction

This document establishes the technology architecture, technology selection rationale, supporting tools, engineering practices, alternative technologies, and future technology roadmap for EquipHealth.

EquipHealth is an independent semiconductor equipment fleet monitoring and health management application.

The technology stack is selected to support the approved application scope, professional software engineering practices, maintainability, security, performance, responsive user interfaces, automated testing, and reproducible deployment.

The selected technologies are project-specific decisions and do not represent a verified inventory of any semiconductor equipment manufacturer's internal technology stack.

## 2. Technology Selection Principles

Technology selection will follow these principles:

- Select technologies according to application requirements.
- Prefer maintainable and well-supported technologies.
- Establish clear architectural responsibilities.
- Avoid unnecessary dependencies and premature complexity.
- Prefer compatible, supported software versions.
- Evaluate security and licensing implications.
- Consider deployment costs and infrastructure limitations.
- Support automated testing and reproducible builds.
- Preserve the ability to understand, explain, debug, and maintain the implementation.
- Introduce advanced technologies only when justified.

## 3. Technology Classification

| Classification | Meaning |
|---|---|
| Core | Required application, build, or engineering capability for the core implementation milestone |
| Development tool | Preferred local development or verification tool; not a production runtime dependency |
| Recommended | Supporting technology proposed for practical engineering benefits |
| Foundation | Knowledge required to understand the implementation |
| Advanced | Technology intended for subsequent internal milestones |
| Alternative | Technology considered but not selected as the primary solution |
| Optional | Technology introduced only when justified |

Technology classification does not indicate installation or implementation completion.

Programming languages, frameworks, libraries, runtimes, protocols, specifications, tools, platforms, architectural patterns, and engineering practices are distinct categories.

Not every listed technology requires a separate installation.

## 4. Complete Technology Architecture

| Layer | Primary Technologies and Concepts |
|---|---|
| 01. Semiconductor Equipment | Equipment, subsystems, sensors, controllers |
| 02. Equipment Simulation | Java, scheduling, synthetic telemetry |
| 03. Industrial Communication | SECS/GEM, HSMS, OPC UA, MQTT |
| 04. Network Communication | TCP/IP, DNS, HTTP, HTTPS, TLS, JSON |
| 05. Frontend | HTML, CSS, JavaScript, TypeScript, Angular |
| 06. Visualization | Chart.js, Canvas, SVG, D3.js |
| 07. API and Integration | REST, OpenAPI, Swagger, WebSocket, SSE |
| 08. Security | Spring Security, sessions, RBAC |
| 09. Backend | Java, Spring Boot, Spring MVC, Tomcat |
| 10. Business Logic | Telemetry processing, health evaluation, alerts, diagnostics |
| 11. Persistence | Spring Data JPA, Hibernate, JDBC, HikariCP |
| 12. Database | MySQL, InnoDB, SQL, Flyway |
| 13. Advanced Data Infrastructure | Redis, Kafka, time-series databases |
| 14. Testing | JUnit, Mockito, Testcontainers, Playwright, Postman |
| 15. Build and Dependencies | JDK, Maven, Node.js, npm, Angular CLI |
| 16. Version Control | Git, GitHub |
| 17. Containerization | Docker, Docker Compose |
| 18. CI/CD | GitHub Actions |
| 19. Cloud and Deployment | Linux, Nginx, managed cloud hosting, DNS, HTTPS |
| 20. Observability | SLF4J, Logback, Actuator, Micrometer, Prometheus, Grafana |

The layers represent technology responsibilities rather than a literal sequential execution flow.

MQTT and distributed monitoring are mandatory for complete delivery, but are introduced after the core milestone. Other industrial protocols and orchestration are optional study topics.

## 5. Core Technology Baseline and Supporting Choices

The table combines the selected core architecture with proposed supporting choices. Supporting libraries and tools, including Angular Material, Flyway, HikariCP and Nginx, remain subject to design and compatibility review.

| Responsibility | Selected or Proposed Technology |
|---|---|
| Backend Language | Java LTS |
| Backend Framework | Spring Boot |
| Web Framework | Spring MVC |
| Application Server | Embedded Apache Tomcat |
| Frontend Framework | Angular |
| Frontend Language | TypeScript |
| Markup and Styling | HTML and CSS |
| Reactive Programming | RxJS and Angular Signals |
| UI Components | Angular Material |
| Visualization | Chart.js |
| Database | MySQL |
| Storage Engine | InnoDB |
| Persistence Specification | Jakarta Persistence |
| ORM Implementation | Hibernate ORM |
| Repository Abstraction | Spring Data JPA |
| Database Connectivity | JDBC and MySQL Connector/J |
| Connection Pool | HikariCP |
| Database Migrations | Flyway |
| API Style | Resource-oriented HTTP JSON APIs (REST-style) |
| Data Interchange | JSON |
| Initial Dashboard Updates | HTTP Polling |
| Application Security | Spring Security |
| User Authentication | Secure session-based authentication |
| Authorization | Role-Based Access Control |
| Architecture | Modular Monolith |
| Equipment Simulator | Independent Java application |
| Backend Build | Apache Maven |
| Frontend Build | Angular CLI |
| Frontend Package Management | npm |
| Version Control | Git |
| Repository Hosting | GitHub |
| Containerization | Docker and Docker Compose |
| CI/CD | GitHub Actions |
| Reverse Proxy | Nginx, subject to deployment topology |
| Deployment | Managed cloud platform |
| Logging | SLF4J and Logback |
| Health and Metrics | Spring Boot Actuator and Micrometer |
| Text Encoding | UTF-8 |

Exact software and dependency versions will be selected after compatibility verification.

The application uses server-side sessions for human authentication. This is a practical REST-style HTTP API design rather than a claim of strict REST statelessness.

## 6. Development Environment

| Technology | Purpose | Classification |
|---|---|---|
| Windows | Local development operating system | Development tool |
| PowerShell | Development and administration commands | Development tool |
| Windows Terminal | Terminal application | Recommended |
| Command Prompt | Alternative Windows shell | Foundation |
| Git Bash | Unix-style shell environment | Recommended |
| Linux | Deployment and operating system fundamentals | Foundation |
| Ubuntu | Candidate Linux distribution | Recommended |
| WSL2 | Linux development environment on Windows | Recommended |
| IntelliJ IDEA | Java and backend development | Development tool |
| Visual Studio Code | Frontend and documentation development | Development tool |
| Chrome and Edge | Browser development and testing | Development tool |
| Browser DevTools | DOM, network, storage, and performance debugging | Development tool |
| MySQL Workbench | Database development and administration | Recommended |
| Postman | API development and testing | Recommended |
| Figma | UI/UX design | Recommended |
| diagrams.net | Engineering diagrams | Recommended |
| Mermaid | Text-based diagrams | Recommended |
| PlantUML | UML modeling | Optional |
| Markdown | Version-controlled documentation | Core |

Development tools will be configured according to the requirements of each development phase.

## 7. Version Control and Collaboration

| Technology or Concept | Purpose |
|---|---|
| Git | Distributed version control |
| GitHub | Remote repository hosting and collaboration |
| Git Credential Manager | Secure Git authentication |
| HTTPS | Initial remote repository communication |
| SSH and SSH Keys | Alternative secure repository communication |
| Personal Access Tokens | Token-based authentication where appropriate |
| Branches | Independent development paths |
| Merge | Integrate development histories |
| Rebase | Reapply commits onto another base |
| Tags | Identify release versions |
| Stash | Temporarily preserve working changes |
| Pull Requests | Review and integrate changes |
| Git Hooks | Repository-related automation |
| Git LFS | Optional large-file management |
| GitHub Issues | Track requirements, tasks, and defects |
| GitHub Projects | Development planning |
| GitHub Releases | Publish software releases |
| Dependabot | Dependency updates and security alerts |
| .gitignore | Exclude appropriate untracked files |
| .gitattributes | Define file-specific Git behavior |
| .editorconfig | Establish consistent editor settings |
| Conventional Commits | Consistent commit messages |
| Semantic Versioning | Software release identification |

Git objects, references, the index, working trees, commit history, remote-tracking branches, packfiles, and remote communication underpin repository operations.

Repository history must not be rewritten without a justified and explicitly approved reason.

Credentials, secrets, generated build outputs, and inappropriate local configuration files must not be committed.

## 8. Semiconductor Domain and Industrial Communication

### 8.1 Domain Foundations

The project requires an understanding of:

- Semiconductor manufacturing processes.
- Inspection and metrology equipment.
- Equipment fleet organization.
- Equipment subsystems and sensors.
- Sensor measurements and units.
- Signal conditioning and analog-to-digital conversion.
- Sampling intervals and measurement quality.
- Equipment operating states.
- Equipment connectivity.
- Equipment health classifications.
- Equipment alarms and alerts.
- Equipment diagnostics.
- Preventive, corrective, condition-based, and predictive maintenance.
- Equipment reliability and availability.

### 8.2 Industrial Communication Technologies

| Technology | Purpose | Classification |
|---|---|---|
| SECS-I | Semiconductor equipment serial communication | Foundation |
| SECS-II | Semiconductor equipment message content | Foundation |
| HSMS | High-speed equipment message transport | Foundation |
| GEM | Generic equipment communication and control model | Foundation |
| GEM300 | Automation-related semiconductor standards | Advanced |
| EDA / Interface A | Equipment data acquisition standards | Advanced |
| OPC UA | Industrial information exchange | Advanced |
| Modbus TCP | Industrial communication over TCP/IP | Advanced |
| Modbus RTU | Serial industrial communication | Advanced |
| MQTT | Lightweight publish-subscribe messaging | Advanced |
| RS-232 and RS-485 | Serial communication foundations | Foundation |
| Industrial Ethernet | Industrial network communication | Foundation |
| PLC | Industrial control system concept | Foundation |
| SCADA | Supervisory control and data acquisition | Foundation |
| HMI | Human-machine interface | Foundation |
| MES | Manufacturing execution system | Foundation |

The core implementation milestone uses simulated equipment telemetry over authenticated HTTP interfaces.

Physical equipment control, production equipment integration, and industrial protocol certification are excluded.

## 9. Java Platform and Equipment Simulator

### 9.1 Java Platform

| Technology | Responsibility |
|---|---|
| Java Language | Backend and simulator implementation |
| OpenJDK | Java platform implementation |
| JDK | Java development tools and runtime |
| JVM | Java bytecode execution environment |
| HotSpot | Candidate JVM implementation |
| javac | Java source compilation |
| java | Application execution |
| javap | Class-file and bytecode inspection |
| jar | Java archive management |
| javadoc | API documentation generation |
| jshell | Interactive Java experimentation |
| jdb | Java debugging |
| jcmd | JVM diagnostic commands |
| jstack | Thread diagnostics |
| jmap | Memory diagnostics |
| jstat | JVM statistics |
| JFR | Java Flight Recorder |
| JMC | Java Mission Control |
| jdeps | Dependency analysis |
| jlink | Custom Java runtime generation |
| jpackage | Optional application packaging |

Java 25 LTS is the preferred project baseline, subject to framework, library, build-tool, and deployment compatibility verification.

Java 21 LTS remains an alternative if required by compatibility considerations.

The project-compatible JDK may coexist with other installed JDK versions.

### 9.2 Java Standard Library

| Package or API | Purpose |
|---|---|
| java.lang | Fundamental language classes |
| java.util | Collections and general utilities |
| java.time | Date, time, duration, and timestamps |
| java.math | Precision-sensitive numerical operations |
| java.io | Stream-based input and output |
| java.nio and java.nio.file | Buffers, channels, and file operations |
| java.net | Network programming |
| java.net.http | Simulator HTTP client |
| java.util.concurrent | Concurrent task execution |
| java.util.concurrent.atomic | Atomic operations |
| java.util.concurrent.locks | Explicit synchronization |
| java.util.function | Functional interfaces |
| java.util.stream | Stream processing |
| java.util.random | Synthetic measurement generation |
| java.sql and javax.sql | Database communication |
| java.security | Security foundations |
| javax.crypto | Cryptographic operations |
| javax.net.ssl | Secure network communication |
| java.lang.reflect | Reflection |
| java.lang.annotation | Annotation mechanisms |
| java.util.logging | Standard Java logging foundations |
| java.util.zip | Compression and archive foundations |
| java.lang.management | JVM management information |

These packages form the broader platform inventory. Application code will use only the APIs required by its implementation.

### 9.3 Equipment Simulator Technologies

| Technology or Concept | Purpose |
|---|---|
| Java Records | Structured telemetry data |
| Java Enums | Equipment states and scenario definitions |
| Collections | Equipment and sensor configuration |
| RandomGenerator | Synthetic measurement generation |
| ScheduledExecutorService | Periodic telemetry generation |
| ExecutorService | Controlled task execution |
| CompletableFuture | Optional asynchronous processing |
| java.time | Measurement timestamps |
| Java HTTP Client | Telemetry transmission |
| Jackson | JSON serialization |
| SLF4J and Logback | Simulator logging |
| Maven | Simulator build |
| JUnit | Simulator testing |
| Docker | Reproducible simulator deployment |
| State Machine | Equipment scenario transitions |
| Seeded Randomness | Repeatable test scenarios |
| Fault Injection | Simulated equipment and communication failures |
| Retry and Backoff | Controlled recovery from temporary failures |

The simulator will operate as an independent application with separate authentication credentials.

It will communicate with the backend through a dedicated ingestion API and will not directly access the database.

## 10. Frontend Technology Stack

### 10.1 Web Foundations

| Technology | Purpose |
|---|---|
| HTML | Semantic document structure |
| CSS | Styling and responsive layout |
| JavaScript | Browser-side programming |
| TypeScript | Typed application development |
| DOM | Browser document representation |
| Browser Events | User interaction |
| Fetch API | HTTP communication fundamentals |
| JSON | Application data interchange |
| Browser Storage | Client-side storage foundations |
| CSS Flexbox | One-dimensional layout |
| CSS Grid | Two-dimensional layout |
| Media Queries | Responsive viewport behavior |
| Container Queries | Component-level responsive behavior |
| CSS Custom Properties | Reusable styling values |
| ARIA | Accessible interface semantics |
| WCAG | Accessibility guidance |

### 10.2 Angular Ecosystem

| Technology | Purpose |
|---|---|
| Angular Core | Component-based application framework |
| Angular Compiler | Template and application compilation |
| Angular CLI | Application generation and build tooling |
| Angular Router | Client-side navigation |
| Angular HttpClient | Backend API communication |
| Angular Reactive Forms | Structured form management and validation |
| Angular Signals | Reactive application state |
| Angular Dependency Injection | Dependency management |
| RxJS | Observable and asynchronous data streams |
| Angular Material | Consistent user interface components |
| Angular CDK | Accessibility and UI behavior primitives |
| Angular Interceptors | Cross-cutting HTTP request handling |
| Route Guards | Client-side navigation control |
| Angular TestBed | Angular component and service testing |
| NgRx | Optional advanced state management |

Backend authorization remains mandatory. Frontend route guards alone are not a security boundary.

### 10.3 Frontend Build Ecosystem

| Technology | Purpose |
|---|---|
| Node.js | JavaScript runtime for development and build tools |
| V8 | JavaScript execution engine used by Node.js |
| npm | Package management |
| npx | Package command execution |
| TypeScript Compiler | Type checking and JavaScript generation |
| esbuild | Build tooling where supported |
| Vite | Development tooling where supported |
| package.json | Package metadata and dependency declarations |
| package-lock.json | Reproducible dependency resolution |
| tsconfig.json | TypeScript configuration |
| angular.json | Angular workspace configuration |
| ESLint | Static code analysis |
| Prettier | Consistent formatting |

The exact Angular build-tool implementation will depend on the selected Angular version.

Node.js is required for frontend development and building. A statically deployed Angular application executes in the user's browser rather than requiring Node.js for every frontend request.

### 10.4 Responsive Design

The application will support desktop, tablet, and mobile layouts using:

- Semantic HTML.
- CSS Grid and Flexbox.
- Media queries and container queries where appropriate.
- Relative units and responsive sizing.
- CSS custom properties.
- Angular CDK BreakpointObserver where justified.
- ResizeObserver for responsive component behavior.
- Keyboard, touch, and pointer interactions.
- Accessible navigation and form controls.
- Responsive tables and charts.

The initial monitoring dashboard will prioritize desktop workflows while maintaining usable tablet and mobile interfaces.

## 11. Data Visualization and Analytics

| Technology | Purpose | Classification |
|---|---|---|
| Chart.js | Initial equipment telemetry charts | Core |
| ng2-charts | Candidate Angular integration for Chart.js | Recommended |
| Canvas | Browser-based graphical rendering | Foundation |
| SVG | Scalable vector graphics | Foundation |
| D3.js | Custom interactive data visualization | Advanced |
| Apache ECharts | Alternative charting library | Alternative |
| Plotly | Alternative analytical visualization | Alternative |
| WebGL | Hardware-accelerated graphics | Advanced |
| Web Workers | Background browser processing | Advanced |
| IndexedDB | Structured browser storage | Optional |
| Service Workers | Optional offline and caching capabilities | Optional |

Initial visualizations may include:

- Fleet health distribution.
- Equipment status summaries.
- Temperature time-series charts.
- Vibration time-series charts.
- Threshold reference lines.
- Alert severity summaries.
- Equipment event timelines.

Statistical foundations include minimum, maximum, mean, median, variance, standard deviation, percentiles, moving averages, rate of change, correlation, hysteresis, and anomaly detection.

Equipment reliability indicators will be introduced when the required event and maintenance data are available.

## 12. Backend Technology Stack

### 12.1 Spring Ecosystem

| Technology | Purpose |
|---|---|
| Spring Framework | Application infrastructure |
| Spring Core | Core framework functionality |
| Spring Beans | Bean creation and management |
| Spring Context | Application context and dependency management |
| Spring Expression Language | Expression evaluation |
| Spring AOP | Cross-cutting behavior |
| Spring Boot | Application configuration and startup |
| Spring MVC | Servlet-based web application framework |
| Spring Web | HTTP and web infrastructure |
| Spring Data JPA | Repository abstraction |
| Spring Data Commons | Shared data-access abstractions |
| Spring JDBC | JDBC integration |
| Spring ORM | ORM integration |
| Spring Transactions | Transaction management |
| Spring Security | Authentication and authorization |
| Spring Task Scheduling | Scheduled application tasks |
| Spring Boot Actuator | Health and management endpoints |
| Spring Validation | Application validation integration |
| Spring Test | Testing infrastructure |
| Spring Boot Test | Application integration testing |
| Spring Boot DevTools | Optional development assistance |

Spring WebFlux, Spring Batch, Spring Integration, Spring Cache, Spring Cloud, and Spring WebSocket will be evaluated when appropriate.

The initial application uses Spring MVC rather than a reactive WebFlux architecture.

### 12.2 Supporting Backend Technologies

| Technology | Responsibility |
|---|---|
| Apache Tomcat | Embedded servlet container |
| Jakarta Servlet | Servlet application specification |
| Jakarta Persistence | ORM and persistence specification |
| Jakarta Validation | Bean validation specification |
| Hibernate ORM | Jakarta Persistence implementation |
| Hibernate Validator | Jakarta Validation implementation |
| Jackson | JSON serialization and deserialization |
| HikariCP | JDBC connection pooling |
| MySQL Connector/J | MySQL JDBC driver |
| SLF4J | Logging abstraction |
| Logback | Logging implementation |
| Micrometer | Application metrics |
| springdoc-openapi | Candidate OpenAPI integration |
| Swagger UI | Interactive API documentation |
| Flyway | Version-controlled database migrations |
| Lombok | Optional source-code generation |
| MapStruct | Optional compile-time object mapping |

Lombok and MapStruct will not be mandatory initial dependencies. Explicit Java implementations may be preferred initially to keep behavior transparent and dependencies minimal.

## 13. API, Network, and Communication Technologies

| Technology or Concept | Purpose | Classification |
|---|---|---|
| TCP/IP | Network communication foundations | Foundation |
| UDP | Datagram communication foundations | Foundation |
| DNS | Hostname resolution | Foundation |
| URI and URL | Resource identification and addressing | Foundation |
| HTTP | Application communication | Core |
| HTTPS | Secure HTTP communication | Core |
| TLS | Transport encryption and authentication | Core |
| REST-style HTTP APIs | Resource-oriented API design | Core |
| JSON | Data interchange | Core |
| OpenAPI | API contract specification | Recommended |
| Swagger UI | Interactive API documentation | Recommended |
| HTTP Methods | Resource operations | Core |
| HTTP Status Codes | Operation outcomes | Core |
| HTTP Headers | Request and response metadata | Core |
| Cookies | Browser session communication | Core |
| CORS | Browser cross-origin access policy; configuration depends on deployment | Foundation |
| HTTP Polling | Initial dashboard refresh mechanism | Core |
| Long Polling | Alternative update mechanism | Alternative |
| Server-Sent Events | Unidirectional server-push updates | Advanced |
| WebSocket | Bidirectional persistent communication | Advanced |
| MQTT | Publish-subscribe messaging | Advanced |
| AMQP | Messaging protocol | Advanced |
| gRPC | Remote procedure communication | Advanced |
| Protocol Buffers | Structured binary serialization | Advanced |
| GraphQL | Alternative API approach | Alternative |
| XML | Structured data interchange | Foundation |
| Webhooks | Event-driven HTTP integration | Optional |

The initial application will use authenticated REST-style HTTP APIs and HTTP polling.

Server-push communication is assigned to M20 in the Group 2 roadmap.

API design will address validation, pagination, filtering, consistent errors, authorization, idempotency, timestamps, versioning, and appropriate caching policies.

## 14. Database and Persistence Technology Stack

### 14.1 Selected Technologies

| Technology | Responsibility |
|---|---|
| MySQL Server | Relational database management |
| InnoDB | Transactional storage engine |
| SQL | Database definition and manipulation |
| JPQL | Entity-oriented queries |
| JDBC | Java database connectivity API |
| MySQL Connector/J | Database driver |
| Jakarta Persistence | Persistence specification |
| Hibernate ORM | Object-relational mapping |
| Spring Data JPA | Repository abstraction |
| HikariCP | Database connection pooling |
| Flyway | Database schema migrations |
| MySQL Workbench | Database development and administration |
| MySQL CLI | Command-line database operations |
| mysqldump | Logical backup and export |

### 14.2 Database Engineering Foundations

The project will address:

- Relational data modeling.
- Entity relationships.
- Primary, foreign, candidate, and composite keys.
- Constraints and referential integrity.
- Normalization and justified denormalization.
- DDL, DML, DQL, DCL, and TCL.
- Transactions and ACID properties.
- Transaction isolation.
- MVCC and locking.
- Deadlocks and transaction recovery.
- B-tree indexes and composite indexes.
- Query execution plans and EXPLAIN.
- Database connection pooling.
- InnoDB buffer pool.
- Redo logs and undo logs.
- Binary logs.
- Schema migrations.
- Pagination and query optimization.
- Data retention.
- Backup and recovery.
- Unicode storage using utf8mb4.
- UTC-based application timestamp policies.

The detailed database schema and transaction boundaries will be established during database design.

### 14.3 Alternative and Advanced Data Technologies

| Technology | Potential Role |
|---|---|
| PostgreSQL | Alternative relational database |
| SQL Server | Alternative enterprise relational database |
| Oracle Database | Alternative enterprise relational database |
| SQLite | Embedded database |
| H2 | Optional lightweight development database |
| Redis | Caching and fast data access |
| MongoDB | Document database |
| InfluxDB | Time-series database |
| TimescaleDB | PostgreSQL-based time-series capabilities |
| Cassandra | Distributed data storage |
| DynamoDB | Managed NoSQL database |
| Elasticsearch | Search and analytical indexing |

MySQL remains the primary database. Alternative databases will not be introduced without a justified requirement.

## 15. Application Security

### 15.1 Initial Security Technologies and Concepts

| Technology or Concept | Purpose |
|---|---|
| Spring Security | Application security framework |
| Security Filter Chain | Request security processing |
| AuthenticationManager | Authentication coordination |
| AuthenticationProvider | Authentication implementation |
| UserDetailsService | User identity retrieval where applicable |
| PasswordEncoder | Secure password verification |
| BCrypt | Candidate password hashing mechanism |
| SecurityContext | Current authentication information |
| Session Management | Authenticated user session lifecycle |
| Secure Cookies | Protected session identifier transport |
| HttpOnly | Reduce script access to session cookies |
| SameSite | Cookie cross-site behavior |
| CSRF Protection | Protect session-authenticated state-changing requests |
| RBAC | Role-based access control |
| Method Security | Service-level authorization |
| Input Validation | Reject invalid or unexpected input |
| Parameterized Queries | Reduce SQL injection risk |
| Output Encoding | Reduce injection vulnerabilities |
| Content Security Policy | Restrict browser resource execution |
| HTTPS and TLS | Protect data in transit |
| HSTS | Enforce HTTPS where appropriate |
| Rate Limiting | Control abusive request rates |
| Environment Variables | Externalized configuration |
| Secret Management | Protect sensitive credentials |
| Security Logging | Record relevant security events |
| Least Privilege | Restrict unnecessary permissions |
| Dependency Scanning | Identify vulnerable dependencies |
| OWASP Guidance | Secure application development practices |

Human users will initially authenticate using secure session-based authentication.

Simulator authentication will be separate from human user authentication. The exact machine-authentication mechanism will be established during security and API design.

### 15.2 Advanced, Alternative, and Supporting Security Technologies

| Technology | Potential Role |
|---|---|
| JWT | Token-based authentication architectures |
| OAuth 2.0 | Delegated authorization |
| OpenID Connect | Identity and authentication |
| Keycloak | Identity and access management |
| Auth0 | Managed identity services |
| SAML | Enterprise identity federation |
| MFA | Additional authentication factors |
| Mutual TLS | Certificate-based mutual authentication |
| HashiCorp Vault | Advanced secret management |
| OWASP ZAP | Recommended security testing tool |
| Trivy | Recommended dependency and container security scanning tool |

Security mechanisms will be selected according to the threat model rather than introduced solely to increase technology count.

## 16. Software Architecture and Design

### 16.1 Selected Architecture

EquipHealth will initially use a modular monolith with clear business-module boundaries.

The backend will organize related functionality into business modules with appropriate API, application-service, domain, and persistence responsibilities.

The approved module identifiers M01 through M25 will remain stable for requirements traceability.

The separate simulator is an external application and does not require the backend to adopt a microservices architecture.

### 16.2 Engineering Principles

- Object-oriented programming.
- SOLID principles.
- Separation of concerns.
- High cohesion and low coupling.
- Encapsulation and abstraction.
- Dependency inversion.
- Inversion of control.
- Dependency injection.
- DRY.
- KISS.
- YAGNI.
- Composition over inheritance where appropriate.
- Clear module boundaries.
- Explicit transaction ownership.
- Defensive programming.
- Consistent error handling.
- Maintainable naming and documentation.

### 16.3 Design Patterns and Concepts

| Pattern or Concept | Potential Application |
|---|---|
| MVC | Web application responsibilities |
| Repository | Data-access abstraction |
| DAO | Data-access implementation |
| Unit of Work | Coordinated persistence operations |
| DTO | API and application data transfer |
| Mapper | Object transformation |
| Factory | Controlled object creation |
| Builder | Complex object construction |
| Singleton | Controlled shared instance lifecycle |
| Adapter | External interface integration |
| Facade | Simplified module interface |
| Decorator | Additional behavior |
| Proxy | Controlled access and framework interception |
| Strategy | Interchangeable health evaluation algorithms |
| Observer | Event notification |
| State | Equipment and alert state transitions |
| Template Method | Reusable processing workflow |
| Chain of Responsibility | Request and validation processing |
| Entity | Domain identity |
| Value Object | Value-based domain representation |
| Aggregate | Consistency boundary |
| Domain Service | Domain-specific business operations |
| Gateway | External system abstraction |

Patterns will be applied only when they solve an identified design problem.

### 16.4 Architecture Documentation

- C4 context, container, and component diagrams.
- UML use-case diagrams.
- UML class diagrams.
- UML sequence diagrams.
- UML state diagrams.
- Entity-relationship diagrams.
- Data-flow diagrams.
- Deployment diagrams.
- Architecture decision records.
- API contracts.
- Requirements traceability information.

## 17. Testing and Quality Engineering

### 17.1 Testing Technologies

| Technology | Purpose | Classification |
|---|---|---|
| JUnit | Java unit testing | Core |
| Mockito | Test doubles and interaction verification | Core |
| AssertJ | Fluent assertions | Recommended |
| Spring Boot Test | Application integration testing | Core |
| MockMvc | Spring MVC endpoint testing | Core |
| Testcontainers | Integration tests using real service containers | Recommended |
| REST Assured | Automated REST API testing | Recommended |
| Postman | API development and manual testing | Recommended |
| Newman | Postman collection automation | Optional |
| Angular TestBed | Angular component and service testing | Core |
| Vitest | Candidate frontend test runner | Recommended |
| Jasmine and Karma | Alternative frontend testing tools | Alternative |
| Playwright | Browser end-to-end testing | Recommended |
| Selenium | Alternative browser automation | Alternative |
| Cypress | Alternative end-to-end testing | Alternative |
| JMeter | Candidate performance testing tool | Recommended |
| k6 | Alternative performance testing tool | Alternative |
| JaCoCo | Java test coverage measurement | Recommended |
| Checkstyle | Java coding-standard verification | Recommended |
| SpotBugs | Java static analysis | Recommended |
| PMD | Java static analysis | Optional |
| Spotless | Code formatting automation | Optional |
| SonarQube | Advanced code quality analysis | Advanced |
| ESLint | Frontend static analysis | Recommended |
| Prettier | Frontend formatting | Recommended |
| OWASP ZAP | Security testing | Recommended |
| Trivy | Container and dependency scanning | Recommended |

Exact test runner and plugin versions will be verified for compatibility.

### 17.2 Testing Scope

The application will address:

- Unit testing.
- Integration testing.
- Database integration testing.
- API contract and endpoint testing.
- Frontend component testing.
- End-to-end testing.
- Positive and negative scenarios.
- Boundary-value testing.
- Duplicate telemetry testing.
- Invalid-data testing.
- Connectivity failure testing.
- Alert lifecycle testing.
- Authentication and authorization testing.
- Regression testing.
- Accessibility testing.
- Responsive layout testing.
- Performance and load testing.
- Backup and recovery verification.
- User acceptance scenarios.

Test coverage percentages alone will not be treated as proof of software correctness.

## 18. Build and Dependency Management

### 18.1 Java Build Ecosystem

| Technology or Concept | Purpose |
|---|---|
| Apache Maven | Java build and dependency management |
| Maven Wrapper | Reproducible Maven execution |
| pom.xml | Maven project configuration |
| Maven Central | Public artifact repository |
| Local Maven Repository | Cached dependency artifacts |
| Maven Lifecycle | Standard build execution phases |
| Maven Compiler Plugin | Java compilation |
| Maven Resources Plugin | Resource processing |
| Maven Surefire Plugin | Unit test execution |
| Maven Failsafe Plugin | Integration test execution |
| Maven JAR Plugin | JAR packaging |
| Spring Boot Maven Plugin | Spring Boot executable packaging |
| Maven Enforcer Plugin | Build environment and dependency rules |
| Dependency Management | Dependency version coordination |
| BOM | Coordinated dependency version definitions |
| Maven Profiles | Environment-specific build configuration |

Maven Wrapper will be used where appropriate to standardize Maven execution.

Gradle and Ant are alternative Java build technologies.

### 18.2 Frontend Build Ecosystem

The frontend will use Node.js, npm, Angular CLI, TypeScript configuration, dependency lockfiles, and Angular production builds.

Yarn and pnpm are alternative package managers.

Frontend production artifacts will be served as static application resources unless a future requirement justifies a different rendering architecture.

## 19. Containerization

| Technology or Concept | Purpose |
|---|---|
| Docker Desktop | Local container development environment |
| Docker Engine | Container execution and management |
| Docker CLI | Container operations |
| Dockerfile | Container image build definition |
| Docker Images | Reproducible application packaging |
| Docker Containers | Isolated application execution |
| Docker Compose | Multi-container application configuration |
| Docker Volumes | Persistent data storage |
| Docker Networks | Container communication |
| Docker Registry | Container image distribution |
| Docker BuildKit | Image build engine |
| Multi-Stage Builds | Separate build and runtime stages |
| .dockerignore | Exclude unnecessary build-context files |
| OCI | Container image and runtime standards |
| containerd | Container lifecycle management foundations |
| runc | Low-level container runtime foundations |
| Linux Namespaces | Process and resource isolation |
| Linux cgroups | Resource control |
| Overlay Filesystems | Layered filesystem foundations |

The proposed local deployment topology contains:

- Angular frontend served by Nginx.
- Spring Boot backend.
- Independent Java simulator.
- MySQL database.
- Private application network.
- Persistent database storage.

Podman is an alternative container technology.

Kubernetes is an advanced orchestration option and is not required for the initial deployment.

## 20. CI/CD and DevOps

| Technology | Purpose |
|---|---|
| GitHub Actions | Build, test, and deployment automation |
| YAML | Workflow and infrastructure configuration |
| GitHub-Hosted Runners | Automated workflow execution |
| GitHub Secrets | Pipeline credential management |
| GitHub Environments | Deployment environment controls |
| GitHub Container Registry | Container image distribution |
| Docker BuildKit | Automated image builds |
| Semantic Versioning | Release version management |
| Conventional Commits | Consistent commit history |
| Dependabot | Dependency maintenance |
| Self-Hosted Runners | Optional custom execution infrastructure |
| Jenkins | Alternative CI/CD automation |
| GitLab CI/CD | Alternative CI/CD platform |
| Terraform | Advanced infrastructure automation |
| Ansible | Advanced configuration management |
| Helm | Advanced Kubernetes packaging |

The proposed delivery pipeline consists of:

    Source Change
        |
        v
    Dependency Resolution
        |
        v
    Compilation and Build
        |
        v
    Automated Testing
        |
        v
    Quality and Security Checks
        |
        v
    Application Packaging
        |
        v
    Container Image Build
        |
        v
    Image Publication
        |
        v
    Deployment
        |
        v
    Health and Smoke-Test Verification

Deployment will require successful applicable quality checks and appropriately protected credentials.

## 21. Cloud and Deployment

### 21.1 Initial Deployment Strategy

The core implementation milestone will use a suitable managed cloud hosting platform.

Railway is a candidate platform. Render is an alternative candidate.

The final provider will be selected after verifying:

- Java and container support.
- MySQL deployment compatibility.
- Persistent storage.
- Private networking.
- HTTPS support.
- Environment variable management.
- Resource limits.
- Database backup capabilities.
- Application availability.
- Deployment costs.
- Simulator execution requirements.

No cloud provider or paid subscription is approved solely by this document.

### 21.2 Infrastructure Technologies

| Technology | Purpose |
|---|---|
| Linux | Deployment operating environment |
| Nginx | Static resource serving and reverse proxy |
| DNS | Application hostname resolution |
| HTTPS | Secure application access |
| TLS Certificates | Secure endpoint identity |
| OpenSSL | TLS and cryptography tooling |
| Let's Encrypt | Certificate authority where appropriate |
| Certbot | Certificate management where appropriate |
| SSH | Secure remote administration |
| systemd | Linux service management foundations |
| Cloudflare | Optional DNS, CDN, and security services |
| Caddy | Alternative reverse proxy |
| Apache HTTP Server | Alternative web server |

Managed platforms may provide reverse proxy, certificate management, and infrastructure capabilities directly.

The preferred browser deployment is same-origin: static Angular resources and backend API routes share one public HTTPS origin. A reverse proxy or equivalent platform routing serves the frontend and forwards API requests. The simulator uses a separately authenticated ingestion interface. Database access remains private. Cookie settings, CSRF protection, and any required CORS configuration will be verified during security design. This topology is proposed and provider-dependent.

### 21.3 Alternative and Advanced Cloud Platforms

| Platform | Relevant Services |
|---|---|
| AWS | EC2, ECS, ECR, RDS, S3, CloudFront, Route 53 |
| Microsoft Azure | App Service, Container Apps, managed databases |
| Google Cloud | Cloud Run, Compute Engine, Cloud SQL |
| Vercel | Alternative frontend hosting |
| Netlify | Alternative frontend hosting |

The project does not require deployment to every cloud provider.

## 22. Logging, Monitoring, and Observability

Equipment monitoring and application observability are separate responsibilities.

Equipment monitoring concerns simulated semiconductor equipment.

Application observability concerns the behavior, reliability, and resource usage of EquipHealth itself.

| Technology | Purpose | Classification |
|---|---|---|
| SLF4J | Logging abstraction | Core |
| Logback | Logging implementation | Core |
| Structured JSON Logs | Machine-readable application logs | Recommended |
| Spring Boot Actuator | Application health and management endpoints | Core |
| Micrometer | Application metrics | Core |
| Uptime Monitoring | Availability verification | Recommended |
| Java Flight Recorder | JVM runtime diagnostics | Recommended |
| Java Mission Control | JVM diagnostic analysis | Recommended |
| Prometheus | Metrics collection | Advanced |
| Grafana | Operational dashboards | Advanced |
| Grafana Loki | Log aggregation | Advanced |
| OpenTelemetry | Observability instrumentation | Advanced |
| Jaeger | Distributed tracing | Advanced |
| Alertmanager | Operational alert routing | Advanced |
| Elastic Stack | Alternative logging and analytics platform | Alternative |

Operational monitoring may include:

- CPU and memory utilization.
- JVM heap and garbage collection.
- Thread counts.
- HTTP request latency.
- Request throughput.
- Error rates.
- Database connection-pool usage.
- Telemetry ingestion throughput.
- Rejected telemetry counts.
- Database storage growth.
- Application health.
- Application availability.

SLIs, SLOs, and SLAs are foundational operational engineering concepts.

Management endpoints and operational metrics must be appropriately protected.

## 23. Advanced Distributed Systems and Data Infrastructure

| Technology | Potential Future Responsibility |
|---|---|
| Apache Kafka | Event streaming |
| RabbitMQ | Message-oriented communication |
| Redis | Distributed caching and fast data access |
| Caffeine | In-process caching |
| Memcached | Alternative distributed caching |
| Mosquitto | MQTT broker |
| Spring for Apache Kafka | Kafka integration |
| Spring AMQP | AMQP integration |
| Resilience4j | Fault-tolerance patterns |
| Spring Cloud Gateway | API gateway |
| Service Discovery | Distributed service location |
| Kubernetes | Container orchestration |
| Helm | Kubernetes application packaging |
| Debezium | Change data capture |
| OpenTelemetry | Distributed observability |

Advanced architectural concepts include:

- Microservices.
- Service-oriented architecture.
- Event-driven architecture.
- Publish-subscribe communication.
- Asynchronous processing.
- Message ordering and delivery semantics.
- Idempotency.
- Backpressure.
- Retries and timeouts.
- Circuit breakers.
- Bulkheads.
- Transactional outbox.
- Saga patterns.
- Eventual consistency.
- Database replication.
- Partitioning and sharding.
- Load balancing.
- Distributed tracing.

These technologies are not mandatory for the initial modular monolith.

Their introduction must be justified by measurable requirements or clearly defined engineering experiments.

## 24. Statistical Analysis and Artificial Intelligence

| Technology | Potential Future Responsibility |
|---|---|
| Apache Commons Math | Java numerical and statistical processing |
| Python | Data science programming |
| NumPy | Numerical processing |
| pandas | Structured data analysis |
| SciPy | Scientific computing |
| scikit-learn | Machine learning |
| Matplotlib | Analytical visualization |
| Jupyter Notebook | Interactive experiments |
| TensorFlow | Optional deep learning |
| PyTorch | Optional deep learning |
| ONNX | Model exchange |
| ONNX Runtime | Model inference |
| MLflow | Model lifecycle management |
| FastAPI | Optional model-serving API |
| Spring AI | Optional AI application integration |

Potential analytical methods include:

- Descriptive statistics.
- Moving averages.
- Statistical process control.
- Z-score anomaly detection.
- Correlation analysis.
- Regression.
- Isolation Forest.
- Frequency-domain analysis.
- Time-series forecasting.
- Experimental predictive maintenance.

Deterministic health evaluation will precede statistical and machine learning approaches.

Synthetic datasets do not establish validated predictive performance for physical semiconductor equipment.

AI-assisted development tools may support implementation. Generated code must be understood, reviewed, tested, and verified before integration.

## 25. Technology Selection Rationale and Alternatives

| Responsibility | Selected Approach | Alternatives |
|---|---|---|
| Backend Language | Java | C#, Python, JavaScript, Go, C++ |
| Backend Framework | Spring Boot | ASP.NET Core, Django, FastAPI, Express, NestJS |
| Web Processing | Spring MVC | Spring WebFlux |
| Frontend Framework | Angular | React, Vue, Svelte |
| Frontend State | Signals and RxJS | NgRx |
| Relational Database | MySQL | PostgreSQL, SQL Server, Oracle Database |
| Persistence | JPA and Hibernate | MyBatis, jOOQ, direct JDBC |
| Java Build | Maven | Gradle, Ant |
| Frontend Package Manager | npm | Yarn, pnpm |
| Visualization | Chart.js | D3.js, ECharts, Plotly |
| API Style | REST-style HTTP JSON APIs | GraphQL, RPC, gRPC |
| Initial Dashboard Updates | HTTP Polling | SSE, WebSocket |
| User Authentication | Spring Security Sessions | Token-based and external identity systems |
| Application Architecture | Modular Monolith | Microservices |
| Containerization | Docker | Podman |
| CI/CD | GitHub Actions | Jenkins, GitLab CI/CD |
| Cloud Deployment | Managed PaaS | AWS, Azure, Google Cloud |
| Reverse Proxy | Nginx | Caddy, Apache HTTP Server |
| Initial Observability | Actuator and Micrometer | Advanced observability platforms |

### 25.1 Java and Spring Boot

Java provides a mature object-oriented ecosystem, strong typing, concurrency support, extensive libraries, and established enterprise application development practices.

Spring Boot provides application configuration, dependency integration, web infrastructure, persistence integration, security integration, and operational capabilities.

The main trade-offs include framework complexity, runtime resource consumption, and the need to understand underlying abstractions.

### 25.2 Angular and TypeScript

Angular provides structured application architecture, dependency injection, routing, form management, reactive programming, and integrated development tooling.

TypeScript supports compile-time type checking and maintainable application interfaces.

The main trade-offs include framework learning complexity and the need to manage frontend application state and rendering carefully.

### 25.3 MySQL and InnoDB

MySQL provides relational data modeling, transactions, constraints, indexing, and established database tooling.

InnoDB supports transactional storage and concurrency mechanisms appropriate for the initial application.

Telemetry retention, indexing, write throughput, and historical query performance must be evaluated as data volume increases.

### 25.4 Modular Monolith

A modular monolith reduces initial deployment complexity while supporting explicit business-module boundaries.

It avoids premature distributed-system overhead.

Module extraction may be evaluated later when independent scaling, deployment, or operational requirements justify it.

### 25.5 REST-style APIs and HTTP Polling

Resource-oriented HTTP APIs provide a widely understood interface design. Server-side authentication sessions mean the application does not claim strict REST statelessness.

HTTP polling provides a straightforward initial dashboard refresh mechanism.

Polling can generate unnecessary requests and introduce update latency. Server-push communication may address these limitations in subsequent internal milestones.

### 25.6 Chart.js

Chart.js provides suitable initial charts for equipment telemetry and monitoring dashboards.

D3.js remains a future option for more specialized and highly customized visualization requirements.

### 25.7 Maven and Docker

Maven provides structured Java builds and dependency management.

Docker supports reproducible application packaging and deployment environments.

Both require explicit configuration, compatible dependencies, and appropriate security practices.

## 26. Representative Application Execution Flow

### 26.1 Telemetry Ingestion

```mermaid
flowchart TD
    S[Java equipment simulator] --> R[Authenticated HTTP JSON request]
    R --> T[Tomcat and servlet infrastructure]
    T --> F[Spring Security filter chain]
    F --> M[Spring MVC deserialization and request validation]
    M --> B[Application service]
    subgraph TX[Candidate application transaction]
        V[Validate equipment and sensor references] --> I[Check reading identity and enforce duplicate protection]
        I --> P[Persist accepted telemetry]
        P --> H[Evaluate health rules]
        H --> A[Update health and alert records]
    end
    B --> V
    A --> C[Commit on success]
    TX -. Transactional failure .-> X[Rollback]
    C --> O[HTTP response]
    X --> E[Controlled error response]
```

Persistence operations use Spring Data JPA, Hibernate, HikariCP, JDBC, and MySQL InnoDB. The diagram is a candidate synchronous design; database constraints must enforce duplicate protection under concurrency. Exact transaction boundaries, duplicate response behavior, persistence ordering, and consistency policies remain subject to design review.

### 26.2 Dashboard Retrieval

    Authorized User
        |
        v
    Angular User Interface
        |
        v
    Angular HttpClient
        |
        v
    Authenticated HTTP JSON API Request
        |
        v
    Spring Security and Spring MVC
        |
        v
    Application Service
        |
        v
    Persistence Layer and MySQL
        |
        v
    Response DTO and JSON Serialization
        |
        v
    Angular Reactive State
        |
        v
    Dashboard Components and Chart.js
        |
        v
    Browser Rendering

The browser and simulator communicate with backend APIs rather than directly accessing the database.

## 27. Milestone-to-Technology Alignment

| Internal milestone | Technology Focus |
|---|---|
| Group 1 | Java, Spring Boot, Angular, MySQL, REST-style HTTP APIs, HTTP polling, Chart.js, Spring Security, Maven, Git, testing, Docker, CI/CD, deployment, basic observability |
| Group 2 | Advanced diagnostics, maintenance workflows, reliability analytics, reports, comprehensive auditing, SSE, specialized visualization |
| Group 3 | Statistical anomaly detection, data science, experimental predictive maintenance, machine learning |
| Group 4 | Industrial communication experiments, messaging infrastructure, distributed processing, orchestration, distributed observability |

Essential security, validation, testing, logging, performance evaluation, documentation, and deployment practices apply from Group 1.

Technology adoption must preserve the approved application module roadmap.

## 28. Engineering Standards

The project will establish and maintain:

- UTF-8 source code and documentation.
- Consistent source formatting.
- Explicit dependency versions and reproducible builds.
- Appropriate dependency and license review.
- Clear package and module naming.
- Documented API contracts.
- Validated input and controlled error responses.
- Database constraints and version-controlled migrations.
- Secure credential management.
- Appropriate transaction boundaries.
- UTC-based timestamp handling.
- Automated functional and integration tests.
- Responsive and accessible user interfaces.
- Structured logging and protected operational endpoints.
- Version-controlled configuration templates.
- Meaningful commit messages.
- Requirements traceability.
- Architecture decision records.
- Deployment and recovery instructions.

Detailed coding standards will be refined during implementation.

## 29. Development and Build Prerequisites

Local development requires compatible Java LTS, Node.js, npm and Git tooling. Maven may be supplied by the Maven Wrapper, Angular CLI by project-local npm dependencies, and MySQL by a local installation, container or suitable remote instance. Container-based workflows require compatible container tooling. IDEs and editors are developer preferences rather than runtime dependencies.

## 30. Compatibility and Version Governance

Exact supported versions will be established through compatibility checks and recorded in the development setup guide and build configuration. Maven dependency management and npm lockfiles will support reproducible dependency resolution. Installation and execution instructions will describe reproducible project prerequisites.

## 31. Official Technical References

| Technology | Official Reference |
|---|---|
| Java | https://dev.java/ |
| OpenJDK | https://openjdk.org/ |
| Maven | https://maven.apache.org/ |
| Git | https://git-scm.com/ |
| GitHub | https://docs.github.com/ |
| Node.js | https://nodejs.org/ |
| npm | https://docs.npmjs.com/ |
| TypeScript | https://www.typescriptlang.org/ |
| Angular | https://angular.dev/ |
| Angular Material | https://material.angular.dev/ |
| RxJS | https://rxjs.dev/ |
| Chart.js | https://www.chartjs.org/ |
| D3.js | https://d3js.org/ |
| Spring | https://spring.io/ |
| Spring Initializr | https://start.spring.io/ |
| Jakarta EE | https://jakarta.ee/ |
| Hibernate | https://hibernate.org/ |
| MySQL | https://dev.mysql.com/ |
| Flyway | https://documentation.red-gate.com/flyway |
| OpenAPI | https://spec.openapis.org/ |
| Swagger | https://swagger.io/ |
| JUnit | https://junit.org/ |
| Mockito | https://site.mockito.org/ |
| Testcontainers | https://testcontainers.com/ |
| Playwright | https://playwright.dev/ |
| Postman | https://learning.postman.com/ |
| Docker | https://docs.docker.com/ |
| Nginx | https://nginx.org/ |
| Kubernetes | https://kubernetes.io/ |
| Kafka | https://kafka.apache.org/ |
| Redis | https://redis.io/ |
| Prometheus | https://prometheus.io/ |
| Grafana | https://grafana.com/ |
| OpenTelemetry | https://opentelemetry.io/ |
| OWASP | https://owasp.org/ |
| SEMI | https://www.semi.org/ |
| OPC Foundation | https://opcfoundation.org/ |

Version-specific documentation and compatibility matrices must be consulted during technology configuration.

## 32. Technology Governance and Limitations

Changes to the selected technology baseline require evaluation of:

- Related application requirements.
- Architectural impact.
- Security impact.
- Compatibility.
- Performance implications.
- Development and maintenance effort.
- Deployment requirements.
- Licensing.
- Operational cost.
- Testing implications.
- Alternative solutions.

Significant technology changes will be recorded in architecture decision records.

This document does not claim that every listed technology is implemented, installed, or required by the core implementation milestone.

Advanced technologies and alternatives constitute an engineering evaluation roadmap.

The technology inventory is not an exhaustive dependency manifest. Exact direct and transitive dependencies will be established by the implemented Maven and npm projects.

The root README should summarize the actual implemented stack, verified capabilities, and links to detailed engineering documents. Planned and implemented capabilities must remain distinguishable.

## 33. Conclusion

EquipHealth will use a Java and Spring Boot backend, an Angular and TypeScript frontend, a MySQL relational database, an independent Java equipment simulator, and a modular monolith architecture.

The application will use authenticated REST-style HTTP interfaces, initial HTTP polling, responsive visualization, automated testing, version-controlled database migrations, containerization, CI/CD, and managed cloud deployment.

Advanced industrial communication, custom visualization, distributed processing, and predictive analytics will be introduced incrementally when justified.

The technology stack provides a foundation for developing and demonstrating professional full-stack software engineering capabilities within an independent semiconductor equipment monitoring project.

## 34. Revision History

| Version | Description |
|---|---|
| 1.0 | Initial comprehensive technology stack and engineering standards prepared for review. |
| 1.1 | Refined technical terminology, consistency, and documentation organization. |
| 1.2 | Refined API terminology and technology governance. |

| 1.3 | Align all 25 modules to one complete public delivery target; retain internal implementation sequence. |


Revision 1.4 synchronizes the complete delivery baseline and approved advanced technology choices.

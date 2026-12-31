# Architecture overview

Status: Agreed, 30 December 2026

Hosil Bozor is one mobile app, one new backend and one database. The backend is divided into modules, so Logistics and Farm can connect later without a rewrite.

```mermaid
flowchart LR
    App[Mobile app: Flutter] -->|HTTPS| API[Backend: Java and Spring Boot]
    Staff[Hosil staff] -->|Browser| Admin[Staff admin: Thymeleaf]
    Admin --- API
    API --> DB[(PostgreSQL)]
    API --> Files[Photo storage]
    API --> Codes[Sign-in codes: Telegram Gateway]
    API --> Bot[Order messages: Telegram bot]
    API --> Push[Push notifications]
```

## Tools

| Part | Proposed tool | Reason |
| --- | --- | --- |
| Mobile app | Flutter | One codebase for Android and iPhone, and earlier shared packages may be reused |
| Backend | Java 25 and Spring Boot 4.2 | Familiar language, with a supported framework |
| Database | PostgreSQL with Flyway | Reliable transactions, with every database change recorded |
| Staff admin | Thymeleaf, inside the backend | No separate web app to build and host |
| Photos | A folder for now, S3-compatible storage once hosting is chosen | Keeps large files out of the database |
| Sign-in codes | Telegram Gateway, with SMS later | Low cost, and no bot to start |
| Order messages | A Telegram bot | Free, and farmers already use Telegram |
| Push, later | Firebase Cloud Messaging | Covers Android and iPhone |
| Local setup | Docker Compose | Starts the backend and database together |
| Tests | JUnit and Testcontainers | Checks orders and stock against a real PostgreSQL database |

Spring Boot 4.2 is [supported until 31 December 2027](https://endoflife.date/spring-boot) and works with Java 17 to 27.

## Backend modules

| Module | Owns |
| --- | --- |
| `identity` | People, phone sign-in, sessions and roles |
| `business` | Buyer business profiles |
| `farm` | Farm profiles, members and verification |
| `catalog` | Categories, listings, photos and stock |
| `order` | Orders, their history and reviews |
| `delivery` | Handover method, places and delivery states |
| `notification` | Telegram messages, and later push messages |
| `support` | Complaints and staff actions |

A module changes another module's data only through that module's public service. For example, `order` asks `catalog` to reserve stock and never edits a listing itself.

## Using the earlier Hosil code

The backend is written new. The earlier [Hosil_Backend](https://github.com/AsilbekAsqarov17/Hosil_Backend) is only a reference. No old backend code is copied without a decision to do so.

| Learn from the earlier backend | Do differently |
| --- | --- |
| Locks stock while an order is placed | Allow direct bulk orders without a negotiated offer |
| Uses a key to stop repeated orders | Link orders to a buyer business, not only a person |
| Keeps a history of every order state | Do not end a reservation at a payment deadline, because people pay on handover |
| Tests against PostgreSQL | Send sign-in codes through Telegram Gateway, so nobody has to start a bot |
| | Leave out leasing, crop diagnosis and online payment |

For the app, check these earlier Flutter packages one by one: `hosil_design_system`, `hosil_shared_models` and `hosil_api_client`. The API package will need changes for the new backend.

## Connecting the other Hosil apps

| Later app | Connects through | Prepared now |
| --- | --- | --- |
| Hosil Logistics | `delivery` | Each delivery has its own ID, places, weight and state |
| Hosil Farm | `farm` and `catalog` | A listing can hold an outside harvest reference |
| All Hosil apps | `identity` | One Hosil account can hold several roles |

Important changes, such as an accepted order, are saved to an events table in the same transaction. Later apps can receive them without changing the order code.

## Environments

| Environment | Purpose |
| --- | --- |
| Local | Development on a computer, with made-up data |
| Staging | Trial builds and testing |
| Production | Real users, with daily database backups and a tested restore |

Hosting is not chosen. Where personal data may be stored is still [a legal question](../startup/legal-checklist.md).

## Security basics

- Never copy secrets from the earlier repositories. Replace any that were ever committed.
- Sign-in codes expire after a few minutes, are stored only as hashes and have a limit on attempts and requests.
- Every request checks that the person owns the farm, listing or order.
- Phone numbers are hidden until an order links the buyer and farmer.
- Secrets stay in environment variables and are never committed.
- Staff accounts need a second sign-in step.
- Photos are checked for type and size, then saved as new files, which removes location data.

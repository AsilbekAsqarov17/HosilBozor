# Hosil Bozor backend

Java 25, Spring Boot and PostgreSQL. So far it has phone sign-in, farms, produce listings with photos, search, buyer businesses and direct bulk orders.

## Run it on your computer

You need [JDK 25](https://adoptium.net/) and [Docker Desktop](https://www.docker.com/products/docker-desktop/). Run these in this folder:

```
docker compose up -d
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=local"
```

On Mac or Linux, use `./mvnw` in place of `.\mvnw.cmd`. Then open http://localhost:8080/api/v1/categories to check that it works.

No message is sent from your computer. The sign-in code appears in the backend's log. To try real Telegram codes, set `HOSIL_TELEGRAM_TOKEN` before starting. Codes to your own Telegram number are free.

People can also hear about their orders from a Telegram bot. To try it, make a bot with [@BotFather](https://t.me/BotFather) and set `HOSIL_BOT_TOKEN` to its token before starting. Then choose "Telegramni ulash" in the app's account tab. Without the token, the app hides this. Anyone with the token can write as the bot, so keep it out of Git and chats.

To fill the market with made-up farms and produce, run this once while the backend is running:

```
docker compose exec postgres psql -U hosil -d hosil_bozor -f /sample-data.sql
```

The sample farms belong to `+998000000001`. Sign in with that number to accept their orders. With the `local` profile, the app can also run in a browser on this computer. Photos are kept in the `uploads` folder here, which Git ignores.

To try staff actions, sign in once, change your role, then sign in again:

```
docker compose exec postgres psql -U hosil -d hosil_bozor -c "UPDATE app_user SET role = 'STAFF' WHERE phone = '+998901234567'"
```

## Test it

```
.\mvnw.cmd test
```

Docker must be running, because the tests use a real PostgreSQL database.

## Where things are

| Package | Holds |
| --- | --- |
| `identity` | People, sign-in codes, sessions and access rules |
| `farm` | Farms, members and staff review |
| `catalog` | Categories, listings, photos, search and stock |
| `business` | Buyer business profiles |
| `order` | Orders, their history and the 24-hour answer limit |
| `delivery` | Pickup or farmer delivery, and its state |
| `shared` | Errors, regions and other small helpers |

Classes in an `internal` package belong to that module alone. A test fails if another module uses them. Database changes go in new files under `src/main/resources/db/migration`. Never edit a file that has already run on a server.

## Before running on a server

- Set `HOSIL_DB_URL`, `HOSIL_DB_USER`, `HOSIL_DB_PASSWORD` and `HOSIL_AUTH_SECRET`. The secret must be random and at least 32 bytes long.
- Set `HOSIL_TELEGRAM_TOKEN` to the token from [Telegram Gateway](https://gateway.telegram.org), and add funds there. Without it, the backend does not start outside the `local` profile. For SMS, add another `CodeSender`.
- Set `HOSIL_BOT_TOKEN` to the token of the Hosil bot. Use another bot on your own computer, because Telegram lets only one running backend listen to a bot.
- Set `HOSIL_PHOTO_FOLDER` to a folder that stays when the server is replaced, and back it up together with the database. For hosted photo storage, add another `PhotoStore`.
- Behind a proxy, allow uploads of 11 MB and set `server.forward-headers-strategy` so limits use each person's own address, and make sure the proxy replaces any forwarded headers people send.
- Add a second sign-in step for staff. It is not built yet.

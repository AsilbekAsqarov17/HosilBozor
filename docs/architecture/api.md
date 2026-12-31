# API

Status: Agreed, 30 December 2026

The mobile app uses JSON over HTTPS under `/api/v1`. The backend will generate an OpenAPI description, which becomes the exact reference.

| Method and path | Use | Who |
| --- | --- | --- |
| `POST /auth/otp/request` | Request a code in Telegram | Anyone, limited |
| `POST /auth/otp/verify` | Exchange the code for tokens | Anyone, limited |
| `POST /auth/token/refresh`, `POST /auth/logout` | Session | Signed in |
| `GET, PATCH /me` | See or change the profile | Signed in |
| `POST, GET /businesses`, `GET, PATCH /businesses/{id}` | Buyer business profiles | Owner |
| `POST /farms`, `GET, PATCH /farms/{id}` | Farm profile | Anyone to see, members to change |
| `GET /categories` | List product categories | Anyone |
| `GET /listings`, `GET /listings/{id}` | Search, filter and see produce | Anyone |
| `POST /listings`, `PATCH /listings/{id}` | Add or change produce | Farm member |
| `GET /me/farms`, `GET /farms/{id}/listings` | My farms and all their listings | Farm member |
| `POST /listings/{id}/photos` | Add a photo, up to 5 | Farm member |
| `DELETE /listings/{id}/photos/{photoId}` | Remove a photo | Farm member |
| `GET /photos/{id}`, `GET /photos/{id}/small` | A photo as JPEG, large or small | Everyone |
| `POST /orders` | Place a direct bulk order | Business owner |
| `GET /orders?as=BUYER` or `as=FARM`, `GET /orders/{id}` | My orders, as buyer or seller | Its buyer or farm |
| `POST /orders/{id}/accept`, `POST /orders/{id}/decline` | Answer an order | Farm |
| `POST /orders/{id}/cancel` | Cancel with a reason | Buyer or farm |
| `POST /orders/{id}/ready`, `POST /orders/{id}/dispatch` | Mark ready for pickup or on the way | Farm |
| `POST /orders/{id}/receive` | Confirm receipt | Buyer |
| `POST /orders/{id}/review` | Rate the farm | Buyer |
| `POST /orders/{id}/complaints` | Report a problem | Buyer or farm |
| `GET /me/telegram`, `DELETE /me/telegram` | Whether Telegram messages are on, and turning them off | Signed in |
| `POST /me/telegram/invite` | A link to the bot that turns them on | Signed in |
| `POST /devices` | Register for push notifications | Signed in |

Staff use these paths until the staff admin is built:

| Method and path | Use |
| --- | --- |
| `GET /staff/farms?status=PENDING` | Farms waiting for review |
| `POST /staff/farms/{id}/verify`, `POST /staff/farms/{id}/reject` | Review a farm |
| `POST /staff/listings/{id}/hide`, `POST /staff/listings/{id}/unhide` | Hide or return a listing |

**Built so far:** sign-in, profile, farms, categories, listings, photos, businesses, orders with delivery steps, Telegram messages about orders, and the staff paths above. Reviews, complaints and push notifications are next.

## Rules

- State changes use named actions. The app cannot set an order's state directly.
- `POST /orders` needs an `Idempotency-Key` header holding a new UUID for each order. A retry sends the same key, so it creates one order.
- `POST /orders` sends the price the buyer saw. If it has changed, the answer is `price_changed`.
- `PATCH /listings/{id}` needs the listing's `version` when it changes `availableKg`. If stock or details changed since, the answer is `conflict` and the app reloads the listing.
- `POST /listings/{id}/photos` takes a form with the file in `photo`, JPEG or PNG up to 10 MB. It needs an `Idempotency-Key` header, like an order.
- A listing's `photos` holds photo ids in order. The first one is shown in the market.
- Lists are returned in pages.
- The link from `POST /me/telegram/invite` works once, for 15 minutes. If `available` is false, the app hides Telegram messages.
- If `POST /auth/otp/request` answers `telegram_not_found`, the number cannot get codes in Telegram. If it answers `code_not_sent`, the person can try again after a minute.
- The server calculates every total.
- The app sends `Accept-Language: uz` or `ru`.

Errors have a fixed code for the app and a message for the person:

```json
{
  "code": "not_enough_stock",
  "message": "Only 300 kg is left.",
  "fields": {}
}
```

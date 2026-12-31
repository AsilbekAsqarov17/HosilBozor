# Data model

Status: Agreed, 30 December 2026

```mermaid
erDiagram
    APP_USER ||--o{ FARM_MEMBER : joins
    FARM ||--|{ FARM_MEMBER : has
    APP_USER ||--o{ BUSINESS : buys_for
    FARM ||--o{ LISTING : sells
    CATEGORY ||--o{ LISTING : groups
    LISTING ||--o{ LISTING_PHOTO : shows
    BUSINESS ||--o{ PURCHASE_ORDER : places
    LISTING ||--o{ PURCHASE_ORDER : receives
    PURCHASE_ORDER ||--|| STOCK_RESERVATION : holds
    PURCHASE_ORDER ||--|| DELIVERY : has
    PURCHASE_ORDER ||--o{ ORDER_EVENT : records
    PURCHASE_ORDER ||--o| REVIEW : gets
    PURCHASE_ORDER ||--o{ COMPLAINT : may_have
```

An order covers one listing in the first version. A buyer who needs two products places two orders.

| Table | Main fields |
| --- | --- |
| `app_user` | id, phone, name, language, role, active |
| `sign_in_code` | id, phone, hashed code, attempts, expiry |
| `refresh_token` | id, person, session, hashed token, expiry |
| `business` | id, owner, name, type, region, address |
| `farm` | id, name, region, district, pickup point, verification state |
| `farm_member` | farm, user, role |
| `category` | id, parent, name in Uzbek, name in Russian |
| `listing` | id, farm, category, title, price per kg, available kg, minimum kg, step kg, harvest time, state, external harvest reference |
| `listing_photo` | id, listing, position, repeat key. The files are named after the id |
| `purchase_order` | id, business, farm, listing, product name, quantity, price per kg, total, state, answer deadline, person, repeat key |
| `stock_reservation` | order, listing, quantity, state |
| `delivery` | id, order, method, pickup place, destination, weight, state, provider |
| `order_event` | id, order, side, person, change, reason, time |
| `review` | order, rating, comment |
| `complaint` | id, order, person, reason, state, outcome |
| `telegram_link` | person, chat, time |
| `telegram_invite` | person, hashed code, expiry |
| `telegram_message` | id, person, text, tries, next try, created time. Deleted once sent |
| `outbox_event` | id, event type, data, created time, sent time |

## Rules

1. IDs are UUIDs, so records from different Hosil apps do not clash.
2. Money and weight use exact decimals, never floating-point numbers. The app shows whole so‘m.
3. An order keeps the product name and price from when it was placed.
4. Placing an order locks the listing and reserves stock in one transaction.
5. Declining, cancelling or expiry returns the stock in one transaction, and only once.
6. An accepted order has no payment deadline, because people pay on handover.
7. Every state change is added to `order_event` and never edited.
8. A review is allowed only after an order is completed, and only by its buyer.
9. Times are stored in UTC and shown in Tashkent time.
10. A deleted account has its personal details removed, subject to any legal duty to keep records.

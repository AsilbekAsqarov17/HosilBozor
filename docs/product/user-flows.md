# User flows

Status: Proposed

The [clickable screens](https://claude.ai/artifact/7SqVHn9AduYFeteKsRNAfz) show the buyer and farmer flows with made-up data. The link is private to Asilbek unless shared.

## Buyer

1. Opens the market and browses without signing in.
2. Filters by product or region and opens a listing.
3. Chooses a quantity at or above the minimum, then pickup or farmer delivery.
4. Signs in by phone number if needed, then places the order.
5. Sees "Waiting for farmer" and can call the farmer.
6. Pays the farmer directly on handover, then confirms that the produce was received.
7. Rates the farm.

## Farmer

1. Signs in and creates a farm profile.
2. Adds produce. It appears in the market once staff have verified the farm.
3. Gets a notification for a new order, then accepts or declines it.
4. Marks the order ready for pickup or on the way.
5. Sees the order close when the buyer confirms receipt.

## Staff

1. Checks new farms and marks them verified or rejected, with a reason.
2. Hides a listing that breaks the rules.
3. Opens a complaint, sees the order history and records the outcome.

## Order and delivery states

An order and its delivery have separate states. This lets Hosil Logistics take over delivery later.

```mermaid
stateDiagram-v2
    [*] --> placed
    placed --> accepted: farmer accepts
    placed --> declined: farmer declines
    placed --> cancelled: buyer cancels
    placed --> expired: no answer in 24 hours
    accepted --> cancelled: either side cancels, with a reason
    accepted --> completed: buyer confirms receipt
```

| Delivery state | Meaning |
| --- | --- |
| `pending` | The order is accepted, but the produce is not ready |
| `ready_for_pickup` | The buyer can collect it |
| `on_the_way` | The farmer is delivering it |
| `handed_over` | The buyer confirmed receipt |

The 24-hour limit is a starting guess to test in the trial.

## Cases the app must handle

| Case | What happens |
| --- | --- |
| Another buyer orders the last stock first | The second order is refused, and the app shows what is left |
| The price changes after ordering | The order keeps the price shown when it was placed |
| The buyer never confirms receipt | A reminder is sent, then staff can close the order |
| Order is declined, cancelled or expires | The reserved stock returns to the listing |
| A listing is hidden by staff | Existing orders continue, but new orders are blocked |

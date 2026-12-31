# Design system

Status: Proposed

The main green and the typeface are agreed, and come from the earlier Hosil design system. All Hosil apps share them. The clickable screens still show an older, darker green and the Onest typeface. Follow them for layout, and this page for color and type.

The app should feel clear and practical. Produce, price, quantity and location come before decoration.

## Colors

| Name | Value | Use |
| --- | --- | --- |
| Hosil green | `#2E7D32` | Main buttons, selected tab, market header |
| Ink | `#16211B` | Main text |
| Quiet text | `#55645B` | Supporting text |
| Leaf wash | `#EEF4EF` | Grouped details |
| Selected wash | `#E4F0E7` | Selected choice |
| Line | `#E3E9E4` | List dividers |
| Field border | `#87958C` | Inputs |
| Apricot | `#F2A03D` | Ratings and focus outline, never small text |
| Problem red | `#A8351F` | Errors, decline and cancel |
| White | `#FFFFFF` | Page background |

Color never carries meaning alone. A status always has words.

Text on Hosil green is white. Text on the selected wash is Ink, because green on it is slightly too faint for small text. On a green background the focus outline is white, because Apricot does not stand out enough there.

## Type and spacing

The typeface is Inter, which supports Latin and Cyrillic.

| Style | Size | Weight |
| --- | --- | --- |
| Screen title | 27 | 700 |
| Price | 17 to 20 | 700 |
| Item title | 16 | 600 |
| Body | 15 | 400 |
| Supporting text | 13 | 400 |

Spacing uses 4, 8, 12, 16, 20 and 24. Screen margins are 20. Main buttons are 52 high, and every touch area is at least 48 by 48.

## Components

| Component | Rule |
| --- | --- |
| Main button | One per screen, named after its action, such as "Place order" |
| Listing row | Photo, product, price per kg, verified farm, region, stock, minimum order and harvest date |
| Photo | The product's drawing takes its place when there is none |
| Quantity control | Starts at the minimum and cannot pass available stock |
| Status label | Uses the same words for the buyer, farmer and staff |
| Empty screen | Says what is missing and offers one next step |
| Error | Says what happened and how to fix it, beside the field when possible |

## Wording

- Use short, everyday words in Uzbek and Russian.
- Show prices with spaces, such as `5 500 so‘m`, and always include "per kg".
- Have a fluent speaker check both languages before the trial.
- Leave room for Russian text, which is often longer.

## Main navigation

| Buying | Selling |
| --- | --- |
| Market, Orders, Account | Orders, My produce, Account |

A person changes between buying and selling in Account.

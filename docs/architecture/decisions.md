# Decisions

| No. | Decision | Status | Reason |
| --- | --- | --- | --- |
| 1 | Build Hosil Bozor before Logistics and Farm | Agreed, 30 December 2026 | Asilbek's direction |
| 2 | Focus on businesses buying in bulk | Agreed, 30 December 2026 | Larger orders can work with pickup before Logistics exists |
| 3 | Launch as a mobile app, with Android tested first | Agreed, 30 December 2026 | Android had [83.5% of mobile use](https://gs.statcounter.com/os-market-share/mobile-/uzbekistan) in Uzbekistan in November 2026 |
| 4 | Settle documents before app coding | Agreed, 30 December 2026 | Asilbek's direction |
| 5 | Write a new Java backend and use Flutter for the app | Agreed, 30 December 2026 | Asilbek's direction. The earlier backend is a reference only |
| 6 | Use one backend divided into modules | Agreed, 30 December 2026 | Simpler to build and run than several services |
| 7 | Add direct bulk orders without negotiation | Agreed, 30 December 2026 | Fewer steps for the first version. The earlier backend accepts produce orders only after an agreed offer |
| 8 | Start with direct payment on handover | Agreed, 30 December 2026 | The trial can test demand before payment work begins |
| 9 | Keep mobile app and backend in one repository | Agreed, 30 December 2026 | Matches the folders Asilbek created |
| 10 | Build the staff admin inside the backend with Thymeleaf | Agreed, 30 December 2026 | Avoids a separate web app, and was already the plan in the earlier documents |
| 11 | Use Spring Boot 4.2, Java 25 and PostgreSQL | Agreed, 30 December 2026 | Asilbek chose Java. The versions were agreed with the architecture |
| 12 | Keep delivery separate from orders | Agreed, 30 December 2026 | Hosil Logistics can take it over later |
| 13 | Refuse an order if the price changed since the buyer saw it | Agreed, 30 December 2026 | Nobody pays a price they did not see |
| 14 | Require the newest listing version to change its stock | Agreed, 30 December 2026 | A farmer's old screen could overwrite stock reserved by an order |
| 15 | Refuse orders from a person's own farm | Agreed, 30 December 2026 | Prevents made-up orders and reviews |
| 16 | Allow 10 unanswered orders per person | Agreed, 30 December 2026 | Nobody can lock up stock for free. Test the number in the trial |
| 17 | Send sign-in codes through Telegram Gateway, and add SMS as a backup before the public launch | Agreed, 30 December 2026 | Asilbek's direction. It costs less than SMS, and nobody has to start a bot |
| 18 | Use the earlier Hosil green, `#2E7D32`, and the Inter typeface | Agreed, 30 December 2026 | Asilbek's direction. All Hosil apps share one look |
| 19 | Tell people about their orders through a Telegram bot first, and add phone notifications later | Agreed, 31 December 2026 | Asilbek's direction. Farmers already use Telegram to sign in |

The earlier repository has its own [decision register](https://github.com/AsilbekAsqarov17/Hosil_Backend/blob/feature/bozor-order-flow/docs/decision_register.md). Where it differs, this page applies to Hosil Bozor.

Add a new row when a decision changes. Do not rewrite an agreed row.

# Decisions

| No. | Decision | Status | Reason |
| --- | --- | --- | --- |
| 1 | Build Hosil Bozor before Logistics and Farm | Agreed, 30 December 2026 | Asilbek's direction |
| 2 | Focus on businesses buying in bulk | Agreed, 30 December 2026 | Larger orders can work with pickup before Logistics exists |
| 3 | Launch as a mobile app, with Android tested first | Agreed, 30 December 2026 | Android had [83.5% of mobile use](https://gs.statcounter.com/os-market-share/mobile-/uzbekistan) in Uzbekistan in November 2026 |
| 4 | Settle documents before app coding | Agreed, 30 December 2026 | Asilbek's direction |
| 5 | Write a new Java backend and use Flutter for the app | Agreed, 30 December 2026 | Asilbek's direction. Using the earlier backend only as a reference is still a proposal |
| 6 | Use one backend divided into modules | Proposed | Simpler to build and run than several services |
| 7 | Add direct bulk orders without negotiation | Proposed | Fewer steps for the first version. The earlier backend accepts produce orders only after an agreed offer |
| 8 | Start with direct payment on handover | Proposed | The trial can test demand before payment work begins |
| 9 | Keep mobile app and backend in one repository | Agreed, 30 December 2026 | Matches the folders Asilbek created |
| 10 | Build the staff admin inside the backend with Thymeleaf | Proposed | Avoids a separate web app, and was already the plan in the earlier documents |
| 11 | Use Spring Boot 4.2, Java 25 and PostgreSQL | Proposed | Asilbek chose Java. The framework and versions are a recommendation |
| 12 | Keep delivery separate from orders | Proposed | Hosil Logistics can take it over later |

The earlier repository has its own [decision register](https://github.com/AsilbekAsqarov17/Hosil_Backend/blob/feature/bozor-order-flow/docs/decision_register.md). Where it differs, this page applies to Hosil Bozor.

Add a new row when a decision changes. Do not rewrite an agreed row.

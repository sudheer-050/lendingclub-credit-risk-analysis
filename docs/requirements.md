# LendingClub Credit Risk Analysis: Requirements

## 1. Credit risk dashboard

### Audience
The credit risk manager and the loan policy team. They set approval rules and interest rates for each loan grade, and they review portfolio risk every month.

### Main question
Which loans are most likely to default, and does the interest rate charged on each grade cover that risk?

### KPIs
1. **Default rate:** share of finished loans (Fully Paid or Charged Off) that were charged off or defaulted. Shown by grade, term, purpose and issue year. Current loans are left out because their outcome isn't known yet.
2. **Loans at risk:** number and dollar balance of loans that are late (16 to 120 days) or in a grace period. An early warning of future charge-offs.
3. **Net return:** total paid back plus recoveries, compared with the amount funded, for finished loans. Shown by grade, to check whether higher rates cover higher losses.
4. **Funded volume:** total dollars and number of loans issued. Shown by year and grade, so risk is read against portfolio size.

### Decisions it supports
1. **Approval rules:** tighten or pause approvals for grades, terms or purposes where default rates are highest.
2. **Pricing:** raise interest rates on grades where net return shows the rate doesn't cover losses.
3. **Collections priority:** focus collections on late and grace-period loans before they charge off.
4. **Portfolio mix:** decide how much new lending to steer toward lower-risk grades and 36-month terms.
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


## 2. Executive overview

### Audience
Senior leadership. They want the big picture in one page, not the detail behind it.

### KPIs
1. **Funded volume by year:** how much we lent each year.
2. **Default rate trend by issue year:** whether loan quality is getting better or worse.
3. **Net return overall:** what lending actually earned.
4. **Funded amount by grade:** where the money went.

### Decision it supports
Where should we lend more, and where should we pull back?

## 3. Collections and portfolio health

### Audience
The collections and loan servicing team. They work the late accounts every day and report on them every week.

### Main question
Where is money stuck right now, and how bad is it?

### KPIs
1. **Loans by status:** count of loans that are Current, In Grace Period, Late (16 to 30 days) and Late (31 to 120 days).
2. **Loans at risk:** loans in a grace period or late, and the At Risk Rate as a share of active loans.
3. **At-risk loans by grade and term:** which parts of the book are falling behind most.
4. **Recoveries on charged-off loans:** how much was collected after a loan was written off.

### Decisions it supports
1. **Work queue:** which late loans to call first, starting with the grades and terms that slip most.
2. **Staffing:** whether the collections team needs more people as the at-risk count grows.
3. **Early warning:** flag grades where grace-period loans are rising before they turn into charge-offs.

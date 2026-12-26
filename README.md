# LendingClub Credit Risk Analysis

Does charging riskier borrowers more interest actually pay off? I looked at 2.26 million LendingClub loans issued from 2007 to 2018 to find out, using SQL Server for the data work and Power BI for the dashboard.

## Dashboards

### 1. Credit risk

![Credit risk dashboard](images/credit_risk_dashboard.png)

### 2. Executive overview

![Executive overview dashboard](images/executive_dashboard.png)

Built for a leader who wants the big picture: how much was lent each year, how defaults moved, what lending earned, and where the money went by grade. It answers one decision: where should we lend more, and where should we pull back?

- **Lending grew fast.** Yearly funded volume went from almost nothing in 2007 to **$7.9B in 2018**, with most of the growth after 2013.
- **Most money went to grades B and C**, about **$9.4B** and **$9.8B**. Grade G took only $0.2B.
- **Net return by issue year peaked at 15.57% for 2013 loans.** The chart stops at 2016, because many 2017 and 2018 loans were still being repaid when the data ends and would show as losses.

### 3. Collections and portfolio health

![Collections dashboard](images/collections_dashboard.png)

Built for the collections team: where is money stuck right now, and how bad is it? Loan status is a snapshot as of March 2019, the last payment month in the data.

- **About 34K loans were behind on payments** out of roughly 911K still being repaid, an at-risk rate of **3.75%**. Most were 31 to 120 days late (21K), with 8K in a grace period and 4K late 16 to 30 days.
- **At-risk rate climbs with grade**, from about 1% for grade A to about 13% for grade G.
- **36-month loans fall behind more often than 60-month loans in most grades.** Grade G 36-month loans were at 15.99% against 12.79% for 60-month.
- **$325.26M was recovered** on charged-off loans after they were written off. Recovery rate rises from about 6% of the amount lent for grade A to about 10% for grade G.

## Key findings

- **Default rate climbs steeply with grade.** About 6% of finished grade A loans defaulted. For grade G it was nearly 50%.
- **Grade B earned the most, not grade A.** Net return was 6.17% for B against 5.75% for A, so B's extra interest more than covered its extra defaults.
- **After B, higher interest stops paying for the risk.** Returns fall at every grade from C (4.50%) down to F (0.52%).
- **Grade G lost money.** Net return was **-3.74%**, so lenders in G got back less than they funded.
- **Overall:** $34.0B funded, a 19.98% default rate and a 4.53% net return across finished loans.

| Grade | Default rate | Net return |
|-------|-------------:|-----------:|
| A | 6.04% | 5.75% |
| B | 13.40% | 6.17% |
| C | 22.44% | 4.50% |
| D | 30.38% | 3.07% |
| E | 38.43% | 2.26% |
| F | 45.15% | 0.52% |
| G | 49.67% | -3.74% |

## How the numbers are defined

- **Finished loans:** loans marked Fully Paid, Charged Off or Default (1,348,099 loans). Loans still running are left out of default rate and return.
- **Default rate:** Charged Off or Default, divided by finished loans.
- **Net return:** total payments received minus funded amount, divided by funded amount.
- **Loans at risk:** loans that are In Grace Period, Late (16-30 days) or Late (31-120 days).
- **Active loans:** loans that are Current, In Grace Period or Late. At-risk rate is loans at risk divided by active loans.
- **Recovery rate:** money collected after charge-off, divided by the amount lent on charged-off and defaulted loans.

A caveat on the trend chart: for recent issue years, most finished loans are the ones that ended early, which skews toward defaults. That makes 2016 and 2017 look worse than they likely are, and 2018 has too few finished loans to rely on.

## Data

LendingClub accepted loans file, `accepted_2007_to_2018Q4.csv` (about 1.55 GB, 151 columns). The raw file isn't in this repo because of its size.

## Tools

SQL Server (SSMS), T-SQL, Python, Power BI (DAX), Git

## Repo layout

```
sql/
  make_staging_table.py         builds the 151-column staging table script
  01_create_stg_loans_raw.sql   staging table
  01b_load_stg_loans_raw.sql    BULK INSERT of the raw CSV
  02_create_loans_clean.sql     typed, cleaned table with a default flag
  03_default_rate_by_grade.sql
  04_data_profile.sql
  05_return_by_grade.sql
powerbi/
  lendingclub_credit_risk.pbit  Power BI template (data model and measures)
docs/
  requirements.md               KPIs and business questions
  project-log.md                dated work log
images/
  credit_risk_dashboard.png
  executive_dashboard.png
  collections_dashboard.png
```

## How to reproduce

1. Create a `LendingClub` database in SQL Server.
2. Run the scripts in `sql/` in order. Update the CSV path in `01b` to where you saved the file.
3. Open `powerbi/lendingclub_credit_risk.pbit` and point it at your SQL Server instance.

## What's next

Three of five dashboards are done. Finance and growth views are planned.

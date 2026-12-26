# LendingClub Credit Risk Analysis: Project Log

A dated record of every working session: what was built, why, what the results were, and what broke and how it was fixed. New sessions are added at the top of the Daily log, newest first.

- **Repository:** https://github.com/sudheer-050/lendingclub-credit-risk-analysis
- **Data source:** LendingClub accepted loans, 2007 to 2018 Q4 (`accepted_2007_to_2018Q4.csv`, about 1.55 GB, 151 columns)
- **Stack:** SQL Server + SSMS, Python, Git/GitHub, Power BI
- **Time zone for all entries:** Central Time (America/Chicago)

---

## Project plan

| Phase | Target date | Status |
|---|---|---|
| Foundation: requirements doc, data load, SQL cleaning, data model | Dec 23 to Dec 25, 2026 | Done Dec 23 (two days early) |
| Dashboard 1: Credit risk (publish + LinkedIn post) | Dec 28, 2026 | Built and pushed Dec 24; LinkedIn post left |
| Dashboard 2: Executive overview | Dec 31, 2026 | Done Dec 24 (a week early) |
| Dashboard 3: Operations and collections | Jan 3, 2027 | Done Dec 26 (a week early) |
| Dashboard 4: Finance | Jan 6, 2027 | Not started |
| Dashboard 5: Growth | Jan 9, 2027 | Not started |

---

## Data pipeline at a glance

```
accepted_2007_to_2018Q4.csv  (C:\lcdata, kept out of git)
        |
        |  BULK INSERT (all text, exact copy of file)
        v
dbo.stg_loans_raw   2,260,701 rows, 151 columns   <- raw landing layer
        |
        |  SELECT INTO with TRY_CAST / TRY_CONVERT, filter footer rows
        v
dbo.loans_clean     2,260,668 rows, ~40 typed columns, PK loan_id   <- analysis layer
        |
        v
Analysis queries (sql/03_ to 05_) and Power BI model (powerbi/lendingclub_credit_risk.pbit)
```

Database: `LendingClub` on local SQL Server.

---

## Daily log

### Saturday, December 26, 2026 (about 2:22 PM to 3:55 PM CT)

**Goal for the session:** build Dashboard 3, the collections and portfolio health page.

#### 1. Active Loans measure
- **What:** `Active Loans = CALCULATE([Total Loans], KEEPFILTERS(loan_status IN {Current, In Grace Period, Late (16-30 days), Late (31-120 days)}))`.
- **Why:** the base for "how much of the live book is late".
- **Issue and fix:** the first version had no KEEPFILTERS, so CALCULATE overwrote the loan_status filter from the chart axis and every status showed the same 0.9M. Wrapping the list in KEEPFILTERS fixed it.

#### 2. Snapshot date
- **What:** `SELECT MAX(last_pymnt_date) FROM dbo.loans_clean` returned 2019-03-01.
- **Why:** loan statuses are frozen when the data was pulled, so "Current" means current as of March 2019. Added that as a note at the top of the page.
- **Issue and fix:** the query first failed with "Invalid object name" because the window was on master. Added `USE LendingClub;`.

#### 3. Recovery measures
- **What:** `Total Recoveries` (sum of recoveries on charged-off and defaulted loans) and `Recovery Rate` (Total Recoveries divided by the amount funded on those loans).
- **Issue and fix:** naming the measure `Recoveries` failed because a column has that name. Renamed it Total Recoveries.

#### 4. Built the Collections page
- **What:** stacked cards (Loans at Risk, At Risk Rate, Total Recoveries), a grade by term heat map (matrix with background color, white to dark red, subtotals off), At Risk Rate by grade, Active Loans by status (labels in thousands), Recovery Rate by grade with a subtitle defining it, and a term slicer.
- **Choice:** kept a bar chart for loan status instead of a pie, because Current is about 96% of active loans and the late statuses would be slivers.
- **Fixes:** heat map colors were reversed at first (A orange, G light blue); reset the gradient. Removed a subtitle that repeated its chart title. Header icons were leaving a gap above the matrix; turned them off.

#### Findings
1. 34K loans at risk out of about 911K active, an at-risk rate of 3.75%.
2. At-risk rate climbs from about 1% (grade A) to about 13% (grade G).
3. 36-month loans fall behind more than 60-month loans in most grades (G: 15.99% vs 12.79%).
4. $325.26M recovered after charge-off; recovery rate rises from about 6% (A) to about 10% (G).

#### Commits
| Time | Commit | Message |
|---|---|---|
| Dec 26, about 3:58 PM | e87c7b1 | Add collections dashboard, README section and Dec 26 log |

#### Open items for the next session
- [ ] LinkedIn post for Dashboard 1 (due Dec 28)
- [ ] Start Dashboard 4: Finance (due Jan 6), beginning with its requirements.md section

---

### Wednesday, December 23 (about 8:52 PM to 10:03 PM CT) and Thursday, December 24, 2026 (about 10:46 AM to 11:17 AM CT)

**Goal for the session:** build Dashboard 1 (credit risk), polish it, and publish it to the repo with a README.

#### 1. Measures for at-risk loans (Dec 23 evening)
- **What:** added Loans at Risk and At Risk Rate measures.
- **Why:** default rate only covers finished loans; this shows the live loans that are already in trouble.
- **Result:** Loans at Risk counts loan_status In Grace Period, Late (16-30 days) and Late (31-120 days). About 34K loans.

#### 2. Built the credit risk page (Dec 23 evening)
- **What:** one report page, `CreditRisk`, with 10 visuals: 4 KPI cards (Funded Amount, Default Rate, Loans at Risk, Net Return), 2 slicers (loan term, issue year), 3 charts (default rate by grade, net return by grade, default rate by issue year) and a caveat note.
- **Why:** the page answers one question, left to right: does higher interest pay for higher risk?
- **Result:** every chart value matches the SQL results (default rate A 6.04% to G 49.67%; net return A 5.75% to G -3.74%; overall net return 4.53%).
- **Issue and fix:** the grade chart sorted by default rate, so A to G ran backwards. Fixed with Sort axis > grade > ascending. Charts showed a subtitle line; turned Subtitle off.

#### 3. Read the trend chart correctly (Dec 23 evening)
- **What:** checked default rate by issue year.
- **Result:** it rises to about 23% in 2016 to 2017, then drops in 2018.
- **Why it matters:** for recent years, the loans that already finished are mostly the ones that defaulted early, because most good loans were still being paid. Recent years read high, and 2018 has too few finished loans to rely on. Added a caveat note under the chart.

#### 4. Polish (Dec 24 morning)
- **What:** trend line set to linear with data labels off; all fonts set to Segoe UI; grade G bar on net return turned red with a conditional formatting rule (Rules, Number, from -1 to below 0); slicer header renamed to Loan Term Months; title spelled LendingClub; caveat note made smaller, grey, white background.
- **Issue and fix:** Funded Amount showed $34.0042086bn. The newer card visual has no display units or decimal setting, so the fix was on the measure itself: Currency format with 2 decimal places. Now shows $34.00bn.
- **Issue and fix:** Windows spell check underlined "LendingClub" in the screenshot. Turned off Highlight misspelled words (Settings > Time and language > Typing).

#### 5. Published to GitHub (Dec 24 morning)
- **What:** added README.md (findings, grade table, metric definitions, trend caveat, repo layout, how to reproduce) and images/credit_risk_dashboard.png.
- **Issue and fix:** the first screenshot included the whole Power BI window. Retook it cropped to the canvas with Windows + Shift + S and pushed again.

#### Findings
1. Default rate climbs from 6.04% (grade A) to 49.67% (grade G).
2. Grade B returned the most (6.17%), more than grade A (5.75%).
3. From C to F, returns fall at every grade even though interest rises.
4. Grade G lost money: net return -3.74%.

#### Commits
| Time | Commit | Message |
|---|---|---|
| Dec 24, about 11:09 AM | cb58c32 | Add credit risk dashboard and README |
| Dec 24, about 11:17 AM | (not recorded) | Crop dashboard screenshot |

#### Open items for the next session
- [ ] LinkedIn post for Dashboard 1 (due Dec 28)
- [ ] Optional: Power BI pbit update with the new page, if the template should include it
- [ ] Start Dashboard 2: Executive overview (due Dec 31)

---

### Wednesday, December 23, 2026, evening (about 7:34 PM to 8:50 PM CT)

**Goal for the session:** build the Power BI data model, the last foundation piece.

#### 1. Connected Power BI to SQL Server
- Get data > SQL Server database, server `localhost`, database `LendingClub`, Import mode, Windows (current) credentials.
- Power BI warned it could not use an encrypted connection; accepted the unencrypted one (normal for a local server).
- Loaded `dbo.loans_clean` only (staging table skipped). About 2.26 million rows.

#### 2. Built the model
- New DAX table `Date`: CALENDAR from Jan 1 2007 to Dec 31 2018, with Year, Month Num, Month, Year Month and Quarter columns.
- Relationship: `loans_clean[issue_date]` to `Date[Date]`. Marked `Date` as the date table.
- Measures in `loans_clean`:
  - `Total Loans = COUNTROWS(loans_clean)`
  - `Funded Amount = SUM(loans_clean[funded_amnt])`
  - `Default Rate = DIVIDE(SUM(is_default), COUNT(is_default))` (finished loans only, since is_default is NULL for others)
  - `Net Return` = (total_pymnt + recoveries - funded_amnt) / funded_amnt, finished loans only, using VAR variables

#### 3. Checked the model against SQL
- Card: Default Rate = 0.20 (19.98%), matches SQL.
- Table by grade: A net return 0.06 (5.75%), default rate 6.04%; G net return -0.04 (-3.74%), default rate 49.67%. Both match `sql/03` and `sql/05` exactly.
- Formatting practice: font sizes, centered values (alignment is set per column under Specific column), gridlines and borders under Grid, row padding, header icons turned off.

#### 4. Saved and pushed
- Saved `powerbi/lendingclub_credit_risk.pbix`: **143 MB, over GitHub's 100 MB limit.**
- **Fix:** exported a Power BI template, `powerbi/lendingclub_credit_risk.pbit` (model and measures, no data, about 16 KB), and added `*.pbix` to `.gitignore`. The pbix stays on the local machine only.
- Commit `4181120` "Add Power BI data model template", pushed to main. (Git warned LF will become CRLF in .gitignore; harmless on Windows.)

**Result:** foundation phase complete on Dec 23, two days ahead of the Dec 25 target.

**Next:** Dashboard 1, credit risk (due Dec 28): default rate and net return by grade, trend by issue year, loans at risk, funded volume. Then publish and write the LinkedIn post. The "loans at risk" KPI still needs its measure.

---

### Wednesday, December 23, 2026 (about 11:15 AM to 12:26 PM CT)

**Goal for the session:** finish the open foundation items (load script, requirements doc, return by grade) and get a first full picture of the data.

#### 1. Saved the load script (about 11:20 AM)

- Saved the BULK INSERT command as `sql/01b_load_stg_loans_raw.sql` (save only, not re-run).
- **Issue:** first commit (`21f1855`) used the name `01b_loans_stg_loans_raw.sql`. The file had already been renamed on disk, so `git mv` failed with "bad source".
- **Fix:** `git add -A sql` staged the delete and the new name together; committed as "Fix load script name" and pushed.

#### 2. Profiled the data (about 11:30 AM to 11:40 AM)

Script: `sql/04_data_profile.sql` (six queries). First run failed with `Invalid column name 'issue_d'` and `'term'`: in `loans_clean` they are `issue_date` and `term_months` (checked with `SELECT name FROM sys.columns WHERE object_id = OBJECT_ID('dbo.loans_clean')`, 36 columns).

| Check | Result |
|---|---|
| Loans, date range | 2,260,668 loans, Jun 2007 to Dec 2018 |
| Total funded | $34.0 billion |
| Status mix | Fully Paid 47.6%, Current 38.9%, Charged Off 11.9%, late or grace period about 34,000 loans (1.5%), Default 40 |
| Growth | 603 loans in 2007 to 495,242 in 2018; 2015 to 2018 hold 1.79M loans (79%) |
| Average loan | about $8,250 (2007) to $16,025 (2018); average rate stayed 11.8% to 14.5% |
| Term | 36 months: 1,609,754 loans, avg $12,745; 60 months: 650,914 loans, avg $20,738; both max $40,000 |
| Purpose | debt consolidation 56.5% + credit card 22.9% = 79% |
| Borrowers | avg income about $78,000 (use median on dashboards); avg DTI 18.8%; missing: 4 incomes, 1,711 DTIs |

**Takeaways:** only about 60% of loans are finished, so default is measured on finished loans only. Most 2016 to 2018 loans were still Current, which makes a default-rate-by-issue-year (vintage) view worth adding.

Also walked through `02_create_loans_clean.sql` line by line (DROP IF EXISTS, ISNULL on the key, TRY_CAST vs TRY_CONVERT, DECIMAL(p,s), date style 106, CASE for `is_default`, SELECT INTO, primary key).

#### 3. Wrote the requirements doc (about 11:27 AM to 12:21 PM)

`docs/requirements.md`, credit risk section: audience (credit risk manager, loan policy team), main question (which loans default and does the rate cover the risk), 4 KPIs (default rate, loans at risk, net return, funded volume), 4 decisions (approval rules, pricing, collections priority, portfolio mix). Commit `88ac587`.

#### 4. Net return by grade (12:24 PM)

Script: `sql/05_return_by_grade.sql`. Net return = (total_pymnt + recoveries - funded_amnt) / funded_amnt, finished loans only.

| Grade | Finished loans | Net return |
|---|---|---|
| A | 235,193 | 5.75% |
| B | 393,102 | 6.17% |
| C | 382,323 | 4.50% |
| D | 201,657 | 3.07% |
| E | 94,192 | 2.26% |
| F | 32,306 | 0.52% |
| G | 9,326 | -3.74% |

**Finding:** return peaks at grade B and falls with every grade after; grade G lost money (about $190M lent, $183M back). The higher rates on E to G do not cover their defaults. Caveat: total lifetime return, not yearly, and 36- and 60-month loans mixed. Commit `1c275a9`.

#### Open items for the next session

- [ ] Power BI data model: connect to `loans_clean`, fact table plus date, grade, purpose and state dimensions (planned for this evening; foundation due Dec 25).
- [ ] Later: split net return by term; default rate by issue year; clean `emp_length` text when a dashboard needs it.
- [ ] Optional: BizPack EDA script (`python/01_eda_bizpack.py`), parked for now.

#### Interview summary of this session

> "Profiling showed only 60% of the 2.26 million loans had finished, so I measured default on finished loans only. Comparing what came back with what was lent by grade, return peaks at 6.2% for grade B and turns negative, minus 3.7%, at grade G, so the highest-rate loans don't pay for their risk."

---

### Tuesday, December 22, 2026 (about 10:45 PM to 11:47 PM CT)

**Goal for the session:** get the full raw dataset into SQL Server, build a clean, typed table, validate it, and put the work on GitHub.

#### 1. Generated the staging table script (about 11:00 PM)

- **What:** wrote `sql/make_staging_table.py`. It reads the CSV header and writes `sql/01_create_stg_loans_raw.sql`, a `CREATE TABLE dbo.stg_loans_raw` statement with one text column per CSV column.
- **Result:** the script printed **151 columns**, which matches the file.
- **Why:** typing 151 column definitions by hand is slow and error-prone. Generating them from the header guarantees the table matches the file.
- **Why every column is text:** a raw landing table should accept the file exactly as it is. If one bad value (for example "n/a" in a number column) hit a numeric column, the whole load would fail. Type fixing happens in the clean layer instead.
- Ran `01_create_stg_loans_raw.sql` in SSMS against the `LendingClub` database: "Commands completed successfully."

#### 2. Loaded the raw file with BULK INSERT (11:09 PM to 11:16 PM)

```sql
BULK INSERT dbo.stg_loans_raw
FROM 'C:\lcdata\accepted_2007_to_2018Q4.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    MAXERRORS = 50,
    TABLOCK
);
```

| Option | What it does |
|---|---|
| `FORMAT = 'CSV'` | Handles quoted fields that contain commas (common in job titles and loan descriptions). |
| `FIRSTROW = 2` | Skips the header row. |
| `ROWTERMINATOR = '0x0a'` | Rows end with a Unix line feed, not a Windows CR+LF. |
| `CODEPAGE = '65001'` | Reads the file as UTF-8 so special characters don't break the load. |
| `MAXERRORS = 50` | Tolerates a few bad rows instead of aborting the whole load. |
| `TABLOCK` | Locks the table during the load, which makes a bulk load much faster. |

- **Issue:** the first run failed with `Msg 7301: Cannot obtain the required interface ("IID_IColumnsInfo") from OLE DB provider "BULK"`.
- **Cause:** SQL Server was looking for Windows line endings and could not find where each row ended.
- **Fix:** added `ROWTERMINATOR = '0x0a'`. The load then ran for about 6 minutes.
- **Result:** **2,260,701 rows affected** (completed 11:16:44 PM).

#### 3. Checked the raw load (11:18 PM)

```sql
SELECT COUNT(*) AS total_rows,
       SUM(CASE WHEN TRY_CAST(id AS BIGINT) IS NULL THEN 1 ELSE 0 END) AS non_loan_rows
FROM dbo.stg_loans_raw;
```

- **Result:** 2,260,701 total rows, **33 non-loan rows**. These are summary lines at the bottom of the file (for example "Total amount funded in policy code 1"), not loans.
- **Real loan count:** 2,260,668.
- **Decision:** the 33 rows stay in staging so the staging table remains an exact copy of the source file. They are filtered out in the clean layer.
- **Sample check:** `SELECT TOP 5` showed real loans (for example loan 46752219: $15,000, 60 months, 23.99%, grade F, Charged Off, Apr-2015).
- **Data issues spotted in the sample:**
  - `term` has a leading space: `" 60 months"`.
  - `issue_d` is text like `"Apr-2015"`, not a date.

#### 4. Built the clean table, `dbo.loans_clean` (11:20 PM to 11:22 PM)

Script: `sql/02_create_loans_clean.sql`

What the script does:

- **Keeps about 40 columns** relevant to credit risk, return and borrower profile: loan amount, funded amount, term, interest rate, installment, grade and sub-grade, employment, home ownership, annual income, verification status, issue date, loan status, purpose, state, DTI, delinquencies, credit history start, FICO range, inquiries, open and total accounts, public records, revolving balance and utilization, total payments, principal and interest received, recoveries, last payment date and amount, and application type. The other columns stay available in staging.
- **Converts types safely** with `TRY_CAST` and `TRY_CONVERT`. If a value cannot convert, it becomes NULL instead of stopping the query, so NULL counts must be checked afterwards (step 5).
- **Fixes term:** `TRY_CAST(LEFT(LTRIM(term), 2) AS TINYINT)` turns `" 60 months"` into `60`.
- **Fixes dates:** `TRY_CONVERT(DATE, '01 ' + REPLACE(issue_d, '-', ' '), 106)` turns `"Apr-2015"` into `2015-04-01`. Applied to `issue_d`, `earliest_cr_line` and `last_pymnt_d`.
- **Adds `is_default`:**
  - `1` = Charged Off, Default, or "Does not meet the credit policy. Status:Charged Off"
  - `0` = Fully Paid, or "Does not meet the credit policy. Status:Fully Paid"
  - `NULL` = loans still running (Current, Late, In Grace Period)
- **Why running loans are NULL, not 0:** their outcome isn't known yet. Counting them as "not defaulted" would make the default rate look falsely low. Default rate is measured only on finished loans.
- **Drops the 33 summary rows:** `WHERE TRY_CAST(id AS BIGINT) IS NOT NULL`.
- **Adds a primary key** on `loan_id`, so each loan appears once and lookups are fast.
- **Result:** **2,260,668 rows affected** (completed 11:22:33 PM). Raw staging table untouched.

#### 5. Validated the clean table (11:24 PM)

| Check | Result |
|---|---|
| Total loans | 2,260,668 |
| Failed issue dates | 0 |
| Failed terms | 0 |
| Failed interest rates | 0 |
| First issue date | 2007-06-01 |
| Last issue date | 2018-12-01 |
| Finished loans (`is_default` not NULL) | 1,348,099 |
| **Default rate (finished loans)** | **19.98%** |

All conversions worked, and the date range matches the dataset.

#### 6. First analysis: default rate by grade (11:45 PM)

Script: `sql/03_default_rate_by_grade.sql`

```sql
SELECT grade,
       COUNT(*) AS finished_loans,
       CAST(AVG(CAST(is_default AS DECIMAL(5,4))) * 100 AS DECIMAL(5,2)) AS default_rate_pct,
       CAST(AVG(int_rate) AS DECIMAL(5,2)) AS avg_int_rate
FROM dbo.loans_clean
WHERE is_default IS NOT NULL
GROUP BY grade
ORDER BY grade;
```

| Grade | Finished loans | Default rate | Avg interest rate |
|---|---:|---:|---:|
| A | 235,193 | 6.04% | 7.11% |
| B | 393,102 | 13.40% | 10.68% |
| C | 382,323 | 22.44% | 14.02% |
| D | 201,657 | 30.38% | 17.71% |
| E | 94,192 | 38.43% | 21.11% |
| F | 32,306 | 45.15% | 24.88% |
| G | 9,326 | 49.67% | 27.54% |

**Findings:**

1. **Grading works.** Default rate rises at every grade, from 6.04% (A) to 49.67% (G).
2. **The business sits in the middle.** Grades B and C hold 775,425 finished loans, 58% of the total.
3. **Risk rises faster than price.** From A to G, default rate rises about 8 times, while the average interest rate rises only about 4 times.
4. **Open question for the next session:** does the extra interest on grades E to G cover the losses? The two numbers above cannot answer it directly, because interest rate is per year and default is over the life of the loan. Next step: compare what borrowers paid back (`total_pymnt`, `recoveries`) with what was lent (`funded_amnt`) to measure realized return by grade.

#### 7. Version control and GitHub (11:28 PM to 11:47 PM)

| Time | Step | Result |
|---|---|---|
| 11:28 PM | `git add sql` | Failed: "not a git repository". Folder had never been initialized. |
| 11:30 PM | `git init`, `git branch -M main`, created `.gitignore` | Repository created. `.gitignore` excludes `data/`, `*.csv`, `*.bak` so the 1.55 GB file can never be committed. |
| 11:31 PM | `git status` | Found `02_create_loans_clean.sql` was missing (the script only existed in SSMS). Saved it into `sql/`. |
| 11:36 PM | Commit `1a5bf45` | "Load LendingClub raw data and build typed loans_clean table" (4 files). |
| 11:41 PM | Created public repo `sudheer-050/lendingclub-credit-risk-analysis`, `git remote add origin`, `git push -u origin main` | Pushed. `main` now tracks `origin/main`. |
| 11:46 PM | Commit `bae06c9`, pushed | "Add default rate by grade analysis". |
| 11:46 PM | `git mv` + commit `a27a393`, pushed | Fixed a doubled extension (`.sql.sql`). |

**Lesson:** when creating a file in VS Code, type the full name once, for example `03_default_rate_by_grade.sql`. Check `git status` before every commit.

#### Files in the repo after this session

```
.gitignore
sql/make_staging_table.py
sql/01_create_stg_loans_raw.sql
sql/02_create_loans_clean.sql
sql/03_default_rate_by_grade.sql
docs/project-log.md   (this file)
```

#### Open items for the next session

- [ ] Save the BULK INSERT command as `sql/01b_load_stg_loans_raw.sql`, so anyone cloning the repo can rebuild the staging table.
- [ ] Write `docs/requirements.md` (business questions, KPIs, audience for each dashboard).
- [ ] Return by grade: compare `total_pymnt + recoveries` with `funded_amnt` for finished loans.
- [ ] Plan the Power BI data model (fact table plus date, grade, purpose and state dimensions).

#### Interview summary of this session

> "I loaded 2.26 million LendingClub loans into SQL Server through a raw staging layer, built a typed and validated clean table, defined default only on finished loans to avoid understating risk, and found that default rates rise about 8 times from grade A to grade G while interest rates rise only about 4 times."

---

## Template for each new day

Copy this block to the top of the Daily log at the start of each session.

```markdown
### Weekday, Month Day, Year (start time to end time CT)

**Goal for the session:**

#### 1. Step name (time)
- **What:**
- **Why:**
- **Result:**
- **Issue and fix (if any):**

#### Findings
1.

#### Commits
| Time | Commit | Message |
|---|---|---|

#### Open items for the next session
- [ ]
```

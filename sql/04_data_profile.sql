-- 04_data_profile.sql: first look at the LendingClub data

-- 1. Size and time span
SELECT COUNT(*) AS total_loans,
       MIN(issue_date) AS first_loan,
       MAX(issue_date) AS last_loan,
       SUM(CAST(funded_amnt AS BIGINT)) AS total_funded
FROM dbo.loans_clean;

-- 2. Loan status mix
SELECT loan_status,
       COUNT(*) AS loans,
       CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct
FROM dbo.loans_clean
GROUP BY loan_status
ORDER BY loans DESC;

-- 3. Loans by year
SELECT YEAR(issue_date) AS issue_year,
       COUNT(*) AS loans,
       CAST(AVG(loan_amnt) AS INT) AS avg_amount,
       CAST(AVG(int_rate) AS DECIMAL(5,2)) AS avg_rate
FROM dbo.loans_clean
GROUP BY YEAR(issue_date)
ORDER BY issue_year;

-- 4. Loan amount and term
SELECT term_months,
       COUNT(*) AS loans,
       MIN(loan_amnt) AS min_amount,
       CAST(AVG(loan_amnt) AS INT) AS avg_amount,
       MAX(loan_amnt) AS max_amount
FROM dbo.loans_clean
GROUP BY term_months;

-- 5. Top 10 loan purposes
SELECT TOP 10 purpose,
       COUNT(*) AS loans,
       CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct
FROM dbo.loans_clean
GROUP BY purpose
ORDER BY loans DESC;

-- 6. Borrower income and debt-to-income
SELECT CAST(AVG(annual_inc) AS INT) AS avg_income,
       CAST(AVG(dti) AS DECIMAL(5,2)) AS avg_dti,
       SUM(CASE WHEN annual_inc IS NULL THEN 1 ELSE 0 END) AS missing_income,
       SUM(CASE WHEN dti IS NULL THEN 1 ELSE 0 END) AS missing_dti
FROM dbo.loans_clean;
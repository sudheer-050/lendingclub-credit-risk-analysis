-- 05_return_by_grade.sql: what came back vs what was lent, finished loans only
SELECT
    grade,
    COUNT(*) AS finished_loans,
    SUM(funded_amnt) AS total_funded,
    SUM(total_pymnt + recoveries) AS total_returned,
    CAST((SUM(total_pymnt + recoveries) - SUM(funded_amnt)) * 100.0
         / SUM(funded_amnt) AS DECIMAL(6,2)) AS net_return_pct
FROM dbo.loans_clean
WHERE is_default IS NOT NULL
GROUP BY grade
ORDER BY grade;
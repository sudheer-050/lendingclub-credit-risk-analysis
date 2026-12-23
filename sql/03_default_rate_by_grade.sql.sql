SELECT grade,
       COUNT(*) AS finished_loans,
       CAST(AVG(CAST(is_default AS DECIMAL(5,4))) * 100 AS DECIMAL(5,2)) AS default_rate_pct,
       CAST(AVG(int_rate) AS DECIMAL(5,2)) AS avg_int_rate
FROM dbo.loans_clean
WHERE is_default IS NOT NULL
GROUP BY grade
ORDER BY grade;
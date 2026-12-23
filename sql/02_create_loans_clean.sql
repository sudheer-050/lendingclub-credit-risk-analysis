IF OBJECT_ID('dbo.loans_clean') IS NOT NULL DROP TABLE dbo.loans_clean;

SELECT
    ISNULL(TRY_CAST(id AS BIGINT), 0)                    AS loan_id,
    TRY_CAST(loan_amnt AS DECIMAL(12,2))                 AS loan_amnt,
    TRY_CAST(funded_amnt AS DECIMAL(12,2))               AS funded_amnt,
    TRY_CAST(LEFT(LTRIM(term), 2) AS TINYINT)            AS term_months,
    TRY_CAST(int_rate AS DECIMAL(5,2))                   AS int_rate,
    TRY_CAST(installment AS DECIMAL(10,2))               AS installment,
    grade,
    sub_grade,
    emp_title,
    emp_length,
    home_ownership,
    TRY_CAST(annual_inc AS DECIMAL(14,2))                AS annual_inc,
    verification_status,
    TRY_CONVERT(DATE, '01 ' + REPLACE(issue_d, '-', ' '), 106)          AS issue_date,
    loan_status,
    CASE
        WHEN loan_status IN ('Charged Off', 'Default',
             'Does not meet the credit policy. Status:Charged Off') THEN 1
        WHEN loan_status IN ('Fully Paid',
             'Does not meet the credit policy. Status:Fully Paid') THEN 0
    END                                                  AS is_default,
    purpose,
    addr_state,
    TRY_CAST(dti AS DECIMAL(7,2))                        AS dti,
    TRY_CAST(delinq_2yrs AS DECIMAL(6,0))                AS delinq_2yrs,
    TRY_CONVERT(DATE, '01 ' + REPLACE(earliest_cr_line, '-', ' '), 106) AS earliest_cr_line,
    TRY_CAST(fico_range_low AS DECIMAL(5,0))             AS fico_low,
    TRY_CAST(fico_range_high AS DECIMAL(5,0))            AS fico_high,
    TRY_CAST(inq_last_6mths AS DECIMAL(6,0))             AS inq_last_6mths,
    TRY_CAST(open_acc AS DECIMAL(6,0))                   AS open_acc,
    TRY_CAST(pub_rec AS DECIMAL(6,0))                    AS pub_rec,
    TRY_CAST(revol_bal AS DECIMAL(14,2))                 AS revol_bal,
    TRY_CAST(revol_util AS DECIMAL(6,2))                 AS revol_util,
    TRY_CAST(total_acc AS DECIMAL(6,0))                  AS total_acc,
    TRY_CAST(total_pymnt AS DECIMAL(14,2))               AS total_pymnt,
    TRY_CAST(total_rec_prncp AS DECIMAL(14,2))           AS total_rec_prncp,
    TRY_CAST(total_rec_int AS DECIMAL(14,2))             AS total_rec_int,
    TRY_CAST(recoveries AS DECIMAL(14,2))                AS recoveries,
    TRY_CONVERT(DATE, '01 ' + REPLACE(last_pymnt_d, '-', ' '), 106)     AS last_pymnt_date,
    TRY_CAST(last_pymnt_amnt AS DECIMAL(14,2))           AS last_pymnt_amnt,
    application_type
INTO dbo.loans_clean
FROM dbo.stg_loans_raw
WHERE TRY_CAST(id AS BIGINT) IS NOT NULL;

ALTER TABLE dbo.loans_clean
    ADD CONSTRAINT PK_loans_clean PRIMARY KEY (loan_id);
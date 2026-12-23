-- Loads the raw LendingClub CSV into the staging table.
-- Run after 01_create_stg_loans_raw.sql. Expects the file at C:\lcdata.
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
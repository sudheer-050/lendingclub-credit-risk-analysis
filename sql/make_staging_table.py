import csv

path = r"C:\lcdata\accepted_2007_to_2018Q4.csv"
with open(path, newline="", encoding="utf-8") as f:
    header = next(csv.reader(f))

cols = ",\n    ".join(f"[{c}] NVARCHAR(MAX) NULL" for c in header)
sql = (
    "DROP TABLE IF EXISTS dbo.stg_loans_raw;\n"
    f"CREATE TABLE dbo.stg_loans_raw (\n    {cols}\n);\n"
)
with open(r"sql\01_create_stg_loans_raw.sql", "w", encoding="utf-8") as f:
    f.write(sql)
print(len(header), "columns")
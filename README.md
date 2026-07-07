# Healthcare Data Analysis — SQL Project

## Project Overview

This project performs end-to-end data cleaning and SQL-based analysis on a synthetic healthcare dataset using **Databricks Free Edition**.  
The goal is to derive actionable insights from patient admission, billing, and medical condition data.

**Platform:** Databricks Free Edition (Cloud — no local setup required)  
**Language:** SQL (Spark SQL / Delta Lake)  
**Dataset:** [Kaggle — Healthcare Dataset](https://www.kaggle.com/datasets/prasad22/healthcare-dataset)  
**Dataset Size:** 55,500 rows | 15 columns

---

## Project Structure

```
healthcare-sql-project/
├── README.md
├── sql/
│   ├── 01_data_cleaning.sql
│   ├── 02_analysis_queries.sql
└── findings.md
```

---

## Tables Created

| Table Name | Description |
|---|---|
| `workspace.default.healthcare_dataset` | Raw data — as uploaded from CSV |
| `workspace.default.healthcare_clean` | After removing duplicates + fixing column names + INITCAP on names |
| `workspace.default.healthcare_final` | Final clean table — negative billing fixed with ABS() |

---

## Data Cleaning Steps

### Step 1 — Duplicate Detection
```sql
SELECT Name, Age, Gender, `Date of Admission`, COUNT(*) as cnt
FROM workspace.default.healthcare_dataset
GROUP BY Name, Age, Gender, `Date of Admission`
HAVING COUNT(*) > 1
ORDER BY cnt DESC;
```
**Finding:** 534 duplicate rows found across 55,500 total rows.

### Step 2 — NULL Value Check
```sql
SELECT 
  COUNT(*) - COUNT(Name) AS null_name,
  COUNT(*) - COUNT(Age) AS null_age,
  COUNT(*) - COUNT(Gender) AS null_gender,
  COUNT(*) - COUNT(`Medical Condition`) AS null_condition,
  COUNT(*) - COUNT(`Billing Amount`) AS null_billing
FROM workspace.default.healthcare_dataset;
```
**Finding:** No NULL values found in any column.

### Step 3 — Name Case Inconsistency
**Problem:** Patient names had inconsistent casing — e.g., `Bobby JacksOn`, `DaNnY sMitH`  
**Fix:** Used `INITCAP()` function to standardize all names.

### Step 4 — Clean Table Creation
```sql
CREATE TABLE workspace.default.healthcare_clean AS
SELECT DISTINCT
  INITCAP(Name) AS name,
  Age AS age,
  Gender AS gender,
  `Blood Type` AS blood_type,
  `Medical Condition` AS medical_condition,
  `Date of Admission` AS date_of_admission,
  `Discharge Date` AS discharge_date,
  Doctor AS doctor,
  Hospital AS hospital,
  `Insurance Provider` AS insurance_provider,
  `Billing Amount` AS billing_amount,
  `Room Number` AS room_number,
  `Admission Type` AS admission_type,
  Medication AS medication,
  `Test Results` AS test_results
FROM workspace.default.healthcare_dataset;
```
**Result:** 54,966 rows after deduplication (534 duplicates removed).

### Step 5 — Negative Billing Detection & Fix
```sql
-- Detection
SELECT COUNT(*) AS negative_billing_count
FROM workspace.default.healthcare_clean
WHERE billing_amount < 0;
```
**Finding:** 106 rows had negative billing amounts — a data quality issue.

```sql
-- Fix using ABS()
CREATE TABLE workspace.default.healthcare_final AS
SELECT *, ABS(billing_amount) AS billing_amount ...
FROM workspace.default.healthcare_clean;
```
**Result:** 0 negative billing rows in final table.

---

## Data Quality Issues Found

| Issue | Count | Action Taken |
|---|---|---|
| Duplicate rows | 534 | Removed using DISTINCT |
| NULL values | 0 | No action needed |
| Inconsistent name casing | All rows | Fixed using INITCAP() |
| Negative billing amounts | 106 | Fixed using ABS() |
| Column names with spaces | 9 columns | Renamed to underscore style |

---

## SQL Analysis

### Query 1 — Top Medical Conditions by Patient Volume
```sql
SELECT 
  medical_condition,
  COUNT(*) AS patient_count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM workspace.default.healthcare_final
GROUP BY medical_condition
ORDER BY patient_count DESC;
```
**Insight:** All 6 conditions are nearly equally distributed (~16-17% each) — Arthritis leads with 9,218 patients.  
**SQL Concepts:** Window Function — `SUM() OVER()`

---

### Query 2 — Billing Analysis by Insurance Provider
```sql
SELECT 
  insurance_provider,
  COUNT(*) AS total_patients,
  ROUND(AVG(billing_amount), 2) AS avg_billing,
  ROUND(MIN(billing_amount), 2) AS min_billing,
  ROUND(MAX(billing_amount), 2) AS max_billing
FROM workspace.default.healthcare_final
GROUP BY insurance_provider
ORDER BY avg_billing DESC;
```
**Insight:** Medicare has highest avg billing (~25,628). All providers have similar billing ranges.  
**SQL Concepts:** `AVG()`, `MIN()`, `MAX()`, `GROUP BY`

---

### Query 3 — Age Group Distribution
```sql
SELECT 
  CASE 
    WHEN age < 18 THEN 'Under 18'
    WHEN age BETWEEN 18 AND 40 THEN '18-40'
    WHEN age BETWEEN 41 AND 60 THEN '41-60'
    ELSE 'Above 60'
  END AS age_group,
  COUNT(*) AS patient_count,
  ROUND(AVG(billing_amount), 2) AS avg_billing
FROM workspace.default.healthcare_final
GROUP BY age_group
ORDER BY patient_count DESC;
```
**Insight:** Above 60 age group has highest patient count (20,172). Under 18 group has highest avg billing (28,512) but small sample size (116 patients).  
**SQL Concepts:** `CASE WHEN`

---

### Query 4 — Admission Type + Condition Ranking (CTE + Window Function)
```sql
WITH admission_summary AS (
  SELECT 
    admission_type,
    medical_condition,
    COUNT(*) AS patient_count,
    ROUND(AVG(billing_amount), 2) AS avg_billing
  FROM workspace.default.healthcare_final
  GROUP BY admission_type, medical_condition
)
SELECT 
  admission_type,
  medical_condition,
  patient_count,
  avg_billing,
  RANK() OVER(PARTITION BY admission_type ORDER BY patient_count DESC) AS rank_within_type
FROM admission_summary
ORDER BY admission_type, rank_within_type;
```
**Insight:** Within each admission type, diseases are ranked by volume — helps hospital plan resources per admission category.  
**SQL Concepts:** CTE (`WITH`), `RANK() OVER(PARTITION BY)`

---

### Query 5 — Length of Stay Analysis
```sql
SELECT 
  medical_condition,
  admission_type,
  ROUND(AVG(DATEDIFF(discharge_date, date_of_admission)), 1) AS avg_stay_days,
  COUNT(*) AS patient_count,
  ROUND(AVG(billing_amount), 2) AS avg_billing
FROM workspace.default.healthcare_final
GROUP BY medical_condition, admission_type
ORDER BY avg_stay_days DESC;
```
**Insight:** Cancer Emergency patients have the longest avg stay (16 days) — indicating higher resource requirements. Useful for hospital bed planning.  
**SQL Concepts:** `DATEDIFF()`, multi-column `GROUP BY`

---

## Key Findings Summary

1. **Disease Distribution** — All 6 conditions are equally spread (~16-17%) — no single dominant condition in this dataset.
2. **Billing Anomaly** — 106 rows had negative billing amounts — flagged and corrected using ABS().
3. **Age Insight** — Senior patients (60+) form the largest group (20,172) — hospitals should prioritize geriatric care resources.
4. **Length of Stay** — Cancer Emergency cases require longest hospitalization (16 days avg) — highest resource utilization.
5. **Insurance Coverage** — All 5 providers have similar patient volumes (~11,000 each) — no single provider dominates.

---

## SQL Concepts Covered

| Concept | Used In |
|---|---|
| `COUNT`, `GROUP BY`, `ORDER BY` | Query 1, 2 |
| Window Function `SUM() OVER()` | Query 1 |
| `AVG`, `MIN`, `MAX` | Query 2 |
| `WHERE` filter | Negative billing check |
| `ABS()` | Billing fix |
| `CASE WHEN` | Query 3 |
| CTE — `WITH` clause | Query 4 |
| `RANK() OVER(PARTITION BY)` | Query 4 |
| `DATEDIFF()` | Query 5 |
| `INITCAP()` | Data cleaning |
| `DISTINCT` | Duplicate removal |

---

## How to Run

1. Sign up at [Databricks Free Edition](https://www.databricks.com/learn/free-edition)
2. Upload `healthcare_dataset.csv` via Catalog → Add Data
3. Run SQL files in order: `01_data_cleaning.sql` → `02_analysis_queries.sql`
4. All queries run on Databricks SQL Editor — no local setup needed

---

*Project by Divyanshu | Healthcare Data Analytics Portfolio*

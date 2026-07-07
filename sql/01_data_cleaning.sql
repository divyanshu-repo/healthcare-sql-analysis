-- ============================================================
-- Healthcare Data Cleaning
-- Platform: Databricks Free Edition
-- Source Table: workspace.default.healthcare_dataset
-- ============================================================

-- Step 1: Preview raw data
SELECT * FROM workspace.default.healthcare_dataset LIMIT 10;

-- Step 2: Total row count
SELECT COUNT(*) AS total_rows FROM workspace.default.healthcare_dataset;

-- Step 3: Check for duplicate rows
SELECT Name, Age, Gender, `Date of Admission`, COUNT(*) as cnt
FROM workspace.default.healthcare_dataset
GROUP BY Name, Age, Gender, `Date of Admission`
HAVING COUNT(*) > 1
ORDER BY cnt DESC;
-- Finding: 534 duplicate rows found

-- Step 4: Check for NULL values in key columns
SELECT 
  COUNT(*) - COUNT(Name) AS null_name,
  COUNT(*) - COUNT(Age) AS null_age,
  COUNT(*) - COUNT(Gender) AS null_gender,
  COUNT(*) - COUNT(`Medical Condition`) AS null_condition,
  COUNT(*) - COUNT(`Billing Amount`) AS null_billing
FROM workspace.default.healthcare_dataset;
-- Finding: 0 NULLs in all checked columns

-- Step 5: Check name case inconsistency
SELECT Name, INITCAP(Name) AS cleaned_name
FROM workspace.default.healthcare_dataset
LIMIT 10;
-- Finding: Names have inconsistent casing e.g. "Bobby JacksOn", "DaNnY sMitH"

-- Step 6: Create cleaned table
-- Fixes: Remove duplicates (DISTINCT), fix name casing (INITCAP), 
--        rename columns to underscore style (no spaces)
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

-- Step 7: Verify row count after deduplication
SELECT COUNT(*) AS total_rows FROM workspace.default.healthcare_clean;
-- Expected: ~54,966 (55,500 - 534 duplicates)

-- Step 8: Check for negative billing amounts
SELECT COUNT(*) AS negative_billing_count
FROM workspace.default.healthcare_clean
WHERE billing_amount < 0;
-- Finding: 106 rows with negative billing

-- Step 9: Fix negative billing using ABS() — create final table
CREATE TABLE workspace.default.healthcare_final AS
SELECT 
  name,
  age,
  gender,
  blood_type,
  medical_condition,
  date_of_admission,
  discharge_date,
  doctor,
  hospital,
  insurance_provider,
  ABS(billing_amount) AS billing_amount,
  room_number,
  admission_type,
  medication,
  test_results
FROM workspace.default.healthcare_clean;

-- Step 10: Verify no negative billing in final table
SELECT COUNT(*) AS negative_check 
FROM workspace.default.healthcare_final 
WHERE billing_amount < 0;
-- Expected: 0

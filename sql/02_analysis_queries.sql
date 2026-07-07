-- ============================================================
-- Healthcare Data Analysis Queries
-- Platform: Databricks Free Edition
-- Source Table: workspace.default.healthcare_final
-- ============================================================

-- Query 1: Top Medical Conditions by Patient Volume
-- Concept: Window Function — SUM() OVER()
SELECT 
  medical_condition,
  COUNT(*) AS patient_count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM workspace.default.healthcare_final
GROUP BY medical_condition
ORDER BY patient_count DESC;

-- -------------------------------------------------------

-- Query 2: Billing Analysis by Insurance Provider
-- Concept: AVG, MIN, MAX, GROUP BY
SELECT 
  insurance_provider,
  COUNT(*) AS total_patients,
  ROUND(AVG(billing_amount), 2) AS avg_billing,
  ROUND(MIN(billing_amount), 2) AS min_billing,
  ROUND(MAX(billing_amount), 2) AS max_billing
FROM workspace.default.healthcare_final
GROUP BY insurance_provider
ORDER BY avg_billing DESC;

-- -------------------------------------------------------

-- Query 3: Age Group Distribution + Avg Billing
-- Concept: CASE WHEN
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

-- -------------------------------------------------------

-- Query 4: Admission Type + Condition Ranking
-- Concept: CTE (WITH clause) + RANK() OVER(PARTITION BY)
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

-- -------------------------------------------------------

-- Query 5: Length of Stay Analysis
-- Concept: DATEDIFF(), multi-column GROUP BY
SELECT 
  medical_condition,
  admission_type,
  ROUND(AVG(DATEDIFF(discharge_date, date_of_admission)), 1) AS avg_stay_days,
  COUNT(*) AS patient_count,
  ROUND(AVG(billing_amount), 2) AS avg_billing
FROM workspace.default.healthcare_final
GROUP BY medical_condition, admission_type
ORDER BY avg_stay_days DESC;

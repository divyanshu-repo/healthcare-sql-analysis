# Key Findings — Healthcare Data Analysis

## Data Quality Issues Found

| Issue | Count | Action |
|---|---|---|
| Duplicate rows | 534 | Removed via DISTINCT |
| NULL values | 0 | None needed |
| Inconsistent name casing | All rows | Fixed via INITCAP() |
| Negative billing amounts | 106 | Fixed via ABS() |
| Column names with spaces | 9 columns | Renamed to underscore style |

---

## Analysis Findings

**1. Disease Distribution**
All 6 conditions nearly equally distributed (~16-17% each).
Arthritis leads with 9,218 patients (16.77%).

**2. Insurance Billing**
Medicare has highest avg billing (~25,628).
All 5 providers have similar patient volumes (~11,000 each).

**3. Age Groups**
Above 60 = largest patient group (20,172 patients).
Under 18 = highest avg billing (28,512) but very small sample (116 patients).

**4. Admission Type + Condition**
Within each admission type, disease distribution is roughly even.
No single condition dominates any admission type.

**5. Length of Stay**
Cancer + Emergency = longest avg stay (16 days).
Higher stay days correlate with higher resource utilization.

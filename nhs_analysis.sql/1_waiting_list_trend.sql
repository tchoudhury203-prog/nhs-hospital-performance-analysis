-- Objective: Understand how the national waiting list has changed between March 2025 and March 2026.

/*
1.1	How has the total NHS waiting list changed over the 13 months?
1.2	How has the number of patients waiting within 18 weeks changed?
1.3	How has the number of patients waiting over 52 weeks changed?
1.4	What percentage of the overall waiting list is waiting within 18 weeks?
*/

SELECT
    reporting_month,
    SUM(total_incomplete_pathways) AS total_waiting_list,
    SUM(total_within_18_weeks) AS within_18_weeks,
    SUM(total_52_plus_weeks) AS waiting_over_52_weeks,
    ROUND(
    SUM(total_within_18_weeks) * 100.0
    / NULLIF(SUM(total_incomplete_pathways), 0),
    2
) AS pct_within_18_weeks
FROM stg_waiting_list
WHERE treatment_function_code = 'C_999'
GROUP BY reporting_month
ORDER BY reporting_month;
/* Why use "C_999"? Each provider has individual treatment-function records as well as an
 overall total row. We use the total rows for trust level totals rather than adding
  speciality rows and total rows together, which would double-count-patients. */
-- 3.1	Which trusts have the largest waiting lists?


SELECT
    treatment_function_code,
    treatment_function,
    SUM(total_incomplete_pathways) AS total_waiting_list,
    SUM(total_within_18_weeks) AS within_18_weeks,
    SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) AS waiting_19_51_weeks,
    SUM(total_52_plus_weeks) AS waiting_over_52_weeks,
    ROUND((SUM(total_within_18_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_18_weeks,
    ROUND((SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_19_51_weeks,
    ROUND((SUM(total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_over_52_weeks

FROM stg_waiting_list

WHERE
    reporting_month = '2026-03-31' AND
    treatment_function_code <> 'C_999'

GROUP BY treatment_function_code, treatment_function

ORDER BY total_waiting_list DESC

LIMIT 10;


-- 3.2	Which specialties have the highest percentage of patients waiting over 18 weeks?

SELECT
    treatment_function_code,
    treatment_function,
    SUM(total_incomplete_pathways) AS total_waiting_list,
    SUM(total_within_18_weeks) AS within_18_weeks,
    SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) AS waiting_19_51_weeks,
    SUM(total_52_plus_weeks) AS waiting_over_52_weeks,
    ROUND((SUM(total_within_18_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_18_weeks,
    ROUND((SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_19_51_weeks,
    ROUND((SUM(total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_over_52_weeks
FROM stg_waiting_list
WHERE
    reporting_month = '2026-03-31' AND
    treatment_function_code <> 'C_999'
GROUP BY treatment_function_code, treatment_function
ORDER BY pct_18_weeks ASC
LIMIT 10;

-- 3.3	Which specialties have the highest number of patients waiting over 52 weeks?

SELECT
    treatment_function_code,
    treatment_function,
    SUM(total_incomplete_pathways) AS total_waiting_list,
    SUM(total_within_18_weeks) AS within_18_weeks,
    SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) AS waiting_19_51_weeks,
    SUM(total_52_plus_weeks) AS waiting_over_52_weeks,
    ROUND((SUM(total_within_18_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_18_weeks,
    ROUND((SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_19_51_weeks,
    ROUND((SUM(total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_over_52_weeks
FROM stg_waiting_list
WHERE
    reporting_month = '2026-03-31' AND
    treatment_function_code <> 'C_999'
GROUP BY treatment_function_code, treatment_function
ORDER BY waiting_over_52_weeks DESC
LIMIT 10;


-- 3.4	How have waiting lists changed across specialties over the 13 months?

WITH speciality_performance AS (

SELECT
    treatment_function_code,
    treatment_function,

    SUM(CASE
        WHEN reporting_month = '2025-03-31'
        THEN total_incomplete_pathways
        ELSE 0
    END) AS waiting_list_mar_2025,

  
    SUM(CASE
        WHEN reporting_month = '2026-03-31'
        THEN total_incomplete_pathways
        ELSE 0
    END) AS waiting_list_mar_2026,

  ROUND(
    SUM(CASE
        WHEN reporting_month = '2025-03-31'
        THEN total_within_18_weeks
        ELSE 0
    END) * 100.0
    /
    NULLIF(SUM(CASE
        WHEN reporting_month = '2025-03-31'
        THEN total_incomplete_pathways
        ELSE 0
    END), 0),
    2
) AS pct_within_18_weeks_mar_2025,

  ROUND(
    SUM(CASE
        WHEN reporting_month = '2026-03-31'
        THEN total_within_18_weeks
        ELSE 0
    END) * 100.0
    /
    NULLIF(SUM(CASE
        WHEN reporting_month = '2026-03-31'
        THEN total_incomplete_pathways
        ELSE 0
    END), 0),
    2
) AS pct_within_18_weeks_mar_2026


FROM stg_waiting_list
WHERE
    reporting_month IN ('2025-03-31', '2026-03-31') AND
    treatment_function_code <> 'C_999'
GROUP BY treatment_function_code, treatment_function

HAVING
    SUM(CASE
        WHEN reporting_month = '2025-03-31'
        THEN total_incomplete_pathways
        ELSE 0
    END) > 0

    AND

    SUM(CASE
        WHEN reporting_month = '2026-03-31'
        THEN total_incomplete_pathways
        ELSE 0
    END) > 0

)

SELECT *,
    ROUND(
        pct_within_18_weeks_mar_2026 - pct_within_18_weeks_mar_2025,
        2
    ) AS change_pct_points 
FROM speciality_performance
ORDER BY change_pct_points ASC;
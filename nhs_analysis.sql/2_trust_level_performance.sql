-- Compare waiting-list performance across individual NHS providers.

-- 2.1	Which trusts have the largest waiting lists?


SELECT
    provider_code,
    provider_name,
    SUM(total_incomplete_pathways) AS total_waiting_list,
    SUM(total_within_18_weeks) AS within_18_weeks,
    SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) AS waiting_19_51_weeks,
    SUM(total_52_plus_weeks) AS waiting_over_52_weeks,
    ROUND((SUM(total_within_18_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_18_weeks,
    ROUND((SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_19_51_weeks,
    ROUND((SUM(total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_over_52_weeks
FROM stg_waiting_list
WHERE
    treatment_function_code = 'C_999' AND
    reporting_month = '2026-03-31'
GROUP BY provider_code, provider_name
ORDER BY total_waiting_list DESC
LIMIT 10;


-- 2.2	Which trusts have the highest percentage of patients waiting over 18 weeks?


SELECT
    provider_code,
    provider_name,
    SUM(total_incomplete_pathways) AS total_waiting_list,
    SUM(total_within_18_weeks) AS within_18_weeks,
    SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) AS waiting_19_51_weeks,
    SUM(total_52_plus_weeks) AS waiting_over_52_weeks,
    ROUND((SUM(total_within_18_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_18_weeks,
    ROUND((SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_19_51_weeks,
    ROUND((SUM(total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_over_52_weeks
FROM stg_waiting_list
WHERE
    treatment_function_code = 'C_999' AND
    reporting_month = '2026-03-31' AND
    total_incomplete_pathways >= 10000
GROUP BY provider_code, provider_name
ORDER BY pct_18_weeks ASC
LIMIT 10;

-- 2.3	Which trusts have the highest number of patients waiting over 52 weeks?

SELECT
    provider_code,
    provider_name,
    SUM(total_incomplete_pathways) AS total_waiting_list,
    SUM(total_within_18_weeks) AS within_18_weeks,
    SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) AS waiting_19_51_weeks,
    SUM(total_52_plus_weeks) AS waiting_over_52_weeks,
    ROUND((SUM(total_within_18_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_18_weeks,
    ROUND((SUM(total_incomplete_pathways - total_within_18_weeks - total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_19_51_weeks,
    ROUND((SUM(total_52_plus_weeks) * 100.0) / NULLIF(SUM(total_incomplete_pathways), 0), 2) AS pct_over_52_weeks
FROM stg_waiting_list
WHERE
    treatment_function_code = 'C_999' AND
    reporting_month = '2026-03-31'
GROUP BY provider_code, provider_name
ORDER BY waiting_over_52_weeks DESC
LIMIT 10;

-- 2.4	Which trusts have experienced the greatest improvement or deterioration in waiting-list performance?


WITH trust_performance AS (

SELECT
    provider_code,
    MAX(CASE
    WHEN reporting_month = '2026-03-31'
    THEN provider_name
END) AS provider_name,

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
    treatment_function_code = 'C_999' AND
    reporting_month IN ('2025-03-31', '2026-03-31')
GROUP BY provider_code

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
FROM trust_performance
ORDER BY change_pct_points ASC;
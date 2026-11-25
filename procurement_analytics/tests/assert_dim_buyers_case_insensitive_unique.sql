SELECT
    UPPER(TRIM(buyer_id)) AS normalised_buyer_id,
    COUNT(*) AS occurrences
FROM {{ ref('dim_buyers') }}
GROUP BY UPPER(TRIM(buyer_id))
HAVING COUNT(*) > 1
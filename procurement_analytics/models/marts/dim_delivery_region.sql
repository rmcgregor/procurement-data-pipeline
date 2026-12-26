-- The source publishes UK-prefixed codes. ONS uses the same codes prefixed TL.
WITH codes AS (
    SELECT DISTINCT
        delivery_region_code,
        CASE
            WHEN delivery_region_code LIKE 'UK_%'
            THEN 'TL' || SUBSTR(delivery_region_code, 3)
        END AS itl_code
    FROM {{ ref('procurement_delivery_regions') }}
),

itl1 AS (
    SELECT DISTINCT itl1_code, itl1_name
    FROM {{ source('procurement', 'ref_itl') }}
),

itl2 AS (
    SELECT DISTINCT itl2_code, itl2_name
    FROM {{ source('procurement', 'ref_itl') }}
),

itl3 AS (
    SELECT DISTINCT itl3_code, itl3_name, itl2_code
    FROM {{ source('procurement', 'ref_itl') }}
),

matched AS (
    SELECT
        c.delivery_region_code,
        CASE
            WHEN c.delivery_region_code = 'NOT_STATED' THEN 'Not stated'
            WHEN c.delivery_region_code = 'UK' THEN 'UK-wide'
            WHEN itl1.itl1_code IS NOT NULL THEN 'UK region'
            WHEN c.delivery_region_code LIKE 'UK%' THEN 'Unrecognised'
            ELSE 'Outside UK'
        END AS delivery_category,
        itl1.itl1_code,
        itl1.itl1_name,
        itl2.itl2_code,
        itl2.itl2_name,
        itl3.itl3_code,
        itl3.itl3_name,
        -- Older codes still match a main region but not the current detailed list
        CASE
            WHEN itl1.itl1_code IS NOT NULL
            THEN c.itl_code = itl1.itl1_code
                OR itl2.itl2_code IS NOT NULL
        END AS is_current_itl_code
    FROM codes AS c
    LEFT JOIN itl1
        ON SUBSTR(c.itl_code, 1, 3) = itl1.itl1_code
    LEFT JOIN itl3
        ON c.itl_code = itl3.itl3_code
    LEFT JOIN itl2
        ON COALESCE(itl3.itl2_code, c.itl_code) = itl2.itl2_code
)

SELECT
    delivery_region_code,
    delivery_category,
    COALESCE(itl1_name, delivery_category) AS delivery_region_name,
    itl1_code,
    itl1_name,
    itl2_code,
    itl2_name,
    itl3_code,
    itl3_name,
    is_current_itl_code
FROM matched

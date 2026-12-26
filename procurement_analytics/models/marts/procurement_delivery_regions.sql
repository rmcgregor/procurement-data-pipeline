-- Use the latest release that has a delivery region, as later releases can omit it
WITH latest_located_release AS (
    SELECT
        ocid,
        release_id,
        ROW_NUMBER() OVER (
            PARTITION BY ocid
            ORDER BY release_date DESC, release_id DESC
        ) AS row_num
    FROM (
        SELECT DISTINCT
            ocid,
            release_id,
            release_date
        FROM {{ ref('stg_procurement_delivery') }}
    )
),

latest_regions AS (
    SELECT DISTINCT
        s.ocid,
        s.delivery_region_code
    FROM {{ ref('stg_procurement_delivery') }} AS s
    INNER JOIN latest_located_release AS l
        ON s.ocid = l.ocid
       AND s.release_id = l.release_id
    WHERE l.row_num = 1
),

uk_wide AS (
    SELECT ocid
    FROM latest_regions
    WHERE delivery_region_code = 'UK'
),

-- UK-wide already covers any specific UK region listed beside it
selected_regions AS (
    SELECT
        r.ocid,
        r.delivery_region_code
    FROM latest_regions AS r
    LEFT JOIN uk_wide AS u
        ON r.ocid = u.ocid
    WHERE u.ocid IS NULL
       OR r.delivery_region_code = 'UK'
       OR r.delivery_region_code NOT LIKE 'UK%'
)

SELECT
    p.ocid,
    COALESCE(s.delivery_region_code, 'NOT_STATED') AS delivery_region_code
FROM {{ ref('current_procurements') }} AS p
LEFT JOIN selected_regions AS s
    ON p.ocid = s.ocid

SELECT
    ocid,
    delivery_region_code,
    COUNT(*) AS total
FROM {{ ref('procurement_delivery_regions') }}
GROUP BY ocid, delivery_region_code
HAVING COUNT(*) > 1

WITH items AS (
    SELECT
        r.release_id,
        r.ocid,
        r.release_date,
        i.value AS item
    FROM {{ source('procurement', 'raw_releases') }} AS r,
         json_each(r.raw_json, '$.tender.items') AS i

    UNION ALL

    SELECT
        r.release_id,
        r.ocid,
        r.release_date,
        i.value AS item
    FROM {{ source('procurement', 'raw_releases') }} AS r,
         json_each(r.raw_json, '$.awards') AS a,
         json_each(a.value, '$.items') AS i

    UNION ALL

    SELECT
        r.release_id,
        r.ocid,
        r.release_date,
        i.value AS item
    FROM {{ source('procurement', 'raw_releases') }} AS r,
         json_each(r.raw_json, '$.contracts') AS c,
         json_each(c.value, '$.items') AS i
)

SELECT DISTINCT
    items.release_id,
    items.ocid,
    items.release_date,
    UPPER(TRIM(d.value ->> '$.region')) AS delivery_region_code
FROM items,
     json_each(items.item, '$.deliveryAddresses') AS d
WHERE NULLIF(TRIM(d.value ->> '$.region'), '') IS NOT NULL

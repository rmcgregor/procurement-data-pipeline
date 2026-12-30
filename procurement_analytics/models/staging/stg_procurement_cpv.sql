-- Tender notices list categories under tender items, award notices under award items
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
)

SELECT
    items.release_id,
    items.ocid,
    items.release_date,
    json_extract_string(c.value, '$.id') AS cpv_code,
    json_extract_string(c.value, '$.description') AS cpv_description
FROM items,
     json_each(items.item, '$.additionalClassifications') AS c
WHERE json_extract_string(c.value, '$.scheme') = 'CPV'
  AND json_extract_string(c.value, '$.id') IS NOT NULL

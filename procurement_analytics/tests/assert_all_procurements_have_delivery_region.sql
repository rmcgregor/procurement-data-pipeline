SELECT p.ocid
FROM {{ ref('current_procurements') }} AS p
LEFT JOIN {{ ref('procurement_delivery_regions') }} AS d
    ON p.ocid = d.ocid
WHERE d.ocid IS NULL

SELECT p.ocid
FROM {{ ref('procurement_delivery_regions') }} AS p
INNER JOIN {{ ref('dim_delivery_region') }} AS d
    ON p.delivery_region_code = d.delivery_region_code
GROUP BY p.ocid
HAVING BOOL_OR(d.delivery_category = 'UK-wide')
   AND BOOL_OR(d.delivery_category = 'UK region')

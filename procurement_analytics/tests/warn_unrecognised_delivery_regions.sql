{{ config(severity='warn') }}

SELECT delivery_region_code
FROM {{ ref('dim_delivery_region') }}
WHERE delivery_category = 'Unrecognised'

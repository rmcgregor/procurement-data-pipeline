WITH ranked_buyers AS (

    SELECT
        buyer_id,
        buyer_name,
        locality,
        postcode,
        postcode_key,
        region,
        country,
        release_date,

        ROW_NUMBER() OVER (
            PARTITION BY buyer_id
            ORDER BY release_date DESC
        ) AS row_num,

        ROW_NUMBER() OVER (
            PARTITION BY buyer_id
            ORDER BY
                CASE
                    WHEN NULLIF(TRIM(postcode_key), '') IS NOT NULL
                    THEN 0
                    ELSE 1
                END,
                release_date DESC
        ) AS address_row_num

    FROM {{ ref('stg_buyers') }}

)

SELECT
    b.buyer_id,
    b.buyer_name,
    a.locality,
    a.postcode,
    a.postcode_key,
    a.region,
    a.country,
    b.release_date AS latest_release_date

FROM ranked_buyers b

LEFT JOIN ranked_buyers a
    ON b.buyer_id = a.buyer_id
    AND a.address_row_num = 1

WHERE b.row_num = 1
SELECT
    r.release_id,
    r.ocid,
    r.release_date,
    c.value ->> '$.id' AS contract_id,
    c.value ->> '$.awardID' AS award_id,
    c.value ->> '$.status' AS contract_status,
    CAST(c.value ->> '$.dateSigned' AS TIMESTAMPTZ) AS date_signed,
    CAST(c.value ->> '$.period.startDate' AS TIMESTAMPTZ) AS contract_start_date,
    CAST(c.value ->> '$.period.endDate' AS TIMESTAMPTZ) AS contract_end_date,
    CAST(c.value ->> '$.value.amount' AS DECIMAL(19,2)) AS contract_value,
    CAST(c.value ->> '$.value.amountGross' AS DECIMAL(19,2)) AS contract_value_gross,
    c.value ->> '$.value.currency' AS currency,
    COALESCE(json_array_length(c.value, '$.amendments') > 0, FALSE) AS is_contract_change
FROM {{ source('procurement', 'raw_releases') }} AS r,
     json_each(r.raw_json, '$.contracts') AS c

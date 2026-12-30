-- One row per award, using its latest version. A later release can omit earlier awards, so
-- this looks at every release instead of only the procurement's latest one
WITH latest_awards AS (
    SELECT *
    FROM {{ ref('stg_awards') }}
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY ocid, award_id
        ORDER BY release_date DESC, release_id DESC
    ) = 1
),

supplier_counts AS (
    SELECT
        release_id,
        award_id,
        -- GB-COH-0 is a placeholder ID, so those suppliers are told apart by name
        COUNT(DISTINCT
            CASE
                WHEN supplier_id = 'GB-COH-0' THEN UPPER(TRIM(supplier_name))
                ELSE supplier_id
            END
        ) AS supplier_count
    FROM {{ ref('stg_award_suppliers') }}
    GROUP BY release_id, award_id
),

-- The value is published on the award or on its contract, never both
valued_awards AS (
    SELECT
        a.ocid,
        a.release_id,
        a.release_date,
        a.award_id,
        a.award_title,
        a.award_status,
        COALESCE(c.date_signed, a.award_date) AS awarded_at,
        COALESCE(c.contract_start_date, a.contract_start_date) AS contract_start_at,
        COALESCE(c.contract_end_date, a.contract_end_date) AS contract_end_at,
        COALESCE(a.award_value, c.contract_value) AS award_value,
        COALESCE(a.award_value_gross, c.contract_value_gross) AS award_value_gross,
        COALESCE(a.currency, c.currency) AS currency,
        COALESCE(s.supplier_count, 0) AS supplier_count
    FROM latest_awards AS a
    LEFT JOIN {{ ref('stg_contracts') }} AS c
        ON a.release_id = c.release_id
       AND a.award_id = c.award_id
    LEFT JOIN supplier_counts AS s
        ON a.release_id = s.release_id
       AND a.award_id = s.award_id
)

SELECT
    v.ocid || '|' || v.award_id AS award_key,
    v.ocid,
    v.release_id,
    v.release_date,
    p.buyer_name,
    p.tender_title,
    v.award_id,
    v.award_title,
    v.award_status,
    CAST(v.awarded_at AT TIME ZONE 'Europe/London' AS DATE) AS award_date,
    CAST(v.contract_start_at AT TIME ZONE 'Europe/London' AS DATE) AS contract_start_date,
    CAST(v.contract_end_at AT TIME ZONE 'Europe/London' AS DATE) AS contract_end_date,
    v.award_value,
    v.award_value_gross,
    v.currency,
    v.supplier_count,
    p.framework_status = 'Framework' AS is_framework,
    COALESCE(v.award_value > 0, FALSE)
        AND COUNT(*) OVER (
            PARTITION BY v.release_id, v.award_value, v.currency
        ) > 1 AS is_repeated_value
FROM valued_awards AS v
INNER JOIN {{ ref('gold_procurement_overview') }} AS p
    ON v.ocid = p.ocid

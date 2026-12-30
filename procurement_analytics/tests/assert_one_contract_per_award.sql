-- current_awards joins contracts to awards one to one. More than one would duplicate award values
SELECT release_id, award_id, COUNT(*) AS total
FROM {{ ref('stg_contracts') }}
WHERE award_id IS NOT NULL
GROUP BY release_id, award_id
HAVING COUNT(*) > 1

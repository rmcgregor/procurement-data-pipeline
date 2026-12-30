# Awards and contract values

Status: approved 30 December 2026

## Intent

Show how much is awarded, to whom and when, alongside existing tender reporting. Today only tender values reach the report, covering 23% of procurements, and awards and suppliers are not used at all.

The purpose above is inferred from the request; correct it if it is wrong.

## Approaches

1. **Improve `current_awards` (chosen).** One awards table with values, dates and one key for suppliers and procurements.
2. **Separate contracts table for reporting.** Adds a join for almost no extra data: a contract always belongs to one award.
3. **Award values on `gold_procurement_overview`.** Simple, but hides who won what.

## Design

- `stg_contracts` (new, staging): one row per contract per release.
- `stg_awards`: adds the contract period published on the award.
- `current_awards`: one row per award, using the latest version of each `ocid` and `award_id`. Earlier versions were taken only from the procurement's latest release, which lost awards.
- `award_suppliers`: adds `award_key`, so Power BI can join on one column.

| `current_awards` column | Rule |
|---|---|
| `award_key` | `ocid` and `award_id` combined |
| `award_value`, `award_value_gross`, `currency` | From the award, otherwise its contract. The source never fills both |
| `award_date` | UK date the contract was signed, otherwise the award date |
| `contract_start_date`, `contract_end_date` | From the contract, otherwise the award |
| `supplier_count` | Distinct suppliers on the award |
| `is_framework` | True where the procurement is flagged as a framework |
| `is_repeated_value` | True where several awards in one notice have the same value above zero |

## Reporting rules

- Report contract and framework values as separate totals. Framework values are spending limits, not spend.
- Some frameworks are not flagged in the source, so they remain in the contract total.
- Never add award values by supplier. Shared awards count in full for each supplier.
- Do not add different currencies together.

## Not included

- Contract changes, terminations and final values: most refer to awards from before the data starts.
- Splitting values between suppliers or awards.
- Changes to the Power BI report itself.

## Known limit

Older-style award numbers include the notice number, so a correction to one appears as a second award. This affects at most 18 awards in the local October data.

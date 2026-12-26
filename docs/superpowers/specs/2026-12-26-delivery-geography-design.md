# Delivery geography for procurements

Status: approved 26 December 2026

## Intent

Report procurements by where the work is delivered. Today geography is linked only to buyers, so regional reporting shows where the buying organisation's office is.

The purpose above is inferred from the request; correct it if it is wrong.

## Goals

- Filter and count procurements by delivery region in Power BI.
- Keep buyer geography unchanged, so either can be used.
- Make gaps and nationwide contracts visible instead of hiding them.

## Not included

- Delivery postcode, local authority or coordinates: the source does not publish them.
- Filling gaps from buyer or supplier addresses, or from place names in text.
- Splitting contract values between regions.
- Changes to the Power BI report itself.

## What the data looks like

Profiled from the local `procurement.duckdb` (7,098 procurements, releases from 30 September to 24 October 2026). MotherDuck, which the pipeline uses, has not been checked.

- Regions are in `items[].deliveryAddresses[].region`, under `tender`, `awards` and `contracts`.
- 5,528 procurements (78%) have at least one region in some release. For 62 of them, the latest release has none.
- Codes are `UK` or a `UK`-prefixed region code at one of three levels of detail (`UKC`, `UKC2`, `UKC22`), or a code for somewhere outside the UK.
- `ref_itl` uses the same codes with a `TL` prefix. 65 of the UK codes used, affecting 1,199 procurements, are not in the 2025 list. All of them still match one of the 12 main (ITL1) regions on their first three characters.

## Approaches

1. **Link table plus a delivery region dimension (chosen).** Handles procurements with several regions and follows the existing `procurement_buyers` and `procurement_categories` pattern. Regional values overlap where a procurement has several regions.
2. **One region column on `gold_procurement_overview`.** Simpler, but has to discard or blur the 419 procurements that list several regions.
3. **Extend `dim_geography`.** One geography table, but it is keyed on postcode and delivery data has none, so it would mix two levels of detail.

## Design

### `stg_procurement_delivery` (new, staging)

One row per release and distinct delivery region code, combining `tender`, `awards` and `contracts`. Codes are trimmed and upper-cased; blanks are dropped.

### `procurement_delivery_regions` (new, mart)

Columns: `ocid`, `delivery_region_code`. One row per procurement and region.

- Uses the latest release that has a region, ordered by `release_date DESC, release_id DESC`, as `procurement_categories` does.
- If `UK` is listed, the procurement is UK-wide and any specific UK regions listed beside it are dropped. Codes outside the UK are kept. This affects 28 procurements.
- Every procurement in `current_procurements` without a region gets one `NOT_STATED` row.

### `dim_delivery_region` (new, mart)

One row per `delivery_region_code` used in the link table.

| Column | Content |
|---|---|
| `delivery_region_code` | Code as published, or `NOT_STATED` |
| `delivery_category` | `UK region`, `UK-wide`, `Outside UK`, `Not stated` or `Unrecognised` |
| `delivery_region_name` | ITL1 region name, otherwise the category name |
| `itl1_code`, `itl1_name` | Main region, matched on the first three characters |
| `itl2_code`, `itl2_name` | Filled only when the code matches the 2025 list |
| `itl3_code`, `itl3_name` | Filled only when the code matches the 2025 list |
| `is_current_itl_code` | False for UK region codes missing from the 2025 list; null for other categories |

`Unrecognised` is for a UK code that matches no main region. There are none today.

`ref_itl` is added to `sources.yml`. No new download, Python code or pipeline step is needed: the existing `dbt run` and `dbt test` steps pick the models up.

### Power BI relationship

`dim_delivery_region` → `procurement_delivery_regions` → `gold_procurement_overview`, matching the buyer link. Count distinct `ocid`.

## Reporting rules

- UK-wide contracts are outside regional totals and shown as their own category.
- A procurement in several regions counts once in each, with its full value in each. Regional figures therefore do not add up to the overall total.
- 274 procurements list all nine English regions and no other UK region. They count in each of the nine, because the publisher named them.

## Checks

- Tests: `not_null` and `unique` on the dimension key; unique `ocid` and region pairs; relationships from the link table to the dimension and to `gold_procurement_overview`; accepted values for `delivery_category`; every current procurement appears in the link table; no procurement has both `UK-wide` and `UK region`.
- A warning, not a failure, if any code is `Unrecognised`, so one bad source code cannot stop the daily run.
- Expected counts on the local data:

| Category | Distinct procurements |
|---|---|
| UK region | 4,224 |
| UK-wide | 1,252 |
| Outside UK | 75 |
| Not stated | 1,570 |

These sum to 7,121, not 7,098, because 23 procurements are in two categories: a UK one and `Outside UK`.

## Left to the builder

SQL layout, test file names and README wording.

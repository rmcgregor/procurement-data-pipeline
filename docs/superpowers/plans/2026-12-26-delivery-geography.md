# Delivery Geography Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Link procurements to the regions where work is delivered.

**Architecture:** One staging model extracts region codes from raw JSON. A link table picks each procurement's current regions and a dimension names and categorises them.

**Tech Stack:** dbt-core 1.12.5, dbt-duckdb 1.11.0, DuckDB / MotherDuck

**Spec:** `docs/superpowers/specs/2026-12-26-delivery-geography-design.md`

## Global Constraints

- Never run dbt with the project profile while developing: it targets `md:procurement`. Use a scratch profile and a copy of `procurement.duckdb`.
- Categories, exactly: `UK region`, `UK-wide`, `Outside UK`, `Not stated`, `Unrecognised`. Missing key: `NOT_STATED`.
- Leave the user's existing uncommitted files alone. Do not commit unless asked.

## Review Focus

- Latest release has no region: use the latest one that does.
- Region dropped in a newer release that lists others: only the newer list applies.
- `UK` listed with specific regions: UK-wide only, overseas codes kept.
- Lower-case or padded codes: treated as the same region.
- Unknown `UK` code: `Unrecognised`, a warning and not a failed run.

---

### Task 1: Staging and link table

**Files:**
- Create: `models/staging/stg_procurement_delivery.sql`, `models/marts/procurement_delivery_regions.sql`, `models/marts/delivery_unit_tests.yml`
- Create: `tests/assert_procurement_delivery_regions_unique_key.sql`, `tests/assert_all_procurements_have_delivery_region.sql`
- Modify: `models/marts/current_procurements.yml`

**Interfaces:**
- Produces: `stg_procurement_delivery(release_id, ocid, release_date, delivery_region_code)`
- Produces: `procurement_delivery_regions(ocid, delivery_region_code)`

- [ ] Write dbt unit test `delivery_regions_follow_selection_rules`: fallback to an earlier release, newest list wins, `UK` + `UKC` + `FR` gives `UK` + `FR`, no region gives `NOT_STATED`.
- [ ] Write dbt unit test `delivery_codes_are_extracted_and_cleaned`: codes from tender, awards and contracts; `" ukc "` becomes `UKC`; blanks dropped; duplicates collapsed.
- [ ] Run them. Expected: failure because the models do not exist.
- [ ] Implement both models, add column tests, rerun. Expected: pass.

### Task 2: Delivery region dimension

**Files:**
- Create: `models/marts/dim_delivery_region.sql`, `tests/assert_uk_wide_excludes_uk_regions.sql`, `tests/warn_unrecognised_delivery_regions.sql`
- Modify: `models/staging/sources.yml` (add `ref_itl`), `models/marts/current_procurements.yml`, `models/marts/delivery_unit_tests.yml`, `README.md`

**Interfaces:**
- Consumes: `procurement_delivery_regions`, source `ref_itl(itl1_code … itl3_name)`
- Produces: `dim_delivery_region` with the columns in the spec

- [ ] Write unit test `delivery_regions_are_categorised` covering `UK`, `UKC`, a current ITL3 code, an old code, `UKZ`, `FR` and `NOT_STATED`.
- [ ] Run it. Expected: failure because the model does not exist.
- [ ] Implement the model and tests, rerun. Expected: pass.

### Task 3: Whole-project check

- [ ] `dbt run` then `dbt test` against the scratch copy. Expected: no failure caused by this change.
- [ ] Compare distinct procurements per category with the spec: 4,224 / 1,252 / 75 / 1,570.

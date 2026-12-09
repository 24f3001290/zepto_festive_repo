# Zepto Festive Demand Plan — SQL, Python & Spreadsheet Stocking-Risk Review

End-to-end demand planning, independent Python verification, and stocking-risk review for Zepto's 4-week festive window (weeks 89–92) across 20 active SKUs and 1 new launch SKU.

## Repository Structure
- `generate_data.py` — Deterministic data generator (`random.Random(2026)`) creating `zepto_festive.db`.
- `zepto_festive.db` — SQLite database (`skus`, `calendar_weeks`, `weekly_sales`, `committed_orders`).
- `verify.sql` — Row count and seasonal split verification queries.
- `01_foundations.sql` — Core SQL filtering, sorting, null handling, and calculated column queries.
- `02_aggregation_joins.sql` — Category aggregations, `LEFT JOIN` coverage check, and seasonal stock-out incidence via CTEs.
- `03_ranking_windows.sql` — Window-function ranking for the 8 Focus SKUs and running weekly totals.
- `04_plan.sql` — Clean-week baseline & category uplift plan query, Focus-List export query, and all-weeks uplift comparison.
- `05_holdback.sql` — Out-of-sample hold-back accuracy check (weeks 73–84 clean baseline vs weeks 85–88 actuals).
- `06_index.sql` — Query plan comparison (`EXPLAIN QUERY PLAN`) before and after indexing `weekly_sales(sku_id)`.
- `sku_plan.csv` — Unedited 20-SKU festive demand and commitment table exported from SQLite.
- `focus_weeks.csv` — Unedited 92 clean historical rows (weeks 77–88) for the 8 Focus SKUs.
- `cross_check.py` — Independent plain-Python verification of baselines, stock-out incidences, and category uplifts.
- `python_check_output.txt` — Verification output confirming `ALL CHECKS PASSED`.
- `zepto_festive_risk_review.xlsx` — Excel workbook containing `Plan`, `Focus Weeks`, `Category View`, and `Focus Stats` with dynamic formulas and conditional formatting.
- `docs/decision_memo.md` — Executive decision memo for category leads.
- `ai_log.md` — Structured AI prompt, draft-to-prompt iterations, and validation log.

import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----

rows = fetch_rows("""
SELECT w.week_no, w.sku_id, s.category, w.units_sold, w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
""")

def clean_values(rows, sku_id, first_week, last_week):
    result = []
    for r in rows:
        if r["sku_id"] == sku_id and r["stockout_days"] == 0 and first_week <= r["week_no"] <= last_week:
            result.append(r["units_sold"])
    return result

def mean_of(values):
    return sum(values) / len(values)

sku_ids = []
sku_to_cat = {}
for r in rows:
    sid = r["sku_id"]
    if sid not in sku_to_cat:
        sku_ids.append(sid)
        sku_to_cat[sid] = r["category"]
sku_ids.sort()

sql_baselines_rows = fetch_rows("""
SELECT sku_id, ROUND(AVG(units_sold), 2) AS b
FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88 AND stockout_days = 0
GROUP BY sku_id
""")
sql_baselines = {r["sku_id"]: r["b"] for r in sql_baselines_rows}

failures = 0
lines = []

for sid in sku_ids:
    vals = clean_values(rows, sid, 77, 88)
    py_base = round(mean_of(vals), 2)
    sql_base = sql_baselines.get(sid)
    if py_base == sql_base:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1
    lines.append(f"SKU {sid} | clean weeks {len(vals)} | baseline {py_base} | SQL {sql_base} | {status}")

season_total = {}
season_stockout = {}
for r in rows:
    s = r["season"]
    season_total[s] = season_total.get(s, 0) + 1
    if r["stockout_days"] > 0:
        season_stockout[s] = season_stockout.get(s, 0) + 1

expected_incidence = {"Festive": 22.5, "Regular": 6.01}
for s in ["Festive", "Regular"]:
    pct = round(season_stockout.get(s, 0) * 100.0 / season_total[s], 2)
    if pct != expected_incidence[s]:
        failures += 1
    lines.append(f"{s} | stock-out incidence {pct}%")

cat_uplifts = {}
for sid in sku_ids:
    pre_vals = clean_values(rows, sid, 25, 36)
    fest_vals = clean_values(rows, sid, 37, 40)
    if len(pre_vals) > 0 and len(fest_vals) > 0:
        u = mean_of(fest_vals) / mean_of(pre_vals)
        cat = sku_to_cat[sid]
        if cat not in cat_uplifts:
            cat_uplifts[cat] = []
        cat_uplifts[cat].append(u)

sql_uplift_rows = fetch_rows("""
WITH bp AS (SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales WHERE week_no BETWEEN 25 AND 36 AND stockout_days = 0 GROUP BY sku_id),
fp AS (SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales WHERE week_no BETWEEN 37 AND 40 AND stockout_days = 0 GROUP BY sku_id)
SELECT s.category, AVG(fp.a / bp.a) AS u
FROM skus s
JOIN bp ON s.sku_id = bp.sku_id
JOIN fp ON s.sku_id = fp.sku_id
GROUP BY s.category
""")
sql_uplifts = {r["category"]: r["u"] for r in sql_uplift_rows}

for cat in sorted(cat_uplifts.keys()):
    py_u = round(mean_of(cat_uplifts[cat]), 4)
    sql_u_raw = sql_uplifts[cat]
    sql_u = round(sql_u_raw, 4)
    if abs(mean_of(cat_uplifts[cat]) - sql_u_raw) >= 0.0001:
        status = "MISMATCH"
        failures += 1
    else:
        status = "OK"
    lines.append(f"{cat} | uplift {py_u} | SQL {sql_u} | {status}")

if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")

print("\n".join(lines))

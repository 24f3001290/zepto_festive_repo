-- (a) Plan table query (exported to sku_plan.csv)
WITH pre_festive AS (
    SELECT sku_id, AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),
festive_weeks AS (
    SELECT sku_id, AVG(units_sold) AS fest_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT s.sku_id,
           s.category,
           (f.fest_avg / p.pre_avg) AS uplift
    FROM skus s
    JOIN pre_festive p ON s.sku_id = p.sku_id
    JOIN festive_weeks f ON s.sku_id = f.sku_id
),
category_uplift_cte AS (
    SELECT category,
           AVG(uplift) AS cat_uplift
    FROM sku_uplift
    GROUP BY category
),
current_baseline AS (
    SELECT sku_id,
           COUNT(*) AS clean_weeks,
           AVG(units_sold) AS base_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
      AND stockout_days = 0
    GROUP BY sku_id
)
SELECT s.sku_id,
       s.sku_name,
       s.category,
       cb.clean_weeks,
       ROUND(cb.base_units, 2) AS baseline_units,
       ROUND(cu.cat_uplift, 4) AS category_uplift,
       ROUND(cb.base_units * cu.cat_uplift, 0) AS planned_weekly_units,
       co.committed_weekly_units
FROM skus s
JOIN current_baseline cb ON s.sku_id = cb.sku_id
JOIN category_uplift_cte cu ON s.category = cu.category
JOIN committed_orders co ON s.sku_id = co.sku_id
ORDER BY s.sku_id;

-- (b) Clean rows for the 8 Focus-List SKUs in weeks 77-88 (exported to focus_weeks.csv)
WITH festive_sku_totals AS (
    SELECT s.sku_id,
           ROW_NUMBER() OVER (PARTITION BY s.category ORDER BY SUM(ws.units_sold) DESC) AS rn
    FROM weekly_sales ws
    JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.category
),
focus_skus AS (
    SELECT sku_id
    FROM festive_sku_totals
    WHERE rn <= 2
)
SELECT ws.week_no,
       ws.sku_id,
       s.sku_name,
       s.category,
       ws.units_sold
FROM weekly_sales ws
JOIN skus s ON ws.sku_id = s.sku_id
JOIN focus_skus fs ON ws.sku_id = fs.sku_id
WHERE ws.week_no BETWEEN 77 AND 88
  AND ws.stockout_days = 0
ORDER BY ws.sku_id, ws.week_no;

-- (c) All-weeks category uplift (without stockout_days = 0 filter)
WITH pre_festive_all AS (
    SELECT sku_id, AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
festive_all AS (
    SELECT sku_id, AVG(units_sold) AS fest_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),
sku_uplift_all AS (
    SELECT s.sku_id,
           s.category,
           (f.fest_avg / p.pre_avg) AS uplift
    FROM skus s
    JOIN pre_festive_all p ON s.sku_id = p.sku_id
    JOIN festive_all f ON s.sku_id = f.sku_id
)
SELECT category,
       ROUND(AVG(uplift), 4) AS category_uplift_all_weeks
FROM sku_uplift_all
GROUP BY category
ORDER BY category;

-- Comparison comment:
-- All-weeks category uplifts (Dry Fruits & Gifting: 2.0073, Pooja & Decor: 2.8552,
-- Snacks & Beverages: 1.3723, Sweets & Mithai: 2.2939) are systematically lower than
-- clean-week category uplifts (2.0771, 3.0651, 1.4270, 2.4028) because stock-outs occur
-- much more frequently during festive weeks (22.5% vs 6.01% in regular weeks), censoring
-- recorded festive sales downward relative to true unconstrained customer demand.

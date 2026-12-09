-- Hold-back check: baseline (clean weeks 73-84) vs actual average (all rows weeks 85-88)
WITH hb_baseline AS (
    SELECT sku_id, AVG(units_sold) AS baseline
    FROM weekly_sales
    WHERE week_no BETWEEN 73 AND 84
      AND stockout_days = 0
    GROUP BY sku_id
),
hb_actual AS (
    SELECT sku_id, AVG(units_sold) AS actual
    FROM weekly_sales
    WHERE week_no BETWEEN 85 AND 88
    GROUP BY sku_id
)
SELECT s.category,
       COUNT(*) AS sku_count,
       ROUND(AVG((a.actual - b.baseline) * 100.0 / b.baseline), 2) AS avg_gap_pct
FROM skus s
JOIN hb_baseline b ON s.sku_id = b.sku_id
JOIN hb_actual a ON s.sku_id = a.sku_id
GROUP BY s.category
ORDER BY s.category;

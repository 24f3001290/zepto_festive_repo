-- Verification Results:
-- skus: 21
-- calendar_weeks: 92 (Festive: 8, Regular: 84)
-- weekly_sales: 1760
-- committed_orders: 20

SELECT COUNT(*) AS skus_count FROM skus;
SELECT COUNT(*) AS calendar_weeks_count FROM calendar_weeks;
SELECT COUNT(*) AS weekly_sales_count FROM weekly_sales;
SELECT COUNT(*) AS committed_orders_count FROM committed_orders;

SELECT season, COUNT(*) AS week_count
FROM calendar_weeks
GROUP BY season;

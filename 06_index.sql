-- Before creating index:
-- EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;
-- |--SCAN weekly_sales

EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;

CREATE INDEX idx_ws_sku ON weekly_sales(sku_id);

-- After creating index:
-- EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;
-- |--SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)

EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;

-- Why sku_id suits an index:
-- The primary key on weekly_sales is (week_no, sku_id), so filtering solely by sku_id
-- cannot use the leftmost prefix of the primary key and forces a full table scan,
-- whereas a dedicated index on sku_id allows direct B-tree lookup of all rows for a SKU.

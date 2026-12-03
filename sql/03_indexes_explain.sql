\echo '=== BEFORE: no index on orders.customer_id / orders.order_date ==='

EXPLAIN ANALYZE
SELECT * FROM orders WHERE customer_id = 12345;

EXPLAIN ANALYZE
SELECT * FROM orders WHERE order_date BETWEEN '2026-01-01' AND '2026-01-31';

CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders (customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_order_date  ON orders (order_date);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id   ON order_items (order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items (product_id);
ANALYZE;

\echo '=== AFTER: indexes created ==='

EXPLAIN ANALYZE
SELECT * FROM orders WHERE customer_id = 12345;

EXPLAIN ANALYZE
SELECT * FROM orders WHERE order_date BETWEEN '2026-01-01' AND '2026-01-31';

EXPLAIN ANALYZE
SELECT customer_total(12345);

INSERT INTO customers (name, email, city, created_at)
SELECT 'Customer ' || g,
       'user' || g || '@example.com',
       (ARRAY['Dhaka','Chattogram','Rajshahi','Khulna','Sylhet','Rangpur'])[1 + (g % 6)],
       now() - (random() * 730 || ' days')::interval
FROM generate_series(1, 50000) g;

INSERT INTO products (name, category, price)
SELECT 'Product ' || g,
       (ARRAY['Electronics','Fashion','Grocery','Health','Home'])[1 + (g % 5)],
       round((50 + random() * 4950)::numeric, 2)
FROM generate_series(1, 500) g;

INSERT INTO orders (customer_id, status, order_date)
SELECT 1 + (random() * 49999)::int,
       (ARRAY['pending','paid','shipped','cancelled'])[1 + (random() * 3)::int],
       current_date - (random() * 730)::int
FROM generate_series(1, 200000);

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT o.id,
       1 + (random() * 499)::int,
       1 + (random() * 4)::int,
       round((50 + random() * 4950)::numeric, 2)
FROM orders o
CROSS JOIN generate_series(1, 3);

ANALYZE;

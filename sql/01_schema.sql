DROP VIEW  IF EXISTS v_daily_sales;
DROP TABLE IF EXISTS order_items, orders, products, customers CASCADE;

CREATE TABLE customers (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    city        VARCHAR(50)  NOT NULL,
    created_at  TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE TABLE products (
    id        SERIAL PRIMARY KEY,
    name      VARCHAR(120)  NOT NULL,
    category  VARCHAR(50)   NOT NULL,
    price     NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE orders (
    id          SERIAL PRIMARY KEY,
    customer_id INT         NOT NULL REFERENCES customers(id) ON DELETE RESTRICT,
    status      VARCHAR(20) NOT NULL CHECK (status IN ('pending','paid','shipped','cancelled')),
    order_date  DATE        NOT NULL
);

CREATE TABLE order_items (
    id         SERIAL PRIMARY KEY,
    order_id   INT           NOT NULL REFERENCES orders(id)   ON DELETE CASCADE,
    product_id INT           NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity   INT           NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);

CREATE VIEW v_daily_sales AS
SELECT o.order_date,
       COUNT(DISTINCT o.id)                AS orders,
       SUM(oi.quantity * oi.unit_price)    AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY o.order_date;

CREATE OR REPLACE FUNCTION customer_total(p_customer_id INT)
RETURNS NUMERIC AS $$
    SELECT COALESCE(SUM(oi.quantity * oi.unit_price), 0)
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    WHERE o.customer_id = p_customer_id
      AND o.status <> 'cancelled';
$$ LANGUAGE sql STABLE;

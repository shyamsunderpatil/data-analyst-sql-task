-- =========================================
-- DATA ANALYST INTERNSHIP - TASK 3 & TASK 4
-- =========================================

-- INTERVIEW QUESTION ANSWERS (IN COMMENTS)

-- 1. Difference between WHERE and HAVING:
--    WHERE filters rows before grouping; HAVING filters groups after GROUP BY.
--    Example: WHERE total_amount > 100 filters orders individually,
--             HAVING SUM(total_amount) > 1000 filters aggregated totals.

-- 2. Types of Joins:
--    INNER JOIN – returns matching rows in both tables.
--    LEFT JOIN – returns all from left table, matches from right.
--    RIGHT JOIN – returns all from right table, matches from left.
--    FULL OUTER JOIN – returns all rows from both sides, matches where possible.

-- 3. Calculate Average Revenue Per User:
--    AVG(total_spent) per customer.

-- 4. Subqueries:
--    A query inside another query, used for filtering or calculating intermediate results.

-- 5. Query Optimization:
--    Use indexes, limit selected columns, filter early, avoid unnecessary sorting.

-- 6. View:
--    A stored query that behaves like a table for easy reuse.

-- 7. Handling NULL:
--    Use COALESCE() or IS NULL to replace or filter NULL values.


-- =========================================
-- STEP 1: CREATE TABLES
-- =========================================

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    country VARCHAR(50)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =========================================
-- STEP 2: INSERT DUMMY DATA
-- =========================================

INSERT INTO customers VALUES
(1, 'Alice Johnson', 'alice@example.com', 'USA'),
(2, 'Bob Smith', 'bob@example.com', 'India'),
(3, 'Charlie Brown', 'charlie@example.com', 'UK');

INSERT INTO products VALUES
(101, 'Laptop', 'Electronics', 800),
(102, 'Mouse', 'Electronics', 20),
(103, 'Keyboard', 'Electronics', 50),
(104, 'Desk Chair', 'Furniture', 120);

INSERT INTO orders VALUES
(1001, 1, '2025-08-01', 820),
(1002, 2, '2025-08-02', 170),
(1003, 3, '2025-08-03', 120);

INSERT INTO order_items VALUES
(1, 1001, 101, 1, 800),
(2, 1001, 102, 1, 20),
(3, 1002, 103, 2, 100),
(4, 1002, 102, 1, 20),
(5, 1003, 104, 1, 120);

-- =========================================
-- STEP 3: BASIC SELECT, WHERE, ORDER BY, GROUP BY
-- =========================================

-- Customers from India
SELECT * FROM customers
WHERE country = 'India';

-- Orders sorted by amount
SELECT * FROM orders
ORDER BY total_amount DESC;

-- Total revenue per country
SELECT c.country, SUM(o.total_amount) AS total_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.country;

-- =========================================
-- STEP 4: JOINS
-- =========================================

-- INNER JOIN: Orders with customer names
SELECT o.order_id, c.name, o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id;

-- LEFT JOIN: All customers with orders (if any)
SELECT c.name, o.order_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- RIGHT JOIN: All orders with customer names
SELECT o.order_id, c.name
FROM orders o
RIGHT JOIN customers c ON o.customer_id = c.customer_id;

-- =========================================
-- STEP 5: SUBQUERY EXAMPLE
-- =========================================

-- Customers who spent more than 500 total
SELECT name FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING SUM(total_amount) > 500
);

-- =========================================
-- STEP 6: AGGREGATES
-- =========================================

-- Average Revenue Per User
SELECT AVG(total_spent) AS avg_revenue_per_user
FROM (
    SELECT customer_id, SUM(total_amount) AS total_spent
    FROM orders
    GROUP BY customer_id
) AS user_totals;

-- =========================================
-- STEP 7: CREATE A VIEW
-- =========================================

CREATE OR REPLACE VIEW customer_sales AS
SELECT c.name, c.country, SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.name, c.country;

-- View usage
SELECT * FROM customer_sales;

-- =========================================
-- STEP 8: OPTIMIZATION WITH INDEXES
-- =========================================

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);


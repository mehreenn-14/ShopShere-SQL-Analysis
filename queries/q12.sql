SELECT
    p.product_id,
    p.product_name,
    p.category
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

SELECT
    EXTRACT(YEAR FROM c.signup_date) AS signup_year,
    COUNT(*) AS customers_never_ordered
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
)
GROUP BY EXTRACT(YEAR FROM c.signup_date)
ORDER BY signup_year;
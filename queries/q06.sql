WITH order_values AS (
    SELECT 
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) AS order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id
)
SELECT 
    c.segment,
    COUNT(*) AS orders,
    SUM(ov.order_value) AS revenue,
    ROUND(AVG(ov.order_value), 2) AS avg_order_value
FROM order_values ov
JOIN customers c ON ov.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY avg_order_value DESC;
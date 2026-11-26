SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price)
        FILTER (WHERE EXTRACT(QUARTER FROM o.order_date) = 1) AS q1,
    SUM(oi.quantity * oi.unit_price)
        FILTER (WHERE EXTRACT(QUARTER FROM o.order_date) = 2) AS q2,
    SUM(oi.quantity * oi.unit_price)
        FILTER (WHERE EXTRACT(QUARTER FROM o.order_date) = 3) AS q3,
    SUM(oi.quantity * oi.unit_price)
        FILTER (WHERE EXTRACT(QUARTER FROM o.order_date) = 4) AS q4,
    SUM(oi.quantity * oi.unit_price) AS total_2025
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.status = 'delivered'
  AND o.order_date >= DATE '2025-01-01'
  AND o.order_date < DATE '2026-01-01'
GROUP BY p.category
ORDER BY total_2025 DESC;
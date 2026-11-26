SELECT
    c.region,
    COUNT(*) AS orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE o.status = 'cancelled'
        ) / COUNT(*),
        2
    ) AS cancel_rate_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE o.status = 'returned'
        ) / COUNT(*),
        2
    ) AS return_rate_pct
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.region
ORDER BY cancel_rate_pct DESC;
WITH gaps AS (
    SELECT
        o.customer_id,
        o.order_date::date -
            LAG(o.order_date::date) OVER (
                PARTITION BY o.customer_id
                ORDER BY o.order_date, o.order_id
            ) AS days_since_prev
    FROM orders o
    WHERE o.status = 'delivered'
)
SELECT
    c.segment,
    ROUND(AVG(g.days_since_prev), 1) AS avg_gap_days,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY g.days_since_prev
        )::numeric,
        1
    ) AS median_gap_days
FROM gaps g
JOIN customers c
    ON g.customer_id = c.customer_id
WHERE g.days_since_prev IS NOT NULL
GROUP BY c.segment
ORDER BY c.segment;
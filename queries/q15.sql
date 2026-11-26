WITH gaps AS (
    SELECT
        customer_id,
        order_id,
        order_date::date -
            LAG(order_date::date) OVER (
                PARTITION BY customer_id
                ORDER BY order_date, order_id
            ) AS days_since_prev
    FROM orders
    WHERE status = 'delivered'
),
customer_gaps AS (
    SELECT
        customer_id,
        COUNT(*) AS orders,
        ROUND(AVG(days_since_prev), 1) AS avg_gap_days,
        MAX(days_since_prev) AS longest_gap_days
    FROM gaps
    GROUP BY customer_id
    HAVING COUNT(*) >= 5
)
SELECT *
FROM customer_gaps
ORDER BY customer_id;
WITH order_sequence AS (
    SELECT
        customer_id,
        order_id,
        order_date::date AS order_date,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
        ) AS seq,
        LEAD(order_date::date) OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
        ) AS next_order_date
    FROM orders
    WHERE status = 'delivered'
),
first_orders AS (
    SELECT
        customer_id,
        order_date AS first_order_date,
        next_order_date,
        DATE_TRUNC('quarter', order_date)::date AS cohort
    FROM order_sequence
    WHERE seq = 1
      AND order_date + INTERVAL '90 days' <= DATE '2026-07-01'
)
SELECT
    TO_CHAR(cohort, 'YYYY-"Q"Q') AS cohort,
    COUNT(*) AS new_customers,
    COUNT(*) FILTER (
        WHERE next_order_date <= first_order_date + INTERVAL '90 days'
    ) AS repeat_within_90d,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE next_order_date <= first_order_date + INTERVAL '90 days'
        ) / COUNT(*),
        1
    ) AS repeat_rate_pct
FROM first_orders
GROUP BY cohort
ORDER BY cohort;
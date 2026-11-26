WITH customer_spend AS (
    SELECT
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) AS lifetime_spend
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id
)
SELECT
    COUNT(*) FILTER (
        WHERE lifetime_spend > (
            SELECT AVG(lifetime_spend)
            FROM customer_spend
        )
    ) AS customers_above_avg,
    COUNT(*) AS paying_customers,
    ROUND(AVG(lifetime_spend), 2) AS avg_customer_spend,
    ROUND(
        100.0 * SUM(lifetime_spend) FILTER (
            WHERE lifetime_spend > (
                SELECT AVG(lifetime_spend)
                FROM customer_spend
            )
        ) / SUM(lifetime_spend),
        1
    ) AS pct_of_revenue
FROM customer_spend;
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS month,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
      AND o.order_date >= DATE '2024-07-01'
      AND o.order_date < DATE '2026-07-01'
    GROUP BY DATE_TRUNC('month', o.order_date)
)
SELECT
    cur.month,
    cur.revenue,
    prev.revenue AS prev_month_revenue,
    ROUND(
        100.0 * (cur.revenue - prev.revenue)
        / NULLIF(prev.revenue, 0),
        1
    ) AS mom_growth_pct
FROM monthly cur
LEFT JOIN monthly prev
    ON prev.month = cur.month - INTERVAL '1 month'
ORDER BY cur.month;
WITH base AS (
    SELECT
        o.customer_id,
        DATE '2026-07-01' - MAX(o.order_date::date)
            AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.quantity * oi.unit_price) AS monetary
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
      AND o.order_date < DATE '2026-07-01'
    GROUP BY o.customer_id
),
scored AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(4) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(4) OVER (ORDER BY monetary ASC) AS m_score
    FROM base
),
labelled AS (
    SELECT
        *,
        CASE
            WHEN r_score = 4 AND f_score = 4 AND m_score = 4
                THEN '1 Champions'
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3
                THEN '2 Loyal Customers'
            WHEN r_score = 4 AND f_score <= 2
                THEN '3 New Customers'
            WHEN r_score >= 3 AND f_score <= 2
                THEN '4 Potential Loyalists'
            WHEN r_score <= 2 AND f_score >= 3
                THEN '5 At Risk'
            ELSE '6 Hibernating'
        END AS rfm_segment
    FROM scored
)
SELECT
    rfm_segment,
    COUNT(*) AS customers,
    ROUND(AVG(recency_days), 0) AS avg_recency_days,
    ROUND(AVG(frequency), 1) AS avg_orders,
    ROUND(AVG(monetary), 0) AS avg_spend,
    ROUND(
        100.0 * SUM(monetary) /
        SUM(SUM(monetary)) OVER (),
        1
    ) AS pct_of_revenue
FROM labelled
GROUP BY rfm_segment
ORDER BY rfm_segment;
WITH product_revenue AS (
    SELECT
        p.category,
        p.product_id,
        p.product_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.status = 'delivered'
    GROUP BY
        p.category,
        p.product_id,
        p.product_name
)
SELECT
    category,
    product_name,
    revenue,
    DENSE_RANK() OVER (
        PARTITION BY category
        ORDER BY revenue DESC
    ) AS rank_in_category,
    ROUND(
        100.0 * revenue /
        SUM(revenue) OVER (PARTITION BY category),
        1
    ) AS pct_of_category,
    ROUND(
        100.0 * SUM(revenue) OVER (
            PARTITION BY category
            ORDER BY revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) /
        SUM(revenue) OVER (PARTITION BY category),
        1
    ) AS cumulative_pct
FROM product_revenue
ORDER BY category, rank_in_category, product_name;
WITH ltv AS (
    SELECT
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) AS lifetime_value
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id
),
ranked AS (
    SELECT
        c.region,
        c.customer_id,
        c.first_name,
        l.lifetime_value,
        RANK() OVER (
            PARTITION BY c.region
            ORDER BY l.lifetime_value DESC
        ) AS region_rank,
        ROUND(
            100.0 * l.lifetime_value /
            SUM(l.lifetime_value) OVER (
                PARTITION BY c.region
            ),
            2
        ) AS pct_of_region
    FROM ltv l
    JOIN customers c
        ON l.customer_id = c.customer_id
)
SELECT *
FROM ranked
WHERE region_rank <= 3
ORDER BY region, region_rank;
# ShopSphere E-commerce Analysis --- Findings

## Purpose and scope

This document records the business question, SQL approach, workshop
checkpoint, and business interpretation for the ShopSphere SQL project.

The project uses PostgreSQL to analyse customers, orders, order items,
and products. The approaches below follow the *SQL for Data Analysis ·
Workshop Manual*.

**Validation note:** The figures labelled *workshop checkpoint* are the
expected values printed in the manual. They are reference values for
checking query output; they should not be described as independently
reproduced results unless the queries have actually been run against the
supplied database.

**Schema assumption:** All column names used in the queries are assumed
to be present in the relevant tables, as requested.

------------------------------------------------------------------------

## Beginner tier (Q1--Q7)

### Q1. Beginner question 1

The supplied manual extract begins with the Q2 checkpoint and does not
include the Q1 question, its guided steps, or its checkpoint. 
Q2 taken as Q1 in the sql files. 

### Q2. Which products sold the most units?

**Business purpose**

Identify the products with the highest unit sales to understand product
demand and support inventory and merchandising decisions.

**SQL approach**

-   Aggregate `quantity` by product.
-   Restrict the order items to the order statuses and date range
    specified by the question.
-   Join or group at product level as needed to report product
    identifiers and sales volume.
-   Sort by units sold in descending order.

**Workshop checkpoint**

-   Expected result: **5 rows**
-   First row: `product_id = 1`, `units_sold = 3418`

**Interpretation**

Product 1 is the leading product by units sold in the checkpoint output.
Unit volume is useful for understanding demand, but it is not the same
as revenue or profit: a high-volume product may have a lower selling
price or margin.

**Validation note**

The available extract contains the Q2 checkpoint and a hint that order
items can be filtered with
`order_id IN (SELECT order_id FROM orders WHERE status IN (...))`. It
does not show the full Q2 prompt or its exact date/status criteria, so
those criteria should be taken from the original query instructions
rather than guessed.

### Q3. Which customers haven't ordered in 90 days?

**Business purpose**

Create a target list for a win-back or re-engagement campaign.

**SQL approach**

-   Group `orders` by `customer_id`.
-   Use `MAX(order_date)` to find each customer's most recent order.
-   Use `HAVING` to retain customers whose last order was before
    `DATE '2026-07-01' - 90`.
-   Calculate days since the last order and lifetime order count.
-   Sort by days since last order, descending.

**Workshop checkpoint**

-   Expected result: **290 rows**
-   First row: customer `1444`; last order `2025-03-19`; `469` days
    since last order; `7` lifetime orders.

**Interpretation**

The output identifies customers whose most recent recorded purchase is
at least 90 days old. The most lapsed customers appear first and can be
prioritized for re-engagement.

**Caveat**

Customers who have never ordered do not appear in `orders`, so this
query cannot identify them. The manual addresses never-ordering
customers separately in Q14.

### Q4. How is our customer base split by region and segment?

**Business purpose**

Understand the distribution of customers across geographic regions and
customer segments.

**SQL approach**

-   Group `customers` by `region` and `segment`.
-   Count customers in each region-segment combination.
-   Sort by region, then customer count descending.
-   Optional extension: calculate each segment's share of its region
    using `SUM(COUNT(*)) OVER (PARTITION BY region)`.

**Workshop checkpoint**

-   Expected result: **15 rows**
-   First row: `region = Central`, `segment = Consumer`,
    `customers = 431`.

**Interpretation**

The grouped counts show where each segment is concentrated. This can
help marketing compare the size of target audiences across regions
before planning campaigns.

### Q5. What does the order status breakdown look like?

**Business purpose**

Measure the distribution of orders by status. Cancelled and returned
orders can create costs without contributing the same value as
successfully completed orders.

**SQL approach**

-   Group `orders` by `status`.
-   Count orders in each status.
-   Divide each status count by the total order count and multiply by
    `100.0`.
-   Round the percentage to one decimal place.

**Workshop checkpoint**

-   Expected result: **4 rows**
-   First row: `status = delivered`, `orders = 22002`,
    `pct_of_orders = 90.9`.

**Interpretation**

Delivered orders make up 90.9% of all orders in the checkpoint output.
The remaining statuses account for a smaller share and should be
examined to understand cancellation, return, and fulfilment outcomes.

### Q6. Which product categories have an average list price above \$30?

**Business purpose**

Identify categories positioned above the \$30 average list-price
threshold.

**SQL approach**

-   Group `products` by `category`.
-   Calculate `AVG(unit_price)` and `COUNT(*)`.
-   Use `HAVING AVG(unit_price) > 30` to filter categories after
    aggregation.
-   Use the list price in `products`, not the charged price in
    `order_items`.

**Workshop checkpoint**

-   Expected result: **3 rows**
-   First row: `category = Electronics`, `products = 8`,
    `avg_list_price = 178.31`.

**Interpretation**

Electronics has an average list price well above the threshold in the
first checkpoint row. The product count provides context for the average
and helps avoid interpreting a category average without knowing how many
products contribute to it.

### Q7. How often were promo codes used in 2025, and which ones?

**Business purpose**

Measure promotion usage because discounts can affect revenue margins.

**SQL approach**

-   Filter orders to the half-open date range from `2025-01-01`
    inclusive to `2026-01-01` exclusive.
-   Group by `COALESCE(promo_code, 'No promo')`.
-   Use `COUNT(*)` so orders with a `NULL` promo code are included in
    the no-promo group.
-   Calculate each group's percentage of all 2025 orders.

**Workshop checkpoint**

-   Expected result: **5 rows**
-   First row: `promo_code = No promo`, `orders = 8996`,
    `pct_of_2025_orders = 79.9`.

**Interpretation**

In the checkpoint output, 79.9% of 2025 orders used no promo code. This
indicates that most orders were not associated with a recorded
promotion. The remaining rows show the relative usage of the listed
codes.

------------------------------------------------------------------------

## Intermediate tier (Q8--Q14)

### Q8. What's the average order value per customer segment?

**Business purpose**

Compare average order value (AOV) across customer segments to inform
acquisition and marketing-spend decisions.

**SQL approach**

-   Build a CTE at **order grain**, with one row per valid order.
-   Calculate order value as `SUM(quantity * unit_price)`.
-   Join the order-level result to `customers` to attach the segment.
-   Group by segment and calculate order count, total revenue, and
    average order value.

**Workshop checkpoint**

-   Expected result: **3 rows**
-   First row: `segment = Small Business`, `orders = 5230`,
    `revenue = 1052080`, `avg_order_value = 201.16`.

**Interpretation**

The Small Business segment has an average order value of \$201.16 in the
first checkpoint row. Aggregating to one row per order before
calculating the average is essential: averaging individual order-item
lines would calculate average line value, not average order value.

### Q9. Which products are frequently bought together?

**Business purpose**

Find product combinations that commonly occur in the same order. These
pairs can inform "customers also bought" recommendations and bundle
offers.

**SQL approach**

-   Self-join `order_items` to itself using the same `order_id`.
-   Use `a.product_id < b.product_id` so each pair is counted once and a
    product is not paired with itself.
-   Join `products` twice to retrieve both product names.
-   Group by the product pair, count co-occurrences, sort descending,
    and return the top 10.

**Workshop checkpoint**

-   Expected result: **10 rows**
-   First row: `Wireless Earbuds` + `Earbud Charging Case`, ordered
    together **678** times.

**Interpretation**

The leading pair combines a device with its accessory. This is a
practical cross-selling and bundling opportunity. The self-join
condition prevents duplicate A--B and B--A rows.

### Q10. What's the month-over-month revenue growth?

**Business purpose**

Track monthly revenue and identify changes in performance over time.

**SQL approach**

-   Create a monthly CTE using `DATE_TRUNC('month', order_date)`.
-   Calculate monthly revenue from valid orders and order-item values.
-   Self-join the monthly result so each current month is matched with
    the preceding month.
-   Use a `LEFT JOIN` to preserve the first month.
-   Calculate growth as
    `100.0 * (current revenue - previous revenue) / previous revenue`.
-   `LAG(revenue)` is an alternative window-function approach.

**Workshop checkpoint**

-   Expected result: **24 rows**
-   First row: month `2024-07-01`; revenue `43908`; previous-month
    revenue `NULL`; growth `NULL`.

**Interpretation**

The first month has no previous month within the analysis period, so its
previous-month revenue and growth are correctly `NULL`. The manual's
overall summary reports revenue rising from \$43.9k in July 2024 to
\$384.1k in June 2026, with strong Q4 seasonality.

### Q11. How did revenue by category evolve across the quarters of 2025?

**Business purpose**

Compare category performance across the four quarters and identify
seasonal patterns.

**SQL approach**

-   Join `orders`, `order_items`, and `products`.
-   Filter to valid orders in calendar year 2025.
-   Group by product category.
-   Use conditional aggregation with
    `SUM(...) FILTER (WHERE EXTRACT(QUARTER FROM order_date) = n)` to
    create Q1--Q4 columns.
-   Calculate total 2025 revenue for each category.

**Workshop checkpoint**

-   Expected result: **6 rows**
-   First row: `category = Electronics`; Q1 `241448`; Q2 `265218`; Q3
    `323730`; Q4 `626111`; `total_2025 = 1456507`.

**Interpretation**

Electronics revenue increases across the first three quarters and rises
substantially in Q4 in the checkpoint output. This supports the manual's
emphasis on a strong fourth-quarter seasonal peak.

### Q12. Which customers spend more than the average customer?

**Business purpose**

Measure how concentrated revenue is among higher-spending customers.

**SQL approach**

-   Create a CTE containing lifetime spend per paying customer.
-   Calculate the average customer spend with a scalar subquery over
    that CTE.
-   Count customers whose lifetime spend exceeds the average.
-   Calculate the above-average customers' share of total revenue.
-   Optionally show the top 10 customers as an appendix.

**Workshop checkpoint**

-   Expected result: **1 row**
-   `customers_above_avg = 704`
-   `paying_customers = 1840`
-   `avg_customer_spend = 2352.29`
-   `pct_of_revenue = 67.6`

**Interpretation**

The 704 above-average customers represent approximately 38.3% of the
1,840 paying customers, while contributing 67.6% of revenue. This
indicates that revenue is concentrated among a smaller portion of the
paying customer base.

### Q13. Do cancellation and return rates differ by region?

**Business purpose**

Identify regional differences in cancellations and returns that may
point to delivery, payment, or service issues.

**SQL approach**

-   Join `orders` to `customers` to attach each customer's region.
-   Group by region.
-   Count total orders.
-   Use conditional aggregation, such as
    `COUNT(*) FILTER (WHERE status = 'cancelled')`, to count
    cancellations and returns.
-   Divide each conditional count by the regional order count and
    multiply by 100.
-   Sort by cancellation rate.

**Workshop checkpoint**

-   Expected result: **5 rows**
-   First row: `region = South`; `orders = 5929`;
    `cancel_rate_pct = 4.55`; `return_rate_pct = 3.00`.

**Interpretation**

The South region has a 4.55% cancellation rate and a 3.00% return rate
in the first checkpoint row. These rates provide a starting point for
regional comparison; they do not by themselves establish the cause of
the cancellations or returns.

### Q14. Which products have never sold, and which customers have never ordered?

**Business purpose**

Identify unsold products that may represent dead stock and registered
customers who have not yet made a purchase.

**SQL approach**

**Products that have never sold** - Start from `products`. - `LEFT JOIN`
to `order_items`. - Keep products where the matching `order_items` row
is `NULL`.

**Customers who have never ordered** - Start from `customers`. - Use
`NOT EXISTS` to retain customers for whom no matching order exists. -
Group the result by signup year.

**Workshop checkpoint**

-   Products result: **1 row**
-   `product_id = 40`; `product_name = Vintage Typewriter Ribbon`;
    `category = Books`.

**Interpretation**

The checkpoint identifies one product with no matching order-item
record: Vintage Typewriter Ribbon. The customer query separately
identifies registered non-buyers by signup year. An inner join would not
work for either anti-join task because the target records are precisely
those without a match.

------------------------------------------------------------------------

## Advanced tier (Q15--Q20)

### Q15. Rank customers by lifetime value within each region.

**Business purpose**

Identify the highest-value customers within each region so
account-management efforts can be prioritized locally.

**SQL approach**

-   Create an LTV CTE with lifetime value per customer from valid
    orders.
-   Join the result to `customers` to attach region and customer name.
-   Use `RANK() OVER (PARTITION BY region ORDER BY lifetime_value DESC)`
    to rank customers within each region.
-   Calculate each customer's share of regional revenue with a windowed
    `SUM`.
-   Keep rows with regional rank less than or equal to 3.

**Workshop checkpoint**

-   Expected result: **15 rows**
-   First row: `region = Central`; `region_rank = 1`; `customer_id = 3`;
    `customer_name = Amna Nawaz`; `lifetime_value = 23777.90`;
    `pct_of_region = 1.57`.

**Interpretation**

The top-ranked Central customer has a lifetime value of \$23,777.90 and
contributes 1.57% of that region's revenue. `RANK()` is appropriate
because it preserves ties; as a result, a region can return more than
three customers if multiple customers share a rank.

### Q16. Calculate a rolling 3-month average of revenue.

**Business purpose**

Smooth monthly revenue fluctuations to make the underlying trend easier
to interpret.

**SQL approach**

-   Reuse the monthly revenue CTE from Q10.
-   Calculate
    `AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)`.
-   Add `COUNT(*) OVER` using the same frame to show how many months
    contribute to each rolling average.

**Workshop checkpoint**

-   Expected result: **24 rows**
-   First row: month `2024-07-01`; revenue `43908`;
    `rolling_3m_avg = 43908`; `months_in_window = 1`.

**Interpretation**

The first row's rolling average equals its own revenue because only one
month is available in the frame. The first two rows use fewer than three
months; subsequent rows use a full three-month window.

**Caveat**

The manual states that every month in this dataset has data. In a
different dataset, missing months should be filled using a calendar
table before applying a `ROWS` frame, otherwise the frame may span
non-consecutive calendar months.

### Q17. Find each customer's time gap between orders.

**Business purpose**

Understand customer purchase cadence and estimate when a reminder may be
timely.

**SQL approach**

-   Use `LAG(order_date)` partitioned by customer and ordered by
    `order_date, order_id`.
-   Calculate the date difference from the previous order for each
    customer.
-   Aggregate per customer to get order count, average gap, and longest
    gap.
-   Keep customers with at least five orders.
-   Summarize average and median gaps by segment using
    `PERCENTILE_CONT(0.5)`.

**Workshop checkpoint**

-   Customer-level result: **1,778 rows**
-   First row: `customer_id = 10`; `orders = 54`; `avg_gap_days = 0.8`;
    `longest_gap_days = 3`.

**Interpretation**

Customer 10 has a high purchase frequency in the checkpoint output, with
an average gap of less than one day and a longest gap of three days.
Segment-level average and median gaps can help distinguish frequent
buyers from customers who may need a reminder.

**Technical note**

The first order for each customer has no previous order, so its gap is
`NULL`. `AVG` ignores `NULL`, while `COUNT(*)` does not; use
`COUNT(days_since_prev)` when counting actual gaps.

### Q18. What share of new customers buy again within 90 days?

**Business purpose**

Measure early repeat purchasing by first-order cohort.

**SQL approach**

-   For each customer's orders, calculate `ROW_NUMBER()` and
    `LEAD(order_date)` over the customer's order history.
-   Keep the first order (`seq = 1`) to obtain one record per customer
    with their first and second order dates.
-   Group customers by the quarter of their first order.
-   Count customers whose next order occurred within 90 days.
-   Exclude cohorts that have not had a full 90-day observation window.

**Workshop checkpoint**

-   Expected result: **7 rows**
-   First row: `cohort = 2024-Q3`; `new_customers = 525`;
    `repeat_within_90d = 367`; `repeat_rate_pct = 69.9`.

**Interpretation**

In the 2024-Q3 cohort, 69.9% of new customers made another purchase
within 90 days. Excluding recent cohorts is important because those
customers have not had enough time to complete the full observation
window.

### Q19. What is each product's revenue rank and share within its category?

**Business purpose**

Identify leading products within each category and understand how much
category revenue is concentrated in the top products.

**SQL approach**

-   Create a CTE with revenue per product.
-   Use
    `DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC)` to
    rank products within their category.
-   Calculate each product's percentage of category revenue using a
    partitioned window sum.
-   Calculate cumulative revenue share using an ordered window sum.

**Workshop checkpoint**

-   Expected result: **39 rows**
-   First row: `category = Beauty`; `rank_in_category = 1`;
    `product_name = Perfume 100ml`; `revenue = 79834`;
    `pct_of_category = 39.2`; `cumulative_pct = 39.2`.

**Interpretation**

Perfume 100ml is the leading Beauty product in the checkpoint output and
contributes 39.2% of category revenue. The cumulative share provides a
Pareto-style view of how quickly revenue accumulates across ranked
products.

### Q20. Segment customers with an RFM model.

**Business purpose**

Create explainable customer segments using Recency, Frequency, and
Monetary value to support differentiated customer engagement.

**SQL approach**

-   Build a base CTE with one row per customer:
    -   **Recency:** days since the customer's last order before 1 July
        2026.
    -   **Frequency:** number of distinct orders.
    -   **Monetary:** total revenue.
-   Use `NTILE(4)` to assign quartile scores for each measure.
-   Score recency in descending order so a score of 4 represents more
    recent purchasing, as directed by the manual.
-   Use a `CASE` expression to map score combinations to named segments.
-   Aggregate by segment to report customer count, average recency,
    average order count, average spend, and revenue share.

**Workshop checkpoint**

-   Expected result: **6 rows**
-   First row: `rfm_segment = 1 Champions`; `customers = 213`;
    `avg_recency_days = 4`; `avg_orders = 21.5`; `avg_spend = 4434`;
    `pct_of_revenue = 21.8`.

**Interpretation**

The Champions segment contains 213 customers in the checkpoint output.
Their average recency is four days, average order count is 21.5, and
average spend is 4,434. Together, they contribute 21.8% of revenue.

**Assumption**

The workshop manual explicitly states that there is no single correct
set of RFM segment rules. The exact `CASE` mapping should therefore be
documented in the SQL and interpreted consistently. The six-row
checkpoint is a validation target for the chosen segmentation.

------------------------------------------------------------------------

## Overall business takeaways

The workshop manual's supplied README summary highlights five broader
conclusions:

1.  Revenue grew substantially over the analysed period, from \$43.9k in
    July 2024 to \$384.1k in June 2026, and showed a strong Q4 seasonal
    pattern.
2.  Electronics was the largest 2025 revenue contributor at 71%; the
    14-inch Laptop accounted for 54% of Electronics revenue.
3.  Frequently bought-together pairs were device-and-accessory
    combinations, which point to potential bundle and cross-selling
    opportunities.
4.  Revenue was concentrated among a subset of customers: 38% generated
    68% of revenue. The manual also identifies 204 high-value customers
    at risk of churn.
5.  The median gap between orders was approximately 20 days, which can
    inform reminder timing.


# ShopSphere E-commerce Analysis --- Findings

## Purpose

This document records the business question, SQL approach, result
checkpoint, and business interpretation for each analysis.

**Important:** The figures below are checkpoint values transcribed from
the workshop manual, not independently verified query outputs. Run the
queries against the ShopSphere database before treating them as
confirmed findings. Where the manual does not provide a full result, add
the actual output and interpretation after running the query.

## Assumptions to confirm

The SQL drafts accompanying this project make the following working
assumptions:

-   `status = 'delivered'` is used as the valid/revenue-generating order
    condition where a question requires valid orders.
-   Revenue is calculated as
    `order_items.quantity * order_items.unit_price`.
-   The orders table contains `order_id`, `customer_id`, `order_date`,
    and `status`.
-   The order-items table contains `order_id`, `product_id`, `quantity`,
    and `unit_price`.
-   The products table contains `product_id`, `product_name`, and
    `category`.
-   The customers table contains `customer_id`, `customer_name`,
    `region`, and `segment`.
-   Q14's signup-year query assumes a customer signup date column.
    Confirm its exact name in the schema.
-   Q20 uses an illustrative RFM segmentation rule. The workshop
    explicitly allows different rules, provided they are documented.

Confirm all column names and status definitions against
`shopsphere_setup.sql`.

------------------------------------------------------------------------

## Q1--Q9 --- Foundational analysis

The supplied workshop excerpt begins at Q10, so it does not contain the
full question wording or checkpoints for Q1--Q9. Add the verified
findings from those queries here rather than inventing results.

For each question, use this format:

### Q1. \[Business question\]

-   **SQL approach:** \[Tables, joins, filters, aggregates, or other
    techniques.\]
-   **Result:** \[Verified figures and row count.\]
-   **Interpretation:** \[What the result means.\]
-   **Recommended action:** \[A practical business response.\]

Repeat for Q2--Q9. Include the product-pair finding from Q9 once
verified.

------------------------------------------------------------------------

## Q10. Month-over-month revenue growth

**Business purpose:** Track monthly revenue changes and identify periods
of growth or decline.

**SQL approach:** A monthly-revenue CTE groups valid orders using
`DATE_TRUNC('month', order_date)`. A self-join matches each month with
the preceding month. A `LEFT JOIN` retains the first month even when no
previous-month value exists.

**Workshop checkpoint:**

-   Expected rows: 24
-   First month: `2024-07-01`
-   Revenue: `43908`
-   Previous-month revenue: `NULL`
-   Month-over-month growth: `NULL`

**Interpretation:** The first month has no comparison month within the
selected period, so its growth rate is undefined. Use the full monthly
result to identify the strongest increases and decreases.

**Alternative:** The manual notes that `LAG()` can be used instead of a
self-join to retrieve the previous month's revenue.

**Recommended action:** Investigate months with substantial revenue
changes and compare them with promotions, product availability, or
seasonal demand.

------------------------------------------------------------------------

## Q11. Revenue by category across the quarters of 2025

**Business purpose:** Identify categories that contribute most to
revenue and reveal seasonal patterns.

**SQL approach:** Join `orders`, `order_items`, and `products`; filter
to valid 2025 orders; group by category; and use conditional aggregation
with `SUM(...) FILTER (WHERE EXTRACT(QUARTER FROM order_date) = n)` to
produce quarterly columns.

**Workshop checkpoint:**

-   Expected rows: 6
-   First category: `Electronics`
-   Q1: `241448`
-   Q2: `265218`
-   Q3: `323730`
-   Q4: `626111`
-   2025 total: `1456507`

**Interpretation:** The checkpoint indicates that Electronics has a
substantial Q4 increase compared with its earlier quarters. Confirm the
full category table before concluding whether this pattern is unique to
Electronics.

**Recommended action:** Review Q4 inventory, campaign timing, and
product availability for categories with strong seasonal increases.

------------------------------------------------------------------------

## Q12. Customers who spend more than the average customer

**Business purpose:** Measure revenue concentration among
higher-spending customers.

**SQL approach:** A CTE calculates lifetime spend per paying customer. A
scalar subquery calculates average customer spend. The outer query
counts customers above that average and calculates their share of total
revenue.

**Workshop checkpoint:**

-   Expected rows: 1
-   Customers above average: `704`
-   Paying customers: `1840`
-   Average customer spend: `2352.29`
-   Share of revenue from above-average customers: `67.6%`

**Interpretation:** The checkpoint indicates that a subset of paying
customers contributes a large share of revenue. The exact concentration
should be interpreted alongside the distribution of customer spend.

**Recommended action:** Consider retention and loyalty initiatives for
high-value customers while continuing to develop repeat-purchase
opportunities among the wider customer base.

------------------------------------------------------------------------

## Q13. Cancellation and return rates by region

**Business purpose:** Compare cancellation and return rates across
regions to identify possible operational issues.

**SQL approach:** Join `orders` to `customers`, group by region, count
all orders, and use conditional aggregation with `FILTER` to calculate
cancellation and return percentages.

**Workshop checkpoint:**

-   Expected rows: 5
-   First region: `South`
-   Orders: `5929`
-   Cancellation rate: `4.55%`
-   Return rate: `3.00%`

**Interpretation:** South has the highest cancellation rate in the
workshop checkpoint ordering. Regional rates can help prioritise further
investigation, but they do not by themselves explain why cancellations
or returns occur.

**Recommended action:** Investigate fulfilment, delivery, and payment
processes in regions with elevated rates.

------------------------------------------------------------------------

## Q14. Products never sold and customers who never ordered

**Business purpose:** Identify products with no recorded sales and
registered customers with no recorded orders.

**SQL approach:**

-   For unsold products, use a `LEFT JOIN` from `products` to
    `order_items` and retain rows where the matching order-item key is
    `NULL`.
-   For customers with no orders, use `NOT EXISTS` against `orders`,
    then group the results by signup year.

**Workshop checkpoint for unsold products:**

-   Expected main-result rows: 1
-   Product ID: `40`
-   Product: `Vintage Typewriter Ribbon`
-   Category: `Books`

**Interpretation:** The checkpoint identifies a product with no matching
order-item record. Customers who have never ordered form a separate
analysis and should be reported by signup year.

**Recommended action:** Review whether unsold products should be
promoted, repriced, restocked differently, or discontinued. Consider a
targeted first-purchase campaign for registered non-buyers.

------------------------------------------------------------------------

## Q15. Rank customers by lifetime value within each region

**Business purpose:** Identify the highest-value customers in each
region.

**SQL approach:** Calculate lifetime value per customer in a CTE, join
the result to `customers`, and use
`RANK() OVER (PARTITION BY region ORDER BY lifetime_value DESC)`.
Calculate each customer's percentage of regional revenue using a
windowed sum. Keep ranks of three or less.

**Workshop checkpoint:**

-   Expected rows: 15
-   First region: `Central`
-   Region rank: `1`
-   Customer ID: `3`
-   Customer name: `Amna Nawaz`
-   Lifetime value: `23777.90`
-   Share of regional revenue: `1.57%`

**Interpretation:** The result identifies leading customers within each
region rather than ranking customers across the entire business.
`RANK()` preserves ties, so a region may return more than three
customers.

**Recommended action:** Use regional rankings to guide
account-management attention and customer-retention activity.

------------------------------------------------------------------------

## Q16. Rolling three-month average revenue

**Business purpose:** Smooth monthly revenue fluctuations to make the
underlying trend easier to interpret.

**SQL approach:** Reuse the monthly revenue CTE from Q10 and calculate
`AVG(revenue)` over an ordered window containing the current month and
the two preceding rows. Add a matching windowed `COUNT(*)` to show the
number of months used.

**Workshop checkpoint:**

-   Expected rows: 24
-   First month: `2024-07-01`
-   Revenue: `43908`
-   Rolling three-month average: `43908`
-   Months in window: `1`

**Interpretation:** The first two months have fewer than three
observations in their rolling average. The third month onward uses a
full three-month window, assuming no missing months.

**Recommended action:** Use the rolling average alongside raw monthly
revenue to distinguish sustained trends from short-term fluctuations.

------------------------------------------------------------------------

## Q17. Customer time gap between orders

**Business purpose:** Understand customer purchase cadence and the time
between repeat orders.

**SQL approach:** Use `LAG()` partitioned by customer and ordered by
order date and order ID to calculate the number of days since the
previous order. Aggregate the gaps per customer, retaining customers
with at least five orders. A separate summary calculates average and
median gaps by customer segment.

**Workshop checkpoint for the customer-level result:**

-   Expected rows: 1,778
-   First customer ID: `10`
-   Orders: `54`
-   Average gap: `0.8` days
-   Longest gap: `3` days

**Interpretation:** The customer-level results describe how frequently
customers place orders. The first order for each customer has no
preceding order and therefore has a `NULL` gap. `AVG()` ignores that
`NULL`, while `COUNT(*)` does not; count non-NULL gaps when counting
intervals.

**Recommended action:** Use segment-level purchase intervals to inform
reminder timing and repeat-purchase campaigns.

------------------------------------------------------------------------

## Q18. Share of new customers who buy again within 90 days

**Business purpose:** Measure early repeat purchasing among new
customers.

**SQL approach:** Use `ROW_NUMBER()` to identify each customer's first
order and `LEAD()` to retrieve the next order date. Group first orders
into quarterly cohorts, count customers with a subsequent order within
90 days, and exclude cohorts that have not had a complete 90-day
observation window.

**Workshop checkpoint:**

-   Expected rows: 7
-   First cohort: `2024-Q3`
-   New customers: `525`
-   Repeat purchases within 90 days: `367`
-   Repeat rate: `69.9%`

**Interpretation:** The checkpoint indicates that approximately seven in
ten customers in the first cohort placed another order within 90 days.
Cohorts need a complete observation window to avoid understating repeat
rates.

**Recommended action:** Compare repeat rates across cohorts and
investigate which onboarding or post-purchase activities may support
second purchases.

------------------------------------------------------------------------

## Q19. Product revenue rank and share within category

**Business purpose:** Identify each category's highest-revenue products
and understand how concentrated category revenue is.

**SQL approach:** Calculate revenue per product in a CTE. Use
`DENSE_RANK()` to rank products within each category, a windowed `SUM()`
to calculate each product's share of category revenue, and a cumulative
windowed sum to calculate running share.

**Workshop checkpoint:**

-   Expected rows: 39
-   First category: `Beauty`
-   First product: `Perfume 100ml`
-   Revenue: `79834`
-   Rank within category: `1`
-   Share of category revenue: `39.2%`
-   Cumulative share: `39.2%`

**Interpretation:** The checkpoint shows that Perfume 100ml contributes
39.2% of Beauty revenue. The cumulative share helps identify how much of
a category's revenue is generated by its highest-performing products.

**Recommended action:** Prioritise availability and performance
monitoring for category-leading products, while reviewing the long tail
for opportunities to improve assortment.

------------------------------------------------------------------------

## Q20. RFM customer segmentation

**Business purpose:** Segment customers using Recency, Frequency, and
Monetary value.

**SQL approach:**

1.  Calculate each customer's recency, frequency, and monetary value in
    a base CTE.
2.  Use `NTILE(4)` to assign quartile scores.
3.  Use a `CASE` expression to assign named customer segments.
4.  Summarise customer counts, average recency, average frequency,
    average spend, and revenue share by segment.

**Segmentation rules used:** Document the exact `CASE` conditions from
the final SQL query here. The workshop allows different rules, so the
chosen definitions must be explicit and consistently applied.

**Workshop checkpoint:**

-   Expected rows: 6
-   First segment: `1 Champions`
-   Customers: `213`
-   Average recency: `4` days
-   Average orders: `21.5`
-   Average spend: `4434`
-   Share of revenue: `21.8%`

**Interpretation:** RFM combines how recently a customer purchased, how
often they purchase, and how much they spend. The named segments help
translate these measures into groups that can be targeted with different
retention or reactivation strategies.

**Recommended action:** Prioritise retention for Champions, nurture
promising newer customers, and design reactivation campaigns for
customers whose recency score is low.

------------------------------------------------------------------------

## Overall conclusion

The questions in this project demonstrate how SQL can turn transactional
e-commerce data into business insights about revenue, products, regions,
and customer behaviour.

The strongest submission will connect each verified result to a business
implication and a practical action. Before final submission:

-   Replace any unverified checkpoint with the actual query output.
-   Add the completed Q1--Q9 findings.
-   Confirm the order-status and revenue assumptions.
-   Document the RFM scoring and segment definitions.
-   Ensure each SQL file runs successfully against the supplied
    database.

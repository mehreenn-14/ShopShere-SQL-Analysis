# ShopSphere E-commerce Analysis (SQL)

## Summary

This project uses PostgreSQL to answer business questions about
ShopSphere, a fictional e-commerce company. The analysis covers customer
behaviour, product performance, order patterns, revenue trends, and
customer segmentation.

The project is organised as a collection of SQL queries, with a separate
findings document explaining what the results mean for the business.

## Skills demonstrated

-   PostgreSQL querying
-   `JOIN` and self-`JOIN`
-   `GROUP BY`, aggregate functions, and `HAVING`
-   Scalar and correlated subqueries
-   Common Table Expressions (CTEs)
-   Date and time functions, including `DATE_TRUNC` and `EXTRACT`
-   Conditional aggregation with `FILTER`
-   Window functions, including `RANK`, `DENSE_RANK`, `LAG`, `LEAD`,
    `ROW_NUMBER`, and `NTILE`
-   Rolling window calculations
-   Cohort and RFM analysis
-   Sargable date filtering
-   Query validation and interpretation

## Repository structure

``` text
ShopSphere-SQL-Analysis/
├── README.md
├── findings.md
└── queries/
    ├── Q01_*.sql
    ├── Q02_*.sql
    ├── ...
    └── Q20_*.sql
```

## Reproduce

1.  Create a PostgreSQL database named `shopsphere`.
2.  Run `shopsphere_setup.sql` to create and populate the tables.
3.  Open the SQL files in the `queries/` directory in PostgreSQL or a
    compatible SQL client.
4.  Execute each query against the database.
5.  Compare the output row counts and checkpoint values with the
    workshop manual.
6.  Read `findings.md` for the business interpretation of each result.

Example setup command:

``` bash
psql -d shopsphere -f shopsphere_setup.sql
```

## Findings

See [`findings.md`](findings.md) for the question-by-question analysis,
checkpoint references, interpretations, and validation notes.

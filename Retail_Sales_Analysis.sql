CREATE DATABASE retail_sales_analysis;

USE retail_sales_analysis;
select * from retail_sales LIMIT 10;
Select count(*) as total_records from retail_sales;
Describe retail_sales;
SELECT
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    SUM(Quantity) AS total_quantity
FROM retail_sales;

SELECT
    ROUND(SUM(Sales), 2) AS total_revenue,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Sales) - SUM(Profit), 2) AS total_cost,
    SUM(Quantity) AS total_units_sold,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2)
        AS profit_margin,
    ROUND(AVG(Discount) * 100, 2) AS avg_discount,
    COUNT(*) AS total_records
FROM retail_sales;

SELECT
    Category,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    SUM(Quantity) AS total_quantity
FROM retail_sales
GROUP BY Category
ORDER BY total_sales DESC;

SELECT
    Region,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    SUM(Quantity) AS total_quantity,
    ROUND(AVG(Discount) * 100, 2) AS avg_discount
FROM retail_sales
GROUP BY Region
ORDER BY total_profit DESC;

SELECT
    State,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM retail_sales
GROUP BY State
ORDER BY total_sales DESC
LIMIT 10;

SELECT
    City,
    State,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM retail_sales
GROUP BY City, State
ORDER BY total_profit DESC
LIMIT 10;

SELECT
    State,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit
FROM retail_sales
GROUP BY State
HAVING SUM(Profit) < 0
ORDER BY total_profit ASC;

SELECT
    Category,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2)
        AS profit_margin
FROM retail_sales
GROUP BY Category
ORDER BY profit_margin DESC;

SELECT
    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.2 THEN 'Low'
        WHEN Discount <= 0.4 THEN 'Medium'
        WHEN Discount <= 0.6 THEN 'High'
        ELSE 'Very High'
    END AS discount_band,
    COUNT(*) AS total_records,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2)
        AS profit_margin
FROM retail_sales
GROUP BY discount_band
ORDER BY AVG(Discount);

SELECT
    Category,
    `Sub-Category`,
    City,
    Sales,
    Profit
FROM retail_sales
WHERE Sales > (
    SELECT AVG(Sales)
    FROM retail_sales
)
ORDER BY Sales DESC;

WITH state_sales AS (
    SELECT
        State,
        SUM(Sales) AS total_sales
    FROM retail_sales
    GROUP BY State
)
SELECT
    State,
    ROUND(total_sales, 2) AS total_sales,
    DENSE_RANK() OVER (
        ORDER BY total_sales DESC
    ) AS sales_rank
FROM state_sales
ORDER BY sales_rank, State;

WITH state_profit AS (
    SELECT
        Region,
        State,
        SUM(Profit) AS total_profit
    FROM retail_sales
    GROUP BY Region, State
),
ranked_states AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY Region
            ORDER BY total_profit DESC, State
        ) AS profit_rank
    FROM state_profit
)
SELECT
    Region,
    State,
    ROUND(total_profit, 2) AS total_profit
FROM ranked_states
WHERE profit_rank = 1
ORDER BY Region;


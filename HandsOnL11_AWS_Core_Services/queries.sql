---------------------------QUERY-1----------------------------------

SELECT *
FROM amazon_sales_data
LIMIT 10;

---------------------------QUERY-2----------------------------------

SELECT category, COUNT(*) AS total_orders
FROM amazon_sales_data
GROUP BY category
LIMIT 10;

---------------------------QUERY-3----------------------------------

SELECT fulfilment,
       COUNT(*) AS total_orders,
       SUM(qty) AS total_units,
       SUM(amount) AS total_revenue
FROM amazon_sales_data
WHERE status NOT IN ('Cancelled', 'Pending')
GROUP BY fulfilment
ORDER BY total_revenue DESC
LIMIT 10;

---------------------------QUERY-4----------------------------------

SELECT date_format(date_parse(date, '%m/%d/%Y'), '%Y-%m') AS month,
       COUNT(*) AS total_orders,
       SUM(amount) AS total_revenue
FROM amazon_sales_data
WHERE status NOT IN ('Cancelled', 'Pending')
GROUP BY date_format(date_parse(date, '%m/%d/%Y'), '%Y-%m')
ORDER BY month
LIMIT 10;

---------------------------QUERY-5----------------------------------

WITH ranked_data AS (
    SELECT 
        category,
        sku,
        SUM(amount) AS total_revenue,
        SUM(qty) AS total_units_sold,
        RANK() OVER (
            PARTITION BY category 
            ORDER BY SUM(amount) DESC
        ) AS rank
    FROM amazon_sales_data
    WHERE status NOT IN ('Cancelled', 'Pending')
      AND qty > 0
    GROUP BY category, sku
)
SELECT 
    category,
    sku,
    total_revenue,
    total_units_sold,
    rank
FROM ranked_data
WHERE rank <= 5
LIMIT 10;
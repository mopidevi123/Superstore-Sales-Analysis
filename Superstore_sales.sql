select * from superstore_sales;

TRUNCATE TABLE superstore_sales;

DROP TABLE IF EXISTS superstore_sales;

CREATE TABLE superstore_sales (
    row_id INT,
    order_id TEXT,
    order_date DATE,
    ship_date DATE,
    ship_mode TEXT,
    customer_id TEXT,
    customer_name TEXT,
    segment TEXT,
    country TEXT,
    city TEXT,
    state TEXT,
    postal_code TEXT,
    region TEXT,
    product_id TEXT,
    category TEXT,
    sub_category TEXT,
    product_name TEXT,
    sales FLOAT,
    quantity INT,
    discount FLOAT,
    profit FLOAT,
    sales_per_unit FLOAT
);

ALTER TABLE superstore_sales
ALTER COLUMN product_name TYPE TEXT;

COPY superstore_sales
FROM 'C:\Users\mopid\Desktop\Superstore.csv'
DELIMITER ','
CSV HEADER
QUOTE '"'
ESCAPE '"';

\copy superstore_sales
FROM 'C:\Users\mopid\Desktop\Superstore.csv'
DELIMITER ','
CSV HEADER;


------ 1. Total revenue

SELECT SUM(sales) AS total_revenue 
FROM superstore_sales;


------- 2. Top 10 Products

SELECT product_name, SUM(sales) AS revenue
FROM superstore_sales
GROUP BY product_name
ORDER BY revenue DESC
LIMIT 10;


------- 3. Sales by region 

SELECT region, SUM(sales) AS total_sales
FROM superstore_sales
GROUP BY region;


-------- 4. Monthly sales trend

SELECT DATE_TRUNC('month', order_date) AS month,
       SUM(sales) AS revenue
FROM superstore_sales
GROUP BY month
ORDER BY month;



------- 5. Profit analysis (WINDOW FUNCTION)

SELECT product_name,
       SUM(profit) AS total_profit,
       RANK() OVER (ORDER BY SUM(profit) DESC) AS rank
FROM superstore_sales
GROUP BY product_name;



------ 6. Customer lifetime value

SELECT customer_id,
       SUM(sales) AS lifetime_value
FROM superstore_sales
GROUP BY customer_id
ORDER BY lifetime_value DESC;



-------- 7. Running Total of Sales (Window Function)

SELECT order_date,
       SUM(sales) AS daily_sales,
       SUM(SUM(sales)) OVER (ORDER BY order_date) AS running_total
FROM superstore_sales
GROUP BY order_date
ORDER BY order_date;


-------- 8.Top product per category 

SELECT category, product_name, total_sales
FROM (
    SELECT category,
           product_name,
           SUM(sales) AS total_sales,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY SUM(sales) DESC) AS rank
    FROM superstore_sales
    GROUP BY category, product_name
) t
WHERE rank = 1;


-------- 9. Year-over-year growth

SELECT year,
       total_sales,
       total_sales - LAG(total_sales) OVER (ORDER BY year) AS growth
FROM (
    SELECT EXTRACT(YEAR FROM order_date) AS year,
           SUM(sales) AS total_sales
    FROM superstore_sales
    GROUP BY year
) t;


---------- 10. Customers with above average spending

SELECT customer_id, SUM(sales) AS total_spent
FROM superstore_sales
GROUP BY customer_id
HAVING SUM(sales) > (
    SELECT AVG(total_sales)
    FROM (
        SELECT customer_id, SUM(sales) AS total_sales
        FROM superstore_sales
        GROUP BY customer_id
    ) t
);


---------- 11.Profit ratio by category

SELECT category,
       SUM(profit) / SUM(sales) AS profit_ratio
FROM superstore_sales
GROUP BY category
ORDER BY profit_ratio DESC;


-------- 12. Detect loss-making products

SELECT product_name,
       SUM(profit) AS total_profit
FROM superstore_sales
GROUP BY product_name
HAVING SUM(profit) < 0
ORDER BY total_profit;

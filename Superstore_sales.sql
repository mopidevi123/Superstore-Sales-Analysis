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


----- To connect to database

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



------ Sales and Profit by Region

SELECT region, SUM(sales) AS revenue,
		SUM(profit) AS total_profit
FROM superstore_sales
GROUP BY region;


-----Category Performance

SELECT category, SUM(sales) AS revenue
FROM superstore_sales
GROUP BY category
ORDER BY revenue DESC;

------ Product level profitability

SELECT product_name, 
	SUM(sales) AS revenue,
	SUM(profit) AS total_profit
FROM superstore_sales
GROUP BY product_name
ORDER BY total_profit ASC;


------ Discount impact on profitability

SELECT CASE
		WHEN discount = 0 THEN 'No Discount'
		WHEN discount <= 0.10 THEN 'Low(0-10%)'
		WHEN discount <= 0.20 THEN 'Medium(10-20%)'
		WHEN discount <= 0.30 THEN 'High(20-30%)'
		ELSE 'Very High(30%+)'
	END AS discount_tier,
	COUNT(*) AS order_count,
	AVG(profit) AS avg_profit,
	SUM(profit) AS total_profit
FROM superstore_sales
GROUP BY discount_tier
ORDER BY avg_profit;

------ or

SELECT CASE
		WHEN discount = 0 THEN 'No Discount'
		WHEN discount <= 0.10 THEN 'Low(0-10%)'
		WHEN discount <= 0.20 THEN 'Medium(10-20%)'
		WHEN discount <= 0.30 THEN 'High(20-30%)'
		ELSE 'Very High(30%+)'
	END AS discount_tier,
	COUNT(*) AS order_count,
	ROUND(CAST(AVG(profit) AS NUMERIC), 2) AS avg_profit,
	ROUND(SUM(profit) :: NUMERIC, 2) AS total_profit
FROM superstore_sales
GROUP BY discount_tier
ORDER BY avg_profit;



-------Rank top 10 products by sales within each category

WITH product_ranked AS (
SELECT category, product_name,
		ROUND(SUM(SALES) :: NUMERIC, 2) AS total_sales,
		ROUND(SUM(profit) :: NUMERIC, 2) AS total_profit,
		RANK() OVER(PARTITION BY category ORDER BY SUM(sales) DESC) AS sales_rank
FROM superstore_sales
GROUP BY category, product_name
)
SELECT * FROM product_ranked
WHERE sales_rank <= 10
ORDER BY category, sales_rank;


-----Month-over-month sales growth

WITH monthly_sales AS (
SELECT EXTRACT(YEAR FROM order_date) AS yr,
		EXTRACT(MONTH FROM order_date) AS mo,
		ROUND(SUM(sales) :: NUMERIC, 2) AS total_sales
FROM superstore_sales
GROUP BY yr, mo
),
growth AS (
SELECT yr, mo, total_sales,
	LAG(total_sales) OVER(ORDER BY yr, mo) AS prev_month_sales
FROM monthly_sales
)
SELECT yr, mo, total_sales, prev_month_sales,
ROUND((total_sales - prev_month_sales) * 100.0 / prev_month_sales, 2) AS growth_pct
FROM growth
WHERE prev_month_sales IS NOT NULL;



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


----------Top 10 Products by Sales using Window Functions:

WITH product_sales AS (
  SELECT
    product_name,
    category,
    ROUND(SUM(sales) :: NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit) :: NUMERIC, 2) AS total_profit,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS sales_rank
  FROM superstore_sales
  GROUP BY product_name, category
)
SELECT * FROM product_sales
WHERE sales_rank <= 10;

------Monthly Sales Trend:

SELECT
  EXTRACT(MONTH FROM order_date) AS month,
  TO_CHAR(order_date, 'Month') AS month_name,
  ROUND(SUM(sales) :: NUMERIC, 2) AS monthly_sales
FROM superstore_sales
GROUP BY month, month_name
ORDER BY month;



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

---------- or

WITH yearly_sales AS (
SELECT EXTRACT(YEAR FROM order_date) AS yr,
	SUM(sales) AS total_sales
FROM superstore_sales
GROUP BY yr
)
SELECT *, 
	total_sales - LAG(total_sales) OVER(ORDER BY yr) AS growth
FROM yearly_sales;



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

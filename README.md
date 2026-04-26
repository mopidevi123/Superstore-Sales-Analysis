Superstore Sales Performance Analysis
An end-to-end data analytics project analyzing 4 years of retail sales data to uncover regional performance, category profitability, discount impact, and seasonal trends — with actionable business recommendations.

Problem Statement
A retail business wants to understand:
Where is it making money? — Which regions and categories drive the most profit?
Where is it losing money? — Which products have high sales but negative profit?
Why is profit being eroded? — How does discounting affect profitability?
When should it invest more? — Are there seasonal patterns to capitalize on?

 Tools & Technologies
Tool	Purpose
Python (Pandas)	Data cleaning & transformation
PostgreSQL	Sales & profitability analysis
Power BI	Interactive dashboard & KPI reporting

Project Workflow
Step 1 — Data Cleaning (Python / Pandas)
Fixed encoding issue in raw file ('ï»¿' characters in 'row_id')
Converted 'order_date' and 'ship_date' to proper datetime format
Checked and handled nulls across all financial columns ('sales', 'profit', 'discount')
Engineered 'profit_margin' column: 'profit / sales × 100'
Removed duplicate 'order_id' records to ensure accurate aggregations
Step 2 — SQL Analysis (PostgreSQL)
Used Advanced SQL including CTEs, window functions, aggregations, and CASE statements to answer key business questions.
Sales & Profit by Region:

SELECT
  region,
  ROUND(SUM(sales), 2) AS total_sales,
  ROUND(SUM(profit), 2) AS total_profit,
  ROUND(SUM(profit) * 100.0 / SUM(sales), 2) AS profit_margin
FROM superstore_sales
GROUP BY region
ORDER BY total_sales DESC;

---------Discount Impact on Profitability:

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
ORDER BY avg_profit;```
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

Step 3 — Power BI Dashboard
Built interactive dashboard with slicers for Region, Category, and Segment
Scatter plot to visualize Sales vs Profit relationship per product
Monthly trend line to identify seasonality
KPI cards for top-level business metrics

 Key Findings
Metric	Value
Total Sales	$2.30M
Total Profit	$286.4K
Profit Margin	12.47%
Total Orders	5,009
Insights
West region leads in total sales at $0.73M, followed by East at $0.68M
Technology is the most profitable category at 36.4% of total sales
Furniture has high sales volume but the lowest profit margins
Products with discounts above 30% consistently generate negative profit
Q4 (Nov–Dec) is peak sales season — November and December show the highest monthly sales-*
Several products show high sales but negative profit — visible as outliers in the scatter plot
---
Business Recommendations
Cap discounts at 20% — analysis shows profit turns negative beyond this threshold; enforce discount approval for anything above 20%
Prioritize Technology category — highest profit margins; increase marketing investment here
Review Furniture pricing — despite strong sales, margins are thin; review supplier costs or adjust pricing
Plan Q4 inventory early — stock top-selling products before October to maximize peak season revenue
Discontinue or reprice loss-making products — identified via scatter plot; these erode overall margin
> Estimated impact: Capping discounts and repricing low-margin products could improve overall profit margin by **2–3%**, adding ~$46K–$69K in annual profit.
---
Dashboard Preview
![Dashboard Preview](dashboard/dashboard_preview.png)
---
Dataset
Source: Superstore Sales Dataset — Kaggle
Records: ~10,000 orders across 4 years
Features: 21 columns covering orders, customers, products, and financials
---
Author
Pravallika Mopidevi
mopidevipravallika123@gmail.com
 GitHub
 SQL & Data Analytics | Power BI | Python
---
If you found this project useful, feel free to star the repository!

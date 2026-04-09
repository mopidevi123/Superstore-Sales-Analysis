import os
import pandas as pd

df = pd.read_csv("data/cleaned_superstore.csv")

print(df.head())


# Total revenue

print("Total Revenue: ", df['sales'].sum())


# Top Products

top_products = df.groupby('product_name')['sales'].sum().sort_values(ascending=False).head(10)
print(top_products)


# Sales by region

region_sales = df.groupby('region')['sales'].sum()
print(region_sales)

'''
# Monthly trend

df['order_date'] = pd.to_datetime(df['order_date'])
df['month'] = df['order_date'].dt.to_period('M')

monthly_sales = df.groupby('month')['sales'].sum()
print(monthly_sales)

'''


os.makedirs("output", exist_ok=True)

df['order_date'] = pd.to_datetime(df['order_date'])
df['month'] = df['order_date'].dt.to_period('M')

monthly_sales = df.groupby('month')['sales'].sum()

monthly_sales.to_csv("output/reports.csv")

print("File saved successfully")



'''
# Save report 

monthly_sales.to_csv("output/reports.csv")

'''


print(df.columns)

print(len(df.columns))
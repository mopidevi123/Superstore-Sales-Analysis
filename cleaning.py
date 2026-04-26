
import pandas as pd

df = pd.read_csv("data/Superstore.csv", encoding='latin1')

print(df.head())



# DATA CLEANING

# 1. Remove duplicates

df.drop_duplicates(inplace=True)


# 2. Handle missing values

df.fillna("Unknown", inplace=True)


# 3. Fix column names

df.columns = df.columns.str.lower().str.replace(" ","_")


# 4. Convert date columns

df['order_date'] = pd.to_datetime(df['order_date'], errors='coerce')

df['ship_date'] = pd.to_datetime(df['ship_date'], errors='coerce')


# 5. Create new columns

df['sales_per_unit'] = df['sales'] / df['quantity']


# 6. Remove invalid rows

df = df[df['sales'] > 0]



df.to_csv("data/cleaned_superstore.csv", index = False, encoding = 'utf-8')

print("Fully cleaned ")

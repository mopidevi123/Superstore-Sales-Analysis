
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


'''
# Save cleaned data

df.to_csv("data/cleaned_superstore.csv", index = False)

print(" Data cleaned successfully!")

print(df.columns)

'''


'''

# Save in UTF-8

df.to_csv("data/cleaned_superstore.csv", index=False, encoding='utf-8')

print("Saved in UTF-8 format")

'''



'''

# Clean weird characters (VERY IMPORTANT)

def clean_text(x):
    if isinstance(x,str):
        return x.encode('utf-8', 'ignore').decode('utf-8')
    return x

df = df.applymap(clean_text)

# Save as UTF-8

df.to_csv("data/cleaned_superstore.csv", index=False, encoding='utf-8')

print("Cleaned and saved in utf-8")


'''

df.columns = df.columns.str.lower().str.replace(" ", "_")


'''

for col in df.select_dtypes(include='object').columns:
    df[col] = df[col].apply(
        lambda x: x.encode('utf-8', 'ignore').decode('utf-8') if isinstance(x,str) else x)


df.to_csv("data/cleaned_superstore.csv", index= False, encoding='utf-8')

print("Cleaned successfully")

'''

for col in df.select_dtypes(include='object').columns:
    df[col] =   (
        df[col]
        .astype(str)
        .str.encode('ascii','ignore')
        .str.decode('ascii')
    )

df.to_csv("data/cleaned_superstore.csv", index = False, encoding = 'utf-8')

print("Fully cleaned ")
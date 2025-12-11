import pandas as pd
from sqlalchemy import create_engine

# 1. Connect to database
engine = create_engine('postgresql://postgres:Satishsri228%40@localhost:5432/amazon_india_sales')

# 2. Check tables exist (SIMPLE VERSION)
result = pd.read_sql("SELECT table_name FROM information_schema.tables WHERE table_schema='public'", engine)
print(f"Found {len(result)} tables in database")
print("\nTables:")
print(result)

print("\n" + "="*50)
print("Row counts for each table:")
for table in result['table_name']:
    try:
        count_df = pd.read_sql(f"SELECT COUNT(*) FROM {table}", engine)
        print(f"{table}: {count_df.iloc[0,0]} rows")
    except:
        print(f"{table}: Could not count rows")
import pandas as pd
from sqlalchemy import create_engine
import os

# Database connection
DATABASE_URL = 'postgresql://postgres:Satishsri228%40@localhost:5432/amazon_india_sales'

# Files to load - UPDATE THESE PATHS
files = {
    'sales_2015': 'cleaned_data_2015.csv',
    'sales_2016': 'cleaned_data_2016.csv', 
    'sales_2017': 'cleaned_data_2017.csv',
    'sales_2018': 'cleaned_data_2018.csv',
    'sales_2019': 'cleaned_data_2019.csv',
    'sales_2020': 'cleaned_data_2020.csv',
    'sales_2021': 'cleaned_data_2021.csv', 
    'sales_2022': 'cleaned_data_2022.csv',
    'sales_2023': 'cleaned_data_2023.csv',
    'sales_2024': 'cleaned_data_2024.csv',
    'sales_2025': 'cleaned_data_2025.csv'
}

def load_data():
    """Simple function to load all CSV files"""
    
    print("Starting data loading...")
    print("-" * 50)
    
    
    engine = create_engine(DATABASE_URL)
     
    base_dir = r'C:\Users\Satish Kumar\Desktop\Amazon India_sales Analytics'
    
    results = []
    
    for table_name, file_name in files.items():
        file_path = os.path.join(base_dir, file_name)
        
        print(f"\nLoading: {file_name} -> {table_name}")
        
        if not os.path.exists(file_path):
            print(f"  ERROR: File not found at {file_path}")
            results.append((table_name, 0, "File not found"))
            continue
        
        try:
           
            df = pd.read_csv(file_path)
            print(f"  Rows: {len(df):,}, Columns: {len(df.columns)}")
            
            
            df.columns = [col.lower().replace(' ', '_').replace('-', '_') for col in df.columns]
            
            
            df.to_sql(
                table_name,
                engine,
                if_exists='replace',
                index=False
            )
            
            print(f"  SUCCESS: Loaded to table '{table_name}'")
            results.append((table_name, len(df), "Success"))
            
        except Exception as e:
            print(f"  ERROR: {str(e)}")
            results.append((table_name, 0, f"Error: {str(e)}"))
    
   
    print("\n" + "=" * 50)
    print("LOADING SUMMARY")
    print("=" * 50)
    
    success_count = sum(1 for r in results if r[2] == "Success")
    total_rows = sum(r[1] for r in results)
    
    for table_name, rows, status in results:
        status_symbol = "✓" if status == "Success" else "✗"
        print(f"{status_symbol} {table_name}: {rows:,} rows - {status}")
    
    print(f"\nTotal: {success_count}/{len(files)} files loaded successfully")
    print(f"Total rows: {total_rows:,}")


if __name__ == "__main__":
    load_data()
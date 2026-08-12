import pandas as pd

def validate_dataset():
    df = pd.read_csv('Dataset/waste_dataset.csv')
    
    print("--- 1 & 2. Shape ---")
    print(f"Total Rows: {df.shape[0]}")
    print(f"Total Columns: {df.shape[1]}")
    
    print("\n--- 3. Columns ---")
    print(list(df.columns))
    
    print("\n--- 4. Missing Values ---")
    print(df.isnull().sum())
    
    print("\n--- 5. Duplicate Rows ---")
    print(f"Duplicates: {df.duplicated().sum()}")
    
    print("\n--- 7. Data Types ---")
    print(df.dtypes)
    
    print("\n--- 8. Summary Statistics (Numerical) ---")
    print(df.describe())
    
    print("\n--- 8. Summary Statistics (Categorical) ---")
    print(df.describe(include=['object']))
    
    print("\n--- 6. Checking for Invalid Values (Unique Categories) ---")
    for col in df.select_dtypes(include=['object']).columns:
        print(f"{col}: {df[col].unique()}")

if __name__ == '__main__':
    validate_dataset()

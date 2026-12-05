
import pandas as pd
import pyodbc
import os
import time

# ==========================================
# 1. CONFIGURATION
# ==========================================

CSV_PATH = r"C:\Users\User\Downloads\Olist-business-intelligence\Data\Raw\olist_geolocation_dataset.csv"

# Change this to your actual SQL Server instance name
SERVER = r"localhost\SQLEXPRESS"

DATABASE = "Olist_BI"

BATCH_SIZE = 10000

# Choose the driver installed on your computer
DRIVER = "ODBC Driver 18 for SQL Server"


# ==========================================
# 2. CONNECT TO SQL SERVER
# ==========================================

connection_string = (
    f"DRIVER={{{DRIVER}}};"
    f"SERVER={SERVER};"
    f"DATABASE={DATABASE};"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)

try:
    conn = pyodbc.connect(connection_string)
    cursor = conn.cursor()

    print("Connected to SQL Server successfully!")

except pyodbc.Error as e:
    print("Database connection failed!")
    print(e)
    raise SystemExit(1)


# ==========================================
# 3. CHECK CSV FILE
# ==========================================

if not os.path.exists(CSV_PATH):
    print("CSV file not found:", CSV_PATH)
    conn.close()
    raise SystemExit(1)


# ==========================================
# 4. CREATE STAGING TABLE
# ==========================================

create_table_query = """
IF OBJECT_ID('stg.geolocation', 'U') IS NULL
BEGIN
    CREATE TABLE stg.geolocation
    (
        geolocation_zip_code_prefix VARCHAR(10),
        geolocation_lat FLOAT,
        geolocation_lng FLOAT,
        geolocation_city NVARCHAR(100),
        geolocation_state VARCHAR(10)
    );
END
"""

cursor.execute(create_table_query)
conn.commit()

print("Staging table checked successfully!")


# ==========================================
# 5. PREPARE INSERT QUERY
# ==========================================

insert_query = """
INSERT INTO stg.geolocation
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
)
VALUES (?, ?, ?, ?, ?)
"""


# ==========================================
# 6. READ CSV IN BATCHES
# ==========================================

total_inserted = 0
start_time = time.time()

try:

    for batch_number, df in enumerate(
        pd.read_csv(
            CSV_PATH,
            chunksize=BATCH_SIZE,
            dtype={
                "geolocation_zip_code_prefix": "string",
                "geolocation_city": "string",
                "geolocation_state": "string"
            },
            encoding="utf-8"
        ),
        start=1
    ):

        # Convert pandas missing values to SQL NULL
        df = df.astype(object).where(pd.notna(df), None)

        records = list(
            df[
                [
                    "geolocation_zip_code_prefix",
                    "geolocation_lat",
                    "geolocation_lng",
                    "geolocation_city",
                    "geolocation_state"
                ]
            ].itertuples(index=False, name=None)
        )

        cursor.fast_executemany = True

        cursor.executemany(insert_query, records)

        conn.commit()

        total_inserted += len(records)

        print(
            f"Batch {batch_number} completed | "
            f"Records inserted: {total_inserted:,}"
        )

    elapsed = time.time() - start_time

    print("\n================================")
    print("IMPORT COMPLETED SUCCESSFULLY")
    print("================================")
    print(f"Total inserted: {total_inserted:,}")
    print(f"Time taken: {elapsed:.2f} seconds")

except Exception as e:

    conn.rollback()

    print("\nIMPORT FAILED!")
    print("Error:", e)
    print(f"Successfully committed before failure: {total_inserted:,}")

finally:

    cursor.close()
    conn.close()

    print("\nDatabase connection closed.")

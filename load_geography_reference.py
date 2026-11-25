import duckdb
import pandas as pd

COUNTRY_FILE = (
    r"C:\Users\rorym\Procurement\postcodes"
    r"\CTRY Country names and codes UK as at 05_25.csv"
)

REGION_FILE = (
    r"C:\Users\rorym\Procurement\postcodes"
    r"\RGN Region names and codes EN as at 05_25.csv"
)

LAD_FILE = (
    r"C:\Users\rorym\Procurement\postcodes"
    r"\LAD Local Authority District names and codes UK as at 04_25.csv"
)

ITL_FILE = (
    r"C:\Users\rorym\Procurement\postcodes"
    r"\ITL125_ITL225_ITL325_LAU125_LAD24_UK_LU.csv"
)

conn = duckdb.connect("md:procurement")

country = pd.read_csv(
    COUNTRY_FILE,
    usecols=["CTRY25CD", "CTRY25NM"]
).dropna(subset=["CTRY25CD"])

country = country.rename(
    columns={
        "CTRY25CD": "country_code",
        "CTRY25NM": "country_name"
    }
)

conn.register("country_df", country)

conn.execute("""
    CREATE OR REPLACE TABLE ref_country AS
    SELECT *
    FROM country_df
""")

row_count = conn.execute("""
    SELECT COUNT(*)
    FROM ref_country
""").fetchone()[0]

print(f"Country reference rows loaded: {row_count}")

region = pd.read_csv(
    REGION_FILE,
    usecols=["RGN25CD", "RGN25NM"]
).dropna(subset=["RGN25CD"])

region = region.rename(
    columns={
        "RGN25CD": "region_code",
        "RGN25NM": "region_name"
    }
)

conn.register("region_df", region)

conn.execute("""
    CREATE OR REPLACE TABLE ref_region AS
    SELECT *
    FROM region_df
""")

row_count = conn.execute("""
    SELECT COUNT(*)
    FROM ref_region
""").fetchone()[0]

print(f"Region reference rows loaded: {row_count}")

lad = pd.read_csv(
    LAD_FILE,
    usecols=["LAD25CD", "LAD25NM"]
).dropna(subset=["LAD25CD"])

lad = lad.rename(
    columns={
        "LAD25CD": "local_authority_code",
        "LAD25NM": "local_authority_name"
    }
)

conn.register("lad_df", lad)

conn.execute("""
    CREATE OR REPLACE TABLE ref_local_authority AS
    SELECT *
    FROM lad_df
""")

row_count = conn.execute("""
    SELECT COUNT(*)
    FROM ref_local_authority
""").fetchone()[0]

print(f"Local authority reference rows loaded: {row_count}")

itl = pd.read_csv(
    ITL_FILE,
    usecols=[
        "LAU125CD",
        "ITL125CD", "ITL125NM",
        "ITL225CD", "ITL225NM",
        "ITL325CD", "ITL325NM"
    ]
).dropna(subset=["LAU125CD"])

itl = itl.rename(
    columns={
        "LAU125CD": "local_area_code",
        "ITL125CD": "itl1_code",
        "ITL125NM": "itl1_name",
        "ITL225CD": "itl2_code",
        "ITL225NM": "itl2_name",
        "ITL325CD": "itl3_code",
        "ITL325NM": "itl3_name"
    }
)

itl = itl.drop_duplicates(subset=["local_area_code"])

conn.register("itl_df", itl)

conn.execute("""
    CREATE OR REPLACE TABLE ref_itl AS
    SELECT *
    FROM itl_df
""")

row_count = conn.execute("""
    SELECT COUNT(*)
    FROM ref_itl
""").fetchone()[0]

print(f"ITL reference rows loaded: {row_count}")

conn.close()
import os
import sys
from scripts.load_argentina_census import parse_census_xlsx, load_into_mysql

if __name__ == "__main__":
    xlsx = "census_lookup.xlsx"
    if len(sys.argv) > 1 and sys.argv[1].endswith(".xlsx"):
        xlsx = sys.argv[1]
    recs = parse_census_xlsx(xlsx)
    load_into_mysql(recs)

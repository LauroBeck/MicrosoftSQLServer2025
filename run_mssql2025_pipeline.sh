#!/usr/bin/env bash
set -euo pipefail

CONTAINER="mssql2025"
SQLCMD="/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'YourStrong@Password123' -C"

run_sql_file() {
    local file="$1"
    docker exec -i "$CONTAINER" /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "YourStrong@Password123" -C -Y 22 < "$file"
}

export_csv() {
    local query="$1"
    local out_file="$2"
    docker exec -i "$CONTAINER" /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "YourStrong@Password123" -C -s"," -W -Q "SET NOCOUNT ON; $query" | grep -v "^---" > "$out_file"
    echo "Saved: $(pwd)/$out_file ($(wc -l < "$out_file") lines)"
}

run_sql_file 01_stock_quotes_and_bdr_schedule.sql
run_sql_file 02_bdr_fx_stress_test.sql
export_csv "SELECT * FROM dbo.vw_BDR_FX_StressTest ORDER BY BDR_Ticker, MonthNum;" bdr_fx_stress_test_55m.csv

run_sql_file 03_bdr_client_cohorts.sql
export_csv "SELECT * FROM dbo.ClientCohortSimulations ORDER BY BDR_Ticker, BDRsPerClient, MonthNum;" jpm_100k_bdr_cohorts.csv

run_sql_file 04_us_cohorts_and_3x3_crossjoin.sql
export_csv "SELECT * FROM dbo.US_ClientCohortSimulations ORDER BY SharesPerClient, MonthNum;" jpm_100k_us_msft_cohorts.csv
export_csv "SELECT * FROM dbo.vw_Full_3x3_CrossJoin_US_MSFT_B3_JPM ORDER BY US_MSFT_Shares, B3_JPMC34_BDRs, MonthNum;" jpm_100k_full_3x3_crossjoin_495rows.csv

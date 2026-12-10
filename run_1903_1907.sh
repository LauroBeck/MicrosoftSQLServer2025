#!/usr/bin/env bash
set -euo pipefail

CONTAINER="mssql2025"

exec_sql() {
    local file="$1"
    local y_width="$2"
    local wide_flag="${3:-}"
    if [[ -n "$wide_flag" ]]; then
        docker exec -i "$CONTAINER" /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "YourStrong@Password123" -C -Y "$y_width" -W < "$file"
    else
        docker exec -i "$CONTAINER" /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "YourStrong@Password123" -C -Y "$y_width" < "$file"
    fi
}

exec_sql 01_stock_quotes_jpm.sql 24
exec_sql 1903_bdr_schedule_from_snapshots.sql 24 wide
exec_sql 1904_select_schedule_wide.sql 24 wide
exec_sql 1905_select_schedule_wrapped.sql 24
exec_sql 1906_bdr_schedule_jpmc34_literals.sql 24
exec_sql 1907_vw_bdr_fx_stress_test.sql 22

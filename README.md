<div align="center">

# Microsoft SQL Server 2025 — Quantitative Equity, BDR Parity & Cohort Analytics Engine

[![Microsoft SQL Server 2025](https://img.shields.io/badge/Microsoft_SQL_Server-2025-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/en-us/sql-server)
[![T-SQL Engine](https://img.shields.io/badge/T--SQL-Enterprise_Analytics-0078D4?style=for-the-badge&logo=microsoft&logoColor=white)](https://learn.microsoft.com/en-us/sql/t-sql/)
[![Bloomberg Market Telemetry](https://img.shields.io/badge/Bloomberg_Telemetry-Equity_%26_BDR_Parity-FF6600?style=for-the-badge&logo=bloomberg&logoColor=white)](https://www.bloomberg.com/)
[![Docker Containerized](https://img.shields.io/badge/Docker-mssql2025-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![B3 & Nasdaq-100](https://img.shields.io/badge/Markets-NYSE_%7C_NASDAQ--100_%7C_B3-107C10?style=for-the-badge&logo=statuspage&logoColor=white)](https://github.com/LauroBeck/MicrosoftSQLServer2025)
[![Author](https://img.shields.io/badge/Architect-LauroBeckDBA-1E1E1E?style=for-the-badge&logo=github&logoColor=white)](https://github.com/LauroBeck)

**Containerized T-SQL analytical pipelines modeling 55-month compound growth schedules, USD/BRL foreign exchange stress tests, 100,000-client retail/institutional cohort simulations, and cross-border US/B3 portfolio matrices.**

</div>

---

## Architecture & Analytical Scope

This repository implements an end-to-end relational analytics workload on **Microsoft SQL Server 2025** (`mssql2025`) using `sqlcmd` (`mssql-tools18`). It ingests real-time equity and Nasdaq-100 market snapshots, projects 55-month compound growth trajectories across Revenue, Net Income, and Forward EPS CAGRs, and evaluates cross-border capital appreciation under Brazilian capital gains taxation (15% IR) and USD/BRL parity scenarios.

| Layer | Database Object | Type | Purpose |
| :--- | :--- | :--- | :--- |
| **Market Ingestion** | `dbo.StockQuotes` | Table | Intraday/extended-hours quote ingestion (`JPM` bid/ask depth, volume, 52-week range) |
| **Index Telemetry** | `dbo.Nasdaq100_Quotes` | Table | Nasdaq-100 constituent market capitalization, last sale, and daily net/pct deltas |
| **Projection Core** | `dbo.BDR_ProjectionSchedule` | Table | 55-month recursive CTE schedule compounding Revenue, Net Income, and Forward EPS CAGRs |
| **FX Risk Matrix** | `dbo.vw_BDR_FX_StressTest` | View | USD/BRL parity sensitivity across Bear (`5.20`), Base (`5.68`), and Bull (`6.20`) regimes |
| **B3 Cohort Engine** | `dbo.ClientCohortSimulations` / `dbo.usp_RunClientBDRSimulation` | Table / Proc | 100,000-client B3 BDR allocation tiers (`1`, `10`, `24` BDRs) net of 15% tax |
| **US Cohort Engine** | `dbo.US_ClientCohortSimulations` / `dbo.usp_RunUSClientSimulation` | Table / Proc | 100,000-client direct US equity tiers (`1`, `5`, `10` shares) in USD |
| **Cross-Border Matrix** | `dbo.vw_Full_3x3_CrossJoin_US_MSFT_B3_JPM` | View | 495-row (3×3 × 55 months) unified USD/BRL wealth projection across `MSFT` & `JPMC34` |

---

## Repository Inventory

### Primary Production Scripts & Pipelines
* **`01_stock_quotes_and_bdr_schedule.sql`** — Creates and populates `dbo.StockQuotes` (`JPM`) and builds the 55-month recursive CTE projection schedule in `dbo.BDR_ProjectionSchedule`.
* **`02_bdr_fx_stress_test.sql`** — Defines `dbo.vw_BDR_FX_StressTest` evaluating parity ratios (`JPMC34` 1:10, `MSFT34` 1:24, `ORCL34` 1:6, `NVDC34` 1:48) across USD/BRL exchange scenarios.
* **`03_bdr_client_cohorts.sql`** — Extends `dbo.BDR_ProjectionSchedule` with Forward EPS CAGR metrics (`MSFT34` and `JPMC34`) and executes `dbo.usp_RunClientBDRSimulation` for 100,000-client cohorts.
* **`04_us_cohorts_and_3x3_crossjoin.sql`** — Builds `dbo.US_ClientCohortSimulations`, executes `dbo.usp_RunUSClientSimulation` for `MSFT`, and creates the 3×3 cross-join view `dbo.vw_Full_3x3_CrossJoin_US_MSFT_B3_JPM`.
* **`05_nasdaq100_quotes.sql`** — Defines `dbo.Nasdaq100_Quotes` with market capitalization and session telemetry.
* **`run_mssql2025_pipeline.sh`** — Master Bash runner executing scripts `01`–`04` against `mssql2025` and exporting CSV datasets (`bdr_fx_stress_test_55m.csv`, `jpm_100k_bdr_cohorts.csv`, `jpm_100k_us_msft_cohorts.csv`, `jpm_100k_full_3x3_crossjoin_495rows.csv`).

### Standalone Execution Snapshots (`1903`–`1907`)
* **`01_stock_quotes_jpm.sql`** — Standalone `dbo.StockQuotes` DDL and `JPM` seed insert.
* **`1903_bdr_schedule_from_snapshots.sql`** — Builds `dbo.BDR_ProjectionSchedule` dynamically from `dbo.BDR_ParitySnapshots`.
* **`1904_select_schedule_wide.sql` / `1905_select_schedule_wrapped.sql`** — Full 55-month schedule inspection queries.
* **`1906_bdr_schedule_jpmc34_literals.sql`** — Self-contained `JPMC34` 55-month schedule generator using explicit snapshot literals.
* **`1907_vw_bdr_fx_stress_test.sql`** — FX stress-test view definition and milestone query (`MonthNum IN (12, 36, 55)`).
* **`run_1903_1907.sh`** — Sequential `sqlcmd` runner for standalone scripts `1903`–`1907`.

---

## Quickstart Execution

```bash
# Make runner scripts executable
chmod +x run_mssql2025_pipeline.sh run_1903_1907.sh

# Execute full analytical pipeline and generate CSV exports
./run_mssql2025_pipeline.sh
docker exec -i mssql2025 /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "YourStrong@Password123" -C -Y 22 \
  < 04_us_cohorts_and_3x3_crossjoin.sql
Engineered by Lauro Beck (LauroBeckDBA) • Enterprise Data Architecture & Quantitative Financial Analytics


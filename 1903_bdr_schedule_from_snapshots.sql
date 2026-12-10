IF OBJECT_ID('dbo.BDR_ProjectionSchedule', 'U') IS NOT NULL
    DROP TABLE dbo.BDR_ProjectionSchedule;

CREATE TABLE dbo.BDR_ProjectionSchedule (
    MonthNum INT PRIMARY KEY,
    ProjectionDate DATE NOT NULL,
    UnderlyingTicker VARCHAR(10) NOT NULL,
    BDR_Ticker VARCHAR(12) NOT NULL,
    USD_RevCAGR DECIMAL(12, 4),
    USD_NICAGR DECIMAL(12, 4),
    BRL_RevCAGR DECIMAL(12, 2),
    BRL_NICAGR DECIMAL(12, 2),
    BRL_RevGainPct DECIMAL(8, 2),
    BRL_NIGainPct DECIMAL(8, 2)
);

WITH Base AS (
    SELECT
        UnderlyingTicker,
        BDR_Ticker,
        SnapshotDate,
        USD_Price,
        Actual_B3_BRL,
        POWER(1.0 + (Rev_3Yr_CAGR_Pct / 100.0), 1.0 / 12.0) - 1.0 AS MonthlyRevRate,
        POWER(1.0 + (NI_3Yr_CAGR_Pct / 100.0), 1.0 / 12.0) - 1.0 AS MonthlyNIRate
    FROM dbo.BDR_ParitySnapshots
    WHERE BDR_Ticker = 'JPMC34'
),
MonthsCTE AS (
    SELECT
        1 AS MonthNum,
        DATEADD(MONTH, 1, SnapshotDate) AS ProjectionDate,
        UnderlyingTicker,
        BDR_Ticker,
        USD_Price AS BaseUSD,
        Actual_B3_BRL AS BaseBRL,
        MonthlyRevRate,
        MonthlyNIRate
    FROM Base
    UNION ALL
    SELECT
        MonthNum + 1,
        DATEADD(MONTH, 1, ProjectionDate),
        UnderlyingTicker,
        BDR_Ticker,
        BaseUSD,
        BaseBRL,
        MonthlyRevRate,
        MonthlyNIRate
    FROM MonthsCTE
    WHERE MonthNum < 55
)
INSERT INTO dbo.BDR_ProjectionSchedule (
    MonthNum, ProjectionDate, UnderlyingTicker, BDR_Ticker,
    USD_RevCAGR, USD_NICAGR, BRL_RevCAGR, BRL_NICAGR, BRL_RevGainPct, BRL_NIGainPct
)
SELECT
    MonthNum,
    ProjectionDate,
    UnderlyingTicker,
    BDR_Ticker,
    CAST(BaseUSD * POWER(1.0 + MonthlyRevRate, MonthNum) AS DECIMAL(12, 4)),
    CAST(BaseUSD * POWER(1.0 + MonthlyNIRate, MonthNum) AS DECIMAL(12, 4)),
    CAST(BaseBRL * POWER(1.0 + MonthlyRevRate, MonthNum) AS DECIMAL(12, 2)),
    CAST(BaseBRL * POWER(1.0 + MonthlyNIRate, MonthNum) AS DECIMAL(12, 2)),
    CAST((POWER(1.0 + MonthlyRevRate, MonthNum) - 1.0) * 100.0 AS DECIMAL(8, 2)),
    CAST((POWER(1.0 + MonthlyNIRate, MonthNum) - 1.0) * 100.0 AS DECIMAL(8, 2))
FROM MonthsCTE;

SELECT *
FROM dbo.BDR_ProjectionSchedule
WHERE MonthNum IN (1, 6, 12, 18, 24, 30, 36, 42, 48, 55)
ORDER BY MonthNum;

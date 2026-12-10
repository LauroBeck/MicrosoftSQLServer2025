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
        'JPM' AS UnderlyingTicker,
        'JPMC34' AS BDR_Ticker,
        CAST('2026-12-09' AS DATE) AS SnapshotDate,
        CAST(312.6800 AS DECIMAL(12, 4)) AS USD_Price,
        CAST(176.6800 AS DECIMAL(12, 4)) AS Actual_B3_BRL,
        POWER(1.0 + (11.2132 / 100.0), 1.0 / 12.0) - 1.0 AS MonthlyRevRate,
        POWER(1.0 + (14.8308 / 100.0), 1.0 / 12.0) - 1.0 AS MonthlyNIRate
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

SELECT * FROM dbo.BDR_ProjectionSchedule ORDER BY MonthNum;

CREATE OR ALTER VIEW dbo.vw_BDR_FX_StressTest AS
WITH Ratios AS (
    SELECT 'JPMC34' AS BDR_Ticker, 10 AS ParityRatio
    UNION ALL SELECT 'MSFT34', 24
    UNION ALL SELECT 'ORCL34', 6
    UNION ALL SELECT 'NVDC34', 48
)
SELECT
    s.BDR_Ticker,
    s.MonthNum,
    s.ProjectionDate,
    s.USD_RevCAGR,
    CAST((s.USD_RevCAGR / r.ParityRatio) * 5.20 AS DECIMAL(12, 2)) AS BRL_Bear_520,
    s.BRL_RevCAGR AS BRL_Base_568,
    CAST((s.USD_RevCAGR / r.ParityRatio) * 6.20 AS DECIMAL(12, 2)) AS BRL_Bull_620,
    CAST(((s.USD_RevCAGR / r.ParityRatio) * 6.20) - ((s.USD_RevCAGR / r.ParityRatio) * 5.20) AS DECIMAL(12, 2)) AS FX_Spread_BRL
FROM dbo.BDR_ProjectionSchedule s
JOIN Ratios r ON s.BDR_Ticker = r.BDR_Ticker;
GO

SELECT *
FROM dbo.vw_BDR_FX_StressTest
WHERE MonthNum IN (12, 36, 55)
ORDER BY BDR_Ticker, MonthNum;

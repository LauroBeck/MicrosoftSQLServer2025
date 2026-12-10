IF COL_LENGTH('dbo.BDR_ProjectionSchedule', 'USD_FwdEPSCAGR') IS NULL
BEGIN
    ALTER TABLE dbo.BDR_ProjectionSchedule ADD
        USD_FwdEPSCAGR DECIMAL(12, 4),
        BRL_FwdEPSCAGR DECIMAL(12, 2),
        BRL_FwdEPSGainPct DECIMAL(8, 2);
END;
GO

DECLARE @pk NVARCHAR(128) = (
    SELECT TOP 1 name FROM sys.key_constraints
    WHERE parent_object_id = OBJECT_ID('dbo.BDR_ProjectionSchedule') AND type = 'PK' AND name <> 'PK_BDR_Schedule'
);
IF @pk IS NOT NULL
BEGIN
    EXEC('ALTER TABLE dbo.BDR_ProjectionSchedule DROP CONSTRAINT ' + @pk);
    ALTER TABLE dbo.BDR_ProjectionSchedule ADD CONSTRAINT PK_BDR_Schedule PRIMARY KEY (BDR_Ticker, MonthNum);
END;
GO

WITH JPM_Params AS (
    SELECT
        CAST(312.6800 AS DECIMAL(12, 4)) AS BaseUSD,
        CAST(176.6800 AS DECIMAL(12, 4)) AS BaseBRL,
        POWER(28.25 / 23.92, 1.0 / 36.0) - 1.0 AS MonthlyFwdEPSRate
)
UPDATE s
SET
    s.USD_FwdEPSCAGR    = CAST(p.BaseUSD * POWER(1.0 + p.MonthlyFwdEPSRate, s.MonthNum) AS DECIMAL(12, 4)),
    s.BRL_FwdEPSCAGR    = CAST(p.BaseBRL * POWER(1.0 + p.MonthlyFwdEPSRate, s.MonthNum) AS DECIMAL(12, 2)),
    s.BRL_FwdEPSGainPct = CAST((POWER(1.0 + p.MonthlyFwdEPSRate, s.MonthNum) - 1.0) * 100.0 AS DECIMAL(8, 2))
FROM dbo.BDR_ProjectionSchedule s
CROSS JOIN JPM_Params p
WHERE s.BDR_Ticker = 'JPMC34';

DELETE FROM dbo.BDR_ProjectionSchedule WHERE BDR_Ticker = 'MSFT34';

WITH Base AS (
    SELECT
        'MSFT' AS UnderlyingTicker,
        'MSFT34' AS BDR_Ticker,
        CAST('2026-12-09' AS DATE) AS SnapshotDate,
        CAST(457.7641 AS DECIMAL(12, 4)) AS USD_Price,
        CAST(108.3500 AS DECIMAL(12, 4)) AS Actual_B3_BRL,
        POWER(331839.0 / 211915.0, 1.0 / 36.0) - 1.0 AS MonthlyRevRate,
        POWER(133749.0 / 72361.0,  1.0 / 36.0) - 1.0 AS MonthlyNIRate,
        POWER(34.65 / 19.91,       1.0 / 36.0) - 1.0 AS MonthlyFwdEPSRate
),
MonthsCTE AS (
    SELECT
        1 AS MonthNum,
        DATEADD(MONTH, 1, SnapshotDate) AS ProjectionDate,
        UnderlyingTicker, BDR_Ticker, USD_Price AS BaseUSD, Actual_B3_BRL AS BaseBRL,
        MonthlyRevRate, MonthlyNIRate, MonthlyFwdEPSRate
    FROM Base
    UNION ALL
    SELECT
        MonthNum + 1,
        DATEADD(MONTH, 1, ProjectionDate),
        UnderlyingTicker, BDR_Ticker, BaseUSD, BaseBRL,
        MonthlyRevRate, MonthlyNIRate, MonthlyFwdEPSRate
    FROM MonthsCTE
    WHERE MonthNum < 55
)
INSERT INTO dbo.BDR_ProjectionSchedule (
    MonthNum, ProjectionDate, UnderlyingTicker, BDR_Ticker,
    USD_RevCAGR, USD_NICAGR, BRL_RevCAGR, BRL_NICAGR, BRL_RevGainPct, BRL_NIGainPct,
    USD_FwdEPSCAGR, BRL_FwdEPSCAGR, BRL_FwdEPSGainPct
)
SELECT
    MonthNum, ProjectionDate, UnderlyingTicker, BDR_Ticker,
    CAST(BaseUSD * POWER(1.0 + MonthlyRevRate, MonthNum) AS DECIMAL(12, 4)),
    CAST(BaseUSD * POWER(1.0 + MonthlyNIRate, MonthNum) AS DECIMAL(12, 4)),
    CAST(BaseBRL * POWER(1.0 + MonthlyRevRate, MonthNum) AS DECIMAL(12, 2)),
    CAST(BaseBRL * POWER(1.0 + MonthlyNIRate, MonthNum) AS DECIMAL(12, 2)),
    CAST((POWER(1.0 + MonthlyRevRate, MonthNum) - 1.0) * 100.0 AS DECIMAL(8, 2)),
    CAST((POWER(1.0 + MonthlyNIRate, MonthNum) - 1.0) * 100.0 AS DECIMAL(8, 2)),
    CAST(BaseUSD * POWER(1.0 + MonthlyFwdEPSRate, MonthNum) AS DECIMAL(12, 4)),
    CAST(BaseBRL * POWER(1.0 + MonthlyFwdEPSRate, MonthNum) AS DECIMAL(12, 2)),
    CAST((POWER(1.0 + MonthlyFwdEPSRate, MonthNum) - 1.0) * 100.0 AS DECIMAL(8, 2))
FROM MonthsCTE;
GO

IF OBJECT_ID('dbo.ClientCohortSimulations', 'U') IS NOT NULL
    DROP TABLE dbo.ClientCohortSimulations;

CREATE TABLE dbo.ClientCohortSimulations (
    SimID INT IDENTITY(1,1) PRIMARY KEY,
    OriginatingBank VARCHAR(20) NOT NULL,
    ClientCount INT NOT NULL,
    BDR_Ticker VARCHAR(12) NOT NULL,
    TierName VARCHAR(25) NOT NULL,
    BDRsPerClient INT NOT NULL,
    TotalBDRs BIGINT NOT NULL,
    EquivUSShares DECIMAL(14, 2) NOT NULL,
    MonthNum INT NOT NULL,
    ProjectionDate DATE NOT NULL,
    InitialCapital_BRL DECIMAL(18, 2) NOT NULL,
    EndingValue_FwdEPS_BRL DECIMAL(18, 2) NOT NULL,
    GrossGain_FwdEPS_BRL DECIMAL(18, 2) NOT NULL,
    NetAfterTax15_FwdEPS_BRL DECIMAL(18, 2) NOT NULL,
    EndingValue_RevCAGR_BRL DECIMAL(18, 2) NOT NULL,
    NetAfterTax15_RevCAGR_BRL DECIMAL(18, 2) NOT NULL,
    EndingValue_NICAGR_BRL DECIMAL(18, 2) NOT NULL,
    NetAfterTax15_NICAGR_BRL DECIMAL(18, 2) NOT NULL
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_RunClientBDRSimulation
    @OriginatingBank VARCHAR(20) = 'JPM',
    @ClientCount INT = 100000,
    @BDR_Ticker VARCHAR(12) = 'MSFT34',
    @ParityRatio INT = 24,
    @EntryBDRPrice DECIMAL(12, 4) = 108.3500
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.ClientCohortSimulations
    WHERE OriginatingBank = @OriginatingBank AND BDR_Ticker = @BDR_Ticker;

    WITH Tiers AS (
        SELECT 'Tier 1 (1 BDR)' AS TierName, 1 AS BDRsPerClient
        UNION ALL SELECT 'Tier 2 (10 BDRs)', 10
        UNION ALL SELECT 'Tier 3 (1 Full Share)', 24
    )
    INSERT INTO dbo.ClientCohortSimulations (
        OriginatingBank, ClientCount, BDR_Ticker, TierName, BDRsPerClient,
        TotalBDRs, EquivUSShares, MonthNum, ProjectionDate, InitialCapital_BRL,
        EndingValue_FwdEPS_BRL, GrossGain_FwdEPS_BRL, NetAfterTax15_FwdEPS_BRL,
        EndingValue_RevCAGR_BRL, NetAfterTax15_RevCAGR_BRL,
        EndingValue_NICAGR_BRL, NetAfterTax15_NICAGR_BRL
    )
    SELECT
        @OriginatingBank,
        @ClientCount,
        s.BDR_Ticker,
        t.TierName,
        t.BDRsPerClient,
        CAST(@ClientCount AS BIGINT) * t.BDRsPerClient,
        CAST((CAST(@ClientCount AS DECIMAL(18,2)) * t.BDRsPerClient) / @ParityRatio AS DECIMAL(14,2)),
        s.MonthNum,
        s.ProjectionDate,
        CAST(CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * @EntryBDRPrice AS DECIMAL(18,2)),
        CAST(CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * s.BRL_FwdEPSCAGR AS DECIMAL(18,2)),
        CAST((CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * s.BRL_FwdEPSCAGR) - (CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * @EntryBDRPrice) AS DECIMAL(18,2)),
        CAST(((CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * s.BRL_FwdEPSCAGR) - (CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * @EntryBDRPrice)) * 0.85 AS DECIMAL(18,2)),
        CAST(CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * s.BRL_RevCAGR AS DECIMAL(18,2)),
        CAST(((CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * s.BRL_RevCAGR) - (CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * @EntryBDRPrice)) * 0.85 AS DECIMAL(18,2)),
        CAST(CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * s.BRL_NICAGR AS DECIMAL(18,2)),
        CAST(((CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * s.BRL_NICAGR) - (CAST(@ClientCount AS BIGINT) * t.BDRsPerClient * @EntryBDRPrice)) * 0.85 AS DECIMAL(18,2))
    FROM dbo.BDR_ProjectionSchedule s
    CROSS JOIN Tiers t
    WHERE s.BDR_Ticker = @BDR_Ticker;
END;
GO

EXEC dbo.usp_RunClientBDRSimulation @OriginatingBank='JPM', @ClientCount=100000, @BDR_Ticker='MSFT34', @ParityRatio=24, @EntryBDRPrice=108.3500;
EXEC dbo.usp_RunClientBDRSimulation @OriginatingBank='JPM', @ClientCount=100000, @BDR_Ticker='JPMC34', @ParityRatio=10, @EntryBDRPrice=176.6800;
GO

SELECT
    BDR_Ticker,
    TierName,
    TotalBDRs,
    EquivUSShares,
    InitialCapital_BRL,
    EndingValue_FwdEPS_BRL,
    NetAfterTax15_FwdEPS_BRL,
    NetAfterTax15_RevCAGR_BRL,
    NetAfterTax15_NICAGR_BRL
FROM dbo.ClientCohortSimulations
WHERE MonthNum = 55
ORDER BY BDR_Ticker, BDRsPerClient;

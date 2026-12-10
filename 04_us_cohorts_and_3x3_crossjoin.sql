IF OBJECT_ID('dbo.US_ClientCohortSimulations', 'U') IS NOT NULL
    DROP TABLE dbo.US_ClientCohortSimulations;

CREATE TABLE dbo.US_ClientCohortSimulations (
    SimID INT IDENTITY(1,1) PRIMARY KEY,
    OriginatingBank VARCHAR(20) NOT NULL,
    ClientCount INT NOT NULL,
    Ticker VARCHAR(10) NOT NULL,
    TierName VARCHAR(25) NOT NULL,
    SharesPerClient INT NOT NULL,
    TotalShares BIGINT NOT NULL,
    MonthNum INT NOT NULL,
    ProjectionDate DATE NOT NULL,
    InitialCapital_USD DECIMAL(18, 2) NOT NULL,
    EndingValue_FwdEPS_USD DECIMAL(18, 2) NOT NULL,
    GrossGain_FwdEPS_USD DECIMAL(18, 2) NOT NULL,
    NetAfterTax15_FwdEPS_USD DECIMAL(18, 2) NOT NULL,
    EndingValue_RevCAGR_USD DECIMAL(18, 2) NOT NULL,
    NetAfterTax15_RevCAGR_USD DECIMAL(18, 2) NOT NULL,
    EndingValue_NICAGR_USD DECIMAL(18, 2) NOT NULL,
    NetAfterTax15_NICAGR_USD DECIMAL(18, 2) NOT NULL
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_RunUSClientSimulation
    @OriginatingBank VARCHAR(20) = 'JPM',
    @ClientCount INT = 100000,
    @Ticker VARCHAR(10) = 'MSFT',
    @EntryUSDPrice DECIMAL(12, 4) = 457.7641
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.US_ClientCohortSimulations
    WHERE OriginatingBank = @OriginatingBank AND Ticker = @Ticker;

    WITH Tiers AS (
        SELECT 'Tier 1 (1 Share)' AS TierName, 1 AS SharesPerClient
        UNION ALL SELECT 'Tier 2 (5 Shares)', 5
        UNION ALL SELECT 'Tier 3 (10 Shares)', 10
    )
    INSERT INTO dbo.US_ClientCohortSimulations (
        OriginatingBank, ClientCount, Ticker, TierName, SharesPerClient,
        TotalShares, MonthNum, ProjectionDate, InitialCapital_USD,
        EndingValue_FwdEPS_USD, GrossGain_FwdEPS_USD, NetAfterTax15_FwdEPS_USD,
        EndingValue_RevCAGR_USD, NetAfterTax15_RevCAGR_USD,
        EndingValue_NICAGR_USD, NetAfterTax15_NICAGR_USD
    )
    SELECT
        @OriginatingBank,
        @ClientCount,
        s.UnderlyingTicker,
        t.TierName,
        t.SharesPerClient,
        CAST(@ClientCount AS BIGINT) * t.SharesPerClient,
        s.MonthNum,
        s.ProjectionDate,
        CAST(CAST(@ClientCount AS BIGINT) * t.SharesPerClient * @EntryUSDPrice AS DECIMAL(18,2)),
        CAST(CAST(@ClientCount AS BIGINT) * t.SharesPerClient * s.USD_FwdEPSCAGR AS DECIMAL(18,2)),
        CAST((CAST(@ClientCount AS BIGINT) * t.SharesPerClient * s.USD_FwdEPSCAGR) - (CAST(@ClientCount AS BIGINT) * t.SharesPerClient * @EntryUSDPrice) AS DECIMAL(18,2)),
        CAST(((CAST(@ClientCount AS BIGINT) * t.SharesPerClient * s.USD_FwdEPSCAGR) - (CAST(@ClientCount AS BIGINT) * t.SharesPerClient * @EntryUSDPrice)) * 0.85 AS DECIMAL(18,2)),
        CAST(CAST(@ClientCount AS BIGINT) * t.SharesPerClient * s.USD_RevCAGR AS DECIMAL(18,2)),
        CAST(((CAST(@ClientCount AS BIGINT) * t.SharesPerClient * s.USD_RevCAGR) - (CAST(@ClientCount AS BIGINT) * t.SharesPerClient * @EntryUSDPrice)) * 0.85 AS DECIMAL(18,2)),
        CAST(CAST(@ClientCount AS BIGINT) * t.SharesPerClient * s.USD_NICAGR AS DECIMAL(18,2)),
        CAST(((CAST(@ClientCount AS BIGINT) * t.SharesPerClient * s.USD_NICAGR) - (CAST(@ClientCount AS BIGINT) * t.SharesPerClient * @EntryUSDPrice)) * 0.85 AS DECIMAL(18,2))
    FROM dbo.BDR_ProjectionSchedule s
    CROSS JOIN Tiers t
    WHERE s.UnderlyingTicker = @Ticker;
END;
GO

EXEC dbo.usp_RunUSClientSimulation @OriginatingBank='JPM', @ClientCount=100000, @Ticker='MSFT', @EntryUSDPrice=457.7641;
GO

CREATE OR ALTER VIEW dbo.vw_Full_3x3_CrossJoin_US_MSFT_B3_JPM AS
SELECT
    u.TierName AS US_MSFT_Tier,
    b.TierName AS B3_JPMC34_Tier,
    u.MonthNum,
    u.ProjectionDate,
    u.TotalShares AS US_MSFT_Shares,
    u.InitialCapital_USD AS US_Init_USD,
    u.EndingValue_FwdEPS_USD AS US_End_FwdEPS_USD,
    u.NetAfterTax15_FwdEPS_USD AS US_Net15_FwdEPS_USD,
    b.TotalBDRs AS B3_JPMC34_BDRs,
    b.InitialCapital_BRL AS B3_Init_BRL,
    b.EndingValue_FwdEPS_BRL AS B3_End_FwdEPS_BRL,
    b.NetAfterTax15_FwdEPS_BRL AS B3_Net15_FwdEPS_BRL,
    CAST(u.InitialCapital_USD + (b.InitialCapital_BRL / 5.680655) AS DECIMAL(18, 2)) AS Total_Init_USD_Eq,
    CAST(u.EndingValue_FwdEPS_USD + (b.EndingValue_FwdEPS_BRL / 5.680655) AS DECIMAL(18, 2)) AS Total_End_FwdEPS_USD_Eq,
    CAST(u.NetAfterTax15_FwdEPS_USD + (b.NetAfterTax15_FwdEPS_BRL / 5.680655) AS DECIMAL(18, 2)) AS Total_Net15_FwdEPS_USD_Eq,
    CAST((u.NetAfterTax15_FwdEPS_USD * 5.680655) + b.NetAfterTax15_FwdEPS_BRL AS DECIMAL(18, 2)) AS Total_Net15_FwdEPS_BRL_Eq,
    CAST(u.NetAfterTax15_RevCAGR_USD + (b.NetAfterTax15_RevCAGR_BRL / 5.680655) AS DECIMAL(18, 2)) AS Total_Net15_RevCAGR_USD_Eq,
    CAST(u.NetAfterTax15_NICAGR_USD + (b.NetAfterTax15_NICAGR_BRL / 5.680655) AS DECIMAL(18, 2)) AS Total_Net15_NICAGR_USD_Eq
FROM dbo.US_ClientCohortSimulations u
CROSS JOIN dbo.ClientCohortSimulations b
WHERE u.Ticker = 'MSFT'
  AND b.BDR_Ticker = 'JPMC34'
  AND u.MonthNum = b.MonthNum
  AND u.OriginatingBank = b.OriginatingBank
  AND u.ClientCount = b.ClientCount;
GO

SELECT
    US_MSFT_Tier,
    B3_JPMC34_Tier,
    Total_Init_USD_Eq,
    Total_End_FwdEPS_USD_Eq,
    Total_Net15_FwdEPS_USD_Eq,
    Total_Net15_FwdEPS_BRL_Eq,
    Total_Net15_RevCAGR_USD_Eq,
    Total_Net15_NICAGR_USD_Eq
FROM dbo.vw_Full_3x3_CrossJoin_US_MSFT_B3_JPM
WHERE MonthNum = 55
ORDER BY US_MSFT_Shares, B3_JPMC34_BDRs;

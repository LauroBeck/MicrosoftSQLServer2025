IF OBJECT_ID('dbo.StockQuotes', 'U') IS NULL
CREATE TABLE dbo.StockQuotes (
    QuoteID INT IDENTITY(1,1) PRIMARY KEY,
    Ticker VARCHAR(10) NOT NULL,
    CompanyName NVARCHAR(100) NOT NULL,
    ExtendedPrice DECIMAL(12, 4),
    ExtendedChange DECIMAL(10, 4),
    ExtendedChangePct DECIMAL(6, 2),
    ExtendedTimestamp DATETIME2,
    ClosePrice DECIMAL(12, 4),
    CloseChange DECIMAL(10, 4),
    CloseChangePct DECIMAL(6, 2),
    CloseDate DATE,
    BidPrice DECIMAL(12, 4),
    BidSize INT,
    AskPrice DECIMAL(12, 4),
    AskSize INT,
    Volume DECIMAL(18, 6),
    DayLow DECIMAL(12, 4),
    DayHigh DECIMAL(12, 4),
    Week52Low DECIMAL(12, 4),
    Week52High DECIMAL(12, 4)
);

INSERT INTO dbo.StockQuotes (
    Ticker, CompanyName, ExtendedPrice, ExtendedChange, ExtendedChangePct, ExtendedTimestamp,
    ClosePrice, CloseChange, CloseChangePct, CloseDate, BidPrice, BidSize, AskPrice, AskSize,
    Volume, DayLow, DayHigh, Week52Low, Week52High
)
VALUES (
    'JPM', N'JP Morgan Chase & Co. Common Stock', 313.4797, 0.7997, 0.26, '2026-12-09 19:07:00',
    312.6800, 1.1500, 0.37, '2026-12-09', 312.7500, 1, 313.9600, 20,
    8096038.806739, 302.9900, 314.7400, 276.1000, 366.3000
);

SELECT * FROM dbo.StockQuotes;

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

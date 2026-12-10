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

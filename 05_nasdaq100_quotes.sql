IF OBJECT_ID('dbo.Nasdaq100_Quotes', 'U') IS NOT NULL
    DROP TABLE dbo.Nasdaq100_Quotes;

CREATE TABLE dbo.Nasdaq100_Quotes (
    Ticker VARCHAR(10) PRIMARY KEY,
    CompanyName NVARCHAR(100) NOT NULL,
    MarketCap_USD BIGINT NOT NULL,
    LastSale_USD DECIMAL(12, 4) NOT NULL,
    NetChange_USD DECIMAL(10, 4) NOT NULL,
    PctChange DECIMAL(6, 2) NOT NULL,
    SnapshotDate DATE DEFAULT '2026-12-09'
);

INSERT INTO dbo.Nasdaq100_Quotes (Ticker, CompanyName, MarketCap_USD, LastSale_USD, NetChange_USD, PctChange) VALUES
('AAPL',  N'Apple Inc. Common Stock', 5122594155000, 349.7680, -2.7320, -0.78),
('ABNB',  N'Airbnb, Inc. Class A Common Stock', 111392125129, 189.2500, -0.3400, -0.18),
('ADBE',  N'Adobe Inc. Common Stock', 81038224000, 196.8249, -11.3851, -5.47),
('ADI',   N'Analog Devices, Inc. Common Stock', 166817795097, 346.4200, 0.8100, 0.23),
('ADP',   N'Automatic Data Processing, Inc.', 127061218378, 321.0500, -0.8200, -0.25),
('ADSK',  N'Autodesk, Inc. Common Stock', 49410400000, 237.5000, -0.0500, -0.02),
('AEP',   N'American Electric Power Co.', 68525121614, 127.2700, -0.4100, -0.32),
('ALAB',  N'Astera Labs, Inc. Common Stock', 33626323409, 195.5500, 3.1600, 1.64),
('ALNY',  N'Alnylam Pharmaceuticals, Inc.', 24057867401, 179.5500, -0.0700, -0.04),
('AMAT',  N'Applied Materials, Inc.', 259581982904, 328.0000, 0.1900, 0.06),
('AMD',   N'Advanced Micro Devices, Inc.', 725417379417, 442.2000, 4.2300, 0.97),
('AMGN',  N'Amgen Inc. Common Stock', 260676065261, 480.3800, -1.5400, -0.32),
('AMZN',  N'Amazon.com, Inc. Common Stock', 2786221347307, 257.9200, 0.2500, 0.10),
('APP',   N'AppLovin Corporation Class A', 144870574233, 433.0000, -4.2500, -0.97),
('ARM',   N'Arm Holdings plc ADR', 171493784965, 163.0000, 1.8300, 1.14),
('ASML',  N'ASML Holding N.V. NY Registry', 504985787213, 1314.0000, 3.7700, 0.29),
('AVGO',  N'Broadcom Inc. Common Stock', 1510424225685, 325.6889, 10.2789, 3.25),
('AXON',  N'Axon Enterprise, Inc.', 33381711630, 408.3000, -1.6300, -0.40),
('BKNG',  N'Booking Holdings Inc.', 115808360401, 155.8900, 0.4400, 0.28),
('BKR',   N'Baker Hughes Company Class A', 48362921635, 48.4500, -0.2500, -0.51),
('CCEP',  N'Coca-Cola Europacific Partners', 53411328855, 121.7700, -0.0490, -0.04),
('CDNS',  N'Cadence Design Systems, Inc.', 85808991790, 311.9700, -0.0400, -0.01),
('CEG',   N'Constellation Energy Corp.', 85173995617, 242.5700, 0.3290, 0.14),
('CMCSA', N'Comcast Corporation Class A', 96445332059, 27.1500, -0.0100, -0.04),
('COST',  N'Costco Wholesale Corporation', 479133608606, 1079.8986, -1.3514, -0.12),
('CPRT',  N'Copart, Inc. (DE) Common Stock', 28337903509, 30.5100, -0.0800, -0.26),
('CRWD',  N'CrowdStrike Holdings, Inc. Class A', 254042042427, 247.8000, 1.3000, 0.53),
('CRWV',  N'CoreWeave, Inc. Class A', 26115663999, 47.9017, 0.9417, 2.01),
('CSCO',  N'Cisco Systems, Inc. (DE)', 475814071327, 120.6500, -0.1400, -0.12),
('CSX',   N'CSX Corporation Common Stock', 91598457055, 49.7700, 0.0800, 0.16),
('CTAS',  N'Cintas Corporation Common Stock', 89836879330, 224.0200, 0.0400, 0.02),
('DASH',  N'DoorDash, Inc. Class A', 75232075677, 173.0000, 0.4400, 0.25),
('DDOG',  N'Datadog, Inc. Class A', 66724272741, 185.6800, 0.8700, 0.47);
-- Append remaining Nasdaq-100 rows starting with DXCM and close statement with semicolon.

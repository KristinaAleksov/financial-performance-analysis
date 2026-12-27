/* Total Sales */

SELECT
    SUM(Sales) AS TotalSales
FROM dbo.FinancialData;

/* Total Profit */
SELECT
    SUM(Profit) AS TotalProfit
FROM dbo.FinancialData;

/* Total cost of goods sold */
SELECT
    SUM(COGS) AS TotalCOGS
FROM dbo.FinancialData;

/* Profit margin */

SELECT
    SUM(Profit) AS TotalProfit,
    SUM(Sales) AS TotalSales,
    ROUND(
        SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0),
        2
    ) AS ProfitMarginPercentage
FROM dbo.FinancialData;

/* Sales by country */

SELECT
    Country,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit
FROM dbo.FinancialData
GROUP BY Country
ORDER BY TotalSales DESC;


SELECT
    Country,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    ROUND(
        SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0),
        2
    ) AS ProfitMargin
FROM dbo.FinancialData
GROUP BY Country
ORDER BY TotalSales DESC;


/* Analyze profitability by product */

SELECT
    Product,
    SUM(Sales) AS TotalSales,
    SUM(COGS) AS TotalCOGS,
    SUM(Profit) AS TotalProfit,
    ROUND(
        SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0),
        2
    ) AS ProfitMargin
FROM dbo.FinancialData
GROUP BY Product
ORDER BY TotalProfit DESC;
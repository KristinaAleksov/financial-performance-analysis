/* Monthly performance */

SELECT
    YEAR([Date])  AS SalesYear,
    MONTH([Date]) AS SalesMonth,
    SUM(Sales)    AS TotalSales,
    SUM(Profit)   AS TotalProfit,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS ProfitMargin
FROM dbo.FinancialData
GROUP BY YEAR([Date]), MONTH([Date])
ORDER BY SalesYear, SalesMonth;


/* Month-over-month growth (CTE + window function) */

WITH MonthlySales AS (
    SELECT
        DATEFROMPARTS(YEAR([Date]), MONTH([Date]), 1) AS MonthStart,
        SUM(Sales) AS TotalSales
    FROM dbo.FinancialData
    GROUP BY DATEFROMPARTS(YEAR([Date]), MONTH([Date]), 1)
)
SELECT
    MonthStart,
    TotalSales,
    LAG(TotalSales) OVER (ORDER BY MonthStart) AS PreviousMonthSales,
    ROUND(
        (TotalSales - LAG(TotalSales) OVER (ORDER BY MonthStart)) * 100.0
        / NULLIF(LAG(TotalSales) OVER (ORDER BY MonthStart), 0),
        2
    ) AS MoMGrowthPct
FROM MonthlySales
ORDER BY MonthStart;



/* Rank products by profit within each segment */

SELECT
    Segment,
    Product,
    SUM(Profit) AS TotalProfit,
    RANK() OVER (PARTITION BY Segment ORDER BY SUM(Profit) DESC) AS ProfitRank
FROM dbo.FinancialData
GROUP BY Segment, Product
ORDER BY Segment, ProfitRank;


/* Do discounts hurt profitability? */


SELECT
    [Discount_Band] AS DiscountBand,
    SUM(Sales)      AS TotalSales,
    SUM(Profit)     AS TotalProfit,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS ProfitMargin
FROM dbo.FinancialData
GROUP BY [Discount_Band]
ORDER BY ProfitMargin DESC;


SELECT
    Product,
    Discount_Band,
    SUM(Sales)  AS TotalSales,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS ProfitMargin
FROM dbo.FinancialData
GROUP BY Product, Discount_Band
ORDER BY Product, Discount_Band;


SELECT
    Product,
    ROUND(SUM(CASE WHEN Discount_Band = 'High' THEN Sales ELSE 0 END)
          * 100.0 / SUM(Sales), 2) AS HighDiscountSharePct,
    ROUND(SUM(CASE WHEN Discount_Band = 'High' THEN Profit ELSE 0 END)
          * 100.0 / NULLIF(SUM(CASE WHEN Discount_Band = 'High' THEN Sales ELSE 0 END), 0), 2) AS HighDiscountMargin,
    ROUND(SUM(Profit) * 100.0 / SUM(Sales), 2) AS OverallMargin
FROM dbo.FinancialData
GROUP BY Product
ORDER BY HighDiscountSharePct DESC;

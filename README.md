# Financial Performance Analysis: SQL Server, Python and Power BI

An end-to-end analysis of a fictional company's revenue, gross profit and margins, built in three tools. SQL Server, Python and Power BI all produce the same results, and the analysis shows how discounting affects profitability.

<p align="center"><img src="05_PowerBI/dashboard.png" alt="Power BI dashboard" width="800"></p>

## Business question

How is the company performing financially, which products drive revenue and profit, and what is putting pressure on margins?

## Data

- **Source:** Microsoft's public *Financial Sample* workbook (fictional data, safe to publish).
- **Size and coverage:** 700 rows, monthly data from September 2013 to December 2014. 2013 is a partial year, so yearly totals should not be compared directly.
- **Main fields:** Segment, Country, Product, Discount Band, Units Sold, Sales, COGS, Profit, Date.
- **Limitations:** the data has no budget or operating expenses, so the analysis covers gross profit only, not net profit or budget vs. actual.
- Each product and segment combination contains only a few dozen rows, so small differences between products within a segment should not be over-read.

## Tools

| Tool | Used for |
|---|---|
| SQL Server (SSMS) | Data import, KPI queries, window functions, discount analysis |
| Python (pandas, matplotlib) | Data cleaning, verification of totals, charts |
| Power BI | Interactive dashboard with KPI cards, slicers and DAX measures |

## Headline results

| Metric | Value |
|---|---|
| Total revenue | $118.73M |
| Gross profit | $16.89M |
| Gross margin | 14.23% |
| Units sold | 1.13M |

These totals are identical in SQL Server, Python and Power BI.

## Key findings

**1. Paseo is the largest product.** It leads in both sales ($33.01M) and profit ($4.80M), about 28% of total revenue.

**2. Margins differ by product.** Amarilla has the best margin (15.86%) but ranks only fourth in sales. Velo has the weakest (12.64%).

| Product | Sales | Profit | Margin |
|---|---|---|---|
| Paseo | $33.01M | $4.80M | 14.53% |
| VTT | $20.51M | $3.03M | 14.79% |
| Velo | $18.25M | $2.31M | 12.64% |
| Amarilla | $17.75M | $2.81M | 15.86% |
| Montana | $15.39M | $2.11M | 13.74% |
| Carretera | $13.82M | $1.83M | 13.22% |

**3. Margin falls at every step of the discount scale.**

| Discount band | Sales | Margin |
|---|---|---|
| None | $7.94M | 21.86% |
| Low | $34.63M | 17.87% |
| Medium | $38.78M | 14.39% |
| High | $37.37M | 9.07% |

High-discount sales make up about 31% of revenue and earn less than half the margin of undiscounted sales. This is an association. The data cannot prove that discounts cause the drop.

<p align="center"><img src="04_Python/margin_by_discount.png" alt="Margin by discount band" width="800"></p>

**4. Carretera and Velo are the most exposed to heavy discounting.**

| Product | Share of sales at high discount | Margin on high-discount sales | Overall margin |
|---|---|---|---|
| Carretera | 40.28% | 3.18% | 13.22% |
| Velo | 36.03% | 6.78% | 12.64% |
| Paseo | 31.69% | 12.43% | 14.53% |
| VTT | 29.50% | 8.56% | 14.79% |
| Amarilla | 27.43% | 8.84% | 15.86% |
| Montana | 25.02% | 13.43% | 13.74% |

Paseo and Montana keep a margin of about 12 to 13% even at high discounts. Velo's margin is also the lowest among its undiscounted sales, so pricing or cost structure may play a role beyond discounting.

**5. Customer segment matters more than product.** Margins differ far more between segments than between products, and Enterprise sells at a loss.

| Segment | Sales | Share of sales | Gross profit | Margin |
|---|---|---|---|---|
| Government | $52.50M | 44.22% | $11.39M | 21.69% |
| Small Business | $42.43M | 35.74% | $4.14M | 9.77% |
| Enterprise | $19.61M | 16.52% | -$0.61M | -3.13% |
| Midmarket | $2.38M | 2.01% | $0.66M | 27.71% |
| Channel Partners | $1.80M | 1.52% | $1.32M | 73.13% |

Government alone generates about two thirds of total gross profit. Enterprise has a negative margin on all six products (between -1.19% and -6.95%), so its costs exceed its net sales. Channel Partners has a very high margin, but on only 1.5% of sales.

**6. Velo's weak margin is concentrated in Small Business, and has two small causes overall.** It gives the largest average discount (7.95% of list price, against 6.63 to 7.51% for the other products) and has the highest unit cost relative to list price (80.41%, against 78.44 to 80.26%). Each gap is small, and Carretera is close behind Velo on both measures. By segment, Velo's problem is clearest in Small Business, where it has the highest discount rate (10.66%, against 8.53 to 8.56% for Amarilla and Carretera) and the lowest margin (6.73%). In Government, Enterprise and Channel Partners it sits in the middle of the pack.

| Product | Discount rate | Unit cost as % of list price |
|---|---|---|
| Velo | 7.95% | 80.41% |
| Carretera | 7.51% | 80.26% |
| Montana | 7.00% | 80.22% |
| VTT | 6.63% | 79.56% |
| Paseo | 7.30% | 79.22% |
| Amarilla | 6.78% | 78.44% |

**7. Monthly revenue is volatile.** Monthly sales range from about $4.5M to about $12.4M, with no steady month-to-month trend. Gross profit stays in a narrow band of roughly $0.6M to $2.0M a month.

<p align="center"><img src="04_Python/monthly_trend.png" alt="Monthly revenue and gross profit" width="800"></p>

## Data quality notes

- Text columns contained extra spaces before and after values (for example `" Low "`), which broke grouping by discount band. I trimmed them in Python.
- The category `None` in the discount band is a real value, not a missing one. Pandas reads it as missing by default, so I loaded the file with `keep_default_na=False`.
- Column names with spaces were renamed to use underscores, so they match the SQL table.

## Recommendations

- Review the discount policy for Carretera and Velo, where high-discount sales earn very low margins.
- Investigate why Enterprise sells at a loss on every product. It accounts for 16.5% of sales, so this is the largest issue found.
- Review discounting for Velo in the Small Business segment, where its discount rate is highest and its margin lowest.
- Test whether Amarilla's strong margin holds as its volume grows.
- Repeat the analysis on full-year data before drawing conclusions about seasonality.

## SQL highlights

- Totals, margin, and profitability by product and country
- Monthly performance and month-over-month growth (CTE with `LAG`)
- Product ranking within each segment (`RANK() OVER (PARTITION BY ...)`)
- Margin by discount band, and by product and discount band

## Repository structure

```
Financial_Performance_Dashboard
├── 01_Raw_Data
├── 02_Clean_Data
├── 03_SQL
│   ├── 00_Verifying_SQL_table.sql
│   ├── 01_Data_Exploration.sql
│   └── 02_advanced_analysis.sql
├── 04_Python
│   ├── 01_financial_analysis.ipynb
│   ├── margin_by_discount.png
│   └── monthly_trend.png
└── 05_PowerBI
    ├── Financial_Performance_Dashboard.pbix
    ├── dashboard.png
    └── dashboard.pdf
```

## How to reproduce

1. Load `02_Clean_Data/Financial Sample Clean.csv` into SQL Server and run the queries in `03_SQL`.
2. Open `04_Python/01_financial_analysis.ipynb` and run all cells.
3. Open the `.pbix` file in `05_PowerBI` with Power BI Desktop.

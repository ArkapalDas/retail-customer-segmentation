CREATE DATABASE RetailAnalytics;

USE RetailAnalytics;

--Verifying the load
SELECT COUNT(*) AS total_rows From raw_retail;

--Profiling the raw data
SELECT COUNT(*) total_rows,
SUM(CASE WHEN[Customer_ID] IS NULL THEN 1 ELSE 0 END) missing_cust,
SUM(CASE WHEN Quantity <= 0 THEN 1 ELSE 0 END) neg_qty,
SUM(CASE WHEN Price <= 0 THEN 1 ELSE 0 END) bad_price,
SUM(CASE WHEN Invoice LIKE 'C%' THEN 1 ELSE 0 END) cancelled
FROM raw_retail;

--Creating Clean Table
SELECT Invoice, StockCode, LTRIM(RTRIM(Description)) AS Description,
Quantity, InvoiceDate, Price, Country,
CAST(CAST([Customer_ID] AS FLOAT) AS INT) AS Customer_ID,
Quantity * Price AS Revenue
INTO clean_retail
FROM raw_retail
WHERE [Customer_ID] IS NOT NULL AND Quantity > 0 AND Price > 0 AND Invoice NOT LIKE 'C%';

--Removing Non Product Codes
DELETE FROM clean_retail
WHERE StockCode IN ('POST', 'D', 'M', 'BANK CHARGES', 'DOT', 'CRUK', 'ADJUST', 'TEST001', 'TEST002');

--Checking the Cleaned Data
SELECT COUNT(*) rows_left, COUNT(DISTINCT Customer_ID) customers,
COUNT(DISTINCT Invoice) orders, SUM(Revenue) total_revenue,
MIN(InvoiceDate) first_date, MAX(InvoiceDate) last_date
FROM clean_retail;

--Building monthly sales and top products tables
SELECT FORMAT(InvoiceDate, 'yyyy-MM') AS ym, SUM(Revenue) revenue,
COUNT(DISTINCT Invoice) orders, COUNT(DISTINCT Customer_ID) customers
INTO monthly_sales FROM clean_retail GROUP BY FORMAT(InvoiceDate, 'yyyy-MM');

SELECT TOP 20 Description, SUM(Quantity) units, SUM(Revenue) revenue
INTO top_products FROM clean_retail GROUP BY Description ORDER BY revenue DESC;

--Computing RFM values
DECLARE @ref DATE = DATEADD(DAY, 1,(SELECT MAX(InvoiceDate) FROM clean_retail));
SELECT Customer_ID,
DATEDIFF(DAY, MAX(InvoiceDate), @ref) AS Recency,
COUNT(DISTINCT Invoice) AS Frequency,
SUM(Revenue) AS Monetary
INTO rfm_base FROM clean_retail GROUP BY Customer_ID;

--Scoring each customer 1 to 5
SELECT *,
NTILE(5) OVER (ORDER BY Recency DESC) AS R,
NTILE(5) OVER (ORDER BY Frequency) AS F,
NTILE(5) OVER (ORDER BY Monetary) AS M
INTO rfm_scores FROM rfm_base;

--Assigning Segments
SELECT *, CASE
WHEN R >= 4 AND F >= 3 AND M >= 4 THEN 'Champions'
WHEN R >= 3 AND F >= 3 THEN 'Loyal Customers'
WHEN R >= 4 AND F <= 2 THEN 'New / Promising'
WHEN R <= 2 AND F >= 3 THEN 'At Risk'
WHEN R <= 2 AND F <= 2 AND M <= 2 THEN 'Lost'
ELSE 'Needs Attention' END AS Segment
INTO rfm_segments FROM rfm_scores;



--Segment Sumamary
SELECT Segment, COUNT(*) customers,
CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER() AS DECIMAL(5,1)) pct_customers,
SUM(Monetary) revenue,
CAST(100.0 * SUM(Monetary) / SUM(SUM(Monetary)) OVER() AS DECIMAL(5,1)) pct_revenue
FROM rfm_segments GROUP BY Segment ORDER BY revenue DESC;

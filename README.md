# Retail Customer Segmentation (RFM Analysis)

Customer segmentation of 1M+ retail transactions using RFM analysis in SQL Server and Power BI, with revenue insights and targeted retention recommendations.

## Business Problem
A UK online retailer needs to know which customers generate the most revenue, which are at risk of leaving, and where to focus marketing spend.

## Dataset
[Online Retail II (UCI / Kaggle)](https://www.kaggle.com/datasets/mashlyn/online-retail-ii-uci): 1,067,371 transactions, Dec 2009 – Dec 2011, 8 columns.

## Approach
1. **Data cleaning (SQL Server):** removed rows with missing Customer ID (~23%), returns, cancelled invoices, zero/negative prices and non-product codes (postage, bank charges, etc.)
2. **RFM metrics:** calculated Recency, Frequency and Monetary value per customer
3. **Scoring:** scored each metric 1–5 using `NTILE`
4. **Segmentation:** assigned 6 segments (Champions, Loyal Customers, At Risk, Needs Attention, New/Promising, Lost)
5. **Dashboard (Power BI):** 2-page interactive report with KPIs, trends and segment analysis

## Key Findings
- **5,853 customers** generated **£17.45M** in revenue across 37K orders
- **Champions:** 23.7% of customers drive **69.5%** of revenue
- **At Risk:** 932 customers (15.9%) contribute 9.9% of revenue, the best win-back target
- **Lost:** 20.7% of customers but only 1.8% of revenue
- Revenue peaks every **November** (holiday season); Dec 2011 is a partial month

## Recommendations
- **Champions:** loyalty rewards and early access to new products
- **At Risk:** personalized win-back offers
- **Lost:** low-cost email only, with minimal spend
- **Seasonality:** start holiday campaigns in September/October

## Dashboard Preview
![Sales Overview](Images/page1_overview.png.png)
![Customer Segmentation](Images/page2_segments.png.png)

## Repository Structure
- `SQL/`: cleaning and RFM queries
- `Dashboard/`: Power BI file (.pbix)
- `Images/`: dashboard screenshots

## Tools
SQL Server (SSMS), Power BI, Excel

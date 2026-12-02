# Chinook SQL Analytics Project

![Chinook database schema](assets/database_schema.jpeg)

## Overview

This project presents an end-to-end SQL analysis of the **Chinook digital music store**. It explores the store’s catalog, customers, invoices, regional revenue, genre performance, purchasing behavior, customer churn, product affinity, and customer lifetime value.

The analysis was completed using **MySQL 8.0 / MySQL Workbench** and is designed as a portfolio-ready demonstration of practical relational analytics, business questioning, and decision-oriented SQL.

## Business Problem

Working as a data analyst for Chinook, the objective is to translate transactional music-sales data into clear commercial decisions:

- Which genres, artists, and albums should receive advertising priority?
- Which regions and customer segments generate the most value?
- How can Chinook increase basket size through recommendations and bundles?
- Which customers are cooling or at risk of churn?
- How can purchase history support retention and lifetime-value strategies?

## Key Findings

- The dataset contains **59 customers across 24 countries**, with **614 invoices** spanning January 2017 through December 2020.
- The catalog contains approximately **3,503 tracks across 347 albums and 25 genres**.
- The USA is the largest customer and revenue market, with **13 customers** and approximately **USD 523.06** in revenue in the supplied analysis.
- **Rock** is the leading USA genre, representing approximately **53.4% of USA sales** in the project analysis.
- International demand supports localized merchandising: **Rock** leads broad non-USA revenue, while **Latin**, **Metal**, and **Alternative** provide regional and cross-selling opportunities.
- The analysis identifies **37.3% churn** using a 180-day inactivity threshold and recommends win-back campaigns before customers cross that boundary.
- Basket and affinity analysis supports cross-genre merchandising, especially combinations such as **Rock + Metal** and **Rock + Alternative**.

## Strategic Recommendations

1. **Prioritize high-converting USA genres** by focusing advertising on Rock and Alternative catalogues and promoting their strongest albums.
2. **Deploy automated win-back campaigns** around day 90 so that cooling customers can be re-engaged before reaching the 180-day churn threshold.
3. **Launch cross-genre bundles and checkout recommendations** to increase the average number of tracks per order beyond the observed basket-size benchmark.
4. **Localize international merchandising** around country-level genre preferences, including Latin-focused campaigns in Brazil and Portugal and Jazz opportunities in Austria.
5. **Use customer lifetime-value and risk profiles** to distinguish high-value loyal customers from customers with declining recency, frequency, or monetary contribution.

## Analytical Coverage

The SQL work answers objective and subjective business questions across the following areas:

- Data-quality checks for duplicate keys and NULL values
- Top-selling tracks, artists, albums, and genres in the USA
- Customer demographics and geographic distribution
- Revenue and invoice counts by country, state, and city
- Top five customers by revenue within each country
- Favorite track identification for each customer
- Purchase frequency, basket size, average order value, and tenure
- Churn measurement using relative purchase-date thresholds
- Genre share and genre ranking in the USA
- Customers purchasing from multiple genres
- Customers inactive during the last three months
- International genre comparisons
- Album promotion recommendations
- Product-affinity and market-basket analysis
- Regional sales and churn comparison
- Customer risk profiling and projected one-year CLV
- Promotional measurement, experimentation, and retention strategy
- Schema extension using `ALTER TABLE`

## SQL Techniques Demonstrated

- Common Table Expressions (`WITH` clauses)
- Window functions including `DENSE_RANK()` and `ROW_NUMBER()`
- Multi-table joins and invoice-line analysis
- Self-joins for product-affinity analysis
- Aggregations using `SUM()`, `COUNT()`, and `COUNT(DISTINCT)`
- NULL handling with `COALESCE()` and `CASE WHEN`
- Date logic using `DATEDIFF()`, `DATE_SUB()`, and dynamic date anchors
- RFM-style customer segmentation
- Revenue share and country-level benchmarking
- Validation of primary keys, missing values, and business-level duplicates

## Repository Structure

```text
├── assets/
│   └── database_schema.jpeg       # Chinook relational database schema
├── docs/
│   ├── Rayan_Chinook_Presentation.pptx
│   └── Tasks-Chinook.docx         # Full task sheet and SQL answers
├── sql/
│   └── chinook_template.sql       # Completed SQL analysis template
└── README.md                      # Project documentation
```

## Dataset Notes and Limitations

The supplied customer table does not include age or gender fields, so demographic analysis is limited to geography and available customer attributes. NULL values in fields such as company, state, postal code, fax, composer, and track metadata should be handled contextually rather than automatically discarded. The churn and CLV calculations use transparent date thresholds and should be recalibrated when the store receives newer transactions.

## Tools

- MySQL 8.0
- MySQL Workbench
- SQL CTEs, joins, window functions, aggregations, and date functions
- Microsoft PowerPoint and Word for presentation and task documentation

## Author

**Rayan Dutt Sahu**  
Aspiring Data Analyst | Bachelors in Computer Applications in Data Science

[LinkedIn](https://linkedin.com/in/r-ds-05071216r/) · [GitHub](https://github.com/r-DS16)

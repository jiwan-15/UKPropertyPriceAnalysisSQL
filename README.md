# UK Property Price Analysis (SQL)

## Table of Contents

* [Project Overview](#project-overview)

* [Interactive Dashboard](#interactive-dashboard)

* [Project Objectives](#project-objectives)

* [Tools and Technologies](#tools-and-technologies)

* [Dataset](#dataset)

  * [Property type codes](#property-type-codes)

  * [Other codes](#other-codes)

* [Data Preparation and Cleaning](#data-preparation-and-cleaning)

  * [Data-quality checks](#data-quality-checks)

* [Analysis and Key Findings](#analysis-and-key-findings)

  * [1. Overall market overview](#1-overall-market-overview)

  * [2. Annual trends](#2-annual-trends)

  * [3. Property types](#3-property-types)

  * [4. New-build and established properties](#4-new-build-and-established-properties)

  * [5. Freehold and leasehold](#5-freehold-and-leasehold)

  * [6. Geographical patterns](#6-geographical-patterns)

  * [7. Price distribution](#7-price-distribution)

  * [8. Low-priced transactions](#8-low-priced-transactions)

  * [9. Investigating the 2018 price increase](#9-investigating-the-2018-price-increase)

  * [10. Impact of the Other category](#10-impact-of-the-other-category)

  * [11. Recent transaction activity and completeness](#11-recent-transaction-activity-and-completeness)

* [SQL Techniques Demonstrated](#sql-techniques-demonstrated)

* [Important Considerations and Limitations](#important-considerations-and-limitations)

* [Suggested Repository Structure](#suggested-repository-structure)

* [Conclusion](#conclusion)

* [Data Source](#data-source)

* [👤 Author](#-author)

## Project Overview

This project explores UK residential and other property transaction data
using **MySQL**. It covers data preparation, quality checks and
exploratory analysis of property prices, transaction volumes, property
characteristics and geographical patterns.

The analysis uses a cleaned table named `pp_clean`, created from the
original imported table `pp_raw`. SQL queries are used to investigate
long-term price trends, compare property groups, identify unusually
high- and low-value transactions, and review recent transaction activity
and record statuses.

## Interactive Dashboard

Explore the visual findings from this SQL analysis in the interactive HTML dashboard:

* **Local Path (for local viewing):** `file:///Users/jiwangurung/Downloads/UKPropertyPriceAnalysisSQL/UK%20Property%20Price%20Paid%20Dashboard.html`

## Project Objectives

* Prepare raw property transaction data for analysis.

* Check record counts, duplicate transaction IDs, missing values and
  invalid prices or dates.

* Understand overall property price levels and transaction volumes.

* Compare prices by property type, new-build status and tenure.

* Explore differences between counties and towns.

* Examine monthly, quarterly and annual transaction patterns.

* Investigate unusual price movements and the influence of the `Other`
  property category.

* Review recent records and record-status patterns to identify
  potential data-completeness issues.

## Tools and Technologies

* **MySQL**

* **MySQL Workbench**

* **SQL**, including aggregation, conditional logic, common table
  expressions (CTEs), subqueries and window functions

## Dataset

The imported dataset contains **98,103 records** and 16 columns.

The fields used in the project include:

| Column | Description | 
| ----- | ----- | 
| `transaction_id` | Transaction identifier | 
| `price` | Recorded transaction price | 
| `date_of_transfer` | Date the property transaction was recorded as transferred | 
| `postcode` | Property postcode | 
| `property_type` | Property category | 
| `old_new` | Indicates whether the property is new-build or established | 
| `duration` | Tenure type | 
| `paon`, `saon` | Primary and secondary address information | 
| `street`, `locality` | Street and locality information | 
| `town_city`, `district`, `county` | Geographic information | 
| `ppd_category` | Price Paid Data category | 
| `record_status` | Record status | 

### Property type codes

| Code | Meaning | 
| ----- | ----- | 
| `D` | Detached | 
| `S` | Semi-detached | 
| `T` | Terraced | 
| `F` | Flats / Maisonettes | 
| `O` | Other | 

### Other codes

* `old_new`: `Y` = new-build; `N` = established property.

* `duration`: `F` = freehold; `L` = leasehold.

* `record_status`: `A` = Added; `C` = Changed; `D` = Deleted.

The source file's provenance and exact extraction method should be
documented alongside the project if available.

## Data Preparation and Cleaning

The raw table, `pp_raw`, was created with text-based columns because the
imported source did not contain column headings. Descriptive column
names were assigned before the data was transformed into `pp_clean`.

Cleaning steps included:

1. Removing leading and trailing spaces with `TRIM()`.

2. Converting the transaction price to a numeric type.

3. Converting the transfer date using `STR_TO_DATE()`.

4. Converting categorical codes to uppercase.

5. Replacing blank postcode and address values with `NULL` using
   `NULLIF()`.

6. Retaining the original transaction records in the cleaned table for
   subsequent quality checks and analysis.

### Data-quality checks

| Check | Result | 
| ----- | ----- | 
| Records in `pp_clean` | 98,103 | 
| Duplicate transaction IDs | 0 | 
| Invalid or non-positive prices | 0 | 
| Missing transfer dates | 0 | 
| Missing postcodes | 246 (0.25%) | 
| Missing secondary address (`saon`) | 85,893 (87.55%) | 
| Missing street values | 1,794 (1.83%) | 
| Missing locality values | 59,895 (61.05%) | 

Missing address fields were retained as `NULL` because they were not
essential to the main price and transaction analysis. No records were
removed solely because address information was missing.

## Analysis and Key Findings

The main analysis excludes records where `record_status = 'D'`. This
leaves **96,551 records** for the headline analysis. Added (`A`) and
Changed (`C`) records remain included unless a query states otherwise.

### 1. Overall market overview

* Transactions analysed: **96,551**

* Average transaction price: **£414,105.16**

* Median transaction price: **£290,000**

* Minimum recorded price: **£100**

* Maximum recorded price: **£250,900,000**

* Date coverage: **6 January 1995 to 30 September 2026**

The difference between the average and median indicates that the
distribution is affected by high-value transactions. The median provides
a useful additional measure of a typical transaction price.

### 2. Annual trends

Transaction volumes and average prices vary across the period. The
annual average price increased substantially in some years, but the
series also contains sharp fluctuations.

The most notable movement was in **2018**, when the average price
reached **£1,594,122.58**, a year-on-year increase of **206.74%**. The
average then fell by **53.43%** in 2019. Further investigation found
that high-value transactions in the `Other` category contributed
significantly to the 2018 result.

### 3. Property types

Among the four standard residential categories, detached properties had
the highest average price:

| Property type | Transactions | Average price | 
| ----- | ----- | ----- | 
| Detached (`D`) | 22,802 | £511,107.56 | 
| Semi-detached (`S`) | 26,476 | £325,352.64 | 
| Flats / Maisonettes (`F`) | 16,145 | £312,777.58 | 
| Terraced (`T`) | 25,444 | £298,835.80 | 
| Other (`O`) | 5,684 | £1,242,185.86 | 

The `Other` category has a much higher average price than the standard
residential categories. Its transactions should therefore be considered
separately when interpreting overall averages.

### 4. New-build and established properties

Established properties (`N`) accounted for **92.15%** of transactions
and had an average price of **£415,362.38**. New-build properties (`Y`)
accounted for **7.85%**, with an average price of **£399,344.23**.

The comparison by property type showed that new-build flats and terraced
properties had higher average prices than their established
counterparts. New-build detached and semi-detached properties had lower
averages in this dataset.

### 5. Freehold and leasehold

* Freehold (`F`): **75,412 transactions**, average price
  **£436,076.37**.

* Leasehold (`L`): **21,139 transactions**, average price
  **£335,724.32**.

Freehold transactions made up approximately **78.11%** of the analysed
records.

### 6. Geographical patterns

Greater London had the highest transaction volume among counties, with
**11,181 transactions** and an average price of **£831,236.97**.

London was also the leading town/city in the town-level results, with
**7,085 transactions** and an average price of **£957,378.62**.

The county comparison identified substantial variation in average prices
across locations. These comparisons should be interpreted with care
because the mix of property types and unusually high-value transactions
can differ by area.

### 7. Price distribution

The largest price band was **£250,000–£499,999**, containing **39,801
transactions (41.22%)**. The next largest was **£100,000–£249,999**,
with **32,692 transactions (33.86%)**.

### 8. Low-priced transactions

There were **51 transactions below £1,000**, representing approximately
**0.05%** of the analysed records.

Excluding these transactions increased the average price from
**£414,105.16** to **£414,323.77**, a difference of **£218.61**. Their
effect on the overall average was therefore small.

### 9. Investigating the 2018 price increase

The average price for `Other` properties increased from **£637,283.19**
in 2017 to **£2,381,654.11** in 2018. The 2018 results included a
transaction of **£53.5 million**.

The `Other` category accounted for 15 of the 20 highest-priced
transactions in 2018. However, the average price for the other property
categories also increased: from **£377,493.86** in 2017 to
**£491,578.45** in 2018 (approximately **30.2%**).

This indicates that the `Other` category amplified the overall increase,
but did not explain all of it.

### 10. Impact of the Other category

Across all analysed transactions, the average price was **£414,105.16**.
Excluding `Other` properties reduced the average to **£362,306.26**,
approximately **14.3%** lower.

The median changed much less, from **£290,000** to **£289,500**. This
demonstrates how a relatively small group of high-value transactions can
have a substantial effect on the mean while having little effect on the
median.

### 11. Recent transaction activity and completeness

The latest transaction date in the dataset is **30 September 2026**.
Recent monthly and quarterly volumes vary substantially. For example, Q3
2026 contains **53,553 transactions**, while Q4 2025 contains
**16,580**.

The record-status mix also changes across recent years:

| Year | Added (`A`) | Changed (`C`) | Deleted (`D`) | 
| ----- | ----- | ----- | ----- | 
| 2024 | 74.09% | 16.00% | 9.91% | 
| 2025 | 94.24% | 2.91% | 2.85% | 
| 2026 | 98.28% | 0.79% | 0.93% | 

These patterns suggest that recent transaction volumes and status
distributions need careful interpretation. The dataset may contain
reporting or update-cycle effects, and the latest periods should not
automatically be treated as complete or directly comparable with earlier
years.

## SQL Techniques Demonstrated

The project uses a range of SQL techniques, including:

* `CREATE TABLE` and `CREATE TABLE AS SELECT`

* `TRIM()`, `NULLIF()`, `CAST()` and `STR_TO_DATE()`

* `COUNT()`, `SUM()`, `AVG()`, `MIN()` and `MAX()`

* `GROUP BY`, `HAVING` and `ORDER BY`

* `CASE` expressions for price bands

* Subqueries and `UNION ALL`

* Common table expressions (CTEs)

* Window functions such as `ROW_NUMBER()`, `COUNT() OVER()` and
  `LAG()`

* Date functions including `YEAR()`, `MONTH()`, `MONTHNAME()` and
  `QUARTER()`

* Dynamic SQL using `information_schema`, `PREPARE` and `EXECUTE` for
  missing-value checks

## Important Considerations and Limitations

* **Partial year:** 2026 covers transactions only up to 30 September
  2026, so its annual totals should not be compared directly with
  complete years.

* **Recent reporting patterns:** Large changes in recent monthly and
  quarterly volumes may reflect data availability, publication or
  update timing rather than only changes in market activity.

* **High-value outliers:** The `Other` property category contains
  exceptionally high-value transactions and has a noticeable effect on
  average prices.

* **Average versus median:** Averages can be skewed by a small number
  of expensive transactions. The median is included to provide a more
  robust measure of the central transaction price.

* **Descriptive analysis:** The findings describe patterns in this
  dataset; they do not establish the causes of price changes or
  differences between property groups.

* **Record status:** Deleted records are excluded from the main
  analysis, while Added and Changed records are included. Status
  definitions and the implications of combining these records should
  be checked against the dataset's official documentation.

* **Data provenance:** Confirm and cite the original dataset source,
  download date, coverage and licence in the repository before
  publishing.

## Suggested Repository Structure

```
UK-Property-Price-Analysis/
│
├── README.md
├── property_price_analysis.sql
├── UK Property Price Paid Dashboard.html
└── data/
    └── (source dataset, if redistribution is permitted)

```

## Conclusion

This project demonstrates an end-to-end SQL workflow, from preparing raw
property transaction data and checking data quality to carrying out
exploratory analysis. It identifies differences in property prices by
type, tenure, new-build status and location, and investigates unusual
price movements and recent transaction patterns.

A key finding is that high-value transactions in the `Other` category
materially increase the overall average price, while the median remains
comparatively stable. The project also highlights why partial-year data,
record status and data completeness should be considered before drawing
conclusions from recent transaction volumes.

*Note: The figures and findings in this README are based on the SQL
outputs supplied for this project. Re-run the queries against the final
version of the dataset before publishing if the underlying data or
cleaning steps change.*

## Data Source

The dataset used in this project is **HM Land Registry Price Paid Data**, downloaded from the official GOV.UK page:

* [HM Land Registry – Price Paid Data downloads](https://www.gov.uk/government/statistical-data-sets/price-paid-data-downloads)

The data contains property sale information for England and Wales, including transaction prices, dates, property types, tenure and location details. The dataset is published by HM Land Registry and is updated regularly.

**Data attribution:**

> Contains HM Land Registry data © Crown copyright and database right 2021. This data is licensed under the Open Government Licence v3.0.

Please review the [HM Land Registry terms and conditions](https://www.gov.uk/government/statistical-data-sets/price-paid-data-downloads) before reusing or republishing the data, particularly the separate conditions that apply to address data.

## 👤 Author

**Jiwan Gurung**

* **LinkedIn:** [Jiwan Gurung](https://www.linkedin.com/in/jiwan-gurung-792088124/)# UKPropertyPriceAnalysisSQL

use UK_Property_Analysis;

-- Creating a raw table because the original dataset did not contain column headings. 
-- Appropriate column names were assigned before proceeding with data cleaning and analysis.
create table pp_raw(
transaction_id VARCHAR(50),
    price VARCHAR(30),
    date_of_transfer VARCHAR(30),
    postcode VARCHAR(20),
    property_type VARCHAR(10),
    old_new VARCHAR(10),
    duration VARCHAR(10),
    paon VARCHAR(100),
    saon VARCHAR(100),
    street VARCHAR(150),
    locality VARCHAR(150),
    town_city VARCHAR(100),
    district VARCHAR(100),
    county VARCHAR(100),
    ppd_category VARCHAR(10),
    record_status VARCHAR(10)
);

-- BASIC DATA INFO

-- Dataset overview
select *
from pp_raw

-- Column information
describe pp_raw;

-- Create the cleaned table
create table pp_clean as
select 
      trim(transaction_id) AS transaction_id,

    cast(trim(price) AS UNSIGNED) AS price,

    STR_TO_DATE(
        trim(date_of_transfer),
        '%Y-%m-%d %H:%i'
    ) AS date_of_transfer,

    nullif(trim(postcode), '') AS postcode,

    upper(trim(property_type)) AS property_type,

    upper(trim(old_new)) AS old_new,

    upper(trim(duration)) AS duration,

    nullif(trim(paon), '') AS paon,

    nullif(trim(saon), '') AS saon,

    nullif(trim(street), '') AS street,

    nullif(trim(locality), '') AS locality,

    trim(town_city) AS town_city,

    trim(district) AS district,

    trim(county) AS county,

    upper(trim(ppd_category)) AS ppd_category,

    upper(trim(record_status)) AS record_status

from pp_raw;

-- Clean data overivew
SELECT *
FROM pp_clean

-- Check column information
describe pp_clean;

-- The number of records
select  
      count(*) as Total_Records
from pp_clean;

-- Answer: Total Records 98103. 

-- Check transaction_id duplicates
select 
      count(*) as Total_Duplicates_ID
from(
     select transaction_id
     from pp_clean
     group by transaction_id
     having count(*) > 1
) as Duplicates;

-- Answer: 0

-- Check missing NULL values
SET SESSION group_concat_max_len = 100000;

SELECT GROUP_CONCAT(
    CONCAT(
        'SELECT ',
        QUOTE(column_name),
        ' AS Column_Name, ',
        'SUM(`', column_name, '` IS NULL) AS Missing_NULLs, ',
        'ROUND(SUM(`', column_name, '` IS NULL) * 100.0 / COUNT(*), 2) AS Missing_Percentage ',
        'FROM pp_clean'
    )
    SEPARATOR ' UNION ALL '
)
INTO @sql
FROM information_schema.columns
WHERE table_schema = DATABASE()
AND table_name = 'pp_clean';

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

'transaction_id','0','0.00'
'price','0','0.00'
'date_of_transfer','0','0.00'
'postcode','246','0.25'
'property_type','0','0.00'
'old_new','0','0.00'
'duration','0','0.00'
'paon','0','0.00'
'saon','85893','87.55'
'street','1794','1.83'
'locality','59895','61.05'
'town_city','0','0.00'
'district','0','0.00'
'county','0','0.00'
'ppd_category','0','0.00'
'record_status','0','0.00'

-- Answer: Missing values in SAON, Street, Locality and Postcode
-- have been retained as NULL because these address fields are
-- not essential for the main property price analysis.
-- No records were removed due to missing address information.

-- Check invalid prices and dates
select 
      sum(price <= 0) as Invalid_Prices,
      sum(date_of_transfer is null) as Invalid_Dates
from pp_clean;

-- Answer: Invalid Prices 0 & Invalid Dates 0.

-- Data Analysis

-- Overall property market statistics
SELECT
    COUNT(*) AS Total_Transactions,
    ROUND(AVG(price), 2) AS Average_Price,
    MIN(price) AS Minimum_Price,
    MAX(price) AS Maximum_Price,
    (
        SELECT price
        FROM pp_clean
        WHERE record_status <> 'D'
        ORDER BY price
        LIMIT 1 OFFSET 48275
    ) AS Approx_Median_Price
FROM pp_clean
WHERE record_status <> 'D';

-- Answer: Total Transaction 96551, Average Price £414105.16, Minimum Price £100, Maximum Price £250900000, and Approx Median Price £290000

-- Property transactions by year
SELECT
    YEAR(date_of_transfer) AS Transaction_Year,
    COUNT(*) AS Total_Transactions,
    ROUND(AVG(price), 2) AS Average_Price,
    MIN(price) AS Minimum_Price,
    MAX(price) AS Maximum_Price
FROM pp_clean
WHERE record_status <> 'D'
GROUP BY YEAR(date_of_transfer)
ORDER BY Transaction_Year;

-- '1995','28','72266.07','16000','210000'
'1996','50','69023.48','12000','266000'
'1997','69','92510.87','3000','374000'
'1998','48','120454.67','14000','875000'
'1999','51','148266.57','20000','1450000'
'2000','53','174293.30','12000','900000'
'2001','78','157562.99','16000','700000'
'2002','81','173336.27','15000','650000'
'2003','69','194355.67','20000','1300000'
'2004','61','193826.79','16000','635000'
'2005','79','226721.82','40000','975000'
'2006','102','272478.67','46500','1250000'
'2007','86','338545.41','32000','2750000'
'2008','52','286631.38','4958','1950000'
'2009','40','205462.50','26000','610000'
'2010','40','245689.75','57500','670000'
'2011','30','273538.77','40000','990000'
'2012','27','356680.93','55000','1590395'
'2013','42','417921.86','26500','3363874'
'2014','56','450687.41','33000','6000000'
'2015','79','516975.78','15000','8000000'
'2016','208','448125.17','30000','7200000'
'2017','95','519694.34','100','11068125'
'2018','96','1594122.58','153','53500000'
'2019','132','742432.72','32000','9930000'
'2020','324','756285.02','400','111579102'
'2021','335','618670.47','5000','22170450'
'2022','332','785231.67','799','22500000'
'2023','441','601976.67','500','18000000'
'2024','1064','684372.25','550','38400000'
'2025','19343','501091.87','100','250900000'
'2026','72960','382321.22','100','70500000'

-- Answer: Annual property transaction analysis shows that transaction
-- volumes and average property prices generally increased
-- between 1995 and 2025, with some fluctuations.
--
-- Transaction volumes increased from 28 in 1995 to 19,343
-- in 2025, while the average property price rose from
-- £72,266.07 to £501,091.87.
--
-- The highest annual average property price was
-- £1,594,122.58 in 2018. Maximum prices also varied
-- considerably, indicating high-value property transactions.
--
-- Note: 2026 may represent a partial year, so figures
-- should be treated with caution when comparing annual totals.

-- Property type analysis
select 
      property_type,
      count(*) as Total_Transactions,
      round(avg(price), 2) as Average_Price,
      round(min(price), 2) as Minimum_Price,
      round(max(price), 2) as Maximum_price
from pp_clean
where record_status <> 'D'
group by property_type
order by Average_Price desc;

-- The dataset uses these property types:
- D = Detached
- S = Semi-detached
- T = Terraced
- F = Flats/Maisonettes
- O = Other

-- 'O','5684','1242185.86','100','250900000'
'D','22802','511107.56','1200','17750000'
'S','26476','325352.64','10000','17000000'
'F','16145','312777.58','12000','25400000'
'T','25444','298835.80','455','36000000'

-- Answer: Detached properties have the highest average price among the four standard residential property types. 
-- The Other category has a much higher average, but may contain unusual property transactions and should be investigated separately.

-- Top 10 counties by transaction volume
select
      county,
      count(*) as Total_Transactions,
      round(avg(price), 2) as Average_Price
from pp_clean
where record_status <> 'D'
group by county
order by Total_Transactions desc
limit 10;

-- 'GREATER LONDON','11181','831236.97'
'GREATER MANCHESTER','4429','325482.39'
'WEST YORKSHIRE','3736','301296.17'
'WEST MIDLANDS','3557','290602.92'
'KENT','2812','422159.50'
'ESSEX','2671','459713.59'
'LANCASHIRE','2449','247725.50'
'HAMPSHIRE','2279','480044.03'
'MERSEYSIDE','2240','258377.97'
'SOUTH YORKSHIRE','2103','268423.23'

-- Answer: Greater London has the highest transaction volume in this dataset.

-- Top 10 towns by transaction volume
select 
      town_city,
      count(*) as Total_Transactions,
      round(avg(price), 2) as Average_Price,
      round(min(price), 2) as Minimum_Price,
      round(max(price), 2) as Maximum_Price
from pp_clean
where record_status <> 'D'
group by town_city
order by Total_Transactions desc
limit 10;

-- 'LONDON','7085','957378.62','100','111579102'
'BRISTOL','1622','420992.75','5000','29530000'
'MANCHESTER','1598','368281.35','455','33725000'
'BIRMINGHAM','1311','303029.00','9000','32500000'
'NOTTINGHAM','1281','287743.17','1000','12250000'
'LIVERPOOL','1091','237726.59','1000','13000000'
'LEEDS','1022','370523.86','1000','21000000'
'SHEFFIELD','819','258107.08','245','5408180'
'LEICESTER','799','366602.82','10000','34000000'
'NORWICH','775','331856.57','1000','7312500'

-- Answer: London recorded the highest number of property transactions
-- (7,085) and the highest average property price (£957,378.62).

-- Investigate low prices
SELECT
    date_of_transfer,
    price,
    property_type,
    postcode,
    town_city,
    county
FROM pp_clean
WHERE price < 10000
AND record_status <> 'D'
ORDER BY price ASC;

-- Answer: The minimum recorded property price was £100, with several transactions below £1,000. 
-- These unusually low values should be investigated as they may reduce average property prices and affect the overall analysis.

-- Impact of Low-Priced Transactions on Average Property Prices
SELECT
    'All Transactions' AS Analysis,
    COUNT(*) AS Total_Transactions,
    ROUND(AVG(price), 2) AS Average_Price
FROM pp_clean
WHERE record_status <> 'D'
UNION ALL
SELECT
    'Excluding Prices Below £1,000' AS Analysis,
    COUNT(*) AS Total_Transactions,
    ROUND(AVG(price), 2) AS Average_Price
FROM pp_clean
WHERE record_status <> 'D'
AND price >= 1000;

-- 'All Transactions','96551','414105.16'
'Excluding Prices Below £1,000','96500','414323.77'

-- Answer: Transactions below £1,000 account for only 51 records (approximately 0.05% of the dataset). Excluding these transactions 
-- increases the average property price from £414,105.16 to £414,323.77, a difference of £218.61. This indicates that unusually low-priced 
-- transactions have a very limited impact on the overall average property price and do not significantly affect the overall analysis.

-- New build versus older properties
SELECT
    old_new,

    COUNT(*) AS Total_Transactions,

    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,

    CONCAT(
        FORMAT(
            COUNT(*) * 100.0 /
            (SELECT COUNT(*)
             FROM pp_clean
             WHERE record_status <> 'D'),
            2
        ),
        '%'
    ) AS Percentage

from pp_clean
where record_status <> 'D'
group by old_new;

-- 'Y','7578','£399,344.23','7.85%'
'N','88973','£415,362.38','92.15%'

-- Answer: Non-new properties (N) accounted for 92.15% of all transactions (88,973 sales) and achieved a higher average price of £415,362.38, 
-- compared to new properties (Y), which represented 7.85% of transactions (7,578 sales) at an average price of £399,344.23.

-- Property prices by property type and new-build status
SELECT
    property_type,
    old_new,

    COUNT(*) AS Total_Transactions,

    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,

    CONCAT('£', FORMAT(MIN(price), 2)) AS Minimum_Price,

    CONCAT('£', FORMAT(MAX(price), 2)) AS Maximum_Price

FROM pp_clean
WHERE record_status <> 'D'
GROUP BY
    property_type,
    old_new
ORDER BY
    property_type,
    old_new;

-- 'D','N','19812','£522,369.04','£1,200.00','£17,750,000.00'
'D','Y','2990','£436,487.97','£55,000.00','£1,748,000.00'
'F','N','14380','£296,338.79','£12,000.00','£18,000,000.00'
'F','Y','1765','£446,709.53','£35,000.00','£25,400,000.00'
'O','N','5551','£1,250,815.53','£100.00','£250,900,000.00'
'O','Y','133','£882,010.56','£1,000.00','£26,000,000.00'
'S','N','24571','£327,431.12','£10,000.00','£17,000,000.00'
'S','Y','1905','£298,544.08','£32,000.00','£1,395,000.00'
'T','N','24659','£298,346.35','£455.00','£36,000,000.00'
'T','Y','785','£314,210.69','£26,235.00','£7,453,688.00'

-- Answer: New-build flats and terraced properties have higher average prices, while established detached, semi-detached and 
-- other properties are more expensive. The largest difference is in flats, where new-build properties average approximately £150,371 more.

-- The percentage price difference between new-build and established properties 
SELECT
    property_type,

    CONCAT('£', FORMAT(
        AVG(CASE WHEN old_new = 'N' THEN price END), 2
    )) AS Established_Average_Price,

    CONCAT('£', FORMAT(
        AVG(CASE WHEN old_new = 'Y' THEN price END), 2
    )) AS New_Build_Average_Price,

    CONCAT(
        ROUND(
            (
                AVG(CASE WHEN old_new = 'Y' THEN price END) -
                AVG(CASE WHEN old_new = 'N' THEN price END)
            ) /
            AVG(CASE WHEN old_new = 'N' THEN price END) * 100,
            2
        ),
        '%'
    ) AS Percentage_Difference
FROM pp_clean
WHERE record_status <> 'D'
GROUP BY property_type
ORDER BY property_type;

-- 'D','£522,369.04','£436,487.97','-16.44%'
'F','£296,338.79','£446,709.53','50.74%'
'O','£1,250,815.53','£882,010.56','-29.49%'
'S','£327,431.12','£298,544.08','-8.82%'
'T','£298,346.35','£314,210.69','5.32%'

-- Answer: New-build prices were higher on average for flats (`F`, +50.74%) and terraced houses (`T`, +5.32%), 
-- but lower for detached (`D`, -16.44%), semi-detached (`S`, -8.82%), and other (`O`, -29.49%) properties compared to established builds.

-- Investigate the Other property category
SELECT
    town_city,

    county,

    COUNT(*) AS Total_Transactions,

    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,

    CONCAT('£', FORMAT(MAX(price), 2)) AS Highest_Price
FROM pp_clean
WHERE property_type = 'O'
AND record_status <> 'D'
GROUP BY
    town_city,
    county
HAVING COUNT(*) >= 5
ORDER BY AVG(price) DESC
LIMIT 20;

-- 'WOKING','SURREY','10','£27,433,812.10','£250,900,000.00'
'UXBRIDGE','GREATER LONDON','7','£9,854,657.14','£33,350,000.00'
'UCKFIELD','EAST SUSSEX','7','£8,829,642.86','£58,200,000.00'
'BARKING','GREATER LONDON','7','£5,893,168.57','£14,395,500.00'
'WARWICK','WARWICKSHIRE','5','£4,918,455.20','£21,652,276.00'
'CROYDON','GREATER LONDON','10','£4,771,000.00','£33,450,000.00'
'STEVENAGE','HERTFORDSHIRE','5','£4,566,185.20','£21,290,000.00'
'SWINDON','SWINDON','14','£4,486,215.14','£49,750,000.00'
'ST AUSTELL','CORNWALL','8','£4,451,964.25','£30,205,714.00'
'MILTON KEYNES','MILTON KEYNES','17','£4,400,883.71','£38,708,153.00'
'COLCHESTER','SUFFOLK','5','£4,264,546.00','£13,225,000.00'
'ENFIELD','GREATER LONDON','5','£4,031,068.60','£14,825,343.00'
'LONDON','GREATER LONDON','446','£3,978,146.39','£111,579,102.00'
'YEOVIL','SOMERSET','6','£3,953,639.83','£21,356,839.00'
'ERITH','GREATER LONDON','5','£3,836,346.80','£13,648,183.00'
'BICESTER','OXFORDSHIRE','8','£3,827,456.38','£17,234,852.00'
'SOUTHAMPTON','HAMPSHIRE','19','£3,821,257.58','£36,875,700.00'
'BARNSLEY','SOUTH YORKSHIRE','15','£3,450,533.33','£41,185,000.00'
'BRIGHTON','BRIGHTON AND HOVE','20','£3,406,965.10','£43,878,177.00'
'WHITSTABLE','KENT','7','£3,281,002.86','£20,572,020.00'

-- Answer: The 'Other' (O) property category has an average price of approximately £1.24 million, considerably higher 
-- than other property types, suggesting that high-value commercial and non-standard property transactions are driving up the average.

-- Freehold versus leasehold
SELECT
    duration,

    COUNT(*) AS Total_Transactions,

    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,

    CONCAT('£', FORMAT(MIN(price), 2)) AS Minimum_Price,

    CONCAT('£', FORMAT(MAX(price), 2)) AS Maximum_Price

FROM pp_clean
WHERE record_status <> 'D'
GROUP BY duration;

-- 'F','75412','£436,076.37','£100.00','£250,900,000.00'
'L','21139','£335,724.32','£100.00','£53,500,000.00'

-- Answer: Freehold (`F`) properties dominated the market with 75,412 transactions (78.11%) and a higher average price of £436,076.37, 
-- compared to leasehold (`L`) properties at 21,139 transactions (21.89%) and an average price of £335,724.32.

-- Property price distribution 
-- This analysis identifies how many properties fall into different price ranges.
SELECT
    CASE
        WHEN price < 100000 THEN 'Under £100k'
        WHEN price < 250000 THEN '£100k - £249k'
        WHEN price < 500000 THEN '£250k - £499k'
        WHEN price < 750000 THEN '£500k - £749k'
        WHEN price < 1000000 THEN '£750k - £999k'
        ELSE '£1 Million+'
    END AS Price_Range,

    COUNT(*) AS Total_Properties,

    CONCAT(
        ROUND(
            COUNT(*) * 100.0 /
            (SELECT COUNT(*)
             FROM pp_clean
             WHERE record_status <> 'D'),
            2
        ),
        '%'
    ) AS Percentage

FROM pp_clean
WHERE record_status <> 'D'
GROUP BY Price_Range
ORDER BY MIN(price);

-- 'Under £100k','5807','6.01%'
'£100k - £249k','32692','33.86%'
'£250k - £499k','39801','41.22%'
'£500k - £749k','10856','11.24%'
'£750k - £999k','3587','3.72%'
'£1 Million+','3808','3.94%'

-- Answer: The most common property price bracket is £250k – £499k, accounting for 39,801 properties (41.22% of all transactions).

-- Affordable versus expensive property locations
SELECT
    county,

    COUNT(*) AS Total_Transactions,

    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,

    CONCAT(
        '£',
        FORMAT(
            (
                SELECT AVG(price)
                FROM pp_clean
                WHERE record_status <> 'D'
            ), 2
        )
    ) AS Overall_Average_Price
FROM pp_clean
WHERE record_status <> 'D'
GROUP BY county
HAVING COUNT(*) >= 100
ORDER BY AVG(price);

-- Answer: City of Kingston upon Hull recorded the lowest average property price at £149,814.44, followed by 
-- North East Lincolnshire (£165,972.92) and County Durham (£167,614.73). These locations were significantly below 
-- the overall dataset average of £414,105.16, highlighting relatively more affordable property markets.

-- Monthly property market trends
SELECT
    YEAR(date_of_transfer) AS Year,

    MONTH(date_of_transfer) AS Month,

    COUNT(*) AS Total_Transactions,

    ROUND(AVG(price), 2) AS Average_Price

FROM pp_clean
WHERE record_status <> 'D'
GROUP BY
    YEAR(date_of_transfer),
    MONTH(date_of_transfer)
ORDER BY Year, Month;

-- Answer: Monthly transaction volumes fluctuate throughout the years, with housing market activity generally increasing over time and 
-- noticeable peaks towards the end of 2025 and during 2026, while average property prices show monthly variations.

-- Quarterly property market trends 
SELECT
    YEAR(date_of_transfer) AS Transaction_Year,

    QUARTER(date_of_transfer) AS Transaction_Quarter,

    COUNT(*) AS Total_Transactions,

    ROUND(AVG(price), 2) AS Average_Price,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (
            PARTITION BY YEAR(date_of_transfer)
        ), 2
    ) AS Percentage_Of_Annual_Transactions

FROM pp_clean
WHERE record_status <> 'D'
GROUP BY
    YEAR(date_of_transfer),
    QUARTER(date_of_transfer)

ORDER BY
    Transaction_Year,
    Transaction_Quarter;

-- '1995','1','9','92050.00','32.14'
'1995','2','8','49250.00','28.57'
'1995','3','7','79142.86','25.00'
'1995','4','4','61750.00','14.29'
'1996','1','17','69280.76','34.00'
'1996','2','12','78233.42','24.00'
'1996','3','10','62600.00','20.00'
'1996','4','11','64418.18','22.00'
'1997','1','17','120588.24','24.64'
'1997','2','10','76070.00','14.49'
'1997','3','24','80831.25','34.78'
'1997','4','18','90700.00','26.09'
'1998','1','12','109829.08','25.00'
'1998','2','14','102532.14','29.17'
'1998','3','11','109358.64','22.92'
'1998','4','11','165952.73','22.92'
'1999','1','6','109333.33','11.76'
'1999','2','12','285083.33','23.53'
'1999','3','12','92537.50','23.53'
'1999','4','21','113054.52','41.18'
'2000','1','16','180002.81','30.19'
'2000','2','9','248722.22','16.98'
'2000','3','17','142735.29','32.08'
'2000','4','11','153863.64','20.75'
'2001','1','15','185583.33','19.23'
'2001','2','16','182093.75','20.51'
'2001','3','26','137996.73','33.33'
'2001','4','21','143083.24','26.92'
'2002','1','13','228348.54','16.05'
'2002','2','25','168330.00','30.86'
'2002','3','18','157083.06','22.22'
'2002','4','25','161438.48','30.86'
'2003','1','17','153587.94','24.64'
'2003','2','17','168829.35','24.64'
'2003','3','14','185478.71','20.29'
'2003','4','21','253940.24','30.43'
'2004','1','12','189541.67','19.67'
'2004','2','17','207644.12','27.87'
'2004','3','18','171124.11','29.51'
'2004','4','14','209910.71','22.95'
'2005','1','12','192041.67','15.19'
'2005','2','17','187095.53','21.52'
'2005','3','27','203368.52','34.18'
'2005','4','23','301519.57','29.11'
'2006','1','12','221704.17','11.76'
'2006','2','30','290007.47','29.41'
'2006','3','35','277148.57','34.31'
'2006','4','25','269278.00','24.51'
'2007','1','24','242368.75','27.91'
'2007','2','11','469840.91','12.79'
'2007','3','22','386761.59','25.58'
'2007','4','29','331760.34','33.72'
'2008','1','15','296430.53','28.85'
'2008','2','17','320371.29','32.69'
'2008','3','14','270897.29','26.92'
'2008','4','6','203250.00','11.54'
'2009','1','4','226375.00','10.00'
'2009','2','3','240000.00','7.50'
'2009','3','16','187000.00','40.00'
'2009','4','17','211823.53','42.50'
'2010','1','9','218121.67','22.50'
'2010','2','15','244326.33','37.50'
'2010','3','12','257883.33','30.00'
'2010','4','4','276250.00','10.00'
'2011','1','6','255254.50','20.00'
'2011','2','5','304805.00','16.67'
'2011','3','12','243800.92','40.00'
'2011','4','7','317857.14','23.33'
'2012','1','7','562199.29','25.93'
'2012','2','7','212214.29','25.93'
'2012','3','7','399356.43','25.93'
'2012','4','6','235665.83','22.22'
'2013','1','8','320062.50','19.05'
'2013','2','5','245390.00','11.90'
'2013','3','16','352530.94','38.10'
'2013','4','13','624982.54','30.95'
'2014','1','15','388079.67','26.79'
'2014','2','11','836909.00','19.64'
'2014','3','17','319370.65','30.36'
'2014','4','13','367846.15','23.21'
'2015','1','15','659333.33','18.99'
'2015','2','19','405532.63','24.05'
'2015','3','12','255145.83','15.19'
'2015','4','33','611642.94','41.77'
'2016','1','20','331274.75','9.62'
'2016','2','57','409964.91','27.40'
'2016','3','110','478918.04','52.88'
'2016','4','21','501693.19','10.10'
'2017','1','19','365621.05','20.00'
'2017','2','30','760657.50','31.58'
'2017','3','21','609764.29','22.11'
'2017','4','25','271975.48','26.32'
'2018','1','24','2138520.79','25.00'
'2018','2','19','3364545.21','19.79'
'2018','3','28','545121.79','29.17'
'2018','4','25','900860.00','26.04'
'2019','1','30','1285034.40','22.73'
'2019','2','28','913753.61','21.21'
'2019','3','25','599478.60','18.94'
'2019','4','49','385265.73','37.12'
'2020','1','35','375585.51','10.80'
'2020','2','124','365481.77','38.27'
'2020','3','94','489465.03','29.01'
'2020','4','71','1979738.07','21.91'
'2021','1','71','727836.73','21.19'
'2021','2','78','409647.87','23.28'
'2021','3','91','794827.14','27.16'
'2021','4','95','539962.07','28.36'
'2022','1','62','893581.26','18.67'
'2022','2','77','633343.52','23.19'
'2022','3','100','951281.87','30.12'
'2022','4','93','660206.87','28.01'
'2023','1','88','598852.32','19.95'
'2023','2','92','705009.65','20.86'
'2023','3','126','624971.95','28.57'
'2023','4','135','512335.96','30.61'
'2024','1','128','1440277.91','12.03'
'2024','2','211','513392.79','19.83'
'2024','3','238','572354.92','22.37'
'2024','4','487','614517.77','45.77'
'2025','1','596','711538.80','3.08'
'2025','2','650','654012.51','3.36'
'2025','3','1517','553453.78','7.84'
'2025','4','16580','482740.97','85.72'
'2026','1','5037','446143.52','6.90'
'2026','2','14370','443154.47','19.70'
'2026','3','53553','359994.81','73.40'

-- Answer: Property transaction activity was highest in Q3 2026, with 53,553 transactions, followed by Q4 2025 with 16,580 transactions. 
-- This indicates significantly higher recorded activity in the most recent reporting periods.

-- Most expensive property transactions
SELECT
    date_of_transfer,
    price,
    property_type,
    postcode,
    town_city,
    county
FROM pp_clean
WHERE record_status <> 'D'
ORDER BY price DESC
LIMIT 10;

-- '2025-12-22 00:00:00','250900000','O','GU21 4YH','WOKING','SURREY'
'2020-12-22 00:00:00','111579102','O','WC2H 8JR','LONDON','GREATER LONDON'
'2026-05-15 00:00:00','70500000','O','SE1 6SB','LONDON','GREATER LONDON'
'2025-09-01 00:00:00','62700000','O','SE16 1AA','LONDON','GREATER LONDON'
'2025-11-12 00:00:00','58200000','O','TN22 5SL','UCKFIELD','EAST SUSSEX'
'2018-05-14 00:00:00','53500000','O','W1K 5DE','LONDON','GREATER LONDON'
'2026-07-27 00:00:00','49750000','O','SN3 4RY','SWINDON','SWINDON'
'2026-03-19 00:00:00','43878177','O','BN1 1GS','BRIGHTON','BRIGHTON AND HOVE'
'2025-07-31 00:00:00','42312215','O','EC4R 1HJ','LONDON','GREATER LONDON'
'2026-05-01 00:00:00','41185000','O','S72 7EZ','BARNSLEY','SOUTH YORKSHIRE'

-- Answer: All ten highest-priced transactions—ranging from £41.19 million to £250.90 million—are classified as "Other" (`O`) properties, 
-- with half located in Greater London.

-- Average property prices by county
SELECT
    county,
    COUNT(*) AS Total_Transactions,
    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,
    CONCAT('£', FORMAT(MIN(price), 2)) AS Minimum_Price,
    CONCAT('£', FORMAT(MAX(price), 2)) AS Maximum_Price

FROM pp_clean
WHERE record_status <> 'D'
GROUP BY county
HAVING COUNT(*) >= 100
ORDER BY AVG(price) DESC
LIMIT 10;

-- 'GREATER LONDON','11181','£831,236.97','£100.00','£111,579,102.00'
'SURREY','1977','£796,731.82','£3,000.00','£250,900,000.00'
'WINDSOR AND MAIDENHEAD','229','£676,957.26','£7,102.00','£2,835,112.00'
'HERTFORDSHIRE','1709','£596,188.59','£100.00','£21,290,000.00'
'BUCKINGHAMSHIRE','873','£586,045.86','£800.00','£9,900,000.00'
'BRIGHTON AND HOVE','459','£584,511.93','£5,000.00','£43,878,177.00'
'WOKINGHAM','292','£565,177.15','£37,500.00','£6,145,688.00'
'OXFORDSHIRE','1270','£514,270.57','£5,000.00','£17,234,852.00'
'MILTON KEYNES','426','£512,429.56','£10,000.00','£38,708,153.00'
'BRACKNELL FOREST','240','£493,370.83','£112,000.00','£6,150,000.00'

-- Answer: Greater London recorded the highest average price (£831,236.97) and most transactions (11,181) among the top ten counties, 
-- followed by Surrey (£796,731.82 across 1,977 sales), which also saw the highest single sale at £250,900,000.00.

-- Calculate the exact median property price
-- The median is particularly useful because extremely expensive properties can distort the average.
WITH RankedPrices AS (
    SELECT
        price,

        ROW_NUMBER() OVER (
            ORDER BY price
        ) AS row_num,

        COUNT(*) OVER () AS total_rows

    FROM pp_clean

    WHERE record_status <> 'D'
)

SELECT
    ROUND(AVG(price), 2) AS Median_Property_Price

FROM RankedPrices

WHERE row_num IN (
    FLOOR((total_rows + 1) / 2),
    FLOOR((total_rows + 2) / 2)
);

-- Answer: Median property price £290000.00

-- Year-on-year property price changes
WITH YearlyPrices AS (
    SELECT
        YEAR(date_of_transfer) AS Transaction_Year,
        AVG(price) AS Average_Price

    FROM pp_clean

    WHERE record_status <> 'D'
    GROUP BY YEAR(date_of_transfer)
),
PriceChanges AS (
    SELECT
        Transaction_Year,
        Average_Price,
        LAG(Average_Price) OVER (
            ORDER BY Transaction_Year
        ) AS Previous_Year_Price
    FROM YearlyPrices
)
SELECT
    Transaction_Year,
    ROUND(Average_Price, 2) AS Average_Price,
    ROUND(Previous_Year_Price, 2) AS Previous_Year_Price,
    CONCAT(
        ROUND(
            (Average_Price - Previous_Year_Price)
            / Previous_Year_Price * 100,
            2
        ),
        '%'
    ) AS Yearly_Price_Change
FROM PriceChanges
ORDER BY Transaction_Year; 

-- '1995','72266.07',NULL,NULL
'1996','69023.48','72266.07','-4.49%'
'1997','92510.87','69023.48','34.03%'
'1998','120454.67','92510.87','30.21%'
'1999','148266.57','120454.67','23.09%'
'2000','174293.30','148266.57','17.55%'
'2001','157562.99','174293.30','-9.60%'
'2002','173336.27','157562.99','10.01%'
'2003','194355.67','173336.27','12.13%'
'2004','193826.79','194355.67','-0.27%'
'2005','226721.82','193826.79','16.97%'
'2006','272478.67','226721.82','20.18%'
'2007','338545.41','272478.67','24.25%'
'2008','286631.38','338545.41','-15.33%'
'2009','205462.50','286631.38','-28.32%'
'2010','245689.75','205462.50','19.58%'
'2011','273538.77','245689.75','11.34%'
'2012','356680.93','273538.77','30.40%'
'2013','417921.86','356680.93','17.17%'
'2014','450687.41','417921.86','7.84%'
'2015','516975.78','450687.41','14.71%'
'2016','448125.17','516975.78','-13.32%'
'2017','519694.34','448125.17','15.97%'
'2018','1594122.58','519694.34','206.74%'
'2019','742432.72','1594122.58','-53.43%'
'2020','756285.02','742432.72','1.87%'
'2021','618670.47','756285.02','-18.20%'
'2022','785231.67','618670.47','26.92%'
'2023','601976.67','785231.67','-23.34%'
'2024','684372.25','601976.67','13.69%'
'2025','501091.87','684372.25','-26.78%'
'2026','382321.22','501091.87','-23.70%'

-- Answer: Average property prices generally increased between 1997 and 2007,
-- followed by significant declines in 2008 and 2009.
-- Strong growth returned between 2012 and 2015.
-- An unusually large increase of 206.74% occurred in 2018,
-- followed by a 53.43% decrease in 2019, suggesting potential
-- unusually high-value transactions affecting the average.
-- Prices fluctuated between 2020 and 2026, with further declines
-- in 2023, 2025 and 2026. 2018 and 2026 require further investigation.

-- Investigate the unusual 2018 price increase

-- Average property prices by type in 2017 and 2018
SELECT
    YEAR(date_of_transfer) AS Transaction_Year,
    property_type,
    COUNT(*) AS Total_Transactions,
    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,
    CONCAT('£', FORMAT(MAX(price), 2)) AS Highest_Price
FROM pp_clean
WHERE record_status <> 'D'
AND YEAR(date_of_transfer) IN (2017, 2018)
GROUP BY
    YEAR(date_of_transfer),
    property_type
ORDER BY
    Transaction_Year,
    Average_Price DESC;

-- '2017','O','52','£637,283.19','£11,068,125.00'
'2017','D','11','£562,136.36','£1,820,000.00'
'2017','F','17','£344,331.53','£950,000.00'
'2017','S','7','£340,228.57','£790,000.00'
'2017','T','8','£226,687.50','£380,000.00'
'2018','D','18','£720,833.33','£2,200,000.00'
'2018','F','13','£342,549.08','£690,000.00'
'2018','S','7','£267,142.86','£495,000.00'
'2018','O','56','£2,381,654.11','£53,500,000.00'
'2018','T','2','£182,500.00','£245,000.00'

-- Answer: The unusual increase in average property prices in 2018
-- was mainly driven by the Other (O) property category.
-- Its average price increased from £637,283.19 in 2017
-- to £2,381,654.11 in 2018, despite only a small increase
-- in transaction volume (52 to 56).

-- The highest transaction in this category reached
-- £53.5 million in 2018, suggesting that one or more
-- unusually high-value transactions significantly
-- influenced the overall average.

-- Other property types showed comparatively smaller
-- changes, indicating that the Other category was the
-- main contributor to the unusual price increase.

-- Identify the highest-priced transactions in 2018
SELECT
    date_of_transfer,
    price,
    property_type,
    postcode,
    town_city,
    county
FROM pp_clean
WHERE YEAR(date_of_transfer) = 2018
AND record_status <> 'D'
ORDER BY price DESC
LIMIT 20;

-- '2018-05-14 00:00:00','53500000','O','W1K 5DE','LONDON','GREATER LONDON'
'2018-01-26 00:00:00','15334000','O','M2 6JP','MANCHESTER','GREATER MANCHESTER'
'2018-11-16 00:00:00','12172000','O','DE65 5PF','DERBY','DERBYSHIRE'
'2018-01-26 00:00:00','9900000','O','M2 6JP','MANCHESTER','GREATER MANCHESTER'
'2018-03-09 00:00:00','8300000','O','SE16 2FJ','LONDON','GREATER LONDON'
'2018-03-27 00:00:00','7650000','O','CR0 1TJ','CROYDON','GREATER LONDON'
'2018-01-15 00:00:00','4250000','O','SW16 3QF','LONDON','GREATER LONDON'
'2018-07-12 00:00:00','2950807','O','CR7 6FE','THORNTON HEATH','GREATER LONDON'
'2018-05-31 00:00:00','2920000','O','SE24 0HJ','LONDON','GREATER LONDON'
'2018-07-12 00:00:00','2316000','O','CR7 6FE','THORNTON HEATH','GREATER LONDON'
'2018-06-08 00:00:00','2200000','D','BH14 8NA','POOLE','BOURNEMOUTH, CHRISTCHURCH AND POOLE'
'2018-08-23 00:00:00','1990000','D','BH14 8NA','POOLE','BOURNEMOUTH, CHRISTCHURCH AND POOLE'
'2018-10-05 00:00:00','1550000','D','BR1 2PS','BROMLEY','GREATER LONDON'
'2018-10-29 00:00:00','1375000','O','CB11 3LG','SAFFRON WALDEN','ESSEX'
'2018-01-18 00:00:00','1350000','O','SE1 7AB','LONDON','GREATER LONDON'
'2018-12-14 00:00:00','1350000','D','SL5 9PQ','ASCOT','WINDSOR AND MAIDENHEAD'
'2018-09-04 00:00:00','1220000','O','PO7 6UQ','WATERLOOVILLE','HAMPSHIRE'
'2018-05-01 00:00:00','1175000','D','RH8 0EN','OXTED','SURREY'
'2018-01-12 00:00:00','1000000','O','S70 6HD','BARNSLEY','SOUTH YORKSHIRE'
'2018-08-30 00:00:00','935000','O','TQ13 9PL','NEWTON ABBOT','DEVON'

-- Answer: The highest-priced property transactions in 2018 were
-- heavily concentrated in the Other (O) category, accounting
-- for 15 of the 20 highest-value transactions (75%).

-- The highest transaction reached £53.5 million in London,
-- significantly exceeding the highest detached property
-- transaction of £2.2 million.

-- This suggests that unusually high-value transactions
-- within the Other category were a major factor behind
-- the substantial increase in average property prices
-- observed in 2018.

-- Compare 2017 and 2018 excluding Other properties
SELECT
    YEAR(date_of_transfer) AS Transaction_Year,
    COUNT(*) AS Total_Transactions,
    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price
FROM pp_clean
WHERE record_status <> 'D'
AND YEAR(date_of_transfer) IN (2017, 2018)
AND property_type <> 'O'
GROUP BY YEAR(date_of_transfer)
ORDER BY Transaction_Year;

-- '2017','43','£377,493.86'
'2018','40','£491,578.45'

-- Answer: After excluding the Other (O) property category,
-- average property prices still increased by approximately
-- 30.2%, from £377,493.86 in 2017 to £491,578.45 in 2018.

-- Transaction volumes decreased slightly from 43 to 40.

-- This suggests that the 2018 price increase was not
-- exclusively driven by unusually expensive Other category
-- transactions. However, the Other category significantly
-- amplified the overall increase due to several exceptionally
-- high-value transactions.

-- Compare average prices with and without Other properties
SELECT
    'All Property Types' AS Analysis,
    COUNT(*) AS Total_Transactions,
    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,
    CONCAT('£', FORMAT(MIN(price), 2)) AS Minimum_Price,
    CONCAT('£', FORMAT(MAX(price), 2)) AS Maximum_Price
FROM pp_clean
WHERE record_status <> 'D'
UNION ALL
SELECT
    'Excluding Other Properties' AS Analysis,
    COUNT(*) AS Total_Transactions,
    CONCAT('£', FORMAT(AVG(price), 2)) AS Average_Price,
    CONCAT('£', FORMAT(MIN(price), 2)) AS Minimum_Price,
    CONCAT('£', FORMAT(MAX(price), 2)) AS Maximum_Price
FROM pp_clean
WHERE record_status <> 'D'
AND property_type <> 'O';

-- 'All Property Types','96551','£414,105.16','£100.00','£250,900,000.00'
'Excluding Other Properties','90867','£362,306.26','£455.00','£36,000,000.00'

-- Answer: Including all property types, the average transaction
-- price was £414,105.16 across 96,551 transactions.

-- After excluding the Other (O) category, the average
-- decreased to £362,306.26, a reduction of approximately
-- 14.3%.

-- The maximum transaction value also decreased
-- significantly from £250.9 million to £36 million.

-- Although Other properties accounted for only
-- approximately 5.9% of transactions, they had a
-- noticeable influence on the overall average price.

-- This highlights how unusually high-value transactions
-- within the Other category can distort overall
-- property price averages.

-- Compare average and median property prices
WITH PriceComparison AS (
    SELECT
        'All Property Types' AS Analysis,
        price
    FROM pp_clean
    WHERE record_status <> 'D'
    UNION ALL
    SELECT
        'Excluding Other Properties' AS Analysis,
        price
    FROM pp_clean
    WHERE record_status <> 'D'
    AND property_type <> 'O'
),
RankedPrices AS (
    SELECT
        Analysis,
        price,
        ROW_NUMBER() OVER (
            PARTITION BY Analysis
            ORDER BY price
        ) AS row_num,
        COUNT(*) OVER (
            PARTITION BY Analysis
        ) AS total_rows
    FROM PriceComparison
)
SELECT
    Analysis,
    CONCAT(
        '£',
        FORMAT(AVG(price), 2)
    ) AS Median_Price
FROM RankedPrices
WHERE row_num IN (
    FLOOR((total_rows + 1) / 2),
    FLOOR((total_rows + 2) / 2)
)
GROUP BY Analysis;

-- 'All Property Types','£290,000.00'
'Excluding Other Properties','£289,500.00'

-- Answeer: Excluding Other properties reduced the average price
-- significantly, while the median remained almost unchanged.
-- This suggests that unusually expensive transactions in
-- the Other category inflated the overall average price.

-- Identify the earliest and latest transaction dates
SELECT
    MIN(date_of_transfer) AS Earliest_Transaction_Date,
    MAX(date_of_transfer) AS Latest_Transaction_Date,
    COUNT(*) AS Total_Transactions
FROM pp_clean
WHERE record_status <> 'D';

-- '1995-01-06 00:00:00','2026-09-30 00:00:00','96551'

-- Answer: The dataset contains 96,551 valid transactions,
-- covering the period from January 1995 to September 2026.

-- Review monthly transaction activity in recent years (2025 and 2026)
SELECT
    YEAR(date_of_transfer) AS Transaction_Year,
    MONTH(date_of_transfer) AS Transaction_Month,
    MONTHNAME(date_of_transfer) AS Month_Name,
    COUNT(*) AS Total_Transactions,
    CONCAT(
        '£',
        FORMAT(AVG(price), 2)
    ) AS Average_Price
FROM pp_clean
WHERE record_status <> 'D'
AND YEAR(date_of_transfer) IN (2025, 2026)
GROUP BY
    YEAR(date_of_transfer),
    MONTH(date_of_transfer),
    MONTHNAME(date_of_transfer)
ORDER BY
    Transaction_Year,
    Transaction_Month;

-- '2025','1','January','125','£1,230,095.48'
'2025','2','February','139','£714,780.84'
'2025','3','March','332','£514,941.73'
'2025','4','April','145','£966,547.24'
'2025','5','May','177','£522,757.14'
'2025','6','June','328','£586,679.18'
'2025','7','July','258','£574,825.43'
'2025','8','August','415','£522,638.87'
'2025','9','September','844','£562,072.62'
'2025','10','October','2350','£498,914.14'
'2025','11','November','6280','£445,481.25'
'2025','12','December','7950','£507,393.06'
'2026','1','January','2022','£425,479.97'
'2026','2','February','714','£571,344.71'
'2026','3','March','2301','£425,451.68'
'2026','4','April','6681','£435,392.45'
'2026','5','May','5403','£450,406.06'
'2026','6','June','2286','£448,700.25'
'2026','7','July','5278','£368,651.22'
'2026','8','August','28056','£354,124.47'
'2026','9','September','20219','£365,880.83'

-- Answer: Monthly transaction volumes varied significantly
-- throughout 2025 and 2026.

-- August 2026 recorded the highest volume, with
-- 28,056 transactions, while January 2025 recorded
-- only 125 transactions.

-- Average property prices also fluctuated, ranging
-- from £354,124.47 to £1,230,095.48.

-- Recent transaction volumes should be reviewed for
-- data completeness, as unusually large monthly
-- variations may reflect incomplete or irregular data.

-- Review quarterly transaction activity
SELECT
    YEAR(date_of_transfer) AS Transaction_Year,
    CONCAT(
        'Q',
        QUARTER(date_of_transfer)
    ) AS Transaction_Quarter,
    COUNT(*) AS Total_Transactions,
    CONCAT(
        '£',
        FORMAT(AVG(price), 2)
    ) AS Average_Price
FROM pp_clean
WHERE record_status <> 'D'
AND YEAR(date_of_transfer) IN (2024, 2025, 2026)
GROUP BY
    YEAR(date_of_transfer),
    CONCAT('Q', QUARTER(date_of_transfer))
ORDER BY
    Transaction_Year,
    Transaction_Quarter;

-- '2024','Q1','128','£1,440,277.91'
'2024','Q2','211','£513,392.79'
'2024','Q3','238','£572,354.92'
'2024','Q4','487','£614,517.77'
'2025','Q1','596','£711,538.80'
'2025','Q2','650','£654,012.51'
'2025','Q3','1517','£553,453.78'
'2025','Q4','16580','£482,740.97'
'2026','Q1','5037','£446,143.52'
'2026','Q2','14370','£443,154.47'
'2026','Q3','53553','£359,994.81'

-- Answer:
-- 1. Transaction volumes increased significantly, reaching 53,553 in Q3 2026.
-- 2. Average property prices generally declined over the period.
-- 3. Q4 2025 recorded a sharp increase in transaction volumes.
-- 4. Q1 2024 had an unusually high average price (£1.44 million).
-- Note: 2026 data is incomplete.

-- Review record status across recent years
SELECT
    YEAR(date_of_transfer) AS Transaction_Year,
    record_status,
    COUNT(*) AS Total_Records,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (
            PARTITION BY YEAR(date_of_transfer)
        ),
        2
    ) AS Percentage
FROM pp_clean
WHERE YEAR(date_of_transfer) IN (2024, 2025, 2026)
GROUP BY
    YEAR(date_of_transfer),
    record_status
ORDER BY
    Transaction_Year,
    record_status;

-- '2024','A','875','74.09'
'2024','C','189','16.00'
'2024','D','117','9.91'
'2025','A','18764','94.24'
'2025','C','579','2.91'
'2025','D','567','2.85'
'2026','A','72378','98.28'
'2026','C','582','0.79'
'2026','D','688','0.93'

-- Answer:
-- 1. Active records (A) increased from 74.09% in 2024 to 98.28% in 2026.
-- 2. Cancelled (C) and deleted (D) records declined significantly over the same period.
-- 3. The changing record-status distribution may contribute to unusual transaction patterns across years.
-- Note: Changes in record status should be considered when comparing annual transaction volumes.

-- Record status analysis (data-quality investigation).
SELECT
    record_status,
    COUNT(*) AS Total_Records,
    CONCAT(
        ROUND(
            COUNT(*) * 100.0 / 
            (SELECT COUNT(*) FROM pp_clean),
            2
        ),
        '%'
    ) AS Percentage
FROM pp_clean
GROUP BY record_status
ORDER BY Total_Records DESC;

-- 'A','93495','95.30'
'C','3056','3.12'
'D','1552','1.58'

-- A = Added record.
-- C = Changed record.
-- D = Deleted record.

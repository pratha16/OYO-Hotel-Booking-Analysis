-- creating a database
CREATE DATABASE oyo_sales;

-- use database
USE oyo_sales;

-- Importing data inside MySQL
/*
1. Right click on tables present within schemas
2. Select Table data import Wizard
3. Browse through files and select required files
4. Click Next --> until you see finish option --> Click Finish
*/ 

-- Let's show the data
SELECT * FROM oyo_sales;
SELECT * FROM oyo_city;

-- data understanding
DESCRIBE oyo_sales; -- we need to change the data type of check_in, check_out and date_of_booking
DESCRIBE oyo_city; -- no changes

-- update - oyo_sales --> "ï»¿booking_id" --> change name of the column --> This will be our primary key

-- CHECK FOR NULL AND DUPLICATE VALUES
SELECT * FROM oyo_sales
WHERE ï»¿booking_id IS NULL;

-- duplicate --> DUPLICATES ARE NOT PRESENT
SELECT ï»¿booking_id FROM oyo_sales
GROUP BY ï»¿booking_id
HAVING COUNT(*)>1;

-- Renaming of the data
ALTER TABLE oyo_sales
RENAME COLUMN ï»¿booking_id TO booking_id;

ALTER TABLE oyo_city
RENAME COLUMN  ï»¿hotel_id TO hotel_id;

-- format correction
SET SQL_SAFE_UPDATES=0;

-- COLUMN CHECK_IN
SELECT CHECK_IN FROM OYO_SALES;

-- UPDATE DATE INSIDE CHECK_IN CORRECTLY
UPDATE OYO_SALES
SET check_in = str_to_date(CHECK_IN, "%m/%d/%Y");

-- LET'S UPDATE DATA TYPE
ALTER TABLE OYO_SALES
MODIFY COLUMN check_out DATE;

-- UPDATE DATE INSIDE CHECK_out CORRECTLY
UPDATE OYO_SALES
SET check_out = str_to_date(CHECK_out, "%m/%d/%Y");

-- LET'S UPDATE DATA TYPE
ALTER TABLE OYO_SALES
MODIFY COLUMN check_out DATE;

-- UPDATE DATE INSIDE date_of_booking CORRECTLY
UPDATE OYO_SALES
SET date_of_booking = str_to_date(date_of_booking, "%m/%d/%Y");

-- LET'S UPDATE DATA TYPE
ALTER TABLE OYO_SALES
MODIFY COLUMN date_of_booking DATE;


-- ==============================================================================================================================
-- Data Analysis: - 

-- KPIs:- Key Performance Indicators
/* Create a viewfor KPIs of oyo_sales.
Sales View:- Number of customers | Maximum Sales | Minimum sales | Maximum discount | minimum discount | 
Total no. of rooms | Average sales | average discount
Date View:-  Min(check_in) | Max(check_in) |
Min(check_out) | Max(check_out) | Min(date_of_booking) | Max(date_of_booking) 
*/

-- Sales view
CREATE VIEW sales_view AS
    SELECT 
        COUNT(*) AS number_of_customers,
        MAX(amount) AS maximum_sales,
        MIN(amount) AS minimum_sales,
        MAX(discount) AS maximum_discount,
        MIN(discount) AS minimum_discount,
        SUM(no_of_rooms) AS total_no_of_rooms,
        AVG(amount) AS average_sales,
        AVG(discount) AS average_discount
    FROM
        oyo_sales;
        
SELECT * FROM sales_view;

use oyo_sales;
-- Date view
CREATE VIEW date_view AS
    SELECT 
        MIN(check_in) AS first_check_in,
        MAX(check_in) AS last_check_in,
        MIN(check_out) AS first_check_out,
        MAX(check_out) AS last_check_out,
        MIN(date_of_booking) AS first_date_of_booking,
        MAX(date_of_booking) AS last_date_of_booking
    FROM
        oyo_sales;
 
 SELECT * FROM date_view;
 
 SELECT * FROM oyo_city;
 
-- City becomes Fact Table
-- FACT TABLE IS AND ALWAYS WILL BE SALES AS IT HAS MOST NUMERICAL VALUES

ALTER TABLE OYO_CITY
ADD constraint PRIMARY KEY(HOTEL_ID);

ALTER TABLE OYO_SALES
ADD CONSTRAINT PRIMARY KEY(BOOKING_ID);

ALTER TABLE OYO_SALES
ADD constraint FOREIGN KEY(HOTEL_ID)
REFERENCES OYO_CITY(HOTEL_ID);

-- MONTH WISE SALES
SELECT monthname(CHECK_IN) AS MONTH_OF_STAY, SUM(AMOUNT-DISCOUNT) AS ACTUAL_SALES 
FROM OYO_SALES
WHERE STATUS="STAYED"
GROUP BY MONTH_OF_STAY
ORDER BY ACTUAL_SALES DESC;

-- CANCELLATION RATE
-- CR=CANCELLED/TOTAL*100

SELECT ((SELECT COUNT(STATUS) FROM OYO_SALES WHERE STATUS="CANCELLED")/COUNT(*))*100 AS CR
FROM OYO_SALES;

-- CITY WISE AVG BOOKING RATE

SELECT * FROM OYO_SALES;

SELECT 
    H.CITY,
    ROUND(SUM(S.STATUS = 'STAYED') * 100.0 / COUNT(S.BOOKING_ID), 2) AS booking_rate
FROM OYO_SALES S
JOIN OYO_CITY H
    ON S.HOTEL_ID = H.HOTEL_ID
GROUP BY H.CITY;

-- TOTAL NO OF HOTELS IN EACH CITY
SELECT CITY,COUNT(HOTEL_ID) AS TOTAL_HOTELS
FROM OYO_CITY
GROUP BY CITY;

-- most loyal customer
SELECT DISTINCT CITY, SUM(AMOUNT-DISCOUNT) AMOUNT_PAID
FROM OYO_SALES S
JOIN OYO_CITY C
ON S.HOTEL_ID=C.HOTEL_ID
WHERE CUSTOMER_ID=(SELECT CUSTOMER_ID FROM OYO_SALES GROUP BY CUSTOMER_ID ORDER BY COUNT(CUSTOMER_ID) DESC LIMIT 1)
GROUP BY CITY;



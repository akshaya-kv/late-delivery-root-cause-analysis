-- Late Delivery project: build the clean table, then answer the business questions

USE DataCoDB;

-- Drop the table if it already exists, so this file can be run again
IF OBJECT_ID('orders_clean') IS NOT NULL
    DROP TABLE orders_clean;

-- PART 1: BUILD THE CLEAN TABLE
-- Keep only the needed columns, remove cancelled shipments
SELECT
    Order_Id,
    Order_Item_Id,
    order_date_DateOrders AS order_date,
    shipping_date_DateOrders AS shipping_date,
    YEAR(order_date_DateOrders) AS order_year,
    MONTH(order_date_DateOrders) AS order_month,
    Shipping_Mode,
    Market,
    Order_Region,
    Order_Country,
    Category_Name,
    Department_Name,
    Customer_Segment,
    Order_Status,
    Delivery_Status,
    Late_delivery_risk AS late_flag,
    Days_for_shipping_real AS days_real,
    Days_for_shipment_scheduled AS days_scheduled,
    Days_for_shipping_real * 1 - Days_for_shipment_scheduled AS days_late,
    Order_Item_Quantity AS quantity,
    ROUND(Sales, 2) AS sales,
    ROUND(Order_Item_Discount, 2) AS discount_amount,
    ROUND(Order_Item_Discount_Rate, 2) AS discount_rate,
    ROUND(Order_Item_Total, 2) AS item_total,
    ROUND(Order_Profit_Per_Order, 2) AS profit
INTO orders_clean
FROM raw_orders
WHERE Delivery_Status <> 'Shipping canceled';

-- Check 1: row count (expect 172765)
SELECT COUNT(*) AS clean_rows
FROM orders_clean;

-- Check 2: overall late rate (expect 57.29)
SELECT COUNT(*) AS total_rows,
       SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) AS late_rows,
       ROUND(100.0 * SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_pct
FROM orders_clean;

-- Check 3: late flag matches days_late
SELECT late_flag,
       SUM(CASE WHEN days_late > 0 THEN 1 ELSE 0 END) AS days_late_positive,
       SUM(CASE WHEN days_late <= 0 THEN 1 ELSE 0 END) AS days_late_zero_or_less
FROM orders_clean
GROUP BY late_flag;

-- PART 2: REMOVE EXTRA SPACES IN TEXT

-- Find text columns with extra spaces
SELECT 'Order_Region' AS column_name, COUNT(*) AS rows_with_spaces
FROM orders_clean
WHERE DATALENGTH(Order_Region) <> DATALENGTH(LTRIM(RTRIM(Order_Region)))
UNION ALL
SELECT 'Category_Name', COUNT(*)
FROM orders_clean
WHERE DATALENGTH(Category_Name) <> DATALENGTH(LTRIM(RTRIM(Category_Name)))
UNION ALL
SELECT 'Shipping_Mode', COUNT(*)
FROM orders_clean
WHERE DATALENGTH(Shipping_Mode) <> DATALENGTH(LTRIM(RTRIM(Shipping_Mode)))
UNION ALL
SELECT 'Market', COUNT(*)
FROM orders_clean
WHERE DATALENGTH(Market) <> DATALENGTH(LTRIM(RTRIM(Market)))
UNION ALL
SELECT 'Order_Country', COUNT(*)
FROM orders_clean
WHERE DATALENGTH(Order_Country) <> DATALENGTH(LTRIM(RTRIM(Order_Country)));

-- Fix region names
UPDATE orders_clean
SET Order_Region = REPLACE(LTRIM(RTRIM(Order_Region)), '  ', ' ');

-- Check the USA region names look right
SELECT DISTINCT Order_Region
FROM orders_clean
WHERE Order_Region LIKE '%USA%';

-- Fix category names
UPDATE orders_clean
SET Category_Name = REPLACE(LTRIM(RTRIM(Category_Name)), '  ', ' ');

-- Both columns should now show 0
SELECT
    SUM(CASE WHEN DATALENGTH(Order_Region) <> DATALENGTH(LTRIM(RTRIM(Order_Region))) THEN 1 ELSE 0 END) AS region_with_spaces,
    SUM(CASE WHEN DATALENGTH(Category_Name) <> DATALENGTH(LTRIM(RTRIM(Category_Name))) THEN 1 ELSE 0 END) AS category_with_spaces
FROM orders_clean;

-- PART 3: ANALYSIS

-- Late rate by shipping mode
SELECT
    Shipping_Mode,
    COUNT(*) AS total_items,
    SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) AS late_items,
    ROUND(100.0 * SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_pct,
    ROUND(AVG(days_scheduled * 1.0), 2) AS avg_days_scheduled,
    ROUND(AVG(days_real * 1.0), 2) AS avg_days_real
FROM orders_clean
GROUP BY Shipping_Mode
ORDER BY late_pct DESC;

-- Late rate by region
SELECT
    Order_Region,
    COUNT(*) AS total_items,
    SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) AS late_items,
    ROUND(100.0 * SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_pct
FROM orders_clean
GROUP BY Order_Region
ORDER BY late_pct DESC;

-- Late rate by category
SELECT
    Category_Name,
    COUNT(*) AS total_items,
    SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) AS late_items,
    ROUND(100.0 * SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_pct
FROM orders_clean
GROUP BY Category_Name
ORDER BY late_pct DESC;

-- Profit and loss, late vs on time
SELECT
    late_flag,
    COUNT(*) AS items,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS avg_profit_per_item,
    ROUND(AVG(discount_rate), 4) AS avg_discount_rate,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_making_items,
    ROUND(SUM(CASE WHEN profit < 0 THEN profit ELSE 0 END), 2) AS total_loss
FROM orders_clean
GROUP BY late_flag;

-- Profit and loss by shipping mode
SELECT
    Shipping_Mode,
    COUNT(*) AS items,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS avg_profit_per_item,
    ROUND(AVG(discount_rate), 4) AS avg_discount_rate,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_making_items,
    ROUND(SUM(CASE WHEN profit < 0 THEN profit ELSE 0 END), 2) AS total_loss
FROM orders_clean
GROUP BY Shipping_Mode
ORDER BY total_profit DESC;

-- How many days late, by shipping mode
SELECT
    Shipping_Mode,
    days_late,
    COUNT(*) AS late_items
FROM orders_clean
WHERE late_flag = 1
GROUP BY Shipping_Mode, days_late
ORDER BY Shipping_Mode, days_late;

-- What-if: First Class promise 1 to 2 days, Second Class promise 2 to 4 days
SELECT
    COUNT(*) AS total_items,
    SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) AS late_now,
    SUM(CASE WHEN late_flag = 1
             AND Shipping_Mode <> 'First Class'
             THEN 1 ELSE 0 END) AS late_after_fix1,
    SUM(CASE WHEN late_flag = 1
             AND Shipping_Mode <> 'First Class'
             AND NOT (Shipping_Mode = 'Second Class' AND days_late <= 2)
             THEN 1 ELSE 0 END) AS late_after_fix1_and_fix2
FROM orders_clean;

-- Late rate by month
SELECT
    order_year,
    order_month,
    COUNT(*) AS total_items,
    SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) AS late_items,
    ROUND(100.0 * SUM(CASE WHEN late_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_pct
FROM orders_clean
GROUP BY order_year, order_month
ORDER BY order_year, order_month;

-- Profit and loss share by discount rate
SELECT
    discount_rate,
    COUNT(*) AS items,
    ROUND(AVG(profit), 2) AS avg_profit_per_item,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_making_items,
    ROUND(100.0 * SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS loss_pct
FROM orders_clean
GROUP BY discount_rate
ORDER BY discount_rate;

-- Loss by category
SELECT
    Category_Name,
    COUNT(*) AS items,
    SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_making_items,
    ROUND(100.0 * SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS loss_pct,
    ROUND(SUM(CASE WHEN profit < 0 THEN profit ELSE 0 END), 2) AS total_loss,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders_clean
GROUP BY Category_Name
ORDER BY total_loss;

-- Total discount given, late vs on time
SELECT
    late_flag,
    COUNT(*) AS items,
    ROUND(SUM(discount_amount), 2) AS total_discount_given,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(100.0 * SUM(discount_amount) / SUM(sales), 2) AS discount_pct_of_sales
FROM orders_clean
GROUP BY late_flag;
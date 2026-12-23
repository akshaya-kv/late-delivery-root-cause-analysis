-- Setup
USE DataCoDB;

-- Checking Number of rows
SELECT COUNT(*) AS total_rows
FROM raw_orders;

-- During importing of data some column names are changed .so using this command to check column names
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'raw_orders';

-- First look at the key columns
SELECT TOP 10
    Order_Id,
    Shipping_Mode,
    Order_Region,
    Category_Name,
    Late_delivery_risk,
    Delivery_Status,
    Order_Item_Discount,
    Order_Profit_Per_Order
FROM raw_orders;

-- Rows vs distinct orders (each row is one order item)
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT Order_Id) AS distinct_orders
FROM raw_orders;

-- Late flag split
SELECT Late_delivery_risk,
       COUNT(*) AS rows_count
FROM raw_orders
GROUP BY Late_delivery_risk;

-- Delivery status split (matches the late flag exactly)
SELECT Delivery_Status,
       COUNT(*) AS rows_count
FROM raw_orders
GROUP BY Delivery_Status
ORDER BY rows_count DESC;

-- Order status split
SELECT Order_Status,
       COUNT(*) AS rows_count
FROM raw_orders
GROUP BY Order_Status
ORDER BY rows_count DESC;

-- Shipping modes
SELECT Shipping_Mode,
       COUNT(*) AS rows_count
FROM raw_orders
GROUP BY Shipping_Mode
ORDER BY rows_count DESC;

-- Duplicate check on order items (both numbers should match)
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT Order_Item_Id) AS distinct_items
FROM raw_orders;

-- Blank text in key text columns
SELECT
    SUM(CASE WHEN Shipping_Mode IS NULL OR Shipping_Mode = '' THEN 1 ELSE 0 END) AS blank_shipping_mode,
    SUM(CASE WHEN Order_Region IS NULL OR Order_Region = '' THEN 1 ELSE 0 END) AS blank_region,
    SUM(CASE WHEN Category_Name IS NULL OR Category_Name = '' THEN 1 ELSE 0 END) AS blank_category
FROM raw_orders;

-- NULLs in the number columns (these are float, so '' would read as 0)
SELECT
    SUM(CASE WHEN Order_Item_Discount IS NULL THEN 1 ELSE 0 END) AS discount_null,
    SUM(CASE WHEN Order_Profit_Per_Order IS NULL THEN 1 ELSE 0 END) AS profit_null
FROM raw_orders;

-- Cancelled shipments are exactly CANCELED + SUSPECTED_FRAUD orders
SELECT Order_Status,
       COUNT(*) AS rows_count
FROM raw_orders
WHERE Delivery_Status = 'Shipping canceled'
GROUP BY Order_Status;

-- Zero profit rows are real values, not missing data
SELECT TOP 10
    Order_Id,
    Sales,
    Order_Item_Total,
    Order_Item_Discount,
    Order_Profit_Per_Order,
    Benefit_per_order
FROM raw_orders
WHERE Order_Profit_Per_Order = 0;

-- Zero discount rows are real values (no discount given)
SELECT TOP 10
    Order_Id,
    Sales,
    Order_Item_Product_Price,
    Order_Item_Discount,
    Order_Item_Discount_Rate,
    Order_Item_Total
FROM raw_orders
WHERE Order_Item_Discount = 0;

-- Data types of the key columns
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'raw_orders'
AND COLUMN_NAME IN (
    'Order_Id', 'order_date_DateOrders', 'shipping_date_DateOrders',
    'Days_for_shipping_real', 'Days_for_shipment_scheduled',
    'Late_delivery_risk', 'Sales', 'Order_Item_Discount',
    'Order_Item_Discount_Rate', 'Order_Item_Total',
    'Order_Profit_Per_Order', 'Order_Item_Quantity'
);

-- Date and days columns
SELECT TOP 10
    order_date_DateOrders,
    shipping_date_DateOrders,
    Days_for_shipping_real,
    Days_for_shipment_scheduled,
    Delivery_Status
FROM raw_orders;

-- Count of zero discount and zero profit rows (expect 10028 and 1177)
SELECT
    SUM(CASE WHEN Order_Item_Discount = 0 THEN 1 ELSE 0 END) AS zero_discount,
    SUM(CASE WHEN Order_Profit_Per_Order = 0 THEN 1 ELSE 0 END) AS zero_profit
FROM raw_orders;
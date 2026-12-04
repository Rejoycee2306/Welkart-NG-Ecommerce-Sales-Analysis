CREATE DATABASE wellkart_db;
USE wellkart_db;
-- Created staging tables
CREATE TABLE customers AS SELECT * FROM wellkart_customers;
CREATE TABLE items AS SELECT * FROM wellkart_order_items;
CREATE TABLE orders AS SELECT * FROM wellkart_orders;
CREATE TABLE products AS SELECT * FROM wellkart_products;

-- ------------------------------------Data Cleaning-----------------------------------------------------
-- quick validation and row counts
SELECT COUNT(*) FROM customers;
SELECT COUNT(DISTINCT customer_id) FROM customers;
SELECT COUNT(*) FROM items;
SELECT COUNT(DISTINCT order_item_id) FROM items;
SELECT COUNT(*) FROM orders;
SELECT COUNT(DISTINCT order_id) FROM orders;
SELECT COUNT(*) FROM products;
SELECT COUNT(DISTINCT product_id) FROM products;
SELECT COUNT(DISTINCT category) as category FROM products;
SELECT COUNT(DISTINCT state) FROM customers;
-- ---------------------checking for text inconsistency 
SELECT DISTINCT category as category FROM products;
SELECT DISTINCT state FROM customers;
SELECT DISTINCT delivery_state FROM orders;
SELECT DISTINCT acquisition_channel FROM customers; -- contain blank rows
SELECT DISTINCT order_status FROM orders;

-- For customers table
UPDATE customers
SET state = TRIM(state),
	acquisition_channel = TRIM(acquisition_channel);
SELECT * FROM customers
WHERE acquisition_channel = '';
UPDATE customers
SET	acquisition_channel = NULLIF(acquisition_channel, '');
SELECT * FROM customers
WHERE acquisition_channel IS NULL;
ALTER TABLE customers
MODIFY COLUMN customer_id VARCHAR(10),
MODIFY COLUMN signup_date DATE,
MODIFY COLUMN state VARCHAR(10),
MODIFY COLUMN acquisition_channel VARCHAR(30);
SELECT * FROM customers
WHERE signup_date < 2025-01-01 AND signup_date >= 2026-10-01; -- dates fall between jan 2025 and sep 2026
SELECT * FROM (
		SELECT customer_id, signup_date, state, acquisition_channel,
        ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY customer_id) rn
        FROM customers
)t WHERE rn > 1;

-- products
SELECT DISTINCT category
FROM products;
SELECT * FROM products
WHERE unit_cost <= 0 OR list_price <=0;

SELECT category, COUNT(*)
FROM products
GROUP BY category;
ALTER TABLE products
MODIFY COLUMN product_id VARCHAR(10),
MODIFY COLUMN product_name VARCHAR(30),
MODIFY COLUMN category VARCHAR(30);
SELECT * FROM (
		SELECT product_id, product_name, category, unit_cost, list_price,
        ROW_NUMBER() OVER(PARTITION BY product_id ORDER BY product_id) rn
        FROM products
)t WHERE rn > 1;

-- orders
UPDATE orders
SET delivery_state = TRIM(delivery_state),
	payment_method = TRIM(payment_method),
    order_status = TRIM(order_status);
SELECT DISTINCT delivery_state FROM orders; -- has both FCT and Abuja, use one - FCT
SELECT delivery_state, COUNT(*)
FROM orders
GROUP BY delivery_state;
UPDATE orders
SET delivery_state = 'FCT'
WHERE delivery_state = 'Abuja';
SELECT payment_method, COUNT(*)
FROM orders
GROUP BY payment_method;
UPDATE orders
SET payment_method = 'Pay on Delivery'
WHERE payment_method = 'POD';
SELECT order_status, COUNT(*)
FROM orders
GROUP BY order_status;

SELECT DISTINCT customer_id FROM orders;
SELECT MIN(order_date), MAX(order_date) FROM orders; -- 2025-01-03 and 2026-09-30,all dates fall within jan 2025 and sep 2026
SELECT c.customer_id, order_id, signup_date, order_date
FROM orders o 
JOIN customers c 
	ON o.customer_id = c.customer_id
WHERE order_date < signup_date;

SELECT * FROM orders
WHERE delivery_days IS NULL AND order_status IN ('Delivered', 'Returned', 'Failed Delivery');
SELECT * FROM orders
WHERE delivery_days = '';
UPDATE orders
SET delivery_days = NULLIF(delivery_days, '');
UPDATE orders
SET delivery_state = 'FCT'
WHERE delivery_state = 'fct';
UPDATE orders
SET delivery_state = 'Lagos'
WHERE delivery_state = 'LAGOS';
UPDATE customers
SET state = 'Oyo'
WHERE state = 'OYO';
UPDATE customers
SET state = 'Borno'
WHERE state = 'BORNO';
UPDATE customers
SET state = 'Anambra'
WHERE state = 'ANAMBRA';

SELECT * FROM orders
WHERE delivery_days IS NULL;
SELECT * FROM orders
WHERE delivery_days IS NULL AND order_status = 'Cancelled';
SELECT DISTINCT delivery_days FROM orders;
ALTER TABLE orders
MODIFY COLUMN order_id VARCHAR(10),
MODIFY COLUMN customer_id VARCHAR(10),
MODIFY COLUMN order_date DATE,
MODIFY COLUMN delivery_state VARCHAR(10),
MODIFY COLUMN payment_method VARCHAR(15),
MODIFY COLUMN order_status VARCHAR(15),
MODIFY COLUMN delivery_days INT;
SELECT * FROM orders
WHERE delivery_days IS NULL AND order_status = 'Delivered';
ALTER TABLE orders
ADD COLUMN delivery_days_status VARCHAR(30);
UPDATE orders
SET delivery_days_status = CASE 
	WHEN delivery_days IS NOT NULL THEN 'Recorded delivery days' 
	WHEN order_status = 'Cancelled' THEN 'Cancelled/No days'
	ELSE 'Missing delivery days' END;
SELECT * FROM orders
WHERE discount_pct =0;
SELECT MAX(discount_pct) FROM orders;
SELECT * FROM orders
WHERE shipping_fee <=0;
SELECT Min(shipping_fee), Max(shipping_fee) FROM orders;
SELECT * FROM (
		SELECT order_id, customer_id, order_date, order_status, delivery_days, delivery_state,
        ROW_NUMBER() OVER(PARTITION BY order_id, customer_id, order_date ORDER BY order_id) rn
        FROM orders
)t WHERE rn > 1;
ALTER TABLE orders 
ADD COLUMN row_id INT AUTO_INCREMENT PRIMARY KEY;
CREATE TABLE orders_duplicates AS
SELECT * FROM (
		SELECT *,
        ROW_NUMBER() OVER(PARTITION BY order_id, customer_id, order_date ORDER BY order_id) rn
        FROM orders
)t WHERE rn > 1;
DELETE FROM orders
WHERE row_id IN (SELECT row_id FROM orders_duplicates);
SELECT COUNT(*) FROM orders;
SELECT COUNT(DISTINCT order_id) FROM orders;
ALTER TABLE orders
ADD COLUMN discount DECIMAL(5,2);
UPDATE orders
SET discount = ROUND(discount_pct/100,2);

-- items
ALTER TABLE items
MODIFY COLUMN order_item_id VARCHAR(10),
MODIFY COLUMN order_id VARCHAR(10),
MODIFY COLUMN product_id VARCHAR(10);
SELECT * FROM items
WHERE quantity <=0;
SELECT * FROM items
WHERE unit_price <=0;
SELECT MIN(unit_price), max(unit_price) FROM items;
SELECT * FROM (
		SELECT *,
        ROW_NUMBER() OVER(PARTITION BY order_item_id ORDER BY order_item_id)rn
        FROM items
)t WHERE rn > 1;

-- checking for orphan keys
SELECT customer_id FROM orders
WHERE customer_id NOT IN (SELECT customer_id FROM customers);
SELECT product_id FROM items
WHERE product_id NOT IN (SELECT product_id FROM products);
SELECT order_id FROM items
WHERE order_id NOT IN (SELECT order_id FROM orders);


-- -----------------------------------------------Analysis-----------------------------------------------------
-- 1. **Growth:** How have orders, revenue and average order value (AOV) moved from Jan 2025 to Sep 2026? 
-- Which categories and states drive the growth?
SELECT MIN(order_date), max(order_date) FROM orders;

SELECT 
	COUNT(DISTINCT o.order_id) AS total_orders,
	SUM(quantity * unit_price * (1 - discount)) AS Revenue,
	ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
FROM orders o 
LEFT JOIN items i 
	USING (order_id)
WHERE order_status = 'Delivered';

-- monthly trend
WITH monthly_sales AS (
	SELECT 
		DATE_FORMAT(order_date, '%Y-%m') AS YearMonth,
		COUNT(DISTINCT o.order_id) AS total_orders,
		ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
		ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
	FROM orders o 
	LEFT JOIN items i 
		USING (order_id)
	WHERE order_status = 'Delivered'
	GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT YearMonth, total_orders, Revenue, AOV,
    Revenue - LAG(Revenue) OVER(ORDER BY YearMonth) AS MoM_Revenue,
    ROUND((Revenue - LAG(Revenue) OVER(ORDER BY YearMonth))/LAG(Revenue) OVER(ORDER BY YearMonth) *100, 2) AS mom_Revenue_pct,
    AOV - LAG(AOV) OVER(ORDER BY YearMonth) AS MoM_AOV
FROM monthly_sales
GROUP BY YearMonth
ORDER BY YearMonth;

WITH yearly_sales AS (
	SELECT 
		YEAR(order_date) AS Year,
		COUNT(DISTINCT o.order_id) AS total_orders,
		ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
		ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
	FROM orders o 
	LEFT JOIN items i 
		USING (order_id)
	WHERE order_status = 'Delivered'
	GROUP BY Year
)
SELECT Year, total_orders, Revenue, AOV,
	ROUND((Revenue - LAG(Revenue) OVER(ORDER BY YEAR))/LAG(Revenue) OVER(ORDER BY YEAR) * 100, 2) AS 'YoY_%'
FROM yearly_sales
GROUP BY Year;


-- which category drive growth?
SELECT 
	DATE_FORMAT(order_date, '%Y-%m') AS YearMonth,
    p.category, 
	COUNT(DISTINCT o.order_id) AS total_orders,
	ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
	ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
FROM orders o 
LEFT JOIN items i 
	USING (order_id)
LEFT JOIN products p 
	USING (product_id)
WHERE order_status = 'Delivered'
GROUP BY YearMonth, p.category
ORDER BY YearMonth;

SELECT 
    p.category, 
	COUNT(DISTINCT o.order_id) AS total_orders,
	ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
	ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
FROM orders o 
LEFT JOIN items i 
	USING (order_id)
LEFT JOIN products p 
	USING (product_id)
WHERE order_status = 'Delivered'
GROUP BY p.category
ORDER BY Revenue desc;

-- which states drive growth?
SELECT 
	DATE_FORMAT(order_date, '%Y-%m') AS YearMonth,
    c.state, 
	COUNT(DISTINCT o.order_id) AS total_orders,
	ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
	ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
FROM orders o 
LEFT JOIN items i 
	USING (order_id)
LEFT JOIN customers c 
	USING (customer_id)
WHERE order_status = 'Delivered'
GROUP BY YearMonth, c.state
ORDER BY YearMonth;		

SELECT 
    c.state, 
	COUNT(DISTINCT o.order_id) AS total_orders,
	ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
	ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
FROM orders o 
LEFT JOIN items i 
	USING (order_id)
LEFT JOIN customers c 
	USING (customer_id)
WHERE order_status = 'Delivered'
GROUP BY c.state
ORDER BY Revenue desc;

-- growth share
WITH share AS (
	SELECT p.category,
		SUM(CASE WHEN YEAR(order_date) = 2025 THEN quantity * unit_price * (1 - discount) END) AS rev_2025,
		SUM(CASE WHEN YEAR(order_date) = 2026 THEN quantity * unit_price * (1 - discount) END) AS rev_2026
    FROM orders o 
    JOIN items i 
		USING (order_id)
	JOIN products p 
		USING (product_id)
	WHERE order_status = 'Delivered' AND MONTH(order_date) <= 9
	GROUP BY p.category
)
SELECT category,
	ROUND(rev_2025) AS Revenue_2025,
    ROUND(rev_2026) AS Revenue_2026,
    ROUND(rev_2026 - rev_2025) AS growth,
    ROUND((rev_2026 - rev_2025) / rev_2025 * 100, 1) AS growth_pct,
    ROUND((rev_2026 - rev_2025) / (SUM(rev_2026) OVER() - SUM(rev_2025) OVER()) * 100, 1) AS share_of_growth_pct
FROM share
ORDER BY growth DESC;

WITH share AS (
	SELECT c.state,
		SUM(CASE WHEN YEAR(order_date) = 2025 THEN quantity * unit_price * (1 - discount) END) AS rev_2025,
		SUM(CASE WHEN YEAR(order_date) = 2026 THEN quantity * unit_price * (1 - discount) END) AS rev_2026
    FROM orders o 
    JOIN items i 
		USING (order_id)
	JOIN customers c 
		USING (customer_id)
	WHERE order_status = 'Delivered' AND MONTH(order_date) <= 9
	GROUP BY c.state
)
SELECT state,
	ROUND(rev_2025) AS Revenue_2025,
    ROUND(rev_2026) AS Revenue_2026,
    ROUND(rev_2026 - rev_2025) AS growth,
    ROUND((rev_2026 - rev_2025) / rev_2025 * 100, 1) AS growth_pct,
    ROUND((rev_2026 - rev_2025) / (SUM(rev_2026) OVER() - SUM(rev_2025) OVER()) * 100, 1) AS share_of_growth_pct
FROM share
ORDER BY growth DESC;

-- is discount affecting sales?
SELECT 
	DATE_FORMAT(order_date, '%Y-%m') AS YearMonth,
    ROUND(AVG(discount), 2) AS avg_discount,
	COUNT(DISTINCT o.order_id) AS total_orders,
	ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
	ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
FROM orders o 
LEFT JOIN items i 
	USING (order_id)
WHERE order_status = 'Delivered'
GROUP BY YearMonth
ORDER BY YearMonth;

SELECT 
    ROUND(AVG(discount), 2) AS avg_discount,
	COUNT(DISTINCT o.order_id) AS total_orders,
	ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
	ROUND(SUM(quantity * unit_price * (1 - discount))/COUNT(DISTINCT order_id), 2) AS AOV
FROM orders o 
LEFT JOIN items i 
	USING (order_id)
WHERE order_status = 'Delivered';

-- 2. **Profitability:** What is our gross margin over time and by category? 
-- Is margin falling, and if so, what is causing it?
SELECT 
	ROUND(SUM(i.quantity * unit_price * (1 - discount)), 2) AS Revenue,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.unit_cost * i.quantity), 2) AS total_cost,
    ROUND(AVG(discount), 2) AS avg_discount,
    ROUND(SUM(i.quantity * unit_price * (1 - discount))/ COUNT(DISTINCT o.order_id), 2) AS AOV,
    ROUND(SUM(i.quantity * unit_price * (1 - discount)) - SUM(unit_cost * i.quantity), 2) AS Profit,
    ROUND((SUM(i.quantity * unit_price * (1 - discount)) - SUM(unit_cost * i.quantity))/ 
			SUM(i.quantity * unit_price * (1 - discount)) * 100 , 2)AS profit_margin_pct
FROM orders o 
LEFT JOIN items i 
	USING (order_id) 
LEFT JOIN products p
	USING (product_id)
WHERE order_status = 'Delivered';

WITH monthly_profit AS (
SELECT 
	DATE_FORMAT(o.order_date, '%Y-%m') AS YearMonth,
    ROUND(AVG(discount), 2) AS avg_discount,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(i.quantity * unit_price * (1 - discount)), 2) AS Revenue,
    ROUND(SUM(i.quantity * unit_price * (1 - discount))/ COUNT(DISTINCT o.order_id), 2) AS AOV,
    ROUND(SUM(p.unit_cost * i.quantity), 2) AS total_cost,
    ROUND(SUM(i.quantity * unit_price * (1 - discount)) - SUM(unit_cost * i.quantity), 2) AS Profit,
    ROUND((SUM(i.quantity * unit_price * (1 - discount)) - SUM(unit_cost * i.quantity))/ 
			SUM(i.quantity * unit_price * (1 - discount)) * 100 , 2)AS profit_margin_pct
FROM orders o 
LEFT JOIN items i 
	USING (order_id)
LEFT JOIN products p 
	USING (product_id)
WHERE order_status = 'Delivered'
GROUP BY YearMonth
ORDER BY YearMonth
) 
SELECT YearMonth, avg_discount, total_orders,Revenue, AOV, total_cost, profit, profit_margin_pct,
		Profit - LAG(Profit) OVER (ORDER BY YearMonth) AS mom_profit,
        ROUND((Profit - LAG(Profit) OVER (ORDER BY YearMonth))/LAG(Profit) OVER (ORDER BY YearMonth)* 100, 2) AS mom_profit_pct
FROM monthly_profit
ORDER BY YearMonth;

SELECT 
	p.category,
	ROUND(SUM(i.quantity * unit_price * (1 - discount)), 2) AS Revenue,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.unit_cost * i.quantity), 2) AS total_cost,
    ROUND(AVG(discount), 2) AS avg_discount,
    ROUND(SUM(i.quantity * unit_price * (1 - discount))/ COUNT(DISTINCT o.order_id), 2) AS AOV,
    ROUND(SUM(i.quantity * unit_price * (1 - discount)) - SUM(unit_cost * i.quantity), 2) AS Profit,
    ROUND((SUM(i.quantity * unit_price * (1 - discount)) - SUM(unit_cost * i.quantity))/ 
			SUM(i.quantity * unit_price * (1 - discount)) * 100 , 2) AS profit_margin_pct
FROM orders o 
LEFT JOIN items i 
	USING (order_id) 
LEFT JOIN products p
	USING (product_id)
WHERE order_status = 'Delivered'
GROUP BY p.category
ORDER BY Profit desc;

-- 3. **Discounting:** Are our promotions earning their keep? 
-- Compare revenue and margin during and outside campaign periods.
-- See above queries. Discount is affecting sales and profit margins, even though order volume is increasing. 
-- Customers pay less per order and order more (High order volume but less AOV). 

SELECT
	ROUND(AVG(discount), 2) AS avg_discount,
	ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS delivered_pct,
	ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS cancelled_pct,
	ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct,
	ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct
FROM orders o;

SELECT product_name,
	AVG(discount) AS avg_discount,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS delivered_pct,
	ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS cancelled_pct,
	ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct,
	ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct
FROM products p 
LEFT JOIN items i  
	USING (product_id)
LEFT JOIN orders o 
	USING (order_id)
GROUP BY product_name;

WITH discount AS (
	SELECT o.order_id, i.quantity, i.unit_price, o.discount, p.unit_cost, o.order_status, o.discount_pct,
		CASE WHEN discount_pct = 0 THEN '0%'
			WHEN discount_pct >0 AND discount_pct <= 10 THEN '1-10%'
			WHEN discount_pct >10 AND discount_pct <= 20 THEN '11-20%'
			WHEN discount_pct >20 AND discount_pct <= 30 THEN '21-30%'
			ELSE '30%+' END AS discount_group
	FROM orders o 
    LEFT JOIN items i
		USING (order_id)
	LEFT JOIN products p
		USING (product_id)
)
SELECT discount_group,
	COUNT(DISTINCT order_id) AS orders,
	ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct,
    ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct
FROM discount
GROUP BY discount_group;

WITH discount AS (
	SELECT o.order_id, i.quantity, i.unit_price, o.discount, p.unit_cost, o.order_status, o.discount_pct,
		CASE WHEN discount_pct = 0 THEN '0%'
			WHEN discount_pct >0 AND discount_pct <= 10 THEN '1-10%'
			WHEN discount_pct >10 AND discount_pct <= 20 THEN '11-20%'
			WHEN discount_pct >20 AND discount_pct <= 30 THEN '21-30%'
			ELSE '30%+' END AS discount_group
	FROM orders o 
    LEFT JOIN items i
		USING (order_id)
	LEFT JOIN products p
		USING (product_id)
)
SELECT discount_group,
	COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(quantity * unit_price * (1 - discount)), 2) AS Revenue,
	ROUND(SUM(quantity * unit_price * (1 - discount))/ COUNT(DISTINCT order_id), 2) AS AOV,
    ROUND(SUM(quantity * unit_price * (1 - discount)) - SUM(unit_cost * quantity), 2) AS Profit,
    ROUND((SUM(quantity * unit_price * (1 - discount)) - SUM(unit_cost * quantity))/ 
			SUM(quantity * unit_price * (1 - discount)) * 100 , 2) AS profit_margin_pct,
	 ROUND((SUM(quantity * unit_price * (1 - discount)) - SUM(unit_cost * quantity))/ 
			COUNT(DISTINCT order_id), 2) AS profit_per_order
FROM discount
WHERE order_status = 'Delivered' -- check across all status as well
GROUP BY discount_group;


-- 4. **Customers:** Which acquisition channels bring customers who actually come back? 
-- Is our biggest channel also our best one?
-- customer demand
SELECT COUNT(DISTINCT customer_id) FROM orders; -- customers who ordered
SELECT COUNT(DISTINCT customer_id) FROM orders WHERE order_status = 'Delivered'; -- customers whose orders were delivered
SELECT COUNT(DISTINCT customer_id) FROM orders WHERE order_status = 'Returned'; -- customers whose orders were returned

-- repeat purchase rate
WITH customer_orders AS (
SELECT customer_id,
		COUNT(DISTINCT order_id) AS unique_orders
FROM orders o 
JOIN customers c 
	USING (customer_id)
WHERE order_status = 'Delivered'
GROUP BY customer_id
)
SELECT
	COALESCE(acquisition_channel, 'Unknown')  AS channel,
    COUNT(c.customer_id) AS total_customers,
	COUNT(o.customer_id) AS buyers,
	SUM(CASE WHEN unique_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(SUM(CASE WHEN unique_orders > 1 THEN 1 ELSE 0 END)/COUNT(o.customer_id) * 100, 2) AS repeat_purchase_pct
FROM customers c 
LEFT JOIN  customer_orders o
	USING (customer_id)
GROUP BY channel
ORDER BY repeat_purchase_pct DESC;

-- 5. **Fulfilment:** How do delivery time, failed deliveries, cancellations and returns vary by state, 
-- payment method and time?
-- Has anything changed recently?
SELECT *
FROM (
	SELECT delivery_state, 
			CONCAT(YEAR(order_date), '-', 'Q', QUARTER(order_date)) AS Quarter,
		ROUND(AVG(delivery_days)) AS delivery_time,
		ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS delivered_pct,
		ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS cancelled_pct,
		ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct,
		ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct
	FROM orders
	GROUP BY delivery_state, Quarter
)t
ORDER BY Quarter, failed_pct DESC; -- alternated the order by for delivery time, delivered orders, cancelled and returned orders.

SELECT 
	ROUND(AVG(delivery_days)) AS delivery_time,
		ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS delivered_pct,
		ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS cancelled_pct,
		ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct,
		ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct
FROM orders;

SELECT payment_method, 
	ROUND(AVG(delivery_days)) AS delivery_time,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS delivered_pct,
    ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS cancelled_pct,
    ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct,
    ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct
FROM orders 
GROUP BY payment_method;

SELECT payment_method, 
	CONCAT(YEAR(order_date), '-', 'Q', QUARTER(order_date)) AS Quarter,
	ROUND(AVG(delivery_days)) AS delivery_time,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS delivered_pct,
    ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS cancelled_pct,
    ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct,
    ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct
FROM orders 
GROUP BY payment_method, Quarter;

SELECT 
	CONCAT(YEAR(order_date), '-', 'Q', QUARTER(order_date)) AS Quarter,
	ROUND(AVG(delivery_days)) AS delivery_time,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS delivered_pct,
    ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS cancelled_pct,
    ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct,
    ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct
FROM orders 
GROUP BY Quarter;

SELECT 
	DATE_FORMAT(order_date, '%Y-%m') AS YearMonth,
	ROUND(AVG(delivery_days)) AS delivery_time,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS delivered_pct,
    ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS cancelled_pct,
    ROUND(SUM(CASE WHEN order_status = 'Failed Delivery' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS failed_pct,
    ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id) * 100, 2) AS returns_pct
FROM orders 
GROUP BY YearMonth;
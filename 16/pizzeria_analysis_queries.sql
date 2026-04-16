-- Pizzeria Analysis Queries for Hot Slice
-- Complex SQL queries to analyze sales, popular dishes, and average check

-- Query 1: Sales Analysis - Daily revenue and order count
SELECT 
    order_date,
    COUNT(*) AS total_orders,
    SUM(total_price) AS daily_revenue,
    ROUND(AVG(total_price), 2) AS average_check,
    MIN(total_price) AS smallest_order,
    MAX(total_price) AS largest_order
FROM orders
GROUP BY order_date
ORDER BY order_date;

-- Query 2: Popular Dishes - Most ordered items by quantity and revenue
SELECT 
    m.name AS dish_name,
    m.price AS unit_price,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * m.price) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS number_of_orders,
    ROUND(AVG(oi.quantity), 2) AS avg_quantity_per_order
FROM menu m
JOIN order_items oi ON m.id = oi.menu_id
GROUP BY m.id, m.name, m.price
ORDER BY total_quantity_sold DESC, total_revenue DESC;

-- Query 3: Category Analysis - Group dishes by type and analyze performance
SELECT 
    CASE 
        WHEN m.name LIKE '%Pizza%' THEN 'Pizza'
        WHEN m.name LIKE '%Salad%' THEN 'Salad'
        WHEN m.name LIKE '%Soup%' THEN 'Soup'
        WHEN m.name LIKE '%Bread%' OR m.name LIKE '%Bruschetta%' OR m.name LIKE '%Antipasto%' THEN 'Appetizer'
        WHEN m.name LIKE '%Tiramisu%' OR m.name LIKE '%Panna%' OR m.name LIKE '%Cannoli%' THEN 'Dessert'
        WHEN m.name LIKE '%Cola%' OR m.name LIKE '%Pepsi%' OR m.name LIKE '%Juice%' OR m.name LIKE '%Lemonade%' OR m.name LIKE '%Water%' THEN 'Beverage'
        WHEN m.name LIKE '%Espresso%' OR m.name LIKE '%Cappuccino%' OR m.name LIKE '%Latte%' OR m.name LIKE '%Coffee%' OR m.name LIKE '%Chocolate%' THEN 'Coffee'
        ELSE 'Other'
    END AS category,
    COUNT(*) AS number_of_items,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * m.price) AS total_revenue,
    ROUND(AVG(m.price), 2) AS average_price,
    ROUND(SUM(oi.quantity * m.price) * 100.0 / SUM(SUM(oi.quantity * m.price)) OVER (), 2) AS revenue_percentage
FROM menu m
JOIN order_items oi ON m.id = oi.menu_id
GROUP BY category
ORDER BY total_revenue DESC;

-- Query 4: High-Value Orders - Orders above average
WITH avg_check AS (
    SELECT AVG(total_price) AS average_check FROM orders
)
SELECT 
    o.id AS order_id,
    o.order_date,
    o.total_price,
    STRING_AGG(m.name || ' (' || oi.quantity || 'x)', ', ') AS items_ordered,
    o.total_price - ac.average_check AS above_average,
    ROUND((o.total_price / ac.average_check - 1) * 100, 2) AS percentage_above_average
FROM orders o
CROSS JOIN avg_check ac
JOIN order_items oi ON o.id = oi.order_id
JOIN menu m ON oi.menu_id = m.id
WHERE o.total_price > ac.average_check
GROUP BY o.id, o.order_date, o.total_price, ac.average_check
ORDER BY o.total_price DESC;

-- Query 5: Best Selling Days - Performance by day of week
SELECT 
    EXTRACT(DOW FROM order_date) AS day_of_week,
    TO_CHAR(order_date, 'Day') AS day_name,
    COUNT(*) AS total_orders,
    SUM(total_price) AS total_revenue,
    ROUND(AVG(total_price), 2) AS average_check,
    ROUND(SUM(total_price) / COUNT(*), 2) AS revenue_per_order
FROM orders
GROUP BY EXTRACT(DOW FROM order_date), TO_CHAR(order_date, 'Day')
ORDER BY day_of_week;

-- Query 6: Item Combination Analysis - Frequently ordered together
SELECT 
    m1.name AS item1,
    m2.name AS item2,
    COUNT(*) AS times_ordered_together,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS percentage_of_orders
FROM order_items oi1
JOIN order_items oi2 ON oi1.order_id = oi2.order_id AND oi1.menu_id < oi2.menu_id
JOIN menu m1 ON oi1.menu_id = m1.id
JOIN menu m2 ON oi2.menu_id = m2.id
GROUP BY m1.name, m2.name
HAVING COUNT(*) >= 2
ORDER BY times_ordered_together DESC, item1, item2;

-- Query 7: Revenue Trends - Weekly performance
SELECT 
    DATE_TRUNC('week', order_date) AS week_start,
    COUNT(*) AS orders_this_week,
    SUM(total_price) AS weekly_revenue,
    ROUND(AVG(total_price), 2) AS avg_check_this_week,
    LAG(SUM(total_price)) OVER (ORDER BY DATE_TRUNC('week', order_date)) AS previous_week_revenue,
    ROUND((SUM(total_price) - LAG(SUM(total_price)) OVER (ORDER BY DATE_TRUNC('week', order_date))) * 100.0 / 
          LAG(SUM(total_price)) OVER (ORDER BY DATE_TRUNC('week', order_date)), 2) AS weekly_growth_percentage
FROM orders
GROUP BY DATE_TRUNC('week', order_date)
ORDER BY week_start;

-- Query 8: Customer Order Patterns - Order size distribution
SELECT 
    CASE 
        WHEN total_price < 200 THEN 'Small (Under 200)'
        WHEN total_price BETWEEN 200 AND 300 THEN 'Medium (200-300)'
        WHEN total_price BETWEEN 300 AND 400 THEN 'Large (300-400)'
        ELSE 'Extra Large (Over 400)'
    END AS order_size_category,
    COUNT(*) AS number_of_orders,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS percentage_of_orders,
    SUM(total_price) AS total_revenue_in_category,
    ROUND(AVG(total_price), 2) AS average_order_value
FROM orders
GROUP BY order_size_category
ORDER BY 
    CASE 
        WHEN total_price < 200 THEN 1
        WHEN total_price BETWEEN 200 AND 300 THEN 2
        WHEN total_price BETWEEN 300 AND 400 THEN 3
        ELSE 4
    END;

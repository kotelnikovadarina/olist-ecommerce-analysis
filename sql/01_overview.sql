-- 01. Обзор бизнеса Olist (только доставленные заказы)
-- Примечание: при импорте из CSV все столбцы в SQLite хранятся как текст,
-- поэтому числа приводим через CAST.

-- 1.1 Ключевые показатели: заказы, выручка, средний чек
SELECT
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(SUM(CAST(oi.price AS REAL)), 2) AS revenue,
    ROUND(SUM(CAST(oi.price AS REAL)) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

-- 1.2 Динамика по месяцам: заказы и выручка
SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS month,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(CAST(oi.price AS REAL)), 0) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;

-- 1.3 Топ-10 категорий по выручке
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name) AS category,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(SUM(CAST(oi.price AS REAL)), 0) AS revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

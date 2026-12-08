WITH product_order_per_customer AS (
    SELECT 
        oi.product_id,
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_cnt 
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY oi.product_id, c.customer_unique_id
)
SELECT 
    p.product_category_name,
    COUNT(*) AS total_buyers,                                 
    SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END) AS repeat_buyers, 
    ROUND(SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS 复购率
FROM product_order_per_customer popc
join products p on popc.product_id=p.product_id 
GROUP by p.product_category_name
HAVING COUNT(*) >= 100
ORDER BY 复购率 desc , total_buyers desc
limit 20;
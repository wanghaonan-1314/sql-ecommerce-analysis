WITH 
-- 1. 计算每个真实买家的原始 RFM 指标
raw_rfm AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM orders), -- 注意：如果你的表名是 olist_orders_dataset，请改回来
            MAX(o.order_purchase_timestamp)
        ) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price + oi.freight_value) AS monetary
    FROM customers c -- 注意表名对应修改
    INNER JOIN orders o 
        ON c.customer_id = o.customer_id
    INNER JOIN order_items oi 
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'  -- 建议只保留已妥投订单
    GROUP BY c.customer_unique_id
),
-- 2. 对 R 和 M 使用 NTILE(5)，对 F 使用自定义 CASE
rfm_scored AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        -- 改用 DESC，让天数越少（越近）的排在最后拿 5 分
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,  
        CASE 
            WHEN frequency >= 4 THEN 5
            WHEN frequency = 3 THEN 4
            WHEN frequency = 2 THEN 3
            ELSE 1  -- frequency = 1 的买家占绝大多数，统一归为 1 分
        END AS f_score,
        -- 改用 ASC，让金额越高的排在最后拿 5 分
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM raw_rfm
)
-- 3. 根据 RFM 评分矩阵输出业务标签
SELECT
    customer_unique_id,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
        WHEN r_score = 1 AND f_score = 1 THEN 'Lost'
        ELSE 'Others'
    END AS rfm_segment
FROM rfm_scored
ORDER BY 
    CASE rfm_segment
        WHEN 'Champions' THEN 1
        WHEN 'Loyal' THEN 2
        WHEN 'At Risk' THEN 3
        WHEN 'Lost' THEN 4
        ELSE 5
    END,
    monetary DESC;
WITH base_data AS (
    -- 1. 提取订单、送达时间、预计时间，并关联评价表
    SELECT 
        o.order_id,
        -- 计算延迟天数：实际送达时间 - 预计送达时间。
        -- 如果结果是负数或0，说明提前或准时；如果是正数，说明延迟了几天。
        DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS delay_days,
        r.review_score
    FROM orders o
    INNER JOIN order_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered' 
      AND o.order_delivered_customer_date IS NOT NULL 
      AND o.order_estimated_delivery_date IS NOT NULL
      AND r.review_score IS NOT NULL
),
bucket_data AS (
    -- 2. 将延迟天数进行业务分桶
    SELECT 
        order_id,
        review_score,
        CASE 
            WHEN delay_days <= 0 THEN '1. 准时/提前'
            WHEN delay_days BETWEEN 1 AND 7 THEN '2. 延迟 1-7 天'
            WHEN delay_days BETWEEN 8 AND 15 THEN '3. 延迟 8-15 天'
            WHEN delay_days > 15 THEN '4. 延迟 15 天以上'
        END AS delay_bucket
    FROM base_data
)
-- 3. 聚合计算各分桶的指标
SELECT 
    delay_bucket,
    COUNT(order_id) AS total_orders, -- 订单总数
    ROUND(AVG(review_score), 2) AS avg_score, -- 平均评分
    -- 计算差评率：假设 1星和2星为差评 (你可以根据业务需求调整 <=2 或 =1)
    ROUND(
        SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(order_id), 
        2
    ) AS bad_review_rate_percent -- 差评率（百分比数值）
FROM bucket_data
GROUP BY delay_bucket
ORDER BY delay_bucket;
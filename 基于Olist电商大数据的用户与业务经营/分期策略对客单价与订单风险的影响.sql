WITH payment_agg AS (
    -- 1. 预处理支付表：按订单聚合。一个订单可能有多次支付，求和金额，取最大分期数
    SELECT 
        order_id,
        SUM(payment_value) AS total_payment_value,
        MAX(payment_installments) AS max_installments
    FROM order_payments
    WHERE payment_type != 'not_defined' -- 剔除未定义支付类型的脏数据
    GROUP BY order_id
),
review_agg AS (
    -- 2. 预处理评价表：防止一个订单多条评价导致数据膨胀（取平均分或最新分）
    SELECT 
        order_id,
        AVG(review_score) AS avg_review_score
    FROM order_reviews
    GROUP BY order_id
),
base_orders AS (
    -- 3. 组装主表：关联订单、支付、评价
    SELECT 
        o.order_id,
        o.order_status,
        p.total_payment_value,
        p.max_installments,
        r.avg_review_score,
        -- 划分分期区间（重点分析一次性和 12 期）
        CASE 
            WHEN p.max_installments = 1 THEN '1. 一次性支付 (1期)'
            WHEN p.max_installments BETWEEN 2 AND 3 THEN '2. 短期分期 (2-3期)'
            WHEN p.max_installments BETWEEN 4 AND 6 THEN '3. 中期分期 (4-6期)'
            WHEN p.max_installments BETWEEN 7 AND 11 THEN '4. 长期分期 (7-11期)'
            WHEN p.max_installments >= 12 THEN '5. 超长期分期 (12期+)'
            ELSE '其他'
        END AS installment_bucket
    FROM orders o
    INNER JOIN payment_agg p ON o.order_id = p.order_id
    LEFT JOIN review_agg r ON o.order_id = r.order_id
)
-- 4. 聚合输出各分桶指标
SELECT 
    installment_bucket,
    COUNT(order_id) AS total_orders,
    
    -- 客单价 (AOV)
    ROUND(AVG(total_payment_value), 2) AS aov,
    
    -- 取消率 (订单状态为 canceled 的占比)
    ROUND(
        SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END) * 100.0 / COUNT(order_id), 
        2
    ) AS cancel_rate_pct,
    
    -- 差评率 (评分 <= 2 的占比，忽略空值)
    ROUND(
        SUM(CASE WHEN avg_review_score <= 2 THEN 1 ELSE 0 END) * 100.0 / 
        SUM(CASE WHEN avg_review_score IS NOT NULL THEN 1 ELSE 0 END), 
        2
    ) AS bad_review_rate_pct,
    
    -- 平均评分
    ROUND(AVG(avg_review_score), 2) AS avg_review_score
FROM base_orders
WHERE installment_bucket != '其他' 
GROUP BY installment_bucket
ORDER BY installment_bucket;
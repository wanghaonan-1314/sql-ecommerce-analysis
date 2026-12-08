DROP TABLE IF EXISTS taobao_analysis.funnel_analysis;


CREATE TABLE taobao_analysis.funnel_analysis AS
SELECT 
    DATE(FROM_UNIXTIME(CAST(`timestamp` AS UNSIGNED))) AS action_date,
    -- 统计每天各个行为阶段的独立用户数（UV）
    COUNT(DISTINCT CASE WHEN behavior_type = 'pv' THEN user_id END) AS pv_users,
    COUNT(DISTINCT CASE WHEN behavior_type = 'fav' THEN user_id END) AS fav_users,
    COUNT(DISTINCT CASE WHEN behavior_type = 'cart' THEN user_id END) AS cart_users,
    COUNT(DISTINCT CASE WHEN behavior_type = 'buy' THEN user_id END) AS buy_users,
    
    -- 统计每天各个行为阶段的总次数（PV）
    SUM(CASE WHEN behavior_type = 'pv' THEN 1 ELSE 0 END) AS pv_count,
    SUM(CASE WHEN behavior_type = 'fav' THEN 1 ELSE 0 END) AS fav_count,
    SUM(CASE WHEN behavior_type = 'cart' THEN 1 ELSE 0 END) AS cart_count,
    SUM(CASE WHEN behavior_type = 'buy' THEN 1 ELSE 0 END) AS buy_count
FROM taobao_analysis.user_behavior
GROUP BY DATE(FROM_UNIXTIME(CAST(`timestamp` AS UNSIGNED)))
HAVING action_date IS NOT NULL;

DELETE FROM taobao_analysis.funnel_analysis 
WHERE action_date < '2017-11-25' 
   OR action_date > '2017-12-03';
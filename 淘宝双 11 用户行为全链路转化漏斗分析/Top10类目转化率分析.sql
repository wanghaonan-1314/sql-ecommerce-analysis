DROP TABLE IF EXISTS taobao_analysis.category_analysis;

CREATE TABLE taobao_analysis.category_analysis AS
SELECT 
    category_id,
    COUNT(DISTINCT CASE WHEN behavior_type = 'pv' THEN user_id END) AS pv_users,
    COUNT(DISTINCT CASE WHEN behavior_type = 'buy' THEN user_id END) AS buy_users,
    ROUND(COUNT(DISTINCT CASE WHEN behavior_type = 'buy' THEN user_id END) / COUNT(DISTINCT CASE WHEN behavior_type = 'pv' THEN user_id END) * 100, 2) AS conversion_rate_percent
FROM taobao_analysis.user_behavior
GROUP BY category_id
ORDER BY pv_users DESC
LIMIT 10;

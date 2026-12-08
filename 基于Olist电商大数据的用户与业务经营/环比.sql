with monthgmv as(
select 
date_format(o.order_purchase_timestamp,'%y-%m') as 年月,
sum(oi.freight_value+oi.price) as gmv
from order_items oi 
join orders o on o.order_id=oi.order_id 
group by 
date_format(o.order_purchase_timestamp,'%y-%m')
),
qiangmv as(
select 
年月,
gmv,
LAG(gmv) over ( order by 年月) as 上月gmv
from monthgmv
)
select 
年月,
gmv,
上月gmv,
round((gmv-上月gmv)/nullif(上月gmv,0)*100,2) as 环比
from qiangmv;
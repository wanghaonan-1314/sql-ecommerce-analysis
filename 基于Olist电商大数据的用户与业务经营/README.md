# 基于Olist电商大数据的用户与业务经营分析

本项目基于真实的电商交易数据，使用 MySQL (DBeaver) 进行数据清洗与业务指标计算，并通过 Power BI 构建多维度的可视化看板，旨在为业务增长提供数据支撑。

## 📊 核心业务分析看板

### 1. RFM 用户分层
通过构建 RFM 模型，对客户进行价值分层，识别高价值用户群体。
- **SQL 代码**：`RFM客户分层.sql`
- **可视化结果**：
<img width="1927" height="1102" alt="RFM用户分层" src="https://github.com/user-attachments/assets/c4d5e910-d460-4da4-b708-aa3a9dc5089b" />


### 2. 商品品类复购率分析
计算不同商品品类的复购率，定位高频复购的刚需品类。
- **SQL 代码**：`客户关于商品种类的复购率.sql`
- **可视化结果**：
<img width="2041" height="1084" alt="各个商品复购率" src="https://github.com/user-attachments/assets/29b4f5e2-5418-4f4d-a8e6-a8e9d56179fd" />


### 3. 物流延迟与差评率关系分析
深入挖掘订单延迟天数与用户差评率之间的相关性，论证提升物流时效的商业价值。
- **SQL 代码**：`差评率和延迟天数关系图.sql`
- **可视化结果**：
<img width="1705" height="969" alt="差评率和延迟到货关系图" src="https://github.com/user-attachments/assets/c9f4c463-142b-4207-af95-8ae157c3ca93" />


### 4. 分期策略对客单价与订单风险的影响
分析提供分期付款服务对客单价提升的拉动作用，以及伴随的订单违约风险。
- **SQL 代码**：`分期策略对客单价与订单风险的影响.sql`
- **可视化结果**：
<img width="1489" height="871" alt="分期策略对客单件与订单风险的影响" src="https://github.com/user-attachments/assets/b4124d75-3016-40d6-a12e-76787a828584" />


### 5. 业务环比与 GMV 趋势
分析平台整体营收走势及环比增长情况。
- **SQL 代码**：`环比.sql`
- **可视化结果**：
<img width="1824" height="1144" alt="环比增长率和GMV" src="https://github.com/user-attachments/assets/2a671b52-d1bc-4f1a-890a-4c6eb10a713c" />


### 6. 用户价值与活跃度分析
综合评估用户的活跃程度及对平台的贡献价值。
- **可视化结果**：
<img width="1840" height="958" alt="用户价值与活跃度分析" src="https://github.com/user-attachments/assets/2f4b657d-2b52-4232-a4e7-23ec7581ca82" />



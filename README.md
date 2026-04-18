# IMBA Feature Engineering for Recommendation / ML

这三个 feature 表是为推荐系统 / 机器学习模型设计的，目标是预测用户下一次会购买哪些商品。

---

## user_features_2 — 用户购买行为特征

**设计思路：** 从用户维度衡量"购买广度"和"忠诚度"

| 字段 | 含义 | 业务意义 |
|------|------|----------|
| user_total_products | 历史总购买件数 | 用户活跃程度 |
| user_distinct_products | 历史购买不重复商品数 | 购买多样性 |
| user_reorder_ratio | 复购率 = 复购次数 / 非首单次数 | 用户对商品的忠诚度 |

> 复购率的分母用 `order_number > 1` 是因为第一单没有"复购"的可能，需要排除掉。

---

## up_features — 用户 × 商品 交叉特征

**设计思路：** 刻画某个用户对某个商品的"关系强度"

| 字段 | 含义 | 业务意义 |
|------|------|----------|
| up_orders | 该用户买过这个商品几次 | 购买频率 |
| up_first_order | 第几单开始买这个商品 | 何时发现这个商品 |
| up_last_order | 最近一次是第几单 | 最近是否还在买 |
| up_avg_cart_position | 平均加入购物车的顺序 | 是否是"习惯性"商品（越早加入说明越重要） |

> 这是连接用户和商品的桥梁表，在协同过滤或 XGBoost 模型中非常关键。

---

## prd_features — 商品维度特征

**设计思路：** 衡量商品的"受欢迎程度"和"黏性"

| 字段 | 含义 | 业务意义 |
|------|------|----------|
| prd_count | 被买了多少次 | 商品热度 |
| prd_reorders | 被复购了多少次 | 商品黏性 |
| prd_first_orders | 有多少人是第一次买 | 新用户吸引力 |
| prd_second_orders | 有多少人买了第二次 | 留存转化率 |

> `product_seq_time` 用 `ROW_NUMBER()` 窗口函数实现，按 `(user_id, product_id)` 分组、`order_number` 排序，给每次购买打上序号。

---

## 三者关系

```
orders ──────────────────► user_features_1 (用户订单行为)
                           user_features_2 (用户商品行为)
                                 ▲
order_products_prior ──────► up_features  (用户×商品关系)
                             prd_features (商品热度/黏性)
```

最终这四张 feature 表会 JOIN 在一起，作为模型的输入，预测用户的"下一单"会包含哪些商品。

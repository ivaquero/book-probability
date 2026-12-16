# 作业 2：模拟 555

> 说明：正文与代码注释已译为中文；代码本身与英文输出保持原样，以确保可复现。

## 1. 修改题目

现在假设：如果一项维修服务无法在第二天完成，则有 90% 的概率会在再下一天结束时完成，此时总收费为 2,100 美元。如果服务未能在三天内完成，卡车将以“未修好”的状态返还，公司只能收到 1,000 美元。除此前题目要求的问题外，还请给出测试期内仍处于“未修好”状态的卡车总数的统计信息。

```python
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from numpy import random
from scipy import stats
```

---

## 2. 讲义 1 — 问题 1

你运营一架每天飞两个航班的飞机：一个是从基地飞往偏远目的地的“去程”航班，随后是返回基地的“回程”航班。

飞机可以混合搭载乘客与货物：如果全部配置为客运，则可容纳 216 个座位。每配置一个货盘会占用 24 个座位；你正在考虑将飞机配置为可装载 0、1、2、3、4、5 或 6 个货盘。

座位与货盘空间的分配必须在飞机进行“大修”时每年确定一次，不能按每个航班临时更改。

每运送一名乘客（无论哪个方向）可获利 50 美元。去程航班的座位需求服从均值为 160 的泊松分布，回程航班的座位需求服从均值为 159 的泊松分布（与去程相互独立）。

货运需求与乘客需求相互独立，且去程与回程之间也相互独立（见 Pallet_Table）。

每运送一个货盘（无论哪个方向）可获利 275 美元。什么样的飞机配置能使日均利润最大？

### 设置问题参数并生成随机变量

```python
N = 10000
# 考虑的货盘数量范围
n = np.arange(0, 7)

# 座位容量 = 216
# 每个货盘占用 24 个座位
# 每位乘客利润 = 50 美元/座
# 每个货盘利润 = 275 美元/货盘
```

```python
# 货盘需求概率表（Pallets_Table）
pallets_table = pd.DataFrame(
    {
        "outbound_pallets_prob": [0.06, 0.08, 0.18, 0.2, 0.21, 0.16, 0.11],
        "inbound_pallets_prob": [0.07, 0.09, 0.18, 0.19, 0.17, 0.16, 0.14],
    },
    index=n,
)

pallets_table
```

**输出：**

```text
   outbound_pallets_prob  inbound_pallets_prob
0                   0.06                  0.07
1                   0.08                  0.09
2                   0.18                  0.18
3                   0.20                  0.19
4                   0.21                  0.17
5                   0.16                  0.16
6                   0.11                  0.14
```

```python
demand_pal_out = stats.rv_discrete(
    name="pal_Out", values=(n, pallets_table["outbound_pallets_prob"])
).rvs(size=N)

demand_pal_in = stats.rv_discrete(
    name="pal_In", values=(n, pallets_table["inbound_pallets_prob"])
).rvs(size=N)
```

```python
# 去程航班的座位需求服从均值为 160 的泊松分布
mu_out = 160

# 回程航班的座位需求服从均值为 159 的泊松分布
mu_in = 159

# 座位需求随机变量

demand_seats_out = stats.poisson(mu_out).rvs(size=N)
demand_seats_in = stats.poisson(mu_in).rvs(size=N)
```

### 考虑飞机装载 0、1、2、3、4、5 或 6 个货盘的方案

```python
# 当飞机上不配置货盘时。
# 货盘销量 = min(货盘需求, 0)，因此：

pallets_out_sale = 0
pallets_in_sale = 0
```

```python
# 去程与回程可用座位数 = 座位容量 = 216
seats_out_sale = np.minimum(demand_seats_out, np.ones(N) * 216)
seats_in_sale = np.minimum(demand_seats_in, np.ones(N) * 216)

seats_out_sale, seats_in_sale
```

**输出：**

```text
(array([155., 152., 182., ..., 153., 143., 170.], shape=(10000,)),
 array([167., 166., 170., ..., 166., 153., 162.], shape=(10000,)))
```

```python
profit_out = seats_out_sale * 50
profit_in = seats_in_sale * 50

profit_total = profit_out + profit_in
mean_profit_0 = np.mean(profit_total)

print(
    f"When there is 0 freight pallet in the plane.\nthe mean of the profit is {mean_profit_0}"
)
```

**输出：**

```text
When there is 0 freight pallet in the plane.
the mean of the profit is 15958.55
```

```python
# 0 <= i <= 9
def mean_profit(i, seats_capacity=216):
    pallets_out_sale = np.minimum(demand_pal_out, np.ones(N) * i)
    pallets_in_sale = np.minimum(demand_pal_in, np.ones(N) * i)

    # 去程与回程可用座位数 = 座位容量 − 每个货盘占用座位数

    seats_out_available = seats_capacity - pallets_out_sale * 24
    seats_out_sale = np.minimum(demand_seats_out, seats_out_available)

    seats_in_available = seats_capacity - pallets_in_sale * 24
    seats_in_sale = np.minimum(demand_seats_in, seats_in_available)

    profit_out = seats_out_sale * 50 + pallets_out_sale * 275
    profit_in = seats_in_sale * 50 + pallets_in_sale * 275

    profit_total = profit_out + profit_in
    return np.mean(profit_total)
```

```python
result_profits = np.empty(6)
result_profits = np.round([*map(mean_profit, range(1, 7))], 2)
print(
    f"The highest profit is {np.max(result_profits)}, when there are {np.argmax(result_profits) + 1} pallets in the plane,the profits plot is displayed below"
)
```

**输出：**

```text
The highest profit is 16772.71, when there are 2 pallets in the plane,the profits plot is displayed below
```

```python
_, ax = plt.subplots(figsize=(6, 6))

for i in range(6):
    ax.plot(i, result_profits[i], "ro", markersize=10)

ax.plot(0, mean_profit_0, "ro", markersize=10)
```

**输出：**

![输出图像](zsh_files/cell15_out1.png)

---

## 3. 完成所附的两个问题

### 第 3 题 — 问题 1

你生产一种易腐烂、易挥发的化学品，售价为每升 2.25 美元。

你有 75 位常规客户，每位客户在任意一天下单的概率独立地为 90%。此外，你平均每天还会收到 30 份来自非常规客户的订单；假设非常规客户每天的订单数服从泊松分布。

每份订单都是一桶 20 升的容器。你通过一道工艺生产该化学品，每运行一次产出 600 升，成本为 1,300 美元。

每天你可以将这道工艺运行任意整数次。由于该化学品非常不稳定，当天结束时未售出的部分必须回收，回收成本为每升 0.35 美元。

最佳的运行次数是多少？

（考虑运行 1、2、3 或 4 次这四种策略。）

### 定义情景

```python
# 每运行一次工艺可生产 600 升化学品，成本为 1300 美元。
# 考虑四种策略：每天运行该工艺 1、2、3 或 4 次。
# 该工艺用以下字典描述：
scen_param = {1: (600, 1300), 2: (1200, 2600), 3: (1800, 3900), 4: (2400, 5200)}
```

```python
class chemSim:
    """模拟 100 天的化学品生产过程
    其中 scen_param = { 1:(600, 1300), 2:(1200, 2600), 3:(1800, 3900), 4:(2400, 5200)}
    """

    def __init__(self, scen_param=None):
        if scen_param is None:
            scen_param = [i]
        self.days = 100
        self.scen_param = {
            1: (600, 1300),
            2: (1200, 2600),
            3: (1800, 3900),
            4: (2400, 5200),
        }

    def chem_df(self, i):
        regular_order = stats.binom.rvs(75, 0.9, size=self.days)
        non_regular_order = stats.poisson.rvs(30, size=self.days)

        chem_prod_sim_df = pd.DataFrame(
            {
                "regular_L": regular_order * 20,
                "non_regular_L": non_regular_order * 20,
                "left_cost": np.zeros(self.days),
                "produce": self.scen_param[i][0],
                "cost": self.scen_param[i][1],
                "sale": np.zeros(self.days),
            }
        )

        chem_prod_sim_df_1 = chem_prod_sim_df.copy()
        chem_prod_sim_df_1 = chem_prod_sim_df_1.query(
            expr="regular_L + non_regular_L > produce"
        )
        chem_prod_sim_df_1["sale"] = chem_prod_sim_df_1["produce"] * 2.25

        chem_prod_sim_df_2 = chem_prod_sim_df.copy()
        chem_prod_sim_df_2 = chem_prod_sim_df_2.query(
            expr="regular_L + non_regular_L <= produce"
        )
        chem_prod_sim_df_2["sale"] = (
            chem_prod_sim_df_2["regular_L"] + chem_prod_sim_df_2["non_regular_L"]
        ) * 2.25
        chem_prod_sim_df_2["left_cost"] = (
            chem_prod_sim_df_2["produce"]
            - (chem_prod_sim_df_2["regular_L"] + chem_prod_sim_df_2["non_regular_L"])
        ) * 0.35

        chem_prod_sim_df = pd.concat([chem_prod_sim_df_1, chem_prod_sim_df_2])
        chem_prod_sim_df["profit"] = chem_prod_sim_df["sale"] - (
            chem_prod_sim_df["cost"] + chem_prod_sim_df["left_cost"]
        )

        return chem_prod_sim_df
```

#### 对四种策略分别模拟 100 天：

```python
# 100 天内运行该工艺 1 次。
chemSim().chem_df(1)
```

**输出：**

```text
    regular_L  non_regular_L  left_cost  produce  cost    sale  profit
0        1320            580        0.0      600  1300  1350.0    50.0
1        1380            600        0.0      600  1300  1350.0    50.0
2        1380            580        0.0      600  1300  1350.0    50.0
3        1180            600        0.0      600  1300  1350.0    50.0
4        1340            640        0.0      600  1300  1350.0    50.0
..        ...            ...        ...      ...   ...     ...     ...
95       1260            520        0.0      600  1300  1350.0    50.0
96       1340            660        0.0      600  1300  1350.0    50.0
97       1360            520        0.0      600  1300  1350.0    50.0
98       1400            400        0.0      600  1300  1350.0    50.0
99       1320            540        0.0      600  1300  1350.0    50.0

[100 rows x 7 columns]
```

```python
# 100 天内运行该工艺 2 次。
chemSim().chem_df(2)
```

**输出：**

```text
    regular_L  non_regular_L  left_cost  produce  cost    sale  profit
0        1380            840        0.0     1200  2600  2700.0   100.0
1        1360            520        0.0     1200  2600  2700.0   100.0
2        1340            480        0.0     1200  2600  2700.0   100.0
3        1380            640        0.0     1200  2600  2700.0   100.0
4        1360            780        0.0     1200  2600  2700.0   100.0
..        ...            ...        ...      ...   ...     ...     ...
95       1380            580        0.0     1200  2600  2700.0   100.0
96       1300            620        0.0     1200  2600  2700.0   100.0
97       1320            500        0.0     1200  2600  2700.0   100.0
98       1340            480        0.0     1200  2600  2700.0   100.0
99       1400            560        0.0     1200  2600  2700.0   100.0

[100 rows x 7 columns]
```

```python
# 100 天内运行该工艺 3 次。
chemSim().chem_df(3)
```

**输出：**

```text
    regular_L  non_regular_L  left_cost  produce  cost    sale  profit
0        1400            600        0.0     1800  3900  4050.0   150.0
1        1380            600        0.0     1800  3900  4050.0   150.0
2        1380            680        0.0     1800  3900  4050.0   150.0
3        1320            560        0.0     1800  3900  4050.0   150.0
4        1380            500        0.0     1800  3900  4050.0   150.0
..        ...            ...        ...      ...   ...     ...     ...
72       1280            380       49.0     1800  3900  3735.0  -214.0
79       1300            500        0.0     1800  3900  4050.0   150.0
81       1200            480       42.0     1800  3900  3780.0  -162.0
82       1340            460        0.0     1800  3900  4050.0   150.0
84       1320            460        7.0     1800  3900  4005.0    98.0

[100 rows x 7 columns]
```

```python
# 100 天内运行该工艺 4 次。
chemSim().chem_df(4)
```

**输出：**

```text
    regular_L  non_regular_L  left_cost  produce  cost    sale  profit
0        1320            680      140.0     2400  5200  4500.0  -840.0
1        1460            680       91.0     2400  5200  4815.0  -476.0
2        1380            620      140.0     2400  5200  4500.0  -840.0
3        1380            520      175.0     2400  5200  4275.0 -1100.0
4        1240            540      217.0     2400  5200  4005.0 -1412.0
..        ...            ...        ...      ...   ...     ...     ...
95       1280            560      196.0     2400  5200  4140.0 -1256.0
96       1320            740      119.0     2400  5200  4635.0  -684.0
97       1360            580      161.0     2400  5200  4365.0  -996.0
98       1280            580      189.0     2400  5200  4185.0 -1204.0
99       1380            680      119.0     2400  5200  4635.0  -684.0

[100 rows x 7 columns]
```

```python
result_mean_profit = np.empty(shape=(5, 2))

for i in range(1, 5):
    result_mean_profit[i, :] = (i, chemSim().chem_df(i).profit.mean().round(2))

print("The mean proifts of each scenatio is:")
result_mean_profit
```

**输出：**

```text
The mean proifts of each scenatio is:
```

```text
array([[ 0.0000e+000,  4.9407e-324],
       [ 1.0000e+000,  5.0000e+001],
       [ 2.0000e+000,  1.0000e+002],
       [ 3.0000e+000,  1.4376e+002],
       [ 4.0000e+000, -1.0012e+003]])
```

```python
print(
    f"\nSo,if there are {np.argmax(result_mean_profit) + 1} times of running the process,the highest profit is {np.max(result_mean_profit)}."
)
```

**输出：**

```text

So,if there are 8 times of running the process,the highest profit is 143.76.
```

### 第 3 题 — 问题 2

酒店管理层正在考虑租用一台便携式过滤装置来处理水，使其达到可饮用标准。共有三种可选的过滤装置：

|              |  装置 1  |  装置 2   |  装置 3   |
| :----------: | :------: | :-------: | :-------: |
| 容量（加仑） |   800    |    900    |   1000    |
|     成本     | 800 美元 | 1000 美元 | 1300 美元 |

他们还在考虑不租用过滤装置。如果不租用装置，或者所租装置的容量不足以满足酒店客人的用水需求，酒店就必须为每间已入住客房提供瓶装水。提供瓶装水会产生 450 美元的固定费用，再加每间已入住客房 5 美元。酒店共有 250 间客房。

目前，他们有 200 份被认为“确定”的客房预订，取消的概率可以忽略不计。

另有 35 份预订被认为“不确定”，每一份最终形成实际入住客房的概率独立地为 65%。

他们预计还会收到一些“最后一刻”的订房请求，估计其数量服从均值为 30 的泊松分布。

每间已入住客房的用水量相互独立，服从均值为 4 加仑、标准差为 3.1 的正态分布。

请为管理层找出最优方案，并计算在该最优方案下过滤水不足以满足需求的概率。

#### 分析

由于瓶装水是对酒店过滤饮水系统的补充，因此共有四种情景：

- 装置 1、装置 2、装置 3，以及不租用任何装置、全部使用瓶装水。

因此可将情景定义为（情景、供水量、成本），如下所示：

```python
# 对每一种情景模拟 1000 天
num_days = 1000

total_rooms = 250
firm_rooms = 200

binom_rooms = stats.binom.rvs(35, 0.65, size=num_days)
lastMin_rooms = np.minimum(50 - binom_rooms, stats.poisson.rvs(30, size=num_days))

day_rooms = 200 + binom_rooms + lastMin_rooms
```

#### 半正态分布？？？？

```python
room_consumption = (
    stats.halfnorm(loc=4, scale=3.1).rvs(size=day_room).astype(int)
    for day_room in day_rooms
)

water_consumption = (room_consum.sum() for room_consum in room_consumption)
```

```python
water_consumption_df = pd.DataFrame(
    {"room_booked": day_rooms, "water_consumption": water_consumption}
)

water_consumption_df["shortage_Unit1_800"] = (
    water_consumption_df["water_consumption"] - 800
)
water_consumption_df["shortage_Unit1_800_ratio"] = round(
    water_consumption_df["shortage_Unit1_800"]
    / water_consumption_df["water_consumption"],
    2,
)

water_consumption_df["shortage_Unit2_900"] = (
    water_consumption_df["water_consumption"] - 900
)

water_consumption_df["shortage_Unit2_900_ratio"] = round(
    water_consumption_df["shortage_Unit2_900"]
    / water_consumption_df["water_consumption"],
    2,
)

water_consumption_df["shortage_Unit3_1000"] = (
    water_consumption_df["water_consumption"] - 1000
)

water_consumption_df["shortage_Unit3_1000_ratio"] = round(
    water_consumption_df["shortage_Unit3_1000"]
    / water_consumption_df["water_consumption"],
    2,
)

water_consumption_df["bottle_water_fee"] = water_consumption_df["room_booked"] * 5

water_consumption_df
```

**输出：**

```text
     room_booked  water_consumption  shortage_Unit1_800  \
0            250               1467                 667
1            249               1472                 672
2            250               1542                 742
3            250               1487                 687
4            250               1506                 706
..           ...                ...                 ...
995          247               1461                 661
996          250               1467                 667
997          247               1484                 684
998          250               1509                 709
999          243               1395                 595

     shortage_Unit1_800_ratio  shortage_Unit2_900  shortage_Unit2_900_ratio  \
0                        0.45                 567                      0.39
1                        0.46                 572                      0.39
2                        0.48                 642                      0.42
3                        0.46                 587                      0.39
4                        0.47                 606                      0.40
..                        ...                 ...                       ...
995                      0.45                 561                      0.38
996                      0.45                 567                      0.39
997                      0.46                 584                      0.39
998                      0.47                 609                      0.40
999                      0.43                 495                      0.35

     shortage_Unit3_1000  shortage_Unit3_1000_ratio  bottle_water_fee
0                    467                       0.32              1250
1                    472                       0.32              1245
2                    542                       0.35              1250
3                    487                       0.33              1250
4                    506                       0.34              1250
..                   ...                        ...               ...
995                  461                       0.32              1235
996                  467                       0.32              1250
997                  484                       0.33              1235
998                  509                       0.34              1250
999                  395                       0.28              1215

[1000 rows x 9 columns]
```

```python
water_consumption_df.describe()
```

**输出：**

```text
       room_booked  water_consumption  shortage_Unit1_800  \
count  1000.000000         1000.00000          1000.00000
mean    248.660000         1491.03800           691.03800
std       2.600608           31.31078            31.31078
min     234.000000         1380.00000           580.00000
25%     248.000000         1470.00000           670.00000
50%     250.000000         1493.00000           693.00000
75%     250.000000         1512.00000           712.00000
max     250.000000         1581.00000           781.00000

       shortage_Unit1_800_ratio  shortage_Unit2_900  shortage_Unit2_900_ratio  \
count               1000.000000          1000.00000               1000.000000
mean                   0.463330           591.03800                  0.396140
std                    0.012031            31.31078                  0.013148
min                    0.420000           480.00000                  0.350000
25%                    0.460000           570.00000                  0.390000
50%                    0.460000           593.00000                  0.400000
75%                    0.470000           612.00000                  0.400000
max                    0.490000           681.00000                  0.430000

       shortage_Unit3_1000  shortage_Unit3_1000_ratio  bottle_water_fee
count           1000.00000                1000.000000       1000.000000
mean             491.03800                   0.329090       1243.300000
std               31.31078                   0.014597         13.003041
min              380.00000                   0.280000       1170.000000
25%              470.00000                   0.320000       1240.000000
50%              493.00000                   0.330000       1250.000000
75%              512.00000                   0.340000       1250.000000
max              581.00000                   0.370000       1250.000000
```

```python
bottle_water_mean = water_consumption_df["bottle_water_fee"].mean() + 450
bottle_water_mean
```

**输出：**

```text
np.float64(1693.3)
```

```python
# “全部使用瓶装水”的情景稍后定义，因为它能满足酒店的全部用水需求。

scen_param = pd.DataFrame(
    {1: (800, 800), 2: (900, 1000), 3: (1000, 1300), 4: (np.inf, 450)}
).T
scen_param
```

**输出：**

```text
        0       1
1   800.0   800.0
2   900.0  1000.0
3  1000.0  1300.0
4     inf   450.0
```

```python
scen_param["uinit_cost"] = scen_param.iloc[:3, 0] + bottle_water_mean
scen_param["all_water_cost"] = bottle_water_mean
scen_param
```

**输出：**

```text
        0       1  uinit_cost  all_water_cost
1   800.0   800.0      2493.3          1693.3
2   900.0  1000.0      2593.3          1693.3
3  1000.0  1300.0      2693.3          1693.3
4     inf   450.0         NaN          1693.3
```

```python
# _, ax = plt.subplots(figsize=(8, 6))

# ax.bar(range(4), cost_ls, color='blue')
# ax.set(xticks=np.arange(4),
#        xticklabels=['Unit1', 'Unit2', 'Unit3', 'All bottle water'],
#        xlabel='Scenario',
#        ylabel='Cost',
#        title='Cost of each scenario')

#
```

---

## 4. 针对讲义 3 中前三个“动态模拟”问题，任选其一编写代码

### 讲义 3 — 问题 1

Gotham 出租车公司拥有 500 辆出租车。在任意使用日，一辆出租车有 0.4% 的概率发生故障。故障车辆会在夜间被拖到公司的维修车间，并在修好的次日重新投入运营。出租车在车间停留的每一天都会使公司损失 350 美元的利润。

Gotham 正在考虑雇佣三名修理工到车间工作：Larry、Moe 和 Curly。每人每天可以修理 1 至 3 辆出租车。

- Larry 每天成本为 300 美元。在任意一天，他有 20% 的概率只能修 1 辆，有 40% 的概率能修 2 辆，另有 40% 的概率能修 3 辆。
- Moe 每天成本为 250 美元。在任意一天，他能修 1 辆、2 辆或 3 辆的概率相等。
- Curly 每天成本为 200 美元。在任意一天，他有 50% 的概率只能修 1 辆，30% 的概率能修 2 辆，20% 的概率能修 3 辆。

公司可以任意组合雇佣这三名修理工：任意一人、任意两人，或三人全部雇佣。

**请解释为什么在进行任何模拟之前，就可以判断只雇佣 Curly 的方案不可行。** `explain this`

对上述每种可能性进行 **每次 100 天、共 200 次试验** 的模拟。哪种方案的平均成本最低？采用该方案时，车间中出租车的平均数量是多少？

```python
from itertools import product
```

```python
def hires(*cols):
    """
    为各列生成一个 0-1 组合矩阵
    """
    matrix_0_1 = product([0, 1], repeat=len(cols))
    assign_df = pd.DataFrame([*matrix_0_1], columns=cols)
    return assign_df.iloc[1:, :]


hr_df = hires("Larry", "Curly", "Moe")
hr_df
```

**输出：**

```text
   Larry  Curly  Moe
1      0      0    1
2      0      1    0
3      0      1    1
4      1      0    0
5      1      0    1
6      1      1    0
7      1      1    1
```

#### def repairTrials_dic()

```python
def repairs(names, cars, probs, days=101):
    repair_dict = {
        name: stats.rv_discrete(values=(car, prob)).rvs(size=days)
        for name, car, prob in zip(names, cars, probs)
    }

    return pd.DataFrame(repair_dict)


names = ("Larry", "Curly", "Moe")
cars = ((1, 2, 3), (1, 2, 3), (1, 2, 3))
probs = ((0.2, 0.4, 0.4), (1 / 3, 1 / 3, 1 / 3), (0.5, 0.3, 0.2))

repairs(names, cars, probs)
```

**输出：**

```text
     Larry  Curly  Moe
0        3      1    1
1        3      3    3
2        3      3    3
3        3      1    3
4        3      1    3
..     ...    ...  ...
96       2      3    1
97       3      1    1
98       3      3    1
99       2      1    2
100      1      3    2

[101 rows x 3 columns]
```

```python
repair_df = repairs(names, cars, probs)
repairs = repair_df.dot(hr_df.T)
repairs
```

**输出：**

```text
     1  2  3  4  5  6  7
0    1  1  2  3  4  4  5
1    1  3  4  2  3  5  6
2    1  3  4  3  4  6  7
3    1  1  2  2  3  3  4
4    2  1  3  2  4  3  5
..  .. .. .. .. .. .. ..
96   3  1  4  3  6  4  7
97   1  1  2  3  4  4  5
98   1  1  2  2  3  3  4
99   3  1  4  2  5  3  6
100  3  1  4  1  4  2  5

[101 rows x 7 columns]
```

```python
def broken(strategy, seed=None, days=101):
    if seed:
        random.seed(seed)

    broken_base = stats.binom(n=500, p=0.004).rvs(size=days)

    broken_df = pd.DataFrame(
        {"broken_base": broken_base, "repair_0": repairs.loc[:, strategy]}
    )

    # 逐行遍历
    remains = 0
    for day in range(broken_df.shape[0]):
        # 当日坏车数量 + 此前剩余量
        daily_broken = broken_df.loc[day, "broken_base"] + remains
        # 当日维修能力
        daily_repair = broken_df.loc[day, "repair_0"]

        # 维修能力<=坏车数量
        remains = daily_broken - daily_repair if daily_broken >= daily_repair else 0
        # 记录当日坏车剩余量
        broken_df.loc[day, "broken_remain"] = remains

    return broken_df


broken_df = broken(3)
broken_df
```

**输出：**

```text
     broken_base  repair_0  broken_remain
0              2         2            0.0
1              1         4            0.0
2              4         4            0.0
3              2         2            0.0
4              2         3            0.0
..           ...       ...            ...
96             3         4            0.0
97             1         2            0.0
98             1         2            0.0
99             0         4            0.0
100            4         4            0.0

[101 rows x 3 columns]
```

```python
import multiprocessing
import os
```

```python
if os.name == "posix":
    multiprocessing.set_start_method("fork")
```

```python
def broken_mean(strategy, seed=None, days=101, trials=1000):
    remain_df = broken(strategy, seed=seed, days=days)["broken_remain"]

    for _ in range(trials - 1):
        remain_df += broken(strategy)["broken_remain"]

    return np.ceil(remain_df / trials)


with multiprocessing.Pool(10) as pool:
    broken_means = pool.map(broken_mean, range(1, 8))

broken_means_df = pd.DataFrame(broken_means).T
broken_means_df.columns = [f"broken_remain_{stg}" for stg in range(1, 8)]
broken_means_df
```

**输出：**

```text
     broken_remain_1  broken_remain_2  broken_remain_3  broken_remain_4  \
0                2.0              2.0              1.0              1.0
1                3.0              1.0              1.0              1.0
2                4.0              1.0              1.0              1.0
3                5.0              2.0              1.0              1.0
4                5.0              3.0              1.0              2.0
..               ...              ...              ...              ...
96              40.0              9.0              1.0              4.0
97              41.0             10.0              1.0              3.0
98              43.0             11.0              2.0              4.0
99              42.0             12.0              1.0              4.0
100             41.0             14.0              1.0              5.0

     broken_remain_5  broken_remain_6  broken_remain_7
0                1.0              1.0              1.0
1                1.0              1.0              1.0
2                1.0              1.0              1.0
3                1.0              1.0              1.0
4                1.0              1.0              1.0
..               ...              ...              ...
96               1.0              1.0              1.0
97               1.0              1.0              1.0
98               1.0              1.0              1.0
99               1.0              1.0              1.0
100              1.0              1.0              1.0

[101 rows x 7 columns]
```

```python
_, ax = plt.subplots(figsize=(8, 6))

for i in range(7):
    df_mean = broken_means_df[f"broken_remain_{i + 1}"]
    t = np.arange(0, 101)
    ax.plot(df_mean, label=f"strategy: {i + 1}")

ax.set(xlabel="Day", ylabel="Broken cars")
ax.legend()
```

**输出：**

![输出图像](zsh_files/cell49_out1.png)

---

## 5. 修改讲义 3 中的问题 4

现在假设：如果一项服务无法在第二天完成，则有 90% 的概率会在再下一天结束时完成，此时总收费为 2,100 美元。

如果服务未能在三天内完成，卡车将以“未修好”的状态返还，公司只能收到 1,000 美元。除此前题目要求的问题外，还请给出测试期内仍处于“未修好”状态的卡车总数的统计信息。

### 原始题目

你管理 Big-Rig 服务中心，该中心为大型卡车提供维修服务，生意十分红火。

每天早晨抵达该设施需要维修的卡车数量可以很好地用均值为 3.8 的泊松随机变量建模。

如果有空闲的维修工位，你会立即开始为一辆抵达的卡车提供服务。

无法立即安排空闲工位的卡车不会等待，而是直接前往竞争对手的设施。

你目前有 5 个维修工位，但由于经常不得不拒绝业务，你正在考虑扩建到 **6 个、7 个，甚至 8 个工位。**

包括债务偿还、保险和税费在内，这些扩建方案折算为每日成本如下：

|    工位总数    | 每日成本 |
| :------------: | :------: |
| 6（增加 1 个） | 175 美元 |
| 7（增加 2 个） | 325 美元 |
| 8（增加 3 个） | 475 美元 |

维修一辆卡车可能需要 1 天、2 天或 3 个完整工作日；你无法事先知道维修需要多长时间。

有 30% 的概率一辆卡车可以在一天结束时完成，此时收费 800 美元。

已知第一天内无法完成服务，则有 75% 的概率会在第二天结束时完成，此时总收费为 1,500 美元。

否则，完成服务需要三个完整工作日，收费为 2,100 美元。

你的运营成本为每工位每天 425 美元。

你是否应该扩建设施？如果应该，需要增加多少个维修工位？在该工位数量下，平均每天被拒绝的服务请求是多少？

```python
# 对不同情景各做 1000 次试验，每次 100 天
N = 1000

cost_bay_scenarios = {5: 0, 6: 175, 7: 325, 8: 475}

# 天数
n_days = 100
```

```python
from itertools import repeat
```

```python
np.array([1, 1 / 2, 1 / 3]) * np.array([6, 7, 8])
```

**输出：**

```text
array([6.        , 3.5       , 2.66666667])
```

```python
def bay_repairs(names, cars, probs, days=101):
    repair_dict = {
        name: stats.rv_discrete(values=(car, prob)).rvs(size=days)
        for name, car, prob in zip(names, cars, probs)
    }

    return pd.DataFrame(repair_dict)


names = ("6 Bays", "7 Bays", "8 Bays")
cars = np.array(
    [
        np.array([1, 1 / 2, 1 / 3]) * 6,
        np.array([1, 1 / 2, 1 / 3]) * 7,
        np.array([1, 1 / 2, 1 / 3]) * 8,
    ]
)
probs = repeat((0.3, 0.75 * (1 - 0.3), 0.25 * (1 - 0.3)), 3)

bay_repairs(names, cars, probs)
```

**输出：**

```text
     6 Bays    7 Bays    8 Bays
0       3.0  7.000000  4.000000
1       3.0  2.333333  4.000000
2       3.0  7.000000  4.000000
3       6.0  3.500000  4.000000
4       2.0  3.500000  4.000000
..      ...       ...       ...
96      6.0  2.333333  2.666667
97      2.0  3.500000  4.000000
98      3.0  7.000000  4.000000
99      3.0  3.500000  8.000000
100     2.0  3.500000  4.000000

[101 rows x 3 columns]
```

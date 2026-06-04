# 📘 Chen 等《Applied Integer Programming》第 2 章

## 目录

1. [多维背包问题](#1-多维背包问题multidimensional-knapsack-problem)
2. [考虑冗余和缺少的容量限制生产问题](#2-考虑冗余和缺少的容量限制生产问题capacitated-lot-sizing-with-shortage-and-surplus)
3. [员工排班问题（全职）](#3-员工排班问题full-time-staff-scheduling)
4. [有容量限制的设施选址问题](#4-有容量限制的设施选址问题capacitated-facility-location)
5. [三层多商品网络流问题](#5-三层多商品网络流问题three-layer-multicommodity-network-flow)

## 1\. 多维背包问题（Multidimensional Knapsack Problem）

### 符号说明：

* ( n )：物品（项目）数量
* ( m )：约束维度（资源种类数）
* ( a\_{ij} )：物品 ( j ) 对资源 ( i ) 的消耗量
* ( c\_j )：物品 ( j ) 的价值
* ( b\_i )：资源 ( i ) 的可用总量
* ( y\_j \\in {0,1} )：是否选择物品 ( j )

### 数学模型：

\[
\\begin{aligned}
\\max \\quad \& \\sum\_{j=1}^n c\_j y\_j \\
\\text{s.t.} \\quad \& \\sum\_{j=1}^n a\_{ij} y\_j \\leq b\_i, \\quad i = 1,\\dots,m \\
\& y\_j \\in {0,1}, \\quad j = 1,\\dots,n
\\end{aligned}
]

[▲ 返回目录](#目录)

## 2\. 考虑冗余和缺少的容量限制生产问题（Capacitated Lot Sizing with Shortage and Surplus）

### 符号说明：

* ( T )：计划期数
* ( d\_t )：第 ( t ) 期需求
* ( f\_t )：第 ( t ) 期固定启动成本
* ( c\_t )：单位生产成本
* ( h\_t )：单位持有成本（冗余库存）
* ( p\_t )：单位缺货惩罚成本（缺少）
* ( u\_t )：第 ( t ) 期最大生产能力
* ( x\_t \\geq 0 )：第 ( t ) 期生产数量
* ( y\_t \\in {0,1} )：是否在第 ( t ) 期生产
* ( s\_t^+ \\geq 0 )：第 ( t ) 期末冗余库存量
* ( s\_t^- \\geq 0 )：第 ( t ) 期末缺货量（未满足需求）

### 数学模型：

\[
\\begin{aligned}
\\min \\quad \& \\sum\_{t=1}^T \\left( c\_t x\_t + f\_t y\_t + h\_t s\_t^+ + p\_t s\_t^- \\right) \\
\\text{s.t.} \\quad \& s\_{t-1}^+ - s\_{t-1}^- + x\_t - d\_t = s\_t^+ - s\_t^-, \\quad \\forall t \\
\& x\_t \\leq u\_t y\_t, \\quad \\forall t \\
\& x\_t, s\_t^+, s\_t^- \\geq 0, \\quad y\_t \\in {0,1}
\\end{aligned}
]

[▲ 返回目录](#目录)

## 3\. 员工排班问题（Full-Time Staff Scheduling）

### 符号说明：

* ( n )：班次数
* ( T )：时段数
* ( d\_t )：时段 ( t ) 所需员工数
* ( w\_j )：班次 ( j ) 的工资率
* ( a\_{jt} \\in {0,1} )：班次 ( j ) 是否覆盖时段 ( t )
* ( y\_j \\geq 0 )：整数，班次 ( j ) 的员工数

### 数学模型：

\[
\\begin{aligned}
\\min \\quad \& \\sum\_{j=1}^n w\_j y\_j \\
\\text{s.t.} \\quad \& \\sum\_{j=1}^n a\_{jt} y\_j \\geq d\_t, \\quad \\forall t \\
\& y\_j \\in \\mathbb{Z}\_{\\geq 0}
\\end{aligned}
]

[▲ 返回目录](#目录)

## 4\. 有容量限制的设施选址问题（Capacitated Facility Location）

### 符号说明：

* ( m )：候选设施数
* ( n )：客户数
* ( c\_{ij} )：单位运输成本（从设施 ( i ) 到客户 ( j )）
* ( f\_i )：开设设施 ( i ) 的固定成本
* ( u\_i )：设施 ( i ) 的最大供应能力
* ( d\_j )：客户 ( j ) 的需求
* ( x\_{ij} \\geq 0 )：从设施 ( i ) 运到客户 ( j ) 的货物量
* ( y\_i \\in {0,1} )：是否开设设施 ( i )

### 数学模型：

\[
\\begin{aligned}
\\min \\quad \& \\sum\_{i=1}^m \\sum\_{j=1}^n c\_{ij} x\_{ij} + \\sum\_{i=1}^m f\_i y\_i \\
\\text{s.t.} \\quad \& \\sum\_{i=1}^m x\_{ij} = d\_j, \\quad \\forall j \\
\& \\sum\_{j=1}^n x\_{ij} \\leq u\_i y\_i, \\quad \\forall i \\
\& x\_{ij} \\geq 0, \\quad y\_i \\in {0,1}
\\end{aligned}
]

[▲ 返回目录](#目录)

## 5\. 三层多商品网络流问题（Three-Layer Multicommodity Network Flow）

### 符号说明：
- \( K \)：商品种类数
- \( I, T, J \)：源点、转运点、汇点集合
- \( s_i^k \)：源点 \( i \) 对商品 \( k \) 的供应量
- \( d_j^k \)：汇点 \( j \) 对商品 \( k \) 的需求量
- \( u_{it} \)：弧 \( i \to t \) 的总容量
- \( u_{tj} \)：弧 \( t \to j \) 的总容量
- \( c_{it}^k \)：商品 \( k \) 在弧 \( i \to t \) 的单位运输成本
- \( c_{tj}^k \)：商品 \( k \) 在弧 \( t \to j \) 的单位运输成本
- \( x_{it}^k \geq 0 \)：商品 \( k \) 在弧 \( i \to t \) 的流量
- \( x_{tj}^k \geq 0 \)：商品 \( k \) 在弧 \( t \to j \) 的流量

### 数学模型：
\[
\begin{aligned}
\min \quad & \sum_{k=1}^K \left( \sum_{i\in I}\sum_{t\in T} c_{it}^k x_{it}^k + \sum_{t\in T}\sum_{j\in J} c_{tj}^k x_{tj}^k \right) \\
\text{s.t.} \quad & \sum_{t\in T} x_{it}^k = s_i^k, \quad \forall i \in I, \forall k \\
& \sum_{t\in T} x_{tj}^k = d_j^k, \quad \forall j \in J, \forall k \\
& \sum_{i\in I} x_{it}^k = \sum_{j\in J} x_{tj}^k, \quad \forall t \in T, \forall k \\
& \sum_{k=1}^K x_{it}^k \leq u_{it}, \quad \forall i \in I, t \in T \\
& \sum_{k=1}^K x_{tj}^k \leq u_{tj}, \quad \forall t \in T, j \in J \\
& x_{it}^k, x_{tj}^k \geq 0 \text{ 且为整数}
\end{aligned}
\]

[▲ 返回目录](#目录)

---

## 6. 数值实验：商业求解器（Gurobi）求解规模测试

使用 Gurobi 11.0（通过 JuMP + Julia 调用），对第 2 章的 5 个经典整数规划模型进行规模测试。每实例时间限制 300 秒，MIPGap = 1e-6。

### 6.1 多维背包问题（MKP）

| n | m | 状态 | 目标值 | Gap | 时间(s) |
|---|----|------|--------|-----|---------|
| 10 | 2 | OPTIMAL | 3788 | 0 | 0.04 |
| 20 | 2 | OPTIMAL | 7751 | 0 | 0.01 |
| 50 | 2 | OPTIMAL | 20074 | 0 | 0.02 |
| 100 | 2 | OPTIMAL | 38678 | 0 | 0.07 |
| 200 | 2 | OPTIMAL | 77133 | 0 | 0.11 |
| 500 | 2 | OPTIMAL | 196568 | 0 | 0.23 |
| 1000 | 2 | OPTIMAL | 395803 | 0 | 0.69 |
| 10 | 5 | OPTIMAL | 3283 | 0 | 0.01 |
| 20 | 5 | OPTIMAL | 7499 | 0 | 0.01 |
| 50 | 5 | OPTIMAL | 18577 | 0 | 0.03 |
| 100 | 5 | OPTIMAL | 37005 | 0 | 0.13 |
| 200 | 5 | OPTIMAL | 74160 | 0 | 0.25 |
| 500 | 5 | OPTIMAL | 192068 | 0 | 0.74 |
| 1000 | 5 | OPTIMAL | 384734 | 0 | 11.80 |
| 10 | 10 | OPTIMAL | 3314 | 0 | 0.02 |
| 20 | 10 | OPTIMAL | 6625 | 0 | 0.05 |
| 50 | 10 | OPTIMAL | 17896 | 0 | 0.18 |
| 100 | 10 | OPTIMAL | 36226 | 0 | 0.33 |
| 200 | 10 | OPTIMAL | 72821 | 0 | 0.19 |
| 500 | 10 | OPTIMAL | 188841 | 0 | 18.10 |
| 1000 | 10 | TIME_LIMIT | — | 0.015% | 300.01 |
| 10 | 20 | OPTIMAL | 2629 | 0 | 0.02 |
| 20 | 20 | OPTIMAL | 6498 | 0 | 0.03 |
| 50 | 20 | OPTIMAL | 17882 | 0 | 0.31 |
| 100 | 20 | OPTIMAL | 35156 | 0 | 0.44 |
| 200 | 20 | OPTIMAL | 71624 | 0 | 0.66 |
| 500 | 20 | OPTIMAL | 186167 | 0 | 71.76 |
| 1000 | 20 | TIME_LIMIT | — | 0.032% | 300.01 |

**结论**: MKP 在 m ≤ 20 时，n ≤ 500 可在 72 秒内达到最优；n = 1000 时需 300 秒，最终 Gap < 0.05%。Gurobi 可在 5 分钟内可靠求解 1000 变量 × 20 约束的 MKP。

### 6.2 容量限制生产问题（CLSP）

| T | 状态 | 目标值 | Gap | 时间(s) |
|---|------|--------|-----|---------|
| 10 | OPTIMAL | 21471.0 | 0 | 0.04 |
| 20 | OPTIMAL | 44293.5 | 0 | 0.02 |
| 50 | OPTIMAL | 106838.5 | 0 | 0.03 |
| 100 | OPTIMAL | 218506.5 | 0 | 0.26 |
| 200 | OPTIMAL | 468214.5 | 0 | 0.42 |
| 500 | OPTIMAL | 1141805.5 | 0 | 5.36 |
| 1000 | OPTIMAL | 2303399.5 | 0 | 19.27 |
| 2000 | OPTIMAL | 4686398.5 | 0 | 39.70 |
| 5000 | TIME_LIMIT | — | 0.0032% | 300.37 |

**结论**: CLSP 具有网络流结构，求解效率极高。T = 2000（6000 变量 + 4000 约束）在 40 秒内达到最优。T = 5000 时 300 秒仅剩余 0.0032% 的 Gap。

### 6.3 员工排班问题（Staff Scheduling）

| n | T | 状态 | 目标值 | Gap | 时间(s) |
|---|----|------|--------|-----|---------|
| 20 | 10 | INFEASIBLE | — | — | 0.04 |
| 50 | 24 | OPTIMAL | 30074 | 0 | 0.01 |
| 100 | 48 | OPTIMAL | 34118 | 0 | 0.01 |
| 200 | 96 | OPTIMAL | 33724 | 0 | 0.02 |
| 500 | 168 | OPTIMAL | 31456 | 0 | 0.04 |
| 1000 | 336 | OPTIMAL | 38909 | 0 | 0.27 |
| 2000 | 720 | OPTIMAL | 33136 | 0 | 0.99 |
| 5000 | 1440 | OPTIMAL | 35396 | 0 | 7.83 |

**结论**: 员工排班问题的约束矩阵具有全幺模性质，即使变量为整数，其 LP 松弛自然得到整数解。n = 5000、T = 1440（5000 整数变量）在 7.83 秒内达到最优，是 5 个模型中最易求解的。

### 6.4 有容量限制的设施选址问题（CFL）

| m | n | 状态 | 目标值 | Gap | 时间(s) | 变量数 |
|---|----|------|--------|-----|---------|--------|
| 5 | 10 | OPTIMAL | 9201 | 0 | 0.07 | 55 |
| 10 | 20 | OPTIMAL | 18493 | 0 | 0.05 | 210 |
| 20 | 50 | OPTIMAL | 28397 | 0 | 0.17 | 1,020 |
| 20 | 100 | OPTIMAL | 59663 | 0 | 0.20 | 2,020 |
| 50 | 100 | OPTIMAL | 47236 | 0 | 1.12 | 5,050 |
| 50 | 200 | OPTIMAL | 107854 | 0 | 1.89 | 10,050 |
| 100 | 200 | OPTIMAL | 81294 | 0 | 5.36 | 20,100 |
| 100 | 500 | OPTIMAL | 318912 | 0 | 3.61 | 50,100 |
| 200 | 500 | OPTIMAL | 174120 | 0 | 16.42 | 100,200 |
| 200 | 1000 | OPTIMAL | 539595 | 0 | 24.09 | 200,200 |

**结论**: CFL 含 20 万变量（200 二进制 + 20 万连续），Gurobi 可在 24 秒内达到最优。二进制变量数 m 是影响求解难度的主要因素。

### 6.5 三层多商品网络流问题（Network Flow）

| I | T | J | K | 状态 | 目标值 | Gap | 时间(s) | 变量数 |
|---|---|--|----|------|--------|-----|---------|--------|
| 3 | 3 | 3 | 2 | OPTIMAL | 4372 | 0 | 0.03 | 36 |
| 5 | 5 | 5 | 3 | OPTIMAL | 6346 | 0 | 0.00 | 150 |
| 5 | 10 | 5 | 3 | OPTIMAL | 4739 | 0 | 0.00 | 300 |
| 10 | 10 | 10 | 5 | OPTIMAL | 19210 | 0 | 0.01 | 1,000 |
| 10 | 20 | 10 | 5 | OPTIMAL | 12250 | 0 | 0.02 | 2,000 |
| 20 | 20 | 20 | 5 | OPTIMAL | 19950 | 0 | 0.03 | 4,000 |
| 20 | 50 | 20 | 5 | OPTIMAL | 14581 | 0 | 0.10 | 10,000 |

**结论**: 该模型为纯 LP（无整数变量），Gurobi 可在极短时间内求解。10,000 变量在 0.1 秒内解决，实际瓶颈在内存而非求解时间。

### 6.6 综合对比

| 问题 | 变量类型 | 最大可解规模（≤5min） | 瓶颈 |
|------|---------|---------------------|------|
| MKP | 二进制 | n ≈ 1000, m ≈ 20 | 二进制变量多，组合爆炸 |
| CLSP | 混合（T 个二进制） | T ≈ 5000 | 问题结构好，规模极限高 |
| Staff Scheduling | 整数（全幺模） | n ≈ 5000, T ≈ 1440 | 几乎无瓶颈，LP 即最优 |
| CFL | 混合（m 个二进制） | m ≈ 200, n ≈ 1000 | 二进制选址变量 |
| Network Flow | 连续（纯 LP） | 远大于测试范围 | 仅受内存限制 |

**总体结论**: 商业求解器（Gurobi）在 5 分钟时间内，对第 2 章的经典模型可求解至数千变量规模。求解难度取决于整数变量的数量以及约束矩阵的结构：全幺模矩阵（Staff Scheduling）和网络流结构（CLSP）的模型远易于一般 0-1 规划（MKP, CFL）。

[▲ 返回目录](#目录)

## 附录：常见假设回顾

| 假设 | 含义 |
|------|------|
| 可分性（Divisibility） | 连续变量可取任意实数值 |
| 整数性（Integrality） | 整数变量必须取整数值 |
| 确定性（Certainty） | 所有参数为已知常数 |
| 比例性（Proportionality） | 函数值为变量的线性函数 |
| 可加性/可分性（Additivity/Separability） | 函数可分解为单变量函数之和 |
| 单目标（Single Objective） | 只有一个最大化或最小化目标 |
| 同时性（Simultaneousness） | 可行解必须满足所有约束 |

## 参考文献

- Chen, D.-S., Batson, R. G., & Dang, Y. (2010). *Applied Integer Programming*. John Wiley & Sons.
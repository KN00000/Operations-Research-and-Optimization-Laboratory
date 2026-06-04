# Operations Research and Optimization Laboratory

## 项目结构

- `AppliedIntegerProgramming/` — 《Applied Integer Programming》学习笔记与数值实验
  - `chapter{N}/` — 各章节目录
    - `note.md` — 章节笔记（文本 agent 维护）
    - `src/` — Julia 源代码（代码 agent 维护）
    - `results/` — 实验输出结果

## Agent 分工

### 代码 Agent
- 负责数值实验的 Julia 代码编写、调试、运行
- 调用 Gurobi 求解器进行求解
- 生成实验数据写入 `results/` 目录
- 确保代码可重复运行

### 文本 Agent
- 使用简洁明确的语言撰写和更新 `.md` 文件
- 将数值实验结果（表格、结论）整理写入对应章节的 `note.md`
- 维护笔记的结构化与可读性

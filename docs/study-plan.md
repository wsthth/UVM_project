# 28 天 UVM 学习计划（正式版）

> **本文件是本项目唯一正式学习路线。** 计划依据本对话前面确定的 28 天安排记录，保持每天的主题、顺序和内容不变。未经用户明确要求，不自行增删、调换或重排课程。

## 学习总目标

用 28 天系统学习 SystemVerilog 与 UVM，并完成一个 APB 相关验证项目。最终能够理解 UVM 验证平台的组成和运行机制，能够独立搭建基本验证环境，使用本地 EDA 工具完成编译、仿真、调试和结果整理。

## 第一周：SystemVerilog

| 天数 | 学习主题 | 内容 |
|---|---|---|
| Day 1 | 数据类型 | logic、wire、数组、队列、关联数组 |
| Day 2 | 面向对象基础 | class、new、句柄、构造函数 |
| Day 3 | 面向对象进阶 | 继承、多态、virtual、深浅拷贝 |
| Day 4 | 随机化机制 | rand、randc、constraint、randomize |
| Day 5 | 进程与通信 | fork join、mailbox、event、semaphore |
| Day 6 | 接口与时序 | interface、modport、clocking block |
| Day 7 | 综合实验 | 使用纯 SV 搭建 FIFO 验证平台 |

## 第二周：UVM 基础

| 天数 | 教材章节/主题 | 内容 |
|---|---|---|
| Day 8 | 第 1 章、2.1～2.2 | 最简单的 UVM 验证平台、driver |
| Day 9 | 第 2.3 节 | transaction、env、monitor |
| Day 10 | 第 2.3 节 | agent、reference model、scoreboard |
| Day 11 | 第 2.4 节 | sequence、sequencer、driver 握手 |
| Day 12 | 第 2.5 节 | base_test、测试用例启动 |
| Day 13 | 第 3 章 | object、component、树形结构、config_db |
| Day 14 | 综合实验 | 脱离书本独立搭建完整 FIFO UVM 平台 |

## 第三周：UVM 核心机制

| 天数 | 教材章节/主题 | 内容 |
|---|---|---|
| Day 15 | 第 4 章：TLM | port、export、imp 的区别 |
| Day 16 | 第 4 章：TLM | analysis_port、TLM FIFO、组件间通信 |
| Day 17 | 第 5 章：Phase | build、connect、run、report |
| Day 18 | 第 5 章：Objection | 仿真启动、结束、时间控制 |
| Day 19 | 第 6 章：Sequence | 握手机制、仲裁、virtual sequence |
| Day 20 | 第 8 章：Factory | 类型注册、type override、instance override |
| Day 21 | 第 7、9 章 | RAL 寄存器模型入门、代码复用 |

## 第四周：项目实战

| 天数 | 学习主题 | 内容 |
|---|---|---|
| Day 22 | 项目需求分析 | APB 协议、DUT、验证计划 |
| Day 23 | 搭建 APB Agent | transaction、driver、monitor、sequencer |
| Day 24 | 自动比对 | reference model、scoreboard |
| Day 25 | 测试用例开发 | 读写、随机地址、连续访问、等待周期 |
| Day 26 | 异常场景验证 | 复位、非法地址、错误响应、SVA |
| Day 27 | 覆盖率与回归 | covergroup、cross coverage、多随机种子 |
| Day 28 | 项目总结 | 整理源码、波形、验证报告、面试问题 |

## 每日固定学习流程

1. **教材学习：** 以张强《UVM实战（卷Ⅰ）》为 UVM 阶段主教材。每天开始时先核对教材实际目录、章节和对应内容，再标明当天学习的章节/小节；不得凭印象编造页码或章节。
2. **知识讲解：** 按照当天计划讲解概念、原理和执行机制，保留教材的术语与组织方式。
3. **代码分析：** 结合教材例程或当天知识点的代码逐行分析；教材之外的补充内容必须明确标记为“扩展知识”。
4. **独立练习：** 每天安排需要用户亲自编写或修改的代码练习。
5. **EDA 实践：** 在用户的 Linux 虚拟机中使用 VCS 编译/仿真；需要观察信号时使用 Verdi 查看波形。给出可直接执行的命令，并根据实际终端输出排查问题。
6. **当天考核：** 通过概念题、代码分析或实验检查掌握情况；完成考核和实践后，才能将当天标记为完成。
7. **GitHub 归档：** 每天将学习笔记、练习代码、脚本、实际仿真日志/结果和进度更新提交到本仓库。
8. **面试准备（自 Day 6 起）：** 每天整理本日知识点相关的潜在面试题、参考回答、典型追问及易错点，联系教材、代码和真实实验；写入每日笔记并持续更新 [面试题库](interview-questions.md)。如进行面试模拟考核，保存用户实际回答与批改。此项仅扩展每日归档规范，不改变原 28 天学习主题及顺序。

## 进度记录规则

- 每天只依据本表推进，不另起一套课程。
- 没有完成的任务保持未完成状态。
- 预期输出不能冒充实际仿真结果；未运行或未验证的代码明确标记为“待验证”。
- 环境检查通过不等于设计仿真通过。
- 若发现教材章节编号与本计划的标注不一致，先核对教材并向用户说明，不擅自改写 28 天主题或顺序。
- 当前进度以 [学习进度](progress.md) 为准。

# Day 1：数据类型（已完成）

## 今日范围（固定 28 天计划）

- `logic`
- `wire`
- 数组
- 队列（Queue）
- 关联数组（Associative Array）

## 教材对照：张强《UVM实战（卷Ⅰ）》

这一天不是教材中的独立章节，而是为后续阅读 UVM 验证平台代码做的 SystemVerilog 预备课。今天先从教材中真实出现的声明和用法入手：

1. **第 2 章 2.2 节的 testbench 示例（代码清单 2-6）**：顶层 testbench 使用 `wire` 连接 DUT 输出信号。由此理解 net 与 testbench 信号连接的角色。
2. **第 2 章 2.2.4 节（代码清单 2-13）**：interface 中声明 `logic [7:0] data` 和 `logic valid`。由此理解 interface 中信号的声明。
3. **第 2 章 2.3.7 节（代码清单 2-52、2-55、2-57）**：
   - transaction 中有 `byte pload[]` 动态数组；
   - driver/monitor 使用动态数组和字节流；
   - monitor 中出现 `byte unsigned data_q[$]` 队列、`byte unsigned data_array[]` 动态数组，以及 `logic [7:0] data`、`logic valid`；
   - monitor 先把采样到的字节放入队列，再复制到动态数组，之后调用 `unpack_bytes`。这说明队列和动态数组在实际验证代码中各有用途。

**教材边界说明：** 当前可检索的《UVM实战（卷Ⅰ）》正文中没有检索到“关联数组/associative array”的专门讲解。因此，关联数组按 28 天计划讲授，但明确标记为本日扩展知识，不冒充教材原文。

## 一、logic 与 wire

- `logic` 是四态数据类型，可表示 0、1、X、Z。教材的 interface 示例用它声明 data 和 valid。
- `wire` 是 net 类型，适合表示连续连接/由连续赋值或模块端口驱动的网络。教材的顶层 testbench 示例用它连接 DUT 输出。
- 两者不能简单理解为“新旧类型替换关系”：`logic` 说明数据类型，`wire` 说明网络对象类型。
- 常见约定：过程块中赋值的 testbench 变量使用 `logic`；连续赋值或模块输出连接使用 `wire`。具体仍需看驱动方式和多驱动需求。

## 二、数组

- **Packed vector**：例如 `logic [7:0] data`，表示一个 8 位向量。
- **固定大小 unpacked array**：例如 `logic [7:0] mem [0:3]`，表示 4 个元素，每个元素 8 位。
- **动态数组**：例如教材中的 `byte pload[]`，声明后需要分配大小（`new[N]`）才能使用。
- 访问元素使用下标；遍历可以使用 `foreach`。

## 三、队列（Queue）

- 声明形式：`byte unsigned data_q[$]`。
- 队列长度可动态变化。
- 常用操作：`push_back()`、`push_front()`、`pop_back()`、`pop_front()`、`size()`。
- 教材第 2 章 2.3.7 节的 monitor 示例用队列收集总线字节，再转成动态数组交给 `unpack_bytes`。

## 四、关联数组（扩展知识）

- 示例声明：`byte unsigned mem_by_addr[int unsigned]`。
- 使用键值访问元素，适合稀疏索引；不需要像普通定长数组那样连续分配所有索引。
- 常用方法：`exists(key)`、`num()`、`delete(key)`。

## 实验

源代码：[`labs/day01/day1_data_types.sv`](../../labs/day01/day1_data_types.sv)

在 Linux 虚拟机中运行：

```bash
cd ~/th_projects/UVM_project
git pull origin main
cd labs/day01
vcs -full64 -sverilog day1_data_types.sv -o simv
./simv
```

### 实际运行记录（2026-12-07）

用户在虚拟机执行 `./simv`，成功得到以下关键输出：

```text
logic src = a5, wire_view = a5
after src=X: logic src = xxxxxxxx, wire_view = xxxxxxxx
fixed_array[0] = 10
fixed_array[1] = 11
fixed_array[2] = 12
fixed_array[3] = 13
dynamic_array[0] = 20
dynamic_array[1] = 21
dynamic_array[2] = 22
dynamic_array[3] = 23
queue size before pop = 3
pop_front = aa
queue size after pop = 2
copied dynamic_array[0] = bb
copied dynamic_array[1] = cc
mem_by_addr[1000] = 5a
associative array entries = 2
===== Simulation finished =====
$finish called
Time: 2000 ps
```

本次仿真运行成功，输出与代码逻辑一致。用户完成随堂测试 5/5，并正确推理：把 `pop_front()` 改为 `pop_back()` 后会取出 CC，剩余 AA、BB。

### pop_back 修改后的实测结果（2026-12-07）

用户将 `pop_front()` 修改为 `pop_back()` 后，运行更新后的仿真程序，实际截图输出：

```text
queue size before pop = 3
pop_back = cc
queue size after pop = 2
copied dynamic_array[0] = aa
copied dynamic_array[1] = bb
===== Simulation finished =====
$finish at simulation time 2000
Time: 2000 ps
```

这证明从队尾取出 CC，剩余 AA、BB，并成功复制到动态数组。仿真正常结束。

## 五、随堂测试记录

- **测试结果：5/5，全部正确。**
- 当时的学习记录确认用户完成了 5 道随堂题且全部答对。
- **历史记录限制：** 目前可检索到的对话与仓库旧笔记没有保留这 5 道题的完整原始题干、选项和用户逐题作答。因此这里如实保留成绩，不根据知识点反向编造“原题”或把后来整理的复习题冒充当时的测试。若之后找到原始题目，再补齐逐题原文、用户答案和标准答案。

## 六、用户的思考、问题与课堂解答

### 队列 pop_front() 与 pop_back() 的区别

**实验中的队列内容：** 队列依次存放 `AA`、`BB`、`CC`。

**课堂讨论的问题：** 如果把原代码中的 `pop_front()` 改成 `pop_back()`，会取出哪个元素，队列中还剩下什么？

**用户当时的原话：**

> CC，剩余AA和BB

**解答与确认：** 用户的判断正确。`pop_back()` 从队尾取出元素，因此取出 `CC`，队列剩余 `AA`、`BB`。随后用户亲自在虚拟机中将代码改为 `pop_back()` 并重新运行，截图得到：

```text
queue size before pop = 3
pop_back = cc
queue size after pop = 2
copied dynamic_array[0] = aa
copied dynamic_array[1] = bb
```

这不仅是概念推理，也通过 VCS 实际仿真验证了结果。队列剩余的 `AA`、`BB` 随后被复制到动态数组。

### 其他问题与原始问答的保存说明

Day 1 的课程还覆盖了 `logic` / `wire`、固定数组、动态数组、队列和关联数组。当前可检索到的材料包含这些知识点的课堂讲解摘要和实验输出，但没有完整保留用户当时围绕每个知识点提出的所有原话问题及助手逐条回答。为避免把助手的教学总结误写成用户本人提出的问题，本笔记暂不虚构这些问答；后续若能从原始聊天记录恢复，将继续按“用户原话—解答—结论”补充。

## 七、当天总结与完成情况

- 能区分 `logic` 与 `wire` 的用途及驱动语义；
- 能区分 packed vector、固定大小数组和动态数组；
- 能使用队列的 push/pop 操作，并理解 `pop_front()` 从队首取出、`pop_back()` 从队尾取出；
- 能使用关联数组按键读写并检查键是否存在；
- 在虚拟机使用 VCS 成功运行实验；
- 随堂测试成绩 5/5；
- 用户正确推理并实际验证 `pop_back()` 取出 `CC`、剩余 `AA` 和 `BB`。

**Day 1 已完成。下一讲按正式 28 天计划进入 Day 2：面向对象基础（class、new、句柄、构造函数）。**

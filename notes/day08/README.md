# Day 8：最简单的 UVM 验证平台与 Driver

日期：2026-12-10  
正式计划：第二周 UVM 基础，教材第 1 章、2.1～2.2 节。以仓库中的 28 天正式计划为准；本笔记记录本日实际讲解、实验和考核，不补造教材页码。

## 1. 本日学习目标与知识点

### 1.1 UVM 是什么

UVM（Universal Verification Methodology）是基于 SystemVerilog 的验证方法学及类库。它提供标准化的验证组件、Factory、配置机制、Phase 调度和报告机制，帮助构建可复用、可扩展的验证平台。

### 1.2 uvm_object 与 uvm_component

| 对比 | uvm_object | uvm_component |
|---|---|---|
| 主要用途 | 数据对象、事务等 | 验证平台中的结构组件 |
| 组件树 parent-child | 不具备组件层次关系 | 具有组件层次关系 |
| UVM Phase | 不参与组件 Phase 调度 | 参与 UVM Phase 调度 |
| 常见例子 | Transaction / sequence item | Test、Env、Agent、Driver、Monitor、Scoreboard |

Transaction 通常继承 `uvm_sequence_item`，最终属于 object 体系；Driver 通常继承 `uvm_driver`，属于 component 体系。

### 1.3 component 构造函数

```systemverilog
function new(string name, uvm_component parent);
    super.new(name, parent);
endfunction
```

- `name`：当前组件实例名称。
- `parent`：父组件句柄，不是“父类的名字”。
- `super.new(name, parent)`：调用父类构造函数，初始化继承自父类的组件信息及层次关系。

创建组件时常见写法：

```systemverilog
my_driver::type_id::create("drv", this);
```

其中 `"drv"` 是新组件的实例名，`this` 是创建它的父组件。

### 1.4 Factory 注册

```systemverilog
`uvm_component_utils(my_driver)
```

将 `my_driver` 类型注册到 UVM Factory，使其能够通过 Factory 创建，并支持 Factory Override。它注册的是类类型，不是提前创建一个 Driver 实例。

### 1.5 run_test 与 Phase

调用 `run_test()` 后，UVM 负责创建测试并启动 Phase 调度。UVM 按阶段管理组件的构建、连接和运行；组件的 `main_phase` 由 Phase 机制调用，不需要用户在顶层手工逐个调用。

简化理解：

```text
run_test()
  -> 创建 Test
  -> 构建组件层次
  -> 执行 UVM Phase 调度
  -> 调用各组件相应 Phase
  -> 进入 main_phase 等运行阶段
```

### 1.6 Objection

- `raise_objection(this)`：声明当前组件仍有工作未完成，阻止对应运行阶段过早结束。
- `drop_objection(this)`：工作完成，释放该组件持有的 objection。
- 如果没有组件持有 objection，运行阶段可以结束；如果 raise 后忘记 drop，阶段可能无法正常结束，仿真可能持续到全局 timeout 或其他终止条件。

`wait(condition)` 与 objection 作用不同：wait 只让当前过程等待条件；objection 用于向 UVM Phase 管理机制声明阶段仍需保持运行。

### 1.7 virtual interface 与 config_db

静态 interface 实例连接 DUT；动态创建的 class 组件通过 virtual interface 句柄访问该实例。

Driver 通过 `uvm_config_db#(virtual my_if)::get(...)` 获取接口，不直接依赖顶层 Testbench 的层次路径，从而降低组件耦合、提高复用性。

set/get 必须匹配配置类型、查找范围/组件路径和 field name。field name 不匹配时，get 失败；若代码对失败调用 `uvm_fatal`，仿真会终止。

### 1.8 UVM 日志 verbosity

日志打印遵循阈值规则：日志 verbosity 小于或等于当前阈值时才打印。

例如当前阈值为 `UVM_MEDIUM`：
- `UVM_LOW`：打印。
- `UVM_MEDIUM`：打印。
- `UVM_HIGH`：过滤。

### 1.9 main_phase 与 NBA

两者不是同一层级的概念：
- `main_phase` 是 UVM 的运行阶段，用于组织验证组件的执行。
- NBA 是 SystemVerilog 仿真时间槽中的事件调度区域，用于更新非阻塞赋值的左值。

## 2. 实验记录

### 实验 0：基础 UVM 平台编译、仿真和波形

### Day 8 原始实验源码归档

用户于 2026-12-10 在当前对话中提供了完整的 `day8_first_uvm.sv` 源码。已按用户粘贴内容保存至仓库：[`labs/day08/day8_first_uvm.sv`](../../labs/day08/day8_first_uvm.sv)。

归档保留用户提供的 `timescale 7ns/1ps`、`my_if`、DUT、`my_driver`、`top_tb`、config_db、objection、UVM 日志及 VCD dump 代码；未擅自重构或改写实验逻辑。此次通过 GitHub 提交源码，因此不依赖虚拟机的剪贴板或 `git push` 网络连接。


用户报告首次遇到环境/编译问题后，后续运行成功，并确认看到了 Verdi 波形。编译输出曾显示 VCS inline pass、UVM package 与模块编译完成，生成 `simv_uvm`。本笔记只记录用户确认成功及看到波形，不补写未提供的信号列表或波形细节。

### 实验 1：注释 Objection

操作：同时注释 Driver `main_phase` 中的 `phase.raise_objection(this)` 和 `phase.drop_objection(this)`，重新编译并运行。

用户提供的终端截图实际显示：
- `main_phase` 在 0ns 被调用。
- 没有出现预期的数据发送记录。
- UVM Report Summary 中无 UVM_FATAL、UVM_ERROR。
- 仿真在 0ns 结束，`$finish` 来自 UVM root。

结论：没有 objection 时，UVM 不需要等待 Driver 中的 wait/发送循环完成，运行阶段可以立即结束，尚未完成的 phase task 会被终止。这验证了 objection 与普通过程 wait 的职责不同。

### 实验 2：Config DB field name 错误注入

操作：将顶层 `uvm_config_db::set` 的 field name 从 `"vif"` 改为 `"wrong_vif"`，而 Driver 的 `get` 仍查找 `"vif"`。

用户截图中的实际报告摘要：
- `UVM_FATAL : 1`
- 仿真在 0ns 结束。

结论：set 与 get 的配置 field name 不匹配，Driver 无法取得 virtual interface，触发 fatal。之后应恢复正确字段名，并重新编译，不能只恢复源文件而继续运行旧的 `simv_uvm`。

### 实验 3：UVM 日志过滤

操作：分别用 `+UVM_VERBOSITY=UVM_LOW` 和 `+UVM_VERBOSITY=UVM_HIGH` 运行，并通过 grep 统计 DEBUG 日志。

排错记录：第一次统计 low.log/high.log 都是 0，但当时可执行文件仍包含 Config DB 错误版本，仿真在 0ns 因 UVM_FATAL 结束，不能据此判断 verbosity 过滤效果。随后重新编译并重新运行，用户报告已完成实验；但最终 grep 计数截图/具体数值未提供。

归档原则：不把预期的 LOW=0、HIGH=8 写成已核验实测结果。理论预期是 LOW 阈值过滤 UVM_HIGH，HIGH 阈值允许 UVM_HIGH 日志打印；实际数量以用户最终日志为准。

### 关键工程经验：源文件与可执行文件

修改 `.sv` 源文件不会自动改变已经生成的 `simv_uvm`。源代码恢复或修改后，必须重新执行 VCS 编译，生成新的可执行文件，再运行仿真。否则可能仍在运行旧版本，造成排错误判。

## 3. Day 8 随堂测试

满分 100 分，10 题，每题 10 分。用户提交的原始答案与评分：

| 题号 | 用户答案摘要 | 得分 | 批改要点 |
|---|---|---:|---|
| 1 | UVM 是基于 SystemVerilog 的验证方法学和类库 | 10 | 正确 |
| 2 | 一个是数据对象，一个是 UVM 组件 | 9 | 正确；需补充 object 不参与 component Phase、component 有树形层次 |
| 3 | 自己的名字、父类的名字、创建父类 | 5 | `parent` 是父组件句柄，不是父类名字；`super.new` 是调用父类构造函数进行初始化 |
| 4 | 注册一个 driver | 7 | 方向正确；是把类类型注册到 Factory，支持 factory create/override，不是创建实例 |
| 5 | run_test 会自动调用，这就是使用 UVM 的原因 | 8 | 基本正确；由 UVM Phase scheduler 调度组件的 phase |
| 6 | 直接退出结束，不能进行仿真 | 8 | 本实验情形正确；更准确地说当前运行阶段无 objection 时可以结束，其他组件仍持有 objection 时不会立即结束 |
| 7 | 一直运行，直至超时 | 9 | 正确；忘记 drop 会使对应 phase 无法正常结束 |
| 8 | 统一管理、更换组件、不用强绑定 | 10 | 正确，体现 config_db 降低组件耦合 |
| 9 | 选择 UVM_LOW 日志 | 10 | 正确；UVM_MEDIUM 阈值会打印 UVM_LOW，不打印 UVM_HIGH |
| 10 | main_phase 是调度阶段，NBA 是非阻塞赋值 | 9 | 正确；前者是 UVM Phase，后者是 SV event region |

**总分：85/100。**

### 本次重点订正

1. `parent` 是父组件对象句柄，不是父类名称。
2. `super.new(name, parent)` 调用父类构造函数并初始化继承的组件信息。
3. `uvm_component_utils` 注册类类型到 Factory，不等于创建 Driver 实例。
4. 没有 objection 时，UVM Phase 可能结束并终止尚未完成的任务；`wait` 不能替代 objection。
5. 修改源文件后必须重新编译，才能保证运行的是新版本。

## 4. 用户主动提出的问题与解答

### Q1. Transaction 是什么？是组件吗？

Transaction 是描述一次验证操作的数据对象，不是 Driver/Monitor 这样的 UVM component。它通常继承 `uvm_sequence_item`，用于携带地址、数据、控制信息等事务字段。Driver 将 Transaction 转换为接口信号；Monitor 从接口采样并重建 Transaction。

### Q2. main_phase 与 NBA 调度区域有什么关系？

两者不是同一概念。UVM Phase 管理组件何时执行；SV NBA 管理同一仿真时间步内非阻塞赋值何时更新。一个 UVM phase task 内部执行的 SV 语句仍遵循 SystemVerilog 事件调度规则。

### Q3. 为什么恢复源码后仍可能运行 Fatal？

VCS 运行的是上一次编译生成的可执行文件。恢复源码后未重新编译，旧 `simv_uvm` 仍可能包含错误的 field name。需要重新编译，再运行。

## 5. 面试常见问题及参考回答

### Q1. UVM 是什么？

UVM 是基于 SystemVerilog 的验证方法学和类库，提供组件结构、Phase、Factory、配置、报告等标准机制。

### Q2. uvm_object 和 uvm_component 的核心区别？

object 体系用于数据对象等，不具备 component 树形层次，也不参与组件 Phase；component 体系用于 Test、Env、Driver、Monitor 等验证平台结构，具有 parent-child 层次并参与 Phase 调度。

### Q3. component 构造函数中的 name 和 parent 分别是什么？

name 是当前组件实例名称；parent 是父组件句柄。super.new(name,parent) 调用父类构造函数并初始化组件基础信息。

### Q4. `uvm_component_utils` 的作用？

将组件类注册到 UVM Factory，以支持 Factory 创建和覆盖。宏本身不创建组件对象。

### Q5. 为什么 run_test 后不手动调用每个组件的 main_phase？

run_test 启动 UVM 测试流程，UVM Phase scheduler 按规定的阶段和组件层次调用 phase 方法。

### Q6. 没有 raise_objection 会怎样？

如果没有任何组件持有 objection，对应运行阶段可以结束；尚未完成的 phase task 可能被终止，导致激励没有执行完。

### Q7. raise_objection 后忘记 drop 会怎样？

对应 phase 可能一直无法结束，仿真可能持续运行，直到 timeout 或其他终止条件。

### Q8. 为什么用 config_db 传递 virtual interface？

让 Driver 不依赖顶层 Testbench 的具体层次路径，降低耦合，方便复用和替换。set/get 的类型、路径范围和 field name 必须正确匹配。

### Q9. UVM_MEDIUM 阈值下 UVM_LOW 和 UVM_HIGH 会怎样？

UVM_LOW 会打印，UVM_HIGH 会被过滤。日志 verbosity 小于或等于当前阈值时才打印。

### Q10. main_phase 与 NBA 是同一个调度机制吗？

不是。main_phase 是 UVM 的运行阶段；NBA 是 SystemVerilog 仿真时间槽中的事件区域。

## 6. 完成情况与下一步

- 基础 UVM 平台：用户确认编译/运行成功并看到 Verdi 波形。
- Objection 错误注入：有终端截图，0ns 结束。
- Config DB 错误注入：有终端截图，UVM_FATAL=1，0ns 结束。
- 日志过滤：用户报告重新编译后已完成；最终计数未留存，不虚构具体数值。
- 随堂测试：85/100，完成。
- Day 8 核心讲解、实验和随堂测试已完成，进入 Day 9。

下一讲按正式计划：**Day 9 — 教材第 2.3 节：Transaction、Env、Monitor**。继续以教材原始例程为主线，教材之外内容明确标注为扩展知识。

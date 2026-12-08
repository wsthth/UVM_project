# Day 6：接口与时序（已完成）

日期：2026-12-08。正式 28 天学习计划第一周 Day 6。主题：interface、modport、clocking block；补充 virtual interface、仿真竞争与事件调度。

## 一、核心知识点

- interface 将时钟、复位、数据及控制信号等封装为统一接口，可含任务、函数、modport、clocking block。与 module 一样静态实例化，不用 new()；不会减少真实硬件信号数。
- virtual interface 是引用已有接口实例的变量，声明不会创建接口。class 可通过构造函数传入接口引用，再通过 vif 访问实际信号；UVM 常通过 config_db set/get 传递，Day 13 再系统学习。与 virtual function 的动态分派含义不同。
- modport 从使用者视角定义接口访问方向/视图；Driver 驱动的 data、valid 对 DUT 是输入，Monitor 通常只读。modport 不创造新信号，也不自动仲裁多个驱动。
- clocking block 规定同步事件、信号采样及驱动偏移（skew）。如 clocking drv_cb @(posedge clk); default input #1step output #0;。通过 @(vif.drv_cb) 同步，再用 vif.drv_cb.data <= d 驱动。
- input #1step 获取当前时间步开始之前的值（等价于 Preponed 采样），不是提前一个时钟周期或固定 1ns；input #0 在 Observed 区域采样，在本实验可以观察当前边沿 NBA 更新后的 q。output #0 按 clocking block 的同步驱动调度规则生效；本例 DUT 在下一上升沿捕获。
- Race Condition：无明确先后约束的并发读写可能导致结果依赖调度顺序。如 module 的两个 Active 进程在同一 posedge 分别用阻塞赋值写入 din 和读取 din。使用适当的 clocking block、非阻塞赋值或明确协议时序可以减少相关竞争，不能宣称消除全部竞争。

## 二、教材配套源码分析

本日读取了《UVM实战（卷Ⅰ）》配套仓库第 2 章 2.3.6 三个文件，未核对教材 PDF 正文或页码。modport、clocking block 与事件调度为 SystemVerilog 扩展讲解，不是该小节原文。

- [my_if.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_if.sv)：my_if(input clk, input rst_n)，包含 logic [7:0] data 与 logic valid。
- [top_tb.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/top_tb.sv)：实例化 input_if 和 output_if，分别连接 DUT 输入、输出；config_db 将输入接口传给输入 Driver/Monitor、输出接口传给输出 Monitor。两个接口是相同类型的独立实例。
- [my_driver.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_driver.sv)：声明 virtual my_if vif，build_phase 通过 config_db::get 获得接口；失败时报告 fatal；main_phase 等待复位，创建和随机化 Transaction，再调用 drive_one_pkt；该 task 将各字段拆分为字节并入队，在时钟上升沿用非阻塞赋值驱动 data 和 valid，取队头逐字节发送。该教材示例直接使用接口信号，未定义 modport/clocking block。

前六日关联：Transaction 描述数据，mailbox 传递句柄，Driver 按时序驱动，virtual interface 建立 class 与静态接口的联系，modport 约定访问角色，clocking block 约定采样/驱动时序，DUT 执行硬件功能。

## 三、VCS 综合实验及对照实验

### 代码和复现

- [基线 input #1step](../../labs/day06/day6_interface_timing.sv)
- [对照 input #0](../../labs/day06/day6_interface_timing_input0.sv)

基线代码按课堂版本整理，未直接读取虚拟机本地文件进行逐字比对。第二份根据用户已实测的 Monitor skew 修改重建，另将 VCD 输出命名为 day6_input0.vcd 以免覆盖；该独立归档文件未重新运行。两个文件均含 module tb，应分别编译，不要一起编译。

```bash
cd ~/th_projects/UVM_project/labs/day06
vcs -full64 -sverilog -debug_access+all day6_interface_timing.sv -o simv_day6 && ./simv_day6
vcs -full64 -sverilog -debug_access+all day6_interface_timing_input0.sv -o simv_day6_input0 && ./simv_day6_input0
```

DUT 是 8 位带 valid 的寄存器；时钟周期 10ns，10ns 释放低有效复位。Driver 使用 clocking block 发送 A5、5A、FF；Monitor 通过各自 modport 和 clocking block 采样并比较预期数据（正式 UVM 中通常把比较放到 Scoreboard）。顶层 fork/join 并发运行，等待两任务结束再延时 1ns 退出。

### 实测一：input #1step（用户截图，2026-12-08）

```text
../simv_day6 up to date
CPU time: 3.571 seconds to compile + 1.322 seconds to elab + 1.810 seconds to link
[15 ns] Driver sends: a5
[25 ns] Driver sends: 5a
[35 ns] Driver sends: ff
[35 ns] Monitor receives: a5
[45 ns] Monitor receives: 5a
[55 ns] Monitor receives: ff
PASS: All three data values matched
$finish called from file "day6_interface_timing.sv", line 212.
$finish at simulation time 56 ns
Time: 56000 ps
CPU Time: 1.470 seconds
```

### 实测二：Monitor 改为 input #0（用户截图，2026-12-08）

```text
../simv_day6 up to date
CPU time: .550 seconds to compile + .225 seconds to elab + .216 seconds to link
[15 ns] Driver sends: a5
[25 ns] Driver sends: 5a
[25 ns] Monitor receives: a5
[35 ns] Driver sends: ff
[35 ns] Monitor receives: 5a
[45 ns] Monitor receives: ff
PASS: All three data values matched
$finish called from file "day6_interface_timing.sv", line 212.
$finish at simulation time 56 ns
Time: 56000 ps
CPU Time: 0.150 seconds
```

截图中的本地实验是在原文件中修改后重新编译，不是运行独立的 input0 归档文件。

| 数据 | Driver 发送（实测） | DUT 寄存（由代码推导） | #1step（实测） | #0（实测） |
|---|---:|---:|---:|---:|
| A5 | 15ns | 25ns | 35ns | 25ns |
| 5A | 25ns | 35ns | 45ns | 35ns |
| FF | 35ns | 45ns | 55ns | 45ns |

两次均 PASS，56ns 正常结束。Monitor 使用 repeat(5) 等待 15、25、35、45、55ns 五个边沿；#0 虽在 45ns 已收到 FF，仍等待至 55ns，再由顶层 #1 结束。改变的是观察时机，不是 DUT 功能或寄存器延迟。Driver 到 DUT 在本例是一个周期，#1step Monitor 又在下一边沿观察结果。

### Verdi 波形实践及排错

用户实际生成 day6.vcd（约 1.2K），which vcd2fsdb 找到 Verdi 2018.09-SP2 的转换工具。执行 vcd2fsdb day6.vcd -o day6.fsdb 后终端显示 “VCD file is converted to FSDB file successfully.”，然后 verdi -ssf day6.fsdb & 打开 nWave。

用户主动问题：“为什么没有波形？” 初始 nWave 已加载 FSDB 并显示时间轴，但信号列表只有空分组 G1，未添加信号。指导点击 nWave，通过 g 或 Signal -> Get Signals 添加信号，随后用户提供波形已显示的截图。上方源码/实例窗口为空与仅加载 FSDB 相符；novas.conf 工作目录缺失警告后工具读取 HOME 配置，本次未妨碍波形显示。

建议观察 tb.clk、tb.rst_n、tb.intf.valid、tb.intf.data、tb.intf.q_valid、tb.intf.q；总线使用 Hex。data 到 q 及 valid 到 q_valid 的一个周期关系符合实验代码和终端输出。波形截图分辨率有限，精确时刻以终端输出和代码推导为准。原始截图未上传公开仓库，本笔记保留可见输出和分析。

```bash
ls -lh day6.vcd day6.fsdb
grep -E '^\$(scope|var)' day6.vcd
verdi -sv day6_interface_timing.sv -top tb -ssf day6.fsdb &
```

最后一条为课堂建议的源码与波形联合打开命令，未见用户执行记录。

## 四、基础随堂测试（6/7，85.7/100）

每题等权。用户原始提交：“1：B   2 B   3   B    4   C     5  B    6  B”。第七题未作答，不视为答对。

| 题号及题目 | 用户答案 | 标准答案及解析 |
|---|---|---|
| 1. interface 实例化需要 new() 吗？ | B | B：不需要，静态实例化。 |
| 2. virtual my_if vif 声明是否创建实际接口？ | B | B：没有，只声明引用变量，必须关联实际接口。 |
| 3. Driver 的 data 为 output，接收数据的 DUT 对应方向？ | B | B：input，方向以访问角色为准。 |
| 4. modport 和 clocking block 区别？ | C | C：前者规定访问方向，后者规定采样与驱动时序。 |
| 5. input #1step 含义？ | B | B：取当前时钟事件时间步之前的值，不是提前 1ns 或一周期。 |
| 6. Driver 15ns 发送 A5，DUT 何时寄存？ | B | B：25ns，下一时钟上升沿。 |
| 7. 同一调度区域无确定先后地读取和阻塞写入同一信号，可能出现什么？ | 未作答 | A：Race Condition。 |

## 五、用户主动提出的问题：仿真事件调度阶段是什么意思？

**用户原话：** “这个调度阶段是什么意思呀”（截图指向 Preponed、Active、NBA、Observed）。

解释：仿真器为了模拟并发硬件，在同一个仿真时间步内把事件按区域和规定的顺序调度。区域之间不增加仿真时间，实际标准有更多区域和迭代规则，下表是教学简化，不是完整单向固定流程。

| 区域 | 主要作用 |
|---|---|
| Preponed | 获取时间步开始前的采样值；clocking input #1step 对应此值。 |
| Active | 普通 module RTL 进程执行、阻塞赋值、求值普通 RTL NBA 右侧。 |
| Inactive | Active 中的普通显式 #0 延时续执行事件。 |
| NBA | 更新先前安排的非阻塞赋值左侧。 |
| Observed | 并发断言求值；clocking input #0 采样。 |
| Reactive | program 进程及断言动作代码等。 |
| Postponed | $strobe、$monitor 等输出当前时间步最终稳定值。 |

以 25ns A5 为例：Preponed 时 q=00，Active 读取 data=A5 并安排 q 的更新，NBA 更新 q=A5，Observed 的 #0 采样看到 A5。#1step 在 25ns 仍采到 00，下次 35ns 才看到 A5。此处省略同一时间步 Driver 的后续同步输出更新。

阻塞/非阻塞交换例：初始 a=10、b=20，同一普通 module 过程中 a=b; b=a; 最终均为20；若 a<=b; b<=a; 则 Active 分别读取旧值并安排更新，NBA 后 a=20、b=10。

## 六、调度机制进阶测试（4/4，100/100）

| 题目 | 用户原始回答 | 标准答案及解析 | 得分 |
|---|---|---|---:|
| 1. Active 与 NBA 之间会增加仿真时间吗？ | 不会 | 不会，同一时间步内调度与迭代。 | 25 |
| 2. a <= b 在哪个区域读取 b、更新 a？ | active和NBA | 普通 module RTL 中 Active 求值 RHS，NBA 更新 LHS。 | 25 |
| 3. 为什么 input #0 能看到本边沿更新的寄存器而 #1step 不能？ | #0是在观察区，#1step是在预采样区域 | #0 在 Observed 采样，#1step 取时间步开始前的值。 | 25 |
| 4. 为什么 $display 和 $strobe 数据不同但时间相同？ | 在不同的区域采样的 | 本例 $display 在 Active 即时打印，$strobe 在 Postponed 打印 NBA 更新后数据。 | 25 |

### 可选补充实验：Active/NBA/Postponed（尚未实测）

代码：[day6_event_regions.sv](../../labs/day06/day6_event_regions.sv)。

```bash
vcs -full64 -sverilog day6_event_regions.sv -o simv_regions && ./simv_regions
```

预期（不是实测）：10ns 时 $display 输出 a=10 b=20；同一时刻 $strobe 输出 a=20 b=10。该文件尚未收到用户仿真结果，不影响本日结课。

## 七、面试常见问题及参考答案

从 Day 6 起按用户明确要求加入每日固定归档。详细题目、参考回答、追问及误区见 [面试题库 Day 6](../../docs/interview-questions.md#day-6接口与时序仿真调度)。这些是根据知识点整理的潜在面试题，不代表特定公司的真实题库。

## 八、结课总结

- VCS 基线和 #0 对照实验均 PASS，Verdi 波形成功查看。
- 基础测试 85.7/100（6/7，第七题未作答），调度进阶 100/100。
- UI 图表与交互测试曾出现原始标记显示问题，已经重新发送普通文本题目；后续优先采用普通 Markdown、代码块、纯文本时序图和直接作答方式。
- 事件调度是用户主动追问的扩展知识；补充实验尚未实测。原计划所要求的考核与 EDA 实践已经完成。
- Day 6 正式完成，下一讲按原计划为 Day 7：使用纯 SystemVerilog 搭建 FIFO 验证平台。

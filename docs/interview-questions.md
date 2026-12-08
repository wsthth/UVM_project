# 数字 IC 验证面试题库

从 Day 6 起，按每天学习主题持续补充面试可能提问的问题、参考回答、追问、易错点与相关实验。此处为基于课程内容整理的模拟面试题，并非声称来自特定企业的真实面试记录。Day 1–5 尚未单独补录，不影响原有笔记与进度；后续复习时可补充。

## Day 6：接口与时序、仿真调度

关联：[Day 6 学习笔记](../notes/day06/README.md)、[基线实验](../labs/day06/day6_interface_timing.sv)、[对照实验](../labs/day06/day6_interface_timing_input0.sv)。

### Q1. interface 和 virtual interface 有什么区别？为什么 UVM Driver 需要 virtual interface？

**参考回答：** interface 将信号及协议相关的定义封装在一个静态实例中。virtual interface 是能够引用已有 interface 实例的变量。Driver 是动态创建的 class 对象，通过 virtual interface 访问 DUT 连接的实际接口信号，使同一 Driver 类可复用于不同接口实例。UVM 常通过 config_db set/get 完成引用传递。

**追问：** 声明 virtual interface 会创建接口吗？不会，必须赋予有效引用；未初始化时不应解引用。

### Q2. modport 与 clocking block 有什么区别？

**参考回答：** modport 从使用者的角度定义接口信号的访问方向及视图；clocking block 定义同步事件及驱动、采样的时间偏移，帮助减少仿真竞争。两者可组合使用，如 modport DRV(clocking drv_cb)。

**易错点：** modport 不创建新信号、不自动处理协议或仲裁多个驱动。

### Q3. 什么是仿真竞争？如何避免？

**参考回答：** 并发进程若在同一调度区域读取、写入同一个信号，而标准未规定其先后顺序，结果可能依赖调度顺序。例如 TB 与 DUT 都在 posedge 执行，TB 使用阻塞赋值修改输入。可采用明确驱动/采样时序、合适的 clocking block 和非阻塞赋值来避免相关竞争；不能保证这些方法自动消除所有竞争。

**追问：** 单纯加入过程 #0 是否是可靠的通用解决方案？不是，#0 只改变调度区域，不能解决所有竞争。

### Q4. SystemVerilog 的 Preponed、Active、NBA 和 Observed 有什么作用？

**参考回答：** 同一个仿真时间步划分为多个调度区域。Preponed 保存时间步开始前的采样值；Active 执行普通 module RTL 和阻塞赋值，并计算普通 RTL 非阻塞赋值的 RHS；NBA 更新 LHS；Observed 进行并发断言求值以及 clocking input #0 采样。区域转换本身不增加仿真时间。实际调度包含更多区域和迭代。

**追问：** Inactive 与 Postponed 有什么作用？普通 Active 过程中的显式 #0 延时续执行安排到 Inactive；$strobe、$monitor 在 Postponed 输出该时间步的最终稳定值。

### Q5. 为什么时序逻辑通常使用非阻塞赋值？

**参考回答：** 普通 RTL 时序过程在 Active 计算非阻塞赋值的右侧，在 NBA 更新左侧，让多个寄存器在同一边沿读取旧数据，再更新状态，更准确地模拟寄存器并行采集行为，并减少由立即更新造成的某些仿真竞争。

**代码追问：** 初值 a=10、b=20，同一个普通 module 过程中执行 a<=b; b<=a;，NBA 后 a=20、b=10；若改为 a=b; b=a;，结果均为20。

### Q6. clocking block 的 input #1step、input #0、output #0 有什么区别？

**参考回答：** input #1step 取当前时间步之前的信号值；input #0 在 Observed 区域采样，可观察本边沿 NBA 更新后的寄存器值；output #0 表示按 clocking block 的同步驱动调度规则在当前时间步驱动。在本例中 DUT 在下一个上升沿采集该输出。具体选择应符合被验证协议。

**易错点：** #1step 不是提前一个时钟周期或固定 1ns；过程 #0 延时与 clocking input #0 不等价。

### Q7. 为什么 $display 与 $strobe 可能打印出不同数据，但时间相同？

**参考回答：** 本例普通 module 过程中的 $display 在 Active 立即执行，可能仍读取 NBA 更新前的值；$strobe 在 Postponed 输出更新后的稳定值。两者位于同一时间步，故 $time 相同。

**实验：** day6_event_regions.sv 提供复现代码，目前尚未实测，不将预期输出当作实测。

### Q8. 如何判断 Driver 到 Monitor 的延迟是否等于 DUT 本身的延迟？

**参考回答：** 需要分别确定 Driver 驱动、DUT 捕获及更新、Monitor 采样的时刻，并结合协议和波形分析。Day 6 实测中 Driver 在 15ns 发送 A5，基于 RTL 推导 DUT 在 25ns 寄存；#1step Monitor 35ns 收到，改为 #0 后实测 25ns 收到。DUT 没改，区别来自采样方式。不能把 20ns 打印间隔直接认为是 DUT 两周期延迟。

### Q9. 为什么 class 中声明 virtual function 与 virtual interface 不一样？

**参考回答：** virtual function/task 支持按对象实际类型动态分派重写方法；virtual interface 是对静态接口实例的引用机制。二者虽然使用相同关键字，作用不同。

### Q10. VCS 仿真 PASS，但 Verdi 看不到波形，应如何排查？

**参考回答：** 先检查是否有有效的 VCD/FSDB，确认 dump 范围、仿真输出及转换成功；在 nWave 加载 FSDB 并通过 Signal -> Get Signals 添加信号，再检查时间范围与显示进制。若需源码关联，再加载设计源码或相应设计数据库。本日实测是波形窗口未添加信号，添加后成功显示。

## 后续维护规则

每完成一天，在对应笔记增加“面试常见问题及参考答案”，并在本题库按 Day 追加问题、参考回答、典型追问和易错点，优先联系实测代码与项目。区分用户实际回答、参考答案和未实测结果。原 28 天学习主题与顺序保持不变。

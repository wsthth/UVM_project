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


## Day 7：同步 FIFO 与纯 SystemVerilog 验证平台

关联：[Day 7 笔记](../notes/day07/README.md)、[FIFO 项目](../projects/fifo/README.md)、[实验结果](../projects/fifo/sv_tb/results.md)。

### Q1. 同步 FIFO 与异步 FIFO 有什么区别？
**参考回答：** 同步 FIFO 读写使用同一时钟，可根据单时钟下的计数或指针判断满空；异步 FIFO 读写位于不同的时钟域，需要安全跨域传递指针，常采用格雷码指针和多级同步器，并在各自时钟域计算满空。
**追问：** 为什么使用格雷码？相邻计数值仅一位变化，有利于降低多位跨域采样不一致的风险，但仍需要同步器和时序约束。

### Q2. FIFO 深度为4，为什么指针2bit、count 3bit？
**参考回答：** 指针表示0～3四个位置，2bit 足够；count 表示0～4五种占用状态，需3bit。深度D>=2时，通常指针为ceil(log2 D)，count 为ceil(log2(D+1))；非2幂深度要显式回绕。
**易错点：** 不能仅说2bit最大为3，还要明确两种变量表示的不同范围。

### Q3. FIFO 同时读写时 count 如何变化？满、空时怎么办？
**参考回答：** 用实际接受的读写而非请求计算占用量：next_count=count+take_wr-take_rd。两者均有效时不变。本项目根据操作前状态决定接受条件，满时只读、空时只写；其他设计可以有满时替换、空时旁路等不同策略，必须依据规格。

### Q4. 如何验证一个 FIFO？
**参考回答：** 明确深度、数据位宽、复位、读写时序、满空及同时读写政策；制定定向测试覆盖复位、单次和连续读写、满空、溢出下溢、指针回绕及同时读写；搭建激励、驱动、监测、独立参考模型和自动比对，结合随机回归、断言及功能覆盖率。Day 7 实现了前述核心功能、5 seed 回归和单一缺陷注入，尚未建立完整覆盖率与断言。

### Q5. Generator、Driver、Monitor 和 Scoreboard 分别负责什么？
**参考回答：** Generator 产生抽象事务；Driver 将事务变为接口信号；Monitor 被动采集实际输入输出并重构采样对象；Reference Model 按规格预测正确输出；Scoreboard 比对实际与预期并汇总错误。Environment 创建、连接及并发运行各组件。

### Q6. 为什么 Generator 每次 new Transaction？
**参考回答：** mailbox 传递 class 句柄而非深拷贝。反复修改并发送同一对象会让未消费的句柄看到新内容，应为每笔事务创建独立对象或进行合适的 clone/copy。
**追问：** Monitor 为什么也每次 new sample？同理，要避免采样历史被覆盖。

### Q7. 为什么 Driver 下降沿驱动、DUT 上升沿采样？（重点复习）
**参考回答：** 将 TB 信号驱动和 DUT 采集时刻分开，使输入在采样前稳定，避免相关仿真竞争。10ns 时钟下有5ns间隔。不是必须使用下降沿，也可以用合适的 clocking block 规范同边沿调度。
**易错点：** 只说便于观察不充分。

### Q8. 为什么 Monitor 的输入使用 #1step、输出使用 #0？（重点复习）
**参考回答：** #1step 取本边沿时间步前稳定的输入，也就是 DUT 此次采样的请求；#0 在 Observed 观察本边沿 NBA 更新后的 dout/full/empty。这样同一个 sample 包含操作输入及更新结果。具体 skew 应按接口协议选择，不是 #0 总比 #1step 好。

### Q9. 为什么 Reference Model 使用 queue，而不是复制 DUT RTL？
**参考回答：** queue 的 push_back、pop_front、size 天然表达 FIFO 功能；与 RTL 的数组、指针、计数器采用不同抽象实现，降低共因实现错误风险。模型仍须按规格独立检查，不保证绝对正确。

### Q10. 为什么参考模型不能依赖 DUT 的 full/empty 来决定有效读写？（重点复习）
**参考回答：** full/empty 本身就是待验证输出，若用它们预测，假满可能导致模型也错误拒绝写入，掩盖功能缺陷。应根据独立队列的操作前长度计算 take_wr/take_rd，再比对 DUT 标志和数据。与复制相同错误实现是不同风险。
**追问：** 为什么先算读写接受条件再修改队列？避免先 pop 后判断写入错误放行满时写入。

### Q11. 如何证明 Scoreboard 有发现缺陷的能力？
**参考回答：** 在正常 DUT 通过后，主动注入已知缺陷并观察检测结果。Day 7 正常 40/40 PASS；将 full 判断 count==4 改为 count==3 后，75ns 检测到假满，最终5次比较失败，FAIL。证明对这一类缺陷有效，不意味着所有缺陷均可检测。

### Q12. 为什么错误 DUT 在85ns仍 PASS？一个 Bug 为什么产生多次 ERROR？
**参考回答：** 外部输出可能暂时相同，而内部状态已分叉；85ns 预期队列4个、错误 DUT 实际按代码推导3个，但 full/empty/dout 一致，44已丢失。145ns 读到55而不是44，后续错误继续传播。5次比较失败不等于5个独立 Bug。日志 count、接受读写数量是模型统计，不是 DUT 内部计数。

### Q13. 什么是随机种子？VCS 如何指定和复现？
**参考回答：** 种子用于初始化伪随机生成器；改变种子可扩大随机场景，在相同代码、工具、仿真配置和随机调用顺序下，相同种子有助于复现缺陷。VCS 运行参数 +ntb_random_seed=5 无需在 SV 声明；Bash 的 $seed 是 Shell 变量。记录失败种子、版本和日志。自定义 +NUM_TRANS=100 则需用 $value$plusargs 等解析。

### Q14. 5个随机种子全部 PASS 是否代表验证完成、覆盖率100%？
**参考回答：** 不代表。通过率是已执行测试的结果；功能覆盖率衡量规划场景命中情况，代码覆盖率衡量 RTL 执行情况。还需结合验证计划、覆盖率、断言和缺陷分析评估充分性。本项目暂无 covergroup、SVA、运行中复位和独立激励一致性检查。

## 后续维护规则

每完成一天，在对应笔记增加“面试常见问题及参考答案”，并在本题库按 Day 追加问题、参考回答、典型追问和易错点，优先联系实测代码与项目。区分用户实际回答、参考答案和未实测结果。原 28 天学习主题与顺序保持不变。

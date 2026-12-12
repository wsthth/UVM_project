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
**参考回答：** 不代表。通过率是已执行测试的结果；功能覆盖率衡量规划场景命中情况，代码覆盖率衡量 RTL 执行情况。还需结合验证计划、覆盖率、断言和缺陷分析评估充分性。本项目原始实测暂无 covergroup、SVA、运行中复位和独立激励一致性检查；后续另提供未实测 SVA 扩展。


### Q15. SVA 是什么？与 Scoreboard 有什么区别？
**参考回答：** SVA 是 SystemVerilog 语言的断言机制，用于自动检查局部状态、协议和时序规则；Scoreboard 通常使用独立参考模型比较实际与预期数据。两者互补，SVA 不属于 UVM Component。FIFO count 范围和满空边界可用断言，数据保序和完整性可用参考队列比对。

### Q16. 立即断言与并发断言有什么区别？（重点）
**参考回答：** 普通立即断言是过程式检查，执行到 assert 时检查当前表达式；并发断言根据采样事件检查属性，支持 sequence、property 和跨周期时序关系。普通立即断言在所在过程区域检查（另有延迟立即断言）；并发断言通常 Preponed 采样、Observed 求值、Reactive 执行动作。详见 Day 7 笔记对比表。
**追问：** 并发断言在 Observed 求值是否等同 clocking input #0？不是，它使用边沿前采样值；input #0 在 Observed 采样可取得 NBA 更新后值。

### Q17. |->、|=> 和 ##n 分别有什么含义？
**参考回答：** 重叠蕴含 |-> 从前件匹配结束的采样点开始检查后件；非重叠蕴含 |=> 从下一采样点开始；##n 表示 n 个时钟事件的周期延迟。对本 FIFO，满且有写请求时使用 |=> $stable(wr_ptr)，下一边沿检查上一操作未推进写指针。
**易错点：** 并发断言的采样时间和 DUT NBA 更新不同，不能用同边沿采样的新旧指针错误比较。

### Q18. disable iff、$past、$stable、$rose、$fell 有什么作用？
**参考回答：** disable iff 常用于复位期间异步禁用/终止并发断言尝试；$past 读取过去采样值，$stable 检查采样值与前次是否相同，$rose/$fell 检测采样值的相应上升/下降变化（多位表达式看最低位）。使用历史采样时需要考虑起始采样和复位。
**追问：** 前件一直不成立是否代表验证充分？不代表，蕴含可能空真；应结合 cover property、定向激励及覆盖率。

### Q19. 如何给本项目添加 SVA 而不改 RTL？
**参考回答：** 可独立编写 checker 模块，再用 bind 将其连接到 DUT 的端口和内部信号。检查 count 范围、full/empty 一致性、满空时指针、同时读写及 dout 保持。独立 fifo_sva.sv 是本次新增的可选扩展，尚未实际运行；原始40/40结果不含 SVA。此例使用 $fatal 报错，不将提前终止的负向测试当成 Scoreboard 原始结果。

### Q20. 为什么 Verdi 已经打开 FSDB 但看不到 $display 打印？如何定位错误？
**参考回答：** FSDB 是波形数据库，VCS 终端日志记录仿真打印。用 ./simv_fifo -l sim.log 保存仿真日志；tail 查看摘要、grep 筛选错误，然后在同一轮的 Verdi 波形定位报错时刻。注意 ns/ps 单位换算。重新仿真后应重新转换 FSDB 保持日志、波形一致。


## 后续维护规则

每完成一天，在对应笔记增加“面试常见问题及参考答案”，并在本题库按 Day 追加问题、参考回答、典型追问和易错点，优先联系实测代码与项目。区分用户实际回答、参考答案和未实测结果。原 28 天学习主题与顺序保持不变。


## Day 8：UVM 基础平台、Driver、Phase 与配置机制

关联：[Day 8 学习笔记](../notes/day08/README.md)。

### Q1. UVM 是什么？

**参考回答：** UVM 是基于 SystemVerilog 的验证方法学和类库，提供标准化的组件结构、Phase、Factory、配置和报告机制，支持构建可复用的验证平台。

### Q2. uvm_object 与 uvm_component 的核心区别？

**参考回答：** uvm_object 用于 Transaction 等数据对象，不具有 component 树形层次，也不参与组件 Phase；uvm_component 用于 Test、Env、Driver、Monitor 等验证平台组件，具有 parent-child 层次并参与 UVM Phase 调度。

### Q3. component 构造函数中的 name 和 parent 分别是什么？super.new 有什么作用？

**参考回答：** name 是当前组件实例名称；parent 是父组件句柄，不是父类名称。super.new(name,parent) 调用父类构造函数，初始化继承自父类的组件信息。

**易错点：** 不要把 parent 说成父类名字，也不要把 super.new 说成“创建父类对象”。

### Q4. `uvm_component_utils(my_driver)` 有什么作用？

**参考回答：** 将 my_driver 类注册到 UVM Factory，使其可通过 Factory 创建并支持 Factory Override。它注册类类型，不会直接创建一个 Driver 实例。

### Q5. 为什么 run_test 后不需要手动调用 Driver 的 main_phase？

**参考回答：** run_test 启动 UVM 测试流程，UVM Phase scheduler 负责按阶段调度组件的 phase 方法。用户不需要在顶层逐个手工调用。

### Q6. main_phase 中没有 raise_objection 会发生什么？

**参考回答：** 当没有组件持有 objection 时，对应运行阶段可以结束，尚未完成的 phase task 可能被终止，Driver 可能还没发送数据仿真就结束。若其他组件仍持有 objection，则不会立即结束。

### Q7. raise_objection 后忘记 drop_objection 会怎样？

**参考回答：** objection 计数不能归零，对应运行阶段可能无法正常结束，仿真会持续到 timeout 或其他终止条件。

### Q8. 为什么使用 uvm_config_db 传递 virtual interface？

**参考回答：** Driver 不需要硬编码顶层 Testbench 的层次路径，降低组件耦合，方便复用。set/get 必须匹配配置类型、查找范围/路径和 field name。

**追问：** set 使用 wrong_vif、get 使用 vif 会怎样？get 找不到配置；若代码对失败调用 uvm_fatal，则仿真 fatal 结束。

### Q9. UVM_MEDIUM 阈值下 UVM_LOW 与 UVM_HIGH 日志会怎样？

**参考回答：** UVM_LOW 会打印，UVM_HIGH 会被过滤。一般规则是日志 verbosity 小于或等于当前阈值时打印。

### Q10. UVM main_phase 与 SystemVerilog NBA 是同一个概念吗？

**参考回答：** 不是。main_phase 是 UVM 运行阶段，组织验证组件的执行；NBA 是 SystemVerilog 仿真时间槽中的事件调度区域，处理非阻塞赋值更新。


## Day 9：Transaction、Env、Monitor 与独立观测

关联：[学习笔记](../notes/day09/README.md)、[实测结果](../labs/day09/results.md)。

### Q1. Transaction 为什么继承 uvm_sequence_item？

**参考回答：** 它属于 uvm_object 体系，用于表示一次协议操作，不属于组件树，不参与组件 Phase 调度；继承 sequence item 还可利用序列相关机制。

### Q2. Transaction 与硬件信号有何区别？

**参考回答：** 事务是抽象数据对象，可跨越多个时钟周期；Driver 将其转换为按协议时序传输的信号，Monitor 反向重组。

### Q3. Driver 与 Monitor 的职责区别？

**参考回答：** Driver 主动驱动 DUT；Monitor 被动采集真实接口信号并重建事务。不能用 Driver 的预期激励代替实际输出。

### Q4. 为什么 Monitor 每次创建新的 Transaction？

**参考回答：** class 变量是句柄；若复用同一对象并传递句柄，后续修改可能覆盖下游保存的历史事务。也可通过明确的复制策略解决。

### Q5. new 与 type_id::create 有什么区别？

**参考回答：** new 直接创建指定类型；Factory create 根据覆盖规则选择实际类型并构造实例。类注册不是创建对象。

### Q6. 组件树如何建立？this 是什么？

**参考回答：** run_test 创建顶层测试，Test 在 build_phase 创建 Env，Env 创建 Driver/Monitor，create 的 parent 参数为当前父组件对象句柄 this。

### Q7. build_phase 的遍历顺序？

**参考回答：** 自顶向下，父组件先构建并创建子组件，UVM 自动调用子组件 build_phase；无需手动调用 main_phase。

### Q8. Monitor 的 forever 为什么不会使仿真永远运行？

**参考回答：** Monitor 不持有 objection，Driver 释放最后的 objection 后对应 task phase 满足结束条件，UVM 终止该阶段未结束的进程。正式项目通常由 Test/Sequence 流程控制生命周期。

### Q9. config_db 如何区分同名 vif？

**参考回答：** 按类型、组件作用域和 field name 查找；drv 与 mon 的路径不同，分别获取 input_if 与 output_if。错误绑定同类型接口仍能 get 成功，UVM 不检查业务语义。

### Q10. 为什么 Driver 15ns 发送、Monitor 30ns 才采集？

**参考回答：** Driver 在15ns上升沿用 NBA 更新输入，DUT 在25ns捕获并更新输出，Monitor 在30ns下降沿采集；错接输入则20ns采集。

### Q11. UVM_ERROR 为0就能证明 DUT 正确吗？

**参考回答：** 不能。它只说明没有报告相应错误；本日没有数据比较器，8笔错误虽被 Monitor 采集但不能自动报告。最终错误统计截图未完整显示。

### Q12. Reference Model 与 Scoreboard 分别做什么？

**参考回答：** 参考模型依据独立规格与实际输入计算预期结果，Scoreboard 匹配预期/实际事务并比较。不能用 DUT 输出直接作为 Golden，否则可能掩盖错误。

### Q13. uvm_driver 自带的两个端口有什么用途？

**参考回答：** seq_item_port 用于与 Sequencer 进行请求/响应握手，rsp_port 为可用于发送响应的 analysis port。本日没有连接使用。

### Q14. uvm_monitor 的继承关系与组件树中的 parent 有何区别？

**参考回答：** my_monitor extends uvm_monitor 描述类继承，获得 UVM Monitor 基类功能；parent 描述具体组件实例在组件树中的父子关系。本例 mon 的父实例是 env，但其父类为 uvm_monitor。super.new(name,parent) 调用父类构造函数并初始化组件基础信息；uvm_component_utils 提供 Factory 注册支持，不直接创建实例。

**追问：** 只继承 uvm_monitor 是否自动监测信号？不会，仍需获取有效虚接口并实现采集代码。

### Q15. build_phase 为什么写成 virtual function void？super.build_phase(phase) 有什么作用？

**参考回答：** virtual 使 UVM 可动态调用重写的回调，function 不消耗仿真时间，void 无返回值。phase 是阶段对象句柄。UVM 自动调用 build_phase；super.build_phase 调用父类既有构建逻辑，包括适用的自动配置处理，不是重新构造父组件或启动新阶段。

### Q16. uvm_config_db::get 的四个参数和返回值分别是什么？（重点）

**参考回答：** cntxt 是组件查找上下文，inst_name 是相对实例路径，field_name 是查找配置的字段字符串，value 是接收配置值的 inout 变量。get 返回 bit，1 为找到配置，0 为未找到。本例 get(this,"","vif",vif) 针对当前组件查找同类型 vif 配置。

**易错点：** 第三个参数 "vif" 与第四个参数 vif 是不同概念；第四个变量名称不影响查找。

### Q17. set(null,"*","hello",intf) 能否通过 get(this,"","hello",world) 获取？为什么？（错题订正）

**参考回答：** 假设配置和变量类型都是 virtual my_if 且作用域匹配，可以。world 接收 intf 的引用，可通过 world.data 访问接口；不创建新 interface。类型、作用域、字段名需要匹配，intf 与 world 的名称无须一致。

**追问：** 改用 get(this,"","vif",world) 会怎样？若只有上述 hello 配置，则字段不匹配，get 返回0。若用 uvm_config_db#(int) 查找，也因类型不匹配而失败。

### Q18. config_db::get 返回1是否证明虚接口连接完全正确？如何排查？

**参考回答：** 不证明。返回1只表示找到匹配配置，仍可能存入 null 或绑定同类型的错误接口。必要时检查 vif == null，核对 set 的实例路径及实际传入的接口；可结合 UVM 配置跟踪、组件树和波形判断。本例 mon 错接 input_if 后依然成功获取8笔数据，但观察时间从30ns提前到20ns，失去对 DUT 输出的独立监测能力。

### Q19. 如何用 sed 精确修改一行，为什么不全局替换 output_if？

**参考回答：** sed -i 's/^[[:space:]]*output_if[[:space:]]*$/            input_if/' day9_uvm_env.sv 只替换除空白外仅有 output_if 的整行。^/$ 限定行首行尾，[[:space:]]* 匹配零个或多个空白。-i 原地修改且默认无备份。全局字符串替换可能误改接口实例声明和 DUT 端口连接。本项目 run_experiment.sh 在独立实验目录复制源码后修改，并用 grep 检查，保留正常版本。



## Day 10：Agent、Reference Model、Scoreboard、TLM 与验证平台自检

关联：[学习笔记](../notes/day10/README.md)、[实验结果](../labs/day10/results.md)。

### Q1. Agent 的意义及 active/passive 区别？

**参考回答：** 按接口或协议封装验证组件，方便管理复用。active 通常含 driver/sequencer/monitor；passive 只观察。本日还没有 sequencer。

### Q2. 为什么 create 后设置 is_active 仍生效？

**参考回答：** Factory create 调用构造函数，不自动执行 build_phase；父 Env build 完成后才由 UVM 自顶向下调度子 Agent build。

### Q3. 为什么 Model 从 Input Monitor 取数据？

**参考回答：** 依据 DUT 实际接口发生的事务预测，避免把未成功驱动或接受的计划激励当成真实输入；复杂协议应依据真实握手。

### Q4. Reference Model 如何独立实现？

**参考回答：** 根据规格预测正确功能，位宽、溢出、舍入、状态语义一致即可，不必复刻 RTL 硬件结构。独立实现避免共同错误；延迟要求另行检查。

### Q5. analysis_port.write 与 blocking_get_port.get 的区别？

**参考回答：** write 是零仿真时间的 function，广播对象句柄；get 是 task，FIFO 空时阻塞当前调用进程。

### Q6. TLM analysis FIFO 的作用？

**参考回答：** 缓存并解耦生产者消费者，提供 analysis_export 写入与 blocking_get_export 读取；不自动复制对象，也不自动解决事务匹配。

### Q7. connect 调用方向和数据流向？

**参考回答：** 生产者 ap.connect(fifo.analysis_export)，消费者 port.connect(fifo.blocking_get_export)；get 方法调用从消费者到 FIFO，数据从 FIFO 到消费者。

### Q8. build_phase 与 connect_phase 为何分开？

**参考回答：** build 自顶向下创建组件和端口，connect 自底向上建立连接；Env 连接时子组件已完成创建和内部连接。

### Q9. Agent.ap 与 mon.ap 的连接？

**参考回答：** 教材采用 ap=mon.ap 的句柄共享，课堂使用独立父级 analysis_port 与 mon.ap.connect(ap) 的层次连接，外部可只依赖 Agent 的端口。

### Q10. write 是否自动深拷贝？

**参考回答：** 不复制对象；若每次创建新对象且发布后不修改可直接发送，若复用/修改则需要合适的复制策略；嵌套对象需关注 copy 配置。

### Q11. 为什么 Reference Model create 后 copy？

**参考回答：** 避免句柄别名；修改预测对象不改变输入。本例 data 是值字段，field_int 支持 copy/compare。

### Q12. 为何 Scoreboard 缓存 Expected？

**参考回答：** Expected/Actual 不一定同时到达；按顺序一对一配对。教材 fork 收发，课堂用两个 FIFO 顺序阻塞 get；乱序 DUT 需 ID 等匹配。

### Q13. compare() 与 MISCMP/uvm_error 的关系？

**参考回答：** compare 返回是否一致，UVM comparer 可报告 MISCMP；本例 actual.compare(expect) 的 lhs 是实际值，rhs 是预期值；SCB 自己调用 uvm_error 并累计 fail_count。

### Q14. uvm_error 是否立即终止？

**参考回答：** 默认通常报告并继续；uvm_fatal 默认报告并结束。报告动作和 quit count 可配置。

### Q15. 为什么 accepted_count == 7 抑制第8笔？

**参考回答：** 计数器从0开始，NBA 在后续区域更新，Active 中判断仍为旧值7。第8笔输出 valid 被拉低，数据仍可更新。

### Q16. 为什么 PASS=7 FAIL=0 仍然失败？

**参考回答：** fail_count 仅统计已比对的数据不一致；未收到的事务没有比较，check_phase 必须检测数量与未匹配事务。

### Q17. 三个 FIFO 都空，是否意味着比较全部完成？

**参考回答：** 不一定。已取出 Expected 后正在 get Actual 时，FIFO 可以为空，pending_expected=1 表明尚未完成匹配。

### Q18. 阻塞 get 或 forever 为什么不阻止结束？

**参考回答：** 只阻塞当前进程。Driver drop 最后 objection 后 UVM 结束 task phase 并终止未完成任务；组件对象保留，check/report 仍能读取成员变量。

### Q19. 编译宏和运行 plusarg 有何区别？

**参考回答：** +define+DUT_BUG 编译预处理选择 RTL 分支，需重编译；+WRONG_MON_IF 仿真时被 $test$plusargs 读取，可不重编译切换。

### Q20. 为何正确计数和零错误不代表 DUT 正确？

**参考回答：** Monitor 错接输入时，比较的两条路径都源自输入，未观察真实输出；参考模型与 DUT 共错同样可能漏检。

### Q21. 如何验证验证平台本身？

**参考回答：** 定向已知答案、错误注入（数据错误/缺失/重复等）、波形日志交叉核对连接与时序、独立参考模型、SVA、随机回归；随机种子不能替代结构正确性。

### Q22. TLM FIFO 与硬件 FIFO 的区别？

**参考回答：** TLM FIFO 是仿真对象缓冲区，不需要 DUT 时钟；有数据时 get/copy/write 可在同一仿真时间内完成。

### Q23. 为什么 Model 主动 connect FIFO，数据却从 FIFO 流向 Model？（重点）

**参考回答：** connect 建立方法调用关系，不传输数据。Model 的 blocking_get_port 连接 FIFO 的 blocking_get_export，调用 port.get(tr) 时由 Model 发起调用，get 的 output 参数将取出的事务句柄传回 Model，因此数据流向与方法调用方向相反。Monitor 的 analysis_port.write(tr) 则是 input 参数推送，调用与数据流向一致。类似 mailbox 的 put/get。

**追问：** FIFO 空时 get 会怎样？仅调用 get 的进程阻塞，其他仿真进程继续；write 不等待消费者，analysis FIFO 无界缓存。不引入固定硬件时钟延迟。

### Q24. ap = mon.ap 和 mon.ap.connect(ap) 有何本质区别？（重点）

**参考回答：** 前者是 SystemVerilog 对象句柄赋值，两个变量引用 Monitor 创建的同一个端口对象，不改变其层次归属，也不建立独立端口连接；后者是 UVM TLM 层次化连接，Monitor 和 Agent 各自 new 端口，两个独立对象建立调用关系。教材采用前者，本仓库 Day10 采用后者。

**追问：** 为什么不让 Env 直接写 i_agt.mon.ap.connect(...)？可直接连接，但 Env 会依赖 Agent 内部层次及名称；向外暴露 Agent.ap 可以降低耦合。三种方式的代码与对象数量对比见 Day10 笔记。

### Q25. 如果 Agent.ap 未 new 且没有执行 ap = mon.ap，Env 能否连接？

**参考回答：** 不能，Agent.ap 未初始化为有效对象句柄，调用 connect 会发生空句柄访问错误。此时如果 Monitor.ap 已创建，可以直接通过 i_agt.mon.ap 连接，但破坏 Agent 对内部结构的封装。build 自顶向下，connect 自底向上，保证上层连接前子组件完成必要初始化与内部连接。

### Q26. Agent 先 new ap，再 ap = mon.ap 是否合理？原对象会怎样？

**参考回答：** 如果采用句柄共享方式，不需要先 new Agent.ap。Monitor 和 Agent 各 new 一次本来产生两个对象，后续句柄赋值让 Agent.ap 指向 Monitor 的端口，原对象不再由 Agent.ap 引用。不能据此认为原对象立即销毁，UVM 内部端口代理及组件层次仍可能持有引用，留下冗余端口。需要独立端口时应保留两个对象并使用 mon.ap.connect(ap)，不混用两种模式。



## Day 11 — Sequence、Sequencer、Driver 握手

### Q1. Sequence、Sequencer、Driver各自职责？

**参考回答：** Sequence 组织、产生激励；Sequencer 负责请求仲裁、调度及握手；Driver 获取事务并按照协议转换为信号。更换激励不必改写驱动。

### Q2. Sequence 与 Transaction、Component 的区别？

**参考回答：** Transaction 描述单笔数据；Sequence 是可执行 body() 的 Object，组织一系列事务；Sequencer 是 Component，属于组件树，参加 Phase 调度。

### Q3. 为什么 Sequence 用 object_utils？

**参考回答：** 继承 uvm_sequence（Object 体系），不是 Component；Factory 创建 Sequence 不会自动调度 body()。

### Q4. 为什么 Sequencer 类通常很短？

**参考回答：** 继承参数化 uvm_sequencer，父类已实现调度、仲裁和握手机制。

### Q5. start_item 做什么？

**参考回答：** 申请并等待 Sequencer 授权；不直接把完整事务发送给 Driver。获授权后通常立即随机化再 finish_item，不插入耗时操作。

### Q6. finish_item 做什么？

**参考回答：** 提交已准备的请求并等待完成握手，正常 get_next_item/item_done 模式下直到 item_done 才返回。

### Q7. get_next_item 与 item_done？

**参考回答：** Driver 拉取请求，缺请求时阻塞；处理完毕后调用 item_done 结束当前握手；每次成功 get_next_item 必须有对应完成确认。

### Q8. req 哪里定义？

**参考回答：** uvm_driver 的参数化 REQ 类型成员，继承后本例为 my_transaction 句柄。

### Q9. Driver 和 Sequencer 如何连接？

**参考回答：** drv.seq_item_port.connect(sqr.seq_item_export)，数据从 Sequencer 到 Driver，方法调用从 Driver 到 Sequencer。

### Q10. 如何启动 Sequence？

**参考回答：** Factory create 后调用 seq.start(sqr)，启动 body 等执行流程，正常结束后 start 返回；教材也可通过 default_sequence 配置自动启动。

### Q11. default_sequence 和 starting_phase？

**参考回答：** 教材2.4.3配置 i_agt.sqr.main_phase 的 default_sequence，由相应 phase 启动，并在 starting_phase 非空时 raise/drop；课堂显式 start，由 Test 管理 objection。

### Q12. 为什么本次0ns请求、12ns获授权？

**参考回答：** Driver 在 wait(rst_n) 中阻塞至12ns，之后 pull 请求触发仲裁；构造对象本身不耗仿真时间。本例实测0到12ns。

### Q13. finish_item 返回是否代表 Scoreboard 已完成？

**参考回答：** 不代表。实验一12ns提交、25ns item_done/finish_item 返回、30ns Scoreboard 比较；最终165ns Sequence结束，170ns最后比较。

### Q14. 为何 Test 管理 Objection？

**参考回答：** Driver 不掌握总激励数量，Test 控制测试流程和尾部等待；释放最后 objection 后可结束 phase 并终止未完成任务。

### Q15. 为什么 seq.start 返回后仍需等待？

**参考回答：** 最后请求已获完成确认，但输出采样与比较可能尚未完成。课堂用#40，工程应按协议完成、未完成事务及超时条件管理。

### Q16. 本例为何每20ns发送一笔而不是10ns？

**参考回答：** 驱动一个上升沿，下一上升沿撤销 valid 且 item_done，再等后一个上升沿驱动。是当前 Driver 时序设计，不是 UVM 本身必然降低吞吐。

### Q17. 如何只编译一次切换激励？

**参考回答：** 运行时 $value$plusargs 读取 +PATTERN=...，只改变 Sequence 生成内容；$test$plusargs 判断存在；+define 是编译时参数。

### Q18. data 不跳变是否代表没有事务？

**参考回答：** 不是；看 valid 和协议采样/握手。本例全0仍可有8次 valid 脉冲。

### Q19. Scoreboard PASS 能证明激励符合指定模式吗？

**参考回答：** 不能。参考模型来自 Input Monitor，只校验实际输入与输出映射；还需独立核对激励模式与数量。

### Q20. 遗漏 item_done 有什么后果？

**参考回答：** finish_item 无法返回，单一 Sequence 无法产生后续事务，Test 的 seq.start 与 drop_objection 无法正常完成。

### Q21. 再次 get_next_item 但未 item_done 会怎样？

**参考回答：** 违反握手约束，本例25ns实测 UVM_ERROR 'Get_next_item called twice without item_done or get in between'，再次返回AA旧数据，并非新事务；不应依赖错误后的行为。

### Q22. 为什么 Skip 模式仍然 PASS[1]？

**参考回答：** 第一笔数据已驱动且 DUT 接受；Monitor/SCB独立运行，30ns比较通过，与 UVM 握手是否完成无关。

### Q23. 阻塞 task 会停止时钟吗？

**参考回答：** 不会，仅阻塞调用进程，其他并发进程继续运行；Watchdog 在仿真时间达到设定值时可终止异常测试。

### Q24. 普通 FIFO get 和 Sequencer get_next_item 区别？

**参考回答：** 普通 FIFO get 取出项，不需要完成确认；get_next_item 是带完成确认的请求接口。Sequencer 本身也有不同的 get 方法，会完成相应握手，不再配对 item_done。

### Q25. 为何创建组件不等于建立连接？

**参考回答：** build 创建对象、组件树描述层次；connect 建立独立 TLM 调用关系。断开连接组件依然存在，但无法通过端口取得请求。

### Q26. 何时检查 seq_item_port.size()？

**参考回答：** 在 end_of_elaboration_phase 检查解析后的连接数，早于运行期。UVM 1.2 pull port 可允许0连接，主动检查能尽早发现漏接。

### Q27. size()==1 是否保证功能正确？

**参考回答：** 只证明解析出一个连接，不能证明连接对象符合设计意图、事务内容正确或测试充分。

### Q28. 为什么 UVM_FATAL 之后 Shell 退出码仍可能为0？

**参考回答：** UVM 默认 fatal 处理可调用 $finish，进程退出码不必为非零。Guarded 实测 UVM_FATAL=1 且 exit status=0，自动回归需解析报告及预期故障签名。

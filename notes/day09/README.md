# Day 9：Transaction、Env、Monitor

日期：2026-12-11。正式计划第二周第2天，教材第2.3节；Day 8 已完成。用户此前提出是否应先学习第三阶段的核心机制，本日保留原28天顺序，按应用、原理、机制三层讲解，不改正式计划。

## 教材与课堂代码
已核对配套 GitHub 源码，未取得教材PDF正文或页码：
- [2.3.1 my_transaction](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.1/my_transaction.sv)
- [2.3.2 my_env](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.2/my_env.sv)
- [2.3.6 my_driver](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_driver.sv)
- [2.3.6 my_monitor](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_monitor.sv)

教材 transaction 表示类似以太网帧：dmac/smac各48bit、ether_type 16bit、pload动态数组46～1500字节、crc 32bit。calc_crc() 返回0，仅占位；post_randomize 后计算。Driver 将多字节字段拆为8bit队列逐周期驱动，Monitor 采集 valid 期间字节并重组。注意配套代码 Driver 低字节优先发送，而 Monitor 左移拼接，若 DUT 原样传输，多字节字段顺序会反转；不能无条件视为互逆。本日课堂使用单字节事务，不直接使用以太网例程，不实测该字节序问题。教材 Env 先创建 drv；Monitor 在后续例程加入，analysis_port 发送事务机制留到后续讲解。

## 核心知识与代码机制
- Transaction 是数据对象，继承 uvm_sequence_item；rand 成员可随机化，object_utils 注册类型，field_int 配合 UVM_ALL_ON 支持常见字段自动化（print/copy/compare/pack等）。构造函数只需 name，不是组件树成员。
- Driver extends uvm_driver #(my_transaction)，类型参数为请求事务类型。今天暂在 Driver 中创建并随机化8笔事务，Sequencer 及握手留到 Day11。
- Monitor extends uvm_monitor，独立通过 virtual interface 观察信号，每笔有效数据创建一个对象，避免将来传递同一对象句柄造成历史数据被覆盖。bit 字段为二态，赋值前通过 $isunknown 检查数据。
- Env extends uvm_env，在 build_phase 创建 drv 与 mon；Test 在 build_phase 创建 env；此处 my_test 只是启动入口，Day12 系统学习。
- Factory create 与 new：前者支持类型/实例覆盖，后者直接创建指定类型。this 表示当前组件对象，作为 parent 建立层次。
- build_phase 自顶向下；UVM 自动调度 task phase。Driver raise/drop objection，Monitor 不持有 objection，forever 进程在阶段结束时由 UVM 终止。report_phase 统计接收数量。
- config_db 按配置类型、作用域和 field name 查找。drv 与 mon 的 vif 字段同名但路径不同；错误接 input_if 仍能匹配，业务语义错误不由 config_db 判断。
- Driver 上升沿 NBA 驱动，DUT 下一上升沿 NBA 更新输出，Monitor 下降沿采样稳定数据。采样安排是课堂简化，真实协议按握手和 clocking block 设计。
- 独立观测并不等于自动判错；参考模型独立从实际输入及规格计算 Golden，Scoreboard 比较对应预期/实际事务。不能使用 DUT 实际输出直接充当 Golden。

## 实验
[课堂源码](../../labs/day09/day9_uvm_env.sv)、[实际日志与波形记录](../../labs/day09/results.md)、[正常运行脚本](../../labs/day09/run.sh)、[对照实验脚本](../../labs/day09/run_experiment.sh)、[Verdi Tcl](../../labs/day09/wave.tcl)。
三组均收到8笔，报告阶段125ns；正常8/8人工一致，错接输入采样提前10ns且数据仍一致，最低位翻转0/8一致。日志最终严重级别统计未完整展示。仓库代码据课堂原代码整理，未与VM文件逐字核对；新增封装脚本待复测。

## 考核原始答案、标准答案与评分

### 理论测试（100/100）
|题目|用户原始回答|标准答案及订正|得分|
|---|---|---|---:|
|1. Transaction 所属类型？|B|uvm_object 体系|20|
|2. 为什么继承 uvm_sequence_item 而非 component？|因为他不是组件，而是组织数据的一种格式|表示一次操作的数据对象，不属于组件树，不参与组件 Phase；支持序列机制|20|
|3. Driver/Monitor 区别及不能用 Driver 事务的原因？|driver产生实际的硬件驱动信号，monitor是监控实际采集到的信号；那么这样就不能采集到真实的错误，如果driver传的是对的，但是实际经过DUT之后信号是错误的，你不使用monitor来采集的话就不能察觉到错误|主动驱动与被动独立采集。预期输出不一定等于输入，应根据规格预测|20|
|4. mon = my_monitor::type_id::create("mon", this) 中 this？|my_env|当前 my_env 实例句柄，不是类名|20|
|5. 发送A5、输出A4，Monitor记录什么？|记录A4，当然是记录最真实的实际的采集到的数据|A4，独立观察实际输出|20|

### 实验二（40/40）
|题目|用户原始回答|标准答案|得分|
|---|---|---|---:|
|首次采集仍30ns吗？|不是|20ns，绕过DUT提前一个周期|10|
|还能接收8笔吗？|能|能，实测8笔|10|
|config_db 为什么不报错？|因为只是改变了接口的接到input了，还是能够接上的|同类型 my_if、同配置路径及字段，get 能成功，不检查语义|10|
|DUT内部Bug能观察到吗？|不能|本输出Monitor错接输入，无法观察输出错误|10|

### 实验三（40/40）
|题目|用户原始回答|标准答案|得分|
|---|---|---|---:|
|首次采集20ns还是30ns？|30ns 因为接口接对了，还是output_if|30ns，经过DUT再在下降沿采集|10|
|能真实采集错误输出吗？|可以|可以，实测8笔均翻转最低位|10|
|为什么可能无UVM错误？|因为没有和golden进行比对，没有scoreboard|只有数量检查和未知数据检查，没有内容比较；接收数量正确并不证明功能正确|10|
|需要什么组件自动发现8笔错误？|加入scoreboard和golden reference|独立参考模型根据输入和规格预测，Scoreboard 匹配比较并报告差异|10|

总成绩180/180，按课堂已公布评分记录。附加追问“参考模型能否直接使用 DUT 输出作为 Golden”未收到单独文字回答，作为复习题，不另计分；答案：不能，否则实际错误会与自身比较而掩盖。用户提供了课堂 Reference Model/Scoreboard 示意图作为第4题回答的辅助材料。

## 用户疑问与解答
- 是否先学习第三阶段再回到第二阶段：先建立平台、讲清当前使用的必要机制，再深入TLM/Phase/Factory/Sequence等；保留原计划。
- config_db 如何连接同名 vif：类型、context、实例路径、field name 决定查找；将 mon 的 output_if 改成 input_if 后仍可连接，实验二证实。
- sed -i 命令（课堂对照实验）：原地修改文件；s/旧/新/ 替换；^ 与 $ 限定整行，两个 [[:space:]]* 匹配可有可无的前后空白，避免修改 output_if 实例声明或 DUT 端口连接。应先复制正常版本再修改，编译后运行。

## 面试题及参考答案
### 1. Transaction 为什么继承 uvm_sequence_item？

它属于 uvm_object 体系，用于表示一次协议操作，不属于组件树，不参与组件 Phase 调度；继承 sequence item 还可利用序列相关机制。

### 2. Transaction 与硬件信号有何区别？

事务是抽象数据对象，可跨越多个时钟周期；Driver 将其转换为按协议时序传输的信号，Monitor 反向重组。

### 3. Driver 与 Monitor 的职责区别？

Driver 主动驱动 DUT；Monitor 被动采集真实接口信号并重建事务。不能用 Driver 的预期激励代替实际输出。

### 4. 为什么 Monitor 每次创建新的 Transaction？

class 变量是句柄；若复用同一对象并传递句柄，后续修改可能覆盖下游保存的历史事务。也可通过明确的复制策略解决。

### 5. new 与 type_id::create 有什么区别？

new 直接创建指定类型；Factory create 根据覆盖规则选择实际类型并构造实例。类注册不是创建对象。

### 6. 组件树如何建立？this 是什么？

run_test 创建顶层测试，Test 在 build_phase 创建 Env，Env 创建 Driver/Monitor，create 的 parent 参数为当前父组件对象句柄 this。

### 7. build_phase 的遍历顺序？

自顶向下，父组件先构建并创建子组件，UVM 自动调用子组件 build_phase；无需手动调用 main_phase。

### 8. Monitor 的 forever 为什么不会使仿真永远运行？

Monitor 不持有 objection，Driver 释放最后的 objection 后对应 task phase 满足结束条件，UVM 终止该阶段未结束的进程。正式项目通常由 Test/Sequence 流程控制生命周期。

### 9. config_db 如何区分同名 vif？

按类型、组件作用域和 field name 查找；drv 与 mon 的路径不同，分别获取 input_if 与 output_if。错误绑定同类型接口仍能 get 成功，UVM 不检查业务语义。

### 10. 为什么 Driver 15ns 发送、Monitor 30ns 才采集？

Driver 在15ns上升沿用 NBA 更新输入，DUT 在25ns捕获并更新输出，Monitor 在30ns下降沿采集；错接输入则20ns采集。

### 11. UVM_ERROR 为0就能证明 DUT 正确吗？

不能。它只说明没有报告相应错误；本日没有数据比较器，8笔错误虽被 Monitor 采集但不能自动报告。最终错误统计截图未完整显示。

### 12. Reference Model 与 Scoreboard 分别做什么？

参考模型依据独立规格与实际输入计算预期结果，Scoreboard 匹配预期/实际事务并比较。不能用 DUT 输出直接作为 Golden，否则可能掩盖错误。

### 13. uvm_driver 自带的两个端口有什么用途？

seq_item_port 用于与 Sequencer 进行请求/响应握手，rsp_port 为可用于发送响应的 analysis port。本日没有连接使用。

## 结课
理论与实操完成。下一讲按原计划 Day10：Agent、Reference Model、Scoreboard；为当前8位DUT加入独立输入/输出观测、参考预测与自动比对，再用错误注入证明检测能力。
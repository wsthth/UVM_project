# Day 10：Agent、Reference Model、Scoreboard

2026-12-11；按正式计划第2.3节，不调整28天课程顺序。核对教材配套源码而非 PDF 正文：
- [2.3.4 Agent](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.4/my_agent.sv)
- [2.3.5 Model](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.5/my_model.sv)
- [2.3.6 Scoreboard](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_scoreboard.sv)
- [2.3.6 Env](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_env.sv)
- [2.3.7 Transaction](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.7/my_transaction.sv)、[Model](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.7/my_model.sv)
教材2.3.5/6使用自定义 my_copy/my_compare，2.3.7采用 field macros 和 copy/compare。教材使用以太网示例，课堂沿用 Day9 8bit透传DUT。教材 Env 直接启动，课堂保留 my_test；教材 Agent 用 ap=mon.ap，课堂独立父级 analysis port 转发；教材 Scoreboard fork 收集 Expected 队列及比较 Actual，课堂使用两个阻塞 get 按顺序配对并在 check_phase 检查完整性。这些差异明确为课堂扩展，非教材原文。

## 架构与核心知识
```text
Test
└─ Env
   ├─ i_agt (active): drv, mon, ap
   ├─ o_agt (passive): mon, ap
   ├─ mdl: get port, analysis port
   ├─ scb: exp_port, act_port
   ├─ agt_mdl_fifo: 输入事务
   ├─ mdl_scb_fifo: Expected
   └─ agt_scb_fifo: Actual
```
Driver 驱动 input_if；Input Monitor 独立采样真实输入，经第一 FIFO 供 Model 预测；Model 创建独立对象 copy 输入（透传规格），经第二 FIFO 提供 Expected；Output Monitor 采样 output_if，经第三 FIFO 提供 Actual。Scoreboard 按顺序一对一比较。DUT 为 HDL 顶层实例，不属于 UVM 组件树。尚无 Sequencer；Driver 内部随机化，最后释放 Objection。每个有效采样创建新事务，避免句柄复用。write 不等待也不自动拷贝；get 可阻塞当前进程但不是整个仿真器；TLM 缓存不增加固定时钟延迟。build 自顶向下，connect 自底向上。check_phase 检查 compare_count、pending_expected 和 FIFO 残留，report_phase 输出统计。固定8笔计数和3周期尾部等待仅适用于当前课堂测试，未证明一般协议或乱序 DUT 适用。

## 四组实验
[源码](../../labs/day10/day10_uvm_scoreboard.sv)、[结果记录](../../labs/day10/results.md)、[运行脚本](../../labs/day10/run.sh)、[波形 Tcl](../../labs/day10/wave.tcl)。
正常：波形8/8一致，部分PASS日志及125ns结束已核验，最终统计待补。错误数据：至少3条完整 FAIL 日志，第四笔 MISCMP 已确认，最终统计待补。遗漏：7 PASS、0比较FAIL、2 UVM_ERROR、0 FATAL、125ns结束，实际8入7出；两条错误对应一个遗漏。错接：波形8笔错误，预期比较8 PASS，但缺最终日志，不能写成已实测漏检。课后补取统计见 results.md。源码为课堂整理版，未逐字核对VM，新增封装待复测。

## 考核
### 理论 93/100
|题目|原始回答|得分|标准答案与订正|
|---|---|---:|---|
|为什么需要 Agent？|Agent 的本质是对某一种接口或协议相关验证组件的封装。减少零散的复杂分布。便于管理。|10/10|按接口或协议封装验证组件，方便管理复用。active 通常含 driver/sequencer/monitor；passive 只观察。本日还没有 sequencer。|
|Active/Passive 区别？|主动和被动，比方说input_if是主动，output_if是被动，被动只有monitor，只需要监察真实的经过DUT的信号数据|10/10|按接口或协议封装验证组件，方便管理复用。active 通常含 driver/sequencer/monitor；passive 只观察。本日还没有 sequencer。|
|为何创建后设置模式仍生效？|Factory 创建组件和执行该组件的 build_phase，并不是同一件事。|8/10|Factory create 调用构造函数，不自动执行 build_phase；父 Env build 完成后才由 UVM 自顶向下调度子 Agent build。|
|为何 Model 从 Input Monitor 取事务？|这样才是和DUT的输入一致呀|10/10|依据 DUT 实际接口发生的事务预测，避免把未成功驱动或接受的计划激励当成真实输入；复杂协议应依据真实握手。|
|Model 必须照搬 RTL 吗？|不需要，只需要数据格式，上溢下溢这些等等一致|9/10|根据规格预测正确功能，位宽、溢出、舍入、状态语义一致即可，不必复刻 RTL 硬件结构。独立实现避免共同错误；延迟要求另行检查。|
|write/get 及阻塞？|进行写入，fifo中取出数据，get可以阻塞等待|10/10|write 是零仿真时间的 function，广播对象句柄；get 是 task，FIFO 空时阻塞当前调用进程。|
|TLM FIFO 的用途？|进行缓冲等待，防止reference的和monitor的数据到达时间不一致导致误判|8/10|缓存并解耦生产者消费者，提供 analysis_export 写入与 blocking_get_export 读取；不自动复制对象，也不自动解决事务匹配。 输入FIFO解决生产消费，后两个FIFO解决匹配缓存。|
|为何缓存 Expected？|因为monitor的数据可能还没来|10/10|Expected/Actual 不一定同时到达；按顺序一对一配对。教材 fork 收发，课堂用两个 FIFO 顺序阻塞 get；乱序 DUT 需 ID 等匹配。|
|为何 build/connect 分开？|组件连接是句柄已经复制或者创建新的了，然后进行连接|8/10|build 自顶向下创建组件和端口，connect 自底向上建立连接；Env 连接时子组件已完成创建和内部连接。|
|两行 connect 的事务流？|你就是想考我数据流向和函数调用的get函数的方向可以不一致。transaction经过这个input monitor之后还需要经过fifo，然后给reference进行get（）读取fifo中缓存的数据。|10/10|生产者 ap.connect(fifo.analysis_export)，消费者 port.connect(fifo.blocking_get_export)；get 方法调用从消费者到 FIFO，数据从 FIFO 到消费者。|
### 实验一 46/50
|题目|原始回答|得分|标准答案与订正|
|---|---|---:|---|
|为什么只有 Input Agent 有 Driver？|output agent只需要monitor|8/10|i_agt 设置为 UVM_ACTIVE，o_agt 为 UVM_PASSIVE；Agent build_phase 仅在 get_is_active()==UVM_ACTIVE 时创建 drv，两种模式均创建 mon。本日尚无 sequencer。|
|write 自动复制吗？|不会，要自己复制，要进行深拷贝|9/10|不复制对象；若每次创建新对象且发布后不修改可直接发送，若复用/修改则需要合适的复制策略；嵌套对象需关注 copy 配置。|
|为何不直接句柄赋值？|会改变输入值，可能导致错误|10/10|避免句柄别名；修改预测对象不改变输入。本例 data 是值字段，field_int 支持 copy/compare。|
|Actual FIFO 空时 get？|阻塞等待呀|10/10|write 是零仿真时间的 function，广播对象句柄；get 是 task，FIFO 空时阻塞当前调用进程。|
|forever 为什么可结束？|因为会有drop_objection|9/10|只阻塞当前进程。Driver drop 最后 objection 后 UVM 结束 task phase 并终止未完成任务；组件对象保留，check/report 仍能读取成员变量。|
### 实验二 50/50
|题目|原始回答|得分|标准答案与订正|
|---|---|---:|---|
|为何编译宏需要重编译？|因为宏定义再代码里面，需要重新进行编译|10/10|+define+DUT_BUG 编译预处理选择 RTL 分支，需重编译；+WRONG_MON_IF 仿真时被 $test$plusargs 读取，可不重编译切换。|
|Input Monitor 数据会变吗？|不会呀，output monitor的才会变|10/10|本例注入只改变输出数据，输入不变。|
|Golden 受 DUT BUG 影响吗？|不会呀，走的两条路径，不会影响的|10/10|本例 Model 根据 Input Monitor 的真实输入独立 copy 预测，DUT XOR 01 仅改变输出，因此 Golden 不随该注入变化。|
|uvm_error 后继续比较吗？|会的|10/10|默认通常报告并继续；uvm_fatal 默认报告并结束。报告动作和 quit count 可配置。|
|参考模型也 XOR 01 能检出吗？|不能，这就体现refercen model写的时候要独立的写，否则会和DUT有一样的错误导致检测不出来|10/10|本例若 Golden 也错误地 XOR 01，预测与错误实际输出一致，数据比较无法检测该缺陷；参考模型应独立依据规格。|
### 实验三 30/50
|题目|原始回答|得分|标准答案与订正|
|---|---|---:|---|
|为何 accepted_count==7 而非8？|看能不能检测出还有漏掉的|2/10|计数器从0开始，NBA 在后续区域更新，Active 中判断仍为旧值7。第8笔输出 valid 被拉低，数据仍可更新。|
|为何输出7笔输入8笔？|driver里的代码没变|8/10|错误注入只抑制第8笔输出 valid，输入 valid 不变。|
|PASS=7 FAIL=0 为什么仍错误？|最后一个数据没有比较|10/10|fail_count 仅统计已比对的数据不一致；未收到的事务没有比较，check_phase 必须检测数量与未匹配事务。|
|FIFO 全空为何仍可能未完成？|因为 Scoreboard 已经将最后一笔 Expected 从 FIFO 取出来了|10/10|不一定。已取出 Expected 后正在 get Actual 时，FIFO 可以为空，pending_expected=1 表明尚未完成匹配。|
|get 阻塞为何仍进入 check_phase？|满足了等于7的条件|0/10|只阻塞当前进程。Driver drop 最后 objection 后 UVM 结束 task phase 并终止未完成任务；组件对象保留，check/report 仍能读取成员变量。 与计数等于7无关。|
### 实验四 49/50
|题目|原始回答|得分|标准答案与订正|
|---|---|---:|---|
|编译宏与运行参数区别？|一个是编译时候的参数一个是仿真时候的参数|10/10|+define+DUT_BUG 编译预处理选择 RTL 分支，需重编译；+WRONG_MON_IF 仿真时被 $test$plusargs 读取，可不重编译切换。|
|第一笔比较预计何时？|20ns|10/10|两 Monitor 同在20ns采集输入；预期同时间内完成比较，未取得实测日志。|
|为何 BUG 可能全通过？|因为他比较的根本就不是golden与DUT的输出，而是和DUT的输入|10/10|Monitor 错接输入时，比较的两条路径都源自输入，未观察真实输出；参考模型与 DUT 共错同样可能漏检。|
|FIFO 全空且比较8笔能证明 DUT 正确吗？|不能|10/10|Monitor 错接输入时，比较的两条路径都源自输入，未观察真实输出；参考模型与 DUT 共错同样可能漏检。|
|如何验证平台自身？|注错、构造典型的错误case、随机种子等|9/10|定向已知答案、错误注入（数据错误/缺失/重复等）、波形日志交叉核对连接与时序、独立参考模型、SVA、随机回归；随机种子不能替代结构正确性。|

总计268/300（89.33%）。重点复习实验三第1题和第5题：NBA旧值与零基计数；阻塞进程不阻止最后 objection 释放后的 phase 结束，组件对象仍存在。第7题区分输入缓存与期望/实际匹配；第9题区分 build/connect 遍历。随机化不能替代平台自检。

## 面试题及参考回答
### 1. Agent 的意义及 active/passive 区别？

按接口或协议封装验证组件，方便管理复用。active 通常含 driver/sequencer/monitor；passive 只观察。本日还没有 sequencer。

### 2. 为什么 create 后设置 is_active 仍生效？

Factory create 调用构造函数，不自动执行 build_phase；父 Env build 完成后才由 UVM 自顶向下调度子 Agent build。

### 3. 为什么 Model 从 Input Monitor 取数据？

依据 DUT 实际接口发生的事务预测，避免把未成功驱动或接受的计划激励当成真实输入；复杂协议应依据真实握手。

### 4. Reference Model 如何独立实现？

根据规格预测正确功能，位宽、溢出、舍入、状态语义一致即可，不必复刻 RTL 硬件结构。独立实现避免共同错误；延迟要求另行检查。

### 5. analysis_port.write 与 blocking_get_port.get 的区别？

write 是零仿真时间的 function，广播对象句柄；get 是 task，FIFO 空时阻塞当前调用进程。

### 6. TLM analysis FIFO 的作用？

缓存并解耦生产者消费者，提供 analysis_export 写入与 blocking_get_export 读取；不自动复制对象，也不自动解决事务匹配。

### 7. connect 调用方向和数据流向？

生产者 ap.connect(fifo.analysis_export)，消费者 port.connect(fifo.blocking_get_export)；get 方法调用从消费者到 FIFO，数据从 FIFO 到消费者。

### 8. build_phase 与 connect_phase 为何分开？

build 自顶向下创建组件和端口，connect 自底向上建立连接；Env 连接时子组件已完成创建和内部连接。

### 9. Agent.ap 与 mon.ap 的连接？

教材采用 ap=mon.ap 的句柄共享，课堂使用独立父级 analysis_port 与 mon.ap.connect(ap) 的层次连接，外部可只依赖 Agent 的端口。

### 10. write 是否自动深拷贝？

不复制对象；若每次创建新对象且发布后不修改可直接发送，若复用/修改则需要合适的复制策略；嵌套对象需关注 copy 配置。

### 11. 为什么 Reference Model create 后 copy？

避免句柄别名；修改预测对象不改变输入。本例 data 是值字段，field_int 支持 copy/compare。

### 12. 为何 Scoreboard 缓存 Expected？

Expected/Actual 不一定同时到达；按顺序一对一配对。教材 fork 收发，课堂用两个 FIFO 顺序阻塞 get；乱序 DUT 需 ID 等匹配。

### 13. compare() 与 MISCMP/uvm_error 的关系？

compare 返回是否一致，UVM comparer 可报告 MISCMP；本例 actual.compare(expect) 的 lhs 是实际值，rhs 是预期值；SCB 自己调用 uvm_error 并累计 fail_count。

### 14. uvm_error 是否立即终止？

默认通常报告并继续；uvm_fatal 默认报告并结束。报告动作和 quit count 可配置。

### 15. 为什么 accepted_count == 7 抑制第8笔？

计数器从0开始，NBA 在后续区域更新，Active 中判断仍为旧值7。第8笔输出 valid 被拉低，数据仍可更新。

### 16. 为什么 PASS=7 FAIL=0 仍然失败？

fail_count 仅统计已比对的数据不一致；未收到的事务没有比较，check_phase 必须检测数量与未匹配事务。

### 17. 三个 FIFO 都空，是否意味着比较全部完成？

不一定。已取出 Expected 后正在 get Actual 时，FIFO 可以为空，pending_expected=1 表明尚未完成匹配。

### 18. 阻塞 get 或 forever 为什么不阻止结束？

只阻塞当前进程。Driver drop 最后 objection 后 UVM 结束 task phase 并终止未完成任务；组件对象保留，check/report 仍能读取成员变量。

### 19. 编译宏和运行 plusarg 有何区别？

+define+DUT_BUG 编译预处理选择 RTL 分支，需重编译；+WRONG_MON_IF 仿真时被 $test$plusargs 读取，可不重编译切换。

### 20. 为何正确计数和零错误不代表 DUT 正确？

Monitor 错接输入时，比较的两条路径都源自输入，未观察真实输出；参考模型与 DUT 共错同样可能漏检。

### 21. 如何验证验证平台本身？

定向已知答案、错误注入（数据错误/缺失/重复等）、波形日志交叉核对连接与时序、独立参考模型、SVA、随机回归；随机种子不能替代结构正确性。

### 22. TLM FIFO 与硬件 FIFO 的区别？

TLM FIFO 是仿真对象缓冲区，不需要 DUT 时钟；有数据时 get/copy/write 可在同一仿真时间内完成。


## 补充精读：TLM 方法调用方向、Agent 端口封装及对象句柄

本节记录用户在 Day10 独立对话中提出的问题与两轮实际考核，不覆盖原268/300，也不把未作答的题计入成绩。代码行号对应当前仓库 day10_uvm_scoreboard.sv（补充时版本）；教材做法与课堂做法明确区分。

### 用户主动提问一：“这里我没听懂”——为什么 Model 的连接方向与数据方向相反？

课堂图中简写为：

```systemverilog
mdl.port.connect(fifo.blocking_get_export);
```

真实工程第244～249行使用三个具名 FIFO：
```systemverilog
i_agt.ap.connect(agt_mdl_fifo.analysis_export);
mdl.port.connect(agt_mdl_fifo.blocking_get_export);
mdl.ap.connect(mdl_scb_fifo.analysis_export);
scb.exp_port.connect(mdl_scb_fifo.blocking_get_export);
o_agt.ap.connect(agt_scb_fifo.analysis_export);
scb.act_port.connect(agt_scb_fifo.blocking_get_export);
```

connect 建立 TLM 接口的方法调用关系，不是把数据立刻传过去。调用侧 port 连接到提供或转接相应接口的一侧；UVM analysis FIFO 的 analysis_export 实际为 uvm_analysis_imp，blocking_get_export 是继承的 get_peek 实现接口视图，名称中的 export 不代表它一定是 uvm_*_export 类。

联系 Day5 mailbox：

```systemverilog
mailbox #(int) mbx = new();
int data;
mbx.put(100);  // 生产者调用
mbx.get(data); // 消费者调用，data 得到 100
```

Driver 调用 mailbox.get，方法调用方向 Driver -> mailbox，数据方向 mailbox -> Driver。TLM blocking get 同理。

本仓库 my_model（145～169行）声明 uvm_blocking_get_port #(my_transaction) port，build_phase 创建端口；main_phase 内 port.get(input_tr)，创建 expect_tr 并 copy(input_tr) 后 ap.write(expect_tr)。透传规格下输入数据值等于期望输出。get 可简化理解为 task get(output my_transaction tr)，出参使取出的对象句柄返回到调用者。假设 FIFO 缓存 A5/B6/C7，则一次 get 取走 A5，B6/C7 留在 FIFO 中；若为空则阻塞当前调用进程，生产者和其他进程仍可继续。write 是 function，不等待接收者执行 get；analysis FIFO 为无界缓冲，写入/读取传递句柄而不自动深拷贝。

| 对比 | Push | Pull |
|---|---|---|
| 连接 | i_agt.ap.connect(agt_mdl_fifo.analysis_export) | mdl.port.connect(agt_mdl_fifo.blocking_get_export) |
| 方法 | write(tr)，input 参数 | get(tr)，output 参数 |
| 主动调用者 | Monitor（经 Agent 层次端口） | Model |
| 方法调用方向 | Monitor -> FIFO | Model -> FIFO |
| 数据流向 | Monitor -> FIFO | FIFO -> Model |
| 阻塞 | write 不消耗仿真时间 | FIFO 空时 get 阻塞当前进程 |

```text
实际数据流：Input Monitor --> FIFO --> Model
方法调用流：Input Monitor --> FIFO <-- Model
                            write / get
```

其余两个 FIFO 也是同样机制；Scoreboard 用 exp_port.get 和 act_port.get 拉取两路事务。FIFO 解耦生产与消费，不引入固定硬件时钟延迟，不负责自动匹配。

此问题后的四道理解测试没有收到独立作答，保留为复习题：1 谁主动调用 get（Model）；2 数据方向（FIFO 到 Model）；3 空 FIFO 时（get 阻塞当前进程）；4 为什么两条 connect 都指向 FIFO 而数据方向不同（write 的 input 与 get 的 output 参数及调用角色不同）。原理论考核末题已有用户相关回答和10/10成绩，不重复评分。

### 用户主动提问二：“没看懂”——教材 Agent 中 ap = mon.ap

课堂讲解的教材形式：
```systemverilog
function void my_agent::connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    ap = mon.ap;
endfunction
```

Monitor 声明 uvm_analysis_port #(my_transaction) ap 并在 build_phase 中 ap = new("ap", this)。Agent 声明同类型 ap，但教材句柄共享方式下不需要创建独立端口。ap = mon.ap 等价于 this.ap = mon.ap，只复制句柄：执行前 Agent.ap 为 null，执行后两个句柄引用同一个 Monitor 所创建的端口对象。没有创建新对象，也没有建立两个独立端口的 TLM 连接。端口对象的原有层次归属仍为 Monitor。

```text
Monitor.ap ----+
               +--> 同一个 analysis_port 对象
Agent.ap ------+
```

联系 Day2：packet p1; packet p2; p1 = new(); p2 = p1; 两个变量引用同一对象。通过 Agent.ap 执行 connect 与通过 Monitor.ap 执行 connect 操作的是同一个对象；Monitor 随后 ap.write(tr) 可到达已连接的 FIFO。Env 不必知道 Agent 内部 Monitor 名称，降低层次耦合。

三种实现对比（以下各方式独立，不能混用）：

| 对比 | 直接访问子端口 | 教材句柄赋值 | 课堂层次连接 |
|---|---|---|---|
| Agent 中的 ap | 无须声明 | 声明，不 new | 声明并 new |
| Agent connect_phase | 无内部端口连接 | ap = mon.ap | mon.ap.connect(ap) |
| Env connect_phase | i_agt.mon.ap.connect(fifo.analysis_export) | i_agt.ap.connect(fifo.analysis_export) | i_agt.ap.connect(fifo.analysis_export) |
| 端口对象数量（每个 Agent，含其 Monitor） | 1 | 1 | 2 |
| Env 对内部 mon 的依赖 | 有 | 无 | 无 |
| 机制 | 直接访问 | 句柄别名 | 子 port 到父 port 的层次连接 |

真实 Day10 源码第97行 Monitor new ap，第134行 Agent new ap，第141行 mon.ap.connect(ap)，第244/248行 Env 将 Agent.ap 接至 FIFO。课堂采用第三种，不是教材第二种。实际对象链：

```text
Monitor.ap (独立对象) -> Agent.ap (独立对象) -> FIFO.analysis_export
```

build_phase 自顶向下创建，connect_phase 自底向上连接，故 Env 连接时 Agent 已完成内部连接；仅句柄赋值也需在上层使用前完成。若教材方式删除 ap = mon.ap 且未另行初始化，Agent.ap 为 null，调用 connect 造成空句柄访问；可直接使用已初始化的 i_agt.mon.ap，但会暴露内部结构。若先 new 再赋值 ap = mon.ap，Agent.ap 原来的对象不再由此句柄引用，不保证立即销毁：UVM 内部的端口代理/组件层次仍可能保有引用，可能留下冗余未连接端口。不需要将该写法当作创建端口的标准步骤。

### 端口封装基础测试（100/100）

| 题目 | 用户原始回答 | 标准答案及解析 | 得分 |
|---|---|---|---:|
| 1. ap = mon.ap 是否创建新的 analysis_port？ | 否 | 否，只复制句柄。 | 25/25 |
| 2. 赋值后 Agent.ap 与 Monitor.ap 是否引用同一对象？ | 是 | 是。 | 25/25 |
| 3. 为什么声明 Agent.ap 而不让 Env 直接访问 i_agt.mon.ap？ | 这就涉及到封装了，减少耦合性 | 封装内部组件，降低 Env 对内部层次和命名的依赖。 | 25/25 |
| 4. 删除句柄赋值且 Agent.ap 未初始化，i_agt.ap.connect 能否成功？ | 不能吧，如果能只能和monitor连接 | 不能，Agent.ap 为 null；可直接使用已初始化的 i_agt.mon.ap 连接。 | 25/25 |

原始完整回答：“1 否  2 是  3 这就涉及到封装了，减少耦合性  4 不能吧，如果能只能和monitor连接”。

### 端口句柄赋值进阶测试（100/100）

前提：Monitor 已 new 自己的 ap；Agent 在 build_phase 执行 ap = new("ap", this)，connect_phase 又执行 ap = mon.ap。

| 题目 | 用户原始回答 | 标准答案及解析 | 得分 |
|---|---|---|---:|
| 1. 一共创建了几个 analysis_port 对象？ | 2个 | 两个独立对象。 | 25/25 |
| 2. 再赋值后 Agent.ap 指向哪个对象？ | 指向monitor的 | Monitor 所创建的对象。 | 25/25 |
| 3. Agent.ap 是否还引用原来自己 new 的对象？ | 不会了 | 不再引用，不能推断对象立即销毁。 | 25/25 |
| 4. 此写法是否必要，为什么？ | 我认为没必要，new出来的没用到 | 不必要，原对象对当前通信链冗余，可能仍有 UVM 内部引用。 | 25/25 |

原始完整回答：“2个   指向monitor的   不会了    我认为没必要，new出来的没用到”。

两轮均为独立100/100。已掌握对象创建、句柄指向与 TLM 连接三个不同层次；关联 Day2 句柄赋值、Day3 封装、Day9 组件层次及 Day10 TLM。面试新增 Q23～Q26 见累计题库，原 Q5～Q9 保留。


## 下一步
Day10 教学、四组实验操作及考核完成，实验一/二/四的完整日志统计待补充核验。进入原计划 Day11：2.4 Sequence、Sequencer、Driver 握手，不提前标记 Day11 完成。

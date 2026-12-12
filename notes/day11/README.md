# Day 11 — Sequence、Sequencer、Driver 握手（2026-12-12）
按28天正式计划第2.4节，已核对教材配套源码 [2.4.1](https://github.com/a2911577248/uvm/tree/main/src/ch2/section2.4/2.4.1)、[2.4.2](https://github.com/a2911577248/uvm/tree/main/src/ch2/section2.4/2.4.2)、[2.4.3](https://github.com/a2911577248/uvm/tree/main/src/ch2/section2.4/2.4.3)；未取得PDF正文。2.4.1新增sequencer；2.4.2使用uvm_do、Driver get_next_item/item_done、Agent connect、Env显式start及objection；2.4.3配置default_sequence及starting_phase。课堂用显式start_item/randomize/finish_item替代宏以观察握手，在Test启动而非Env，保留Day10双Agent、三个FIFO和Scoreboard；固定#40尾等待及间断valid是教学设计，非协议普遍要求。

## 核心代码和知识
```systemverilog
// Sequence
start_item(tr);
if (!tr.randomize()) `uvm_fatal("SEQ","Randomization failed")
finish_item(tr);
// Driver (另一个并发任务)
seq_item_port.get_next_item(req);
drive_one_pkt(req);
@(posedge vif.clk);
vif.valid <= 0;
seq_item_port.item_done();
// Agent connect_phase
drv.seq_item_port.connect(sqr.seq_item_export);
// Test main_phase
phase.raise_objection(this);
seq.start(env.i_agt.sqr);
#40;
phase.drop_objection(this);
```
Transaction描述单笔数据；Sequence属于Object，有body，不自动参与组件Phase；Sequencer属于Component，父类实现仲裁，Driver负责协议驱动。get_next_item请求事务，start_item等待授权，finish_item提交并等待完成，item_done确认请求完成；方法调用方向与数据流不同；普通FIFO get无需此完成确认。正常seq.start返回不等同Scoreboard完成。所有最后有效objection释放后phase可结束，阻塞的任务被终止，但组件对象保留。Watchdog作为异常退出保护。default_sequence为另一种启动方式，本日未单独实测。多个Sequence仲裁与virtual sequence留Day19。

## 实验设计及工程意义
|实验|为什么做|知识关联|设计与控制变量|希望理解/判定标准|工程意义|
|---|---|---|---|---|---|
|一 基线握手|解耦激励与驱动|Sequence、Sequencer、四个方法、Objection|沿用Day10透传DUT及监测比较；加入握手日志；Driver每笔有效1周期、间隔1周期|8笔授权、提交、完成；观察授权及完成阻塞时间、握手与比较不同步|通用驱动与测试生命周期管理|
|二 模式切换|验证复用性|Sequence组织激励、运行参数|同一可执行程序，random/zero/ones/alternate，只改变Sequence数据|预计每组8笔、205ns结束，valid节奏相同；还需独立核验指定激励|复用Agent，降低测试开发成本|
|三 握手注错|检验完成通知必要性|get_next_item、finish_item、item_done、Objection、Watchdog|normal/skip/retry；跳过第一笔item_done，retry额外重复请求；随后刻意等待，不再驱动|normal 8 PASS；skip/retry 预计1 PASS后超时；retry额外握手错误|诊断停滞、重复请求、回归超时|
|四 断开连接|区分组件创建和通信|build/connect/end_of_elaboration、TLM port/export|normal/disconnect/guarded，切换连接和主动检查，其他逻辑不变|连接数1/0/0；guarded 0ns明确fatal，disconnect故障表现待实际核验|提前发现集成漏接，避免难定位运行错误|

实际日志、命令及证据限制见[结果记录](../../labs/day11/results.md)。

## 考核（保留原评分）
### 理论 88/100
|题目|用户原始回答|得分|参考答案与订正|
|---|---|---:|---|
|为何不在 Driver 随机化？|交给sequence了，他负责组织数据，sequencer负责调度仲裁数据，driver只需要获取数据进行产生实际的硬件信号即可|10/10|Sequence 组织、产生激励；Sequencer 负责请求仲裁、调度及握手；Driver 获取事务并按照协议转换为信号。更换激励不必改写驱动。|
|三个角色职责？|sequence组织数据，sequencer负责调度仲裁数据，driver产生实际的硬件信号|10/10|Sequence 组织、产生激励；Sequencer 负责请求仲裁、调度及握手；Driver 获取事务并按照协议转换为信号。更换激励不必改写驱动。|
|为何 object_utils/component_utils？|Sequence是描述数据的，sequencer是组件树中的一部分|8/10|Transaction 描述单笔数据；Sequence 是可执行 body() 的 Object，组织一系列事务；Sequencer 是 Component，属于组件树，参加 Phase 调度。|
|start_item/finish_item？|发起请求并等待sequencer授权 发送事务并等待事务完成|10/10|申请并等待 Sequencer 授权；不直接把完整事务发送给 Driver。获授权后通常立即随机化再 finish_item，不插入耗时操作。 提交已准备的请求并等待完成握手，正常 get_next_item/item_done 模式下直到 item_done 才返回。|
|get_next_item/item_done？|driver获取需要处理的事务 通知sequencer当前的事务处理完成了|10/10|Driver 拉取请求，缺请求时阻塞；处理完毕后调用 item_done 结束当前握手；每次成功 get_next_item 必须有对应完成确认。|
|无事务时？|阻塞|10/10|阻塞当前 Driver 进程，其他进程继续。|
|忘记 item_done？|后面的可能会出问题，是否正常退出|5/10|finish_item 无法返回，单一 Sequence 无法产生后续事务，Test 的 seq.start 与 drop_objection 无法正常完成。 再次请求可报握手错误。|
|connect及方向？|进行组件的连接，将driver的port和sequencer的export连在一起。数据流向是sequencer流向driver的，但是是driver来调用sequncer给的数据的|10/10|drv.seq_item_port.connect(sqr.seq_item_export)，数据从 Sequencer 到 Driver，方法调用从 Driver 到 Sequencer。|
|create为何不自动执行？如何启动？|因为sequence不是组件中的一部分，不会通过test自动调度执行|7/10|Factory create 后调用 seq.start(sqr)，启动 body 等执行流程，正常结束后 start 返回；教材也可通过 default_sequence 配置自动启动。|
|为何 Test 管理 objection？|去耦合，因为objection结束之后，会结束当前进程，仿真也结束|8/10|Driver 不掌握总激励数量，Test 控制测试流程和尾部等待；释放最后 objection 后可结束 phase 并终止未完成任务。|
### 实验一预测题 37/50
|题目|用户原始回答|得分|参考答案与订正|
|---|---|---:|---|
|0ns请求为何12ns授权？|因为前面还有创建的操作|3/10|Driver 在 wait(rst_n) 中阻塞至12ns，之后 pull 请求触发仲裁；构造对象本身不耗仿真时间。本例实测0到12ns。|
|finish_item为何阻塞？|因为sequencer需要等待driver完成之后给item_done之后才会进行finish_item|9/10|finish_item 已经执行并提交请求，只是等待 item_done 后才返回。|
|为何 Driver 不再 repeat(8)？|解耦之后，sequence中组织这批数据，sequencer进行仲裁，test来进行调用|10/10|Sequence 组织、产生激励；Sequencer 负责请求仲裁、调度及握手；Driver 获取事务并按照协议转换为信号。更换激励不必改写驱动。|
|25ns握手、30ns比较说明什么？|完成sequencer到driver的握手机制与完成比较是2回事|10/10|不代表。实验一12ns提交、25ns item_done/finish_item 返回、30ns Scoreboard 比较；最终165ns Sequence结束，170ns最后比较。|
|删除#40会丢最后比较吗？|有可能 因为最后一个事务可能driver还没有传回item_done，但是这个时候释放objection就会终止进程和其他phase了|5/10|可能；seq.start正常返回时最后一次 item_done 已调用，但最后输出可能尚未采集/比较。最后请求已获完成确认，但输出采样与比较可能尚未完成。课堂用#40，工程应按协议完成、未完成事务及超时条件管理。|
### 实验三 39/50
|题目|用户原始回答|得分|参考答案与订正|
|---|---|---:|---|
|没有item_done为何不能生成第二笔？|没有item_done就没有finish就不能生成第二笔数据|10/10|finish_item 无法返回，单一 Sequence 无法产生后续事务，Test 的 seq.start 与 drop_objection 无法正常完成。|
|为何仍可PASS[1]？|任然可以比较，影响的是下一次数据的生成与发送|9/10|第一笔数据已驱动且 DUT 接受；Monitor/SCB独立运行，30ns比较通过，与 UVM 握手是否完成无关。|
|卡住为何 clk 仍翻转？|卡住的只是当前自己的进程|10/10|不会，仅阻塞调用进程，其他并发进程继续运行；Watchdog 在仿真时间达到设定值时可终止异常测试。|
|为何 Test 不 drop objection？|这个你回答|0/10|finish_item 无法返回，单一 Sequence 无法产生后续事务，Test 的 seq.start 与 drop_objection 无法正常完成。 不是 objection 自身故障，而是程序未执行到释放语句。|
|与 FIFO get 区别？|一个是取下一次要处理的事务，再次之前前面的数据握手必须完整，一个是取fifo中的数据|10/10|普通 FIFO get 取出项，不需要完成确认；get_next_item 是带完成确认的请求接口。Sequencer 本身也有不同的 get 方法，会完成相应握手，不再配对 item_done。|
已评分共164/200（82%）。实验二、四思考题没有提交答案，不计分，不把未作答写成满分。实验三第4题用户要求老师回答，已讲解但未重新考核。
### 实验二复习（未作答）
1. 为什么只编译一次？答：PATTERN 为运行参数，由$value$plusargs读取。
2. 全零 data 不跳变为何能采8笔？答：依据valid及采样时刻。
3. 四模式为什么预计205ns？答：同样8笔、相同驱动时序与尾等待。
4. 增加递增激励改哪？答：my_sequence 中 case 增加 "increment": tr.data = i;（8bit字段自动截取，本例i为0～7）。
5. Scoreboard能证明指定模式正确吗？答：不能，Model根据实际输入预测，需独立校验激励模式。
### 实验四复习（未作答）
1. 断开连接为何组件树仍有两组件？答：build创建对象，connect独立建立通信。
2. Sequencer存在仍无法get_next_item？答：Driver port没有有效实现连接。
3. size=0/1分别含义？答：解析出0/1个连接，不代表功能正确。
4. 为什么 end_of_elaboration 检查？答：连接已解析，build阶段过早。
5. 提前fatal好处？答：明确故障、避免进入无效仿真，降低排查成本。

## 用户主动问题及解答
- 以后实验先解释目的、知识关联、设计理由、期望理解和工程意义，并记录；规范已更新 study-plan.md。
- 不再逐处修改旧源码：完整可执行源码和命令；再改为先提交GitHub，用户pull运行，完成后归档。规范已更新。
- 只打开alternate波形：cd alternate 后脚本只打开当前目录FSDB，四模式需分别进入目录或循环打开。用户确认实验二完成。
- Git pull --ff-only 失败：远程数据成功下载，但本地提交历史与远程分叉，本地还有修改和未跟踪文件；git log FETCH_HEAD..HEAD 显示9fa593e Add Day 8 UVM lab。避免reset --hard或强制覆盖。保留原 ~/th_projects/UVM_project（历史实测），新克隆 ~/th_projects/UVM_project_sync 用于同步，实验四实测路径证明该方案可用。以后在同步仓库 git pull --ff-only origin main，再进实验目录 bash run.sh；无须用户push。原仓库不删除，未自动迁移日志。
- Guarded 的 UVM_FATAL=1 且 shell status=0 是真实现象：检查日志严重级别与预期，而不是只看退出码。

## 面试题
### 1. Sequence、Sequencer、Driver各自职责？

Sequence 组织、产生激励；Sequencer 负责请求仲裁、调度及握手；Driver 获取事务并按照协议转换为信号。更换激励不必改写驱动。

### 2. Sequence 与 Transaction、Component 的区别？

Transaction 描述单笔数据；Sequence 是可执行 body() 的 Object，组织一系列事务；Sequencer 是 Component，属于组件树，参加 Phase 调度。

### 3. 为什么 Sequence 用 object_utils？

继承 uvm_sequence（Object 体系），不是 Component；Factory 创建 Sequence 不会自动调度 body()。

### 4. 为什么 Sequencer 类通常很短？

继承参数化 uvm_sequencer，父类已实现调度、仲裁和握手机制。

### 5. start_item 做什么？

申请并等待 Sequencer 授权；不直接把完整事务发送给 Driver。获授权后通常立即随机化再 finish_item，不插入耗时操作。

### 6. finish_item 做什么？

提交已准备的请求并等待完成握手，正常 get_next_item/item_done 模式下直到 item_done 才返回。

### 7. get_next_item 与 item_done？

Driver 拉取请求，缺请求时阻塞；处理完毕后调用 item_done 结束当前握手；每次成功 get_next_item 必须有对应完成确认。

### 8. req 哪里定义？

uvm_driver 的参数化 REQ 类型成员，继承后本例为 my_transaction 句柄。

### 9. Driver 和 Sequencer 如何连接？

drv.seq_item_port.connect(sqr.seq_item_export)，数据从 Sequencer 到 Driver，方法调用从 Driver 到 Sequencer。

### 10. 如何启动 Sequence？

Factory create 后调用 seq.start(sqr)，启动 body 等执行流程，正常结束后 start 返回；教材也可通过 default_sequence 配置自动启动。

### 11. default_sequence 和 starting_phase？

教材2.4.3配置 i_agt.sqr.main_phase 的 default_sequence，由相应 phase 启动，并在 starting_phase 非空时 raise/drop；课堂显式 start，由 Test 管理 objection。

### 12. 为什么本次0ns请求、12ns获授权？

Driver 在 wait(rst_n) 中阻塞至12ns，之后 pull 请求触发仲裁；构造对象本身不耗仿真时间。本例实测0到12ns。

### 13. finish_item 返回是否代表 Scoreboard 已完成？

不代表。实验一12ns提交、25ns item_done/finish_item 返回、30ns Scoreboard 比较；最终165ns Sequence结束，170ns最后比较。

### 14. 为何 Test 管理 Objection？

Driver 不掌握总激励数量，Test 控制测试流程和尾部等待；释放最后 objection 后可结束 phase 并终止未完成任务。

### 15. 为什么 seq.start 返回后仍需等待？

最后请求已获完成确认，但输出采样与比较可能尚未完成。课堂用#40，工程应按协议完成、未完成事务及超时条件管理。

### 16. 本例为何每20ns发送一笔而不是10ns？

驱动一个上升沿，下一上升沿撤销 valid 且 item_done，再等后一个上升沿驱动。是当前 Driver 时序设计，不是 UVM 本身必然降低吞吐。

### 17. 如何只编译一次切换激励？

运行时 $value$plusargs 读取 +PATTERN=...，只改变 Sequence 生成内容；$test$plusargs 判断存在；+define 是编译时参数。

### 18. data 不跳变是否代表没有事务？

不是；看 valid 和协议采样/握手。本例全0仍可有8次 valid 脉冲。

### 19. Scoreboard PASS 能证明激励符合指定模式吗？

不能。参考模型来自 Input Monitor，只校验实际输入与输出映射；还需独立核对激励模式与数量。

### 20. 遗漏 item_done 有什么后果？

finish_item 无法返回，单一 Sequence 无法产生后续事务，Test 的 seq.start 与 drop_objection 无法正常完成。

### 21. 再次 get_next_item 但未 item_done 会怎样？

违反握手约束，本例25ns实测 UVM_ERROR 'Get_next_item called twice without item_done or get in between'，再次返回AA旧数据，并非新事务；不应依赖错误后的行为。

### 22. 为什么 Skip 模式仍然 PASS[1]？

第一笔数据已驱动且 DUT 接受；Monitor/SCB独立运行，30ns比较通过，与 UVM 握手是否完成无关。

### 23. 阻塞 task 会停止时钟吗？

不会，仅阻塞调用进程，其他并发进程继续运行；Watchdog 在仿真时间达到设定值时可终止异常测试。

### 24. 普通 FIFO get 和 Sequencer get_next_item 区别？

普通 FIFO get 取出项，不需要完成确认；get_next_item 是带完成确认的请求接口。Sequencer 本身也有不同的 get 方法，会完成相应握手，不再配对 item_done。

### 25. 为何创建组件不等于建立连接？

build 创建对象、组件树描述层次；connect 建立独立 TLM 调用关系。断开连接组件依然存在，但无法通过端口取得请求。

### 26. 何时检查 seq_item_port.size()？

在 end_of_elaboration_phase 检查解析后的连接数，早于运行期。UVM 1.2 pull port 可允许0连接，主动检查能尽早发现漏接。

### 27. size()==1 是否保证功能正确？

只证明解析出一个连接，不能证明连接对象符合设计意图、事务内容正确或测试充分。

### 28. 为什么 UVM_FATAL 之后 Shell 退出码仍可能为0？

UVM 默认 fatal 处理可调用 $finish，进程退出码不必为非零。Guarded 实测 UVM_FATAL=1 且 exit status=0，自动回归需解析报告及预期故障签名。

## 下一讲
Day11 教学及四组实验操作完成，按用户要求归档；未展示统计与未作答题保留复习。Day12 依原计划第2.5节 base_test、测试用例启动。

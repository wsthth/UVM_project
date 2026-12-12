# 学习进度

## 当前状态

- **正式学习计划：** [28 天 UVM 学习计划](study-plan.md)
- **当前阶段：** Day 12 — 第二周：UVM 基础
- **当前进度：** 11 / 28 天完成（第一周 7/7，第二周 4/7）
- **Day 1 状态：** 已完成（数据类型学习、VCS 仿真实践、`pop_back()` 修改实测、随堂测试 5/5）
- **Day 2 状态：** 已完成（class、new、句柄、构造函数；VCS 仿真实践成功；理论测试 4/5，错题已讲解订正）
- **Day 3 状态：** 已完成（继承、多态、virtual、深浅拷贝；两项 VCS 实验通过；教材 my_copy()/my_compare() 分析完成；最终考核 75/100）
- **Day 4 状态：** 已完成（随堂测试 95/100；思考题 24/30；VCS 8/8 组通过；教材配套源码分析完成；额外最终考核未提交，保留为复习题）
- **Day 5 状态：** 已完成（七道随堂测试 100/100；VCS 综合实验通过，60ns 正常结束；教材配套源码分析与 UVM 架构预习完成）
- **Day 6 状态：** 已完成（基础测试 6/7，85.7分；调度进阶测试 4/4，100分；两次 VCS 实验 PASS；Verdi 波形查看通过）
- **Day 7 状态：** 已完成（理论88/100；正常 DUT 40/40 PASS；假满注入检测5次错误；Verdi Tcl 自动加载；seed 1～5 全PASS；种子对照实验用户确认完成）
- **Day 8 状态：** 已完成（最简单 UVM 平台与 Driver；Objection、Config DB 错误注入；日志 verbosity 实验由用户报告完成；随堂测试 85/100）
- **Day 9 状态：** 已完成（理论100/100；两组思考题各40/40；正常、错接接口、DUT错误注入三组实测完成）
- **Day 10 状态：** 已完成（考核268/300；四组实验操作完成，正常/翻转/错接最终统计待补核验）
- **Day 11 状态：** 已完成（四组实验操作完成；已评分164/200，实验二及四思考题保留复习，部分日志待核验）
- **下一讲：** Day 12 — 第 2.5 节：base_test、测试用例启动
- **Day 1 笔记：** [notes/day01/README.md](../notes/day01/README.md)
- **Day 1 实验代码：** [labs/day01/day1_data_types.sv](../labs/day01/day1_data_types.sv)
- **Day 2 笔记：** [notes/day02/README.md](../notes/day02/README.md)
- **Day 2 实验代码：** [labs/day02/day2_class_handle.sv](../labs/day02/day2_class_handle.sv)
- **Day 3 笔记：** [notes/day03/README.md](../notes/day03/README.md)
- **Day 3 继承与多态实验：** [labs/day03/day3_inheritance_polymorphism.sv](../labs/day03/day3_inheritance_polymorphism.sv)
- **Day 3 深浅拷贝实验：** [labs/day03/day3_copy.sv](../labs/day03/day3_copy.sv)

- **Day 4 笔记：** [notes/day04/README.md](../notes/day04/README.md)
- **Day 4 实验代码：** [labs/day04/day4_randomization.sv](../labs/day04/day4_randomization.sv)

- **Day 5 笔记：** [notes/day05/README.md](../notes/day05/README.md)
- **Day 5 实验代码：** [labs/day05/day5_process_communication.sv](../labs/day05/day5_process_communication.sv)

- **Day 6 笔记：** [notes/day06/README.md](../notes/day06/README.md)
- **Day 6 基线实验：** [labs/day06/day6_interface_timing.sv](../labs/day06/day6_interface_timing.sv)
- **Day 6 对照实验：** [labs/day06/day6_interface_timing_input0.sv](../labs/day06/day6_interface_timing_input0.sv)
- **Day 6 可选补充实验（未实测）：** [labs/day06/day6_event_regions.sv](../labs/day06/day6_event_regions.sv)
- **面试题库：** [docs/interview-questions.md](interview-questions.md)

- **Day 7 笔记：** [notes/day07/README.md](../notes/day07/README.md)
- **Day 8 笔记：** [notes/day08/README.md](../notes/day08/README.md)
- **Day 8 基础 UVM 实验：** [labs/day08/day8_first_uvm.sv](../labs/day08/day8_first_uvm.sv)（源码已归档）
- **Day 9 笔记：** [notes/day09/README.md](../notes/day09/README.md)
- **Day 9 源码：** [labs/day09/day9_uvm_env.sv](../labs/day09/day9_uvm_env.sv)
- **Day 9 实测结果：** [labs/day09/results.md](../labs/day09/results.md)
- **Day 10 笔记：** [notes/day10/README.md](../notes/day10/README.md)
- **Day 10 源码：** [labs/day10/day10_uvm_scoreboard.sv](../labs/day10/day10_uvm_scoreboard.sv)
- **Day 10 实测结果：** [labs/day10/results.md](../labs/day10/results.md)
- **Day 11 笔记：** [notes/day11/README.md](../notes/day11/README.md)
- **Day 11 实验源码与结果：** [labs/day11/README.md](../labs/day11/README.md)、[results.md](../labs/day11/results.md)
- **FIFO 项目：** [projects/fifo/README.md](../projects/fifo/README.md)
- **实测结果：** [projects/fifo/sv_tb/results.md](../projects/fifo/sv_tb/results.md)

## Day 11 实操与考核记录（2026-12-12）

- 教材2.4.1～2.4.3配套源码核对，Sequence、Sequencer、Driver四方法、显式start、default_sequence、Test Objection；未核对PDF正文。
- 实验一波形8/8 AA B3 7F 9A 2F 60 C3 3F，205ns；第一笔0ns请求12ns授权、25ns完成、30ns比较，最终统计待补。
- 实验二用户确认完成，alternate波形8笔AA/55一致，其他三种波形及最终统计未展示。
- 实验三normal实测8 PASS、0 FAIL，165ns Sequence结束、170ns最后比较、205ns drop；skip/retry均12ns提交AA、25ns跳过item_done、30ns PASS[1]、超时；retry在25ns额外UVM_ERROR并重复取得AA。Watchdog设1000ns，异常实际时间戳未显示。
- 实验四使用GitHub同步仓库实际执行，Guarded实测0ns连接数0、UVM_FATAL=1、UVM_ERROR=0、exit status=0；normal/disconnect完整日志待补。脚本完成不代表各模式无错。
- 理论88/100、实验一37/50、实验三39/50，共164/200（82%）；实验二/四未作答不计分。新增28道面试题。重点复习授权、finish_item返回、start阻塞与最后比较。
- 用户新增实验教学/完整源码/GitHub优先交付规范已写入正式计划。原VM仓库保留历史日志，新 ~/th_projects/UVM_project_sync 克隆同步成功；以后先pull再run。
- 实验1～3课堂整理源码未与VM逐字核对、封装未独立复测；实验4保留已拉取运行版本。用户要求归档，进度11/28，下一讲Day12。

---

## Day 10 实操与考核记录（2026-12-11）

- Agent active/passive、Reference Model 独立预测、Scoreboard 自动比较，三条 TLM FIFO，copy/compare，build/connect/check/report、Objection。核对配套源码2.3.4～2.3.7，未核对PDF正文。
- 正常波形8/8一致，125ns结束，部分PASS日志；DUT XOR 01 注入至少3条完整FAIL及第四笔MISCMP；两组最终统计待核验。
- DROP_LAST 实测8入7出，Compared=7 PASS=7 FAIL=0，UVM_ERROR=2、FATAL=0，125ns结束；一笔遗漏触发两条错误。
- 错接输出Monitor到输入并注入DUT XOR 01：波形8笔错误，预计8 PASS 漏检，最终SCB日志未提供。区分实测波形和推导结果。
- 理论93/100，实验一46/50、二50/50、三30/50、四49/50，总268/300；新增22道面试题。重点复习NBA旧值、phase结束与阻塞get。
- 补充精读：TLM Push/Pull 与方法调用方向、Agent 端口句柄赋值与层次化连接、三种封装方式、先 new 后覆盖句柄的冗余对象问题。两轮独立考核各100/100，原始回答与解析已归档；Push/Pull 四道独立练习未收到作答，保留为复习，不重复计分。新增4道面试题，Day10 累计26道；订正原笔记中个别参考答案与题目对应关系，原268/300不变。
- 源码按课堂版整理未与VM逐字核对，脚本封装未独立复测；补取日志命令见结果记录。教学及实验操作完成，进度10/28，下一讲Day11。

---

## Day 9 实操与考核记录（2026-12-11）

- Transaction、Env、Monitor；Factory create、组件树、Phase、Objection、config_db；配套源码2.3.1/2.3.2/2.3.6已核对，PDF正文未取得。
- 正常实验：Driver发送87 AE D0 DA 0E 20 17 F6（15～85ns），Monitor 30～100ns采集同样数据，人工8/8一致，Verdi波形对应。
- 错接接口：20～90ns采集8笔输入数据，提前10ns；数据虽一致但绕过DUT。
- DUT最低位翻转：30～100ns采集86 AF D1 DB 0F 21 16 F7，人工8笔不一致；尚无Scoreboard，不等于自动检出8次。
- 三组报告阶段125ns，Total received=8，最终严重级别统计未完整显示。课堂源码整理版未与VM逐字比对，新增脚本封装未复测。
- 考核180/180；独立Golden参考模型附加追问未单独作答，保留复习。新增13道面试题，保留原计划顺序。
- 补充学习：Monitor 类定义、build_phase、config_db 四参数与匹配规则、sed 精确整行替换；独立三轮考核90/100、75/100、100/100，错题已订正。保留原180/180考核及三组实测结果。新增6道面试题，Day 9 累计19道；未收到作答的Monitor五题保留为复习题，不计分。
- 总进度9/28，下一讲Day10。

---

## Day 7 实操与考核记录（2026-12-09）

- 独立纯 SV 同步 FIFO，8bit×4，16定向+20随机+4清空。Generator、Driver、Monitor、Scoreboard/queue Reference Model、Environment、typed mailbox、clocking block。
- 正常 DUT 40/40 PASS，0错误，421ns；假满注入 count==3：35/40 PASS、5次比较失败，75ns 首报，145ns 数据55/44不匹配，395ns 数据A1/AD及empty错误，415ns FAIL。另两次错误时刻未提供。统计量来自模型。
- Verdi 波形显示，用户明确确认 Tcl 自动加载；seed1～5 均 PASS；相同/不同 seed 对照实验用户确认完成，未取得具体 diff 输出。
- 理论考核 88/100，原始答案及解析详见笔记。重点复习指针与count、驱动采样竞争、混合skew、模型独立性。
- 用户主动提问 Verdi 自动加载及 +ntb_random_seed，已经归档详细解答。新增14道潜在面试题及参考回答。
- 项目源码按课堂逻辑整理，未与VM本地文件逐字核对；保留实测截图日志摘录，封装脚本未逐一复测。未宣称100%功能覆盖率。
- 结课补充（2026-12-09）：归档 Verdi/VCS 日志查看方法、SVA 基础、立即/并发断言对比及6道新增面试题（Day 7 共20道）。新增可选 [FIFO SVA checker](../projects/fifo/sv_tb/fifo_sva.sv)，尚未实测；run.sh 增加日志保存，未独立复测。保留原成绩、实测结果和课程进度。
- 第一周7/7完成。Day 8 按正式计划进入第1章、2.1～2.2 最简单 UVM 平台与 driver。

---

## Day 6 实操与考核记录（2026-12-08）

- 知识点：interface、modport、virtual interface、clocking block、race condition；根据用户提问扩展仿真事件调度机制。
- 教材配套源码：2.3.6 my_if、my_driver、top_tb；已读取配套代码，未核对教材 PDF 页码。
- VCS 实测：Driver 在 15/25/35ns 发送 A5/5A/FF，#1step Monitor 在 35/45/55ns 采集；改为 #0 后在 25/35/45ns 采集。两次均 PASS，56ns 正常结束。DUT 捕获时刻 25/35/45ns 为代码推导。VCD 生成及 FSDB 转换成功，Verdi 初始未添加信号，添加后波形成功显示。
- 基础随堂测试：B、B、B、C、B、B、第七题未作答；6/7，85.7分。调度进阶测试 4/4，100分。原始回答及标准答案见笔记。
- 可选 $display/$strobe 补充实验尚未实测，不影响结课。代码归档按课堂版本整理，非虚拟机文件逐字拷贝。
- 用户要求从今以后每日记录面试可能提问的问题。已创建面试题库并更新正式学习计划的每日流程，不改变课程顺序。
- Day 6 已完成，进入 Day 7。

---

## Day 5 实操与考核记录（2026-12-08）

- 知识点：fork join、join_any、join_none、mailbox、event、semaphore、task 与 function。
- VCS 实测：Generator 在 5/10/15ns 生成 12/11/17，Driver 在 5/15/25ns 按相同顺序接收；event 在 40ns 触发并收到；信号量 A 占用 40～50ns、B 占用 50～60ns；60ns 正常结束。join_any、join_none 等边界机制未单独实测。
- 教材配套源码：2.3.6 Scoreboard、Driver、Monitor、top_tb；已核对源码，未核对教材 PDF 页码。
- 用户主动提问 Transaction 是否为组件，补充讲解 UVM Object/Component 区别及整体架构，不改变原计划。
- 正式随堂测试：C、B、A、B、C、A、B，7/7，100/100；原始选择、完整题目与解析见学习笔记。
- 架构预习测试此前课堂报告为 100/100；逐题原始作答状态本次未取得，不另行推测。
- 按正式计划考核及实践要求，Day 5 已完成，进入 Day 6。

---

## Day 4 实操与考核记录（2026-12-08）

- 知识点：rand、randc、constraint、randomize()、内联约束、post_randomize()、动态数组随机化。
- 教材配套例程：2.3.1、6.4.1、6.4.2、6.8.2；核对源码，未核对 PDF 页码。
- 实际 VCS 仿真：8 组均满足 addr 为 10～20、data=addr×2、crc=addr XOR data；mode 两轮均无轮内重复，第4、5次均为10是正常跨周期重复。示例 crc 不是真实 CRC。
- 随堂测试 95/100，思考题 24/30，原始作答、标准答案、评分及解析见 Day 4 笔记。
- 依据正式计划的考核与实践要求，以两轮已完成考核及实际实验作为结课依据。另设七题最终考核未收到作答记录，保留为复习题，不计虚构成绩。用户提出归档并进入下一讲。
- Day 4 已完成，进入 Day 5。

---

## Day 2 实操与考核记录（2026-12-07）

### 学习内容

- `class` 与 object：类定义描述对象的数据和行为；类声明本身不创建对象。
- Handle：class 类型变量保存对象引用；刚声明的句柄初始为 `null`。
- `new()`：创建对象并返回对象引用，创建时自动调用构造函数。
- Constructor：使用 `function new(...)` 初始化对象成员。
- Handle assignment：`pkt2 = pkt1` 复制句柄引用，两个句柄可指向同一个对象；通过一个句柄修改成员，另一个句柄可观察到修改。
- 教材联系：`my_transaction extends uvm_sequence_item` 中 `my_transaction` 是子类，`uvm_sequence_item` 是父类；`super.new()` 调用父类构造函数。继承机制留到 Day 3 展开。

### 实验文件

- 笔记：[notes/day02/README.md](../notes/day02/README.md)
- 实验代码：[labs/day02/day2_class_handle.sv](../labs/day02/day2_class_handle.sv)

### VCS 运行结果（用户终端截图，2026-12-07）

用户执行 `./simv` 后实际输出：

```text
pkt1 is null
Constructor called
pkt1: addr=00001000 data=000000a5
pkt1 after pkt2 update: addr=00001000 data=0000005a
pkt2: addr=00001000 data=0000005a
$finish called from file "day2_class_handle.sv", line 54.
$finish at simulation time 0
Time: 0
```

判定：输出与实验预期一致，验证句柄初始为 null、构造函数被调用、构造参数初始化成员，以及两个句柄共享同一个对象。仿真在 time 0 结束，因为本实验没有延时或时钟等待。截图展示运行输出 `./simv`，未展示本轮 VCS 编译命令/编译日志，因此仅记录已核验的仿真运行成功，不声称已核验截图未展示的编译日志。

### 理论考核

- 得分：4/5。
- 已正确掌握：句柄声明、new 创建对象和传参、句柄共享对象、`super.new()` 的作用。
- 错题订正：`my_transaction` 是子类，`uvm_sequence_item` 是父类。

### 完成判定

Day 2 核心概念讲解、理论测试和虚拟机仿真实践已完成，**Day 2 标记为完成**。

### 下一步

进入正式计划 Day 3：面向对象进阶——继承、多态、virtual、深浅拷贝。

---

## 最新实操记录（2026-12-07）

用户在虚拟机的 `labs/day01` 目录执行了编译和仿真实验。最初一次编译曾因 License 错误中断；后续用户成功运行 `./simv`，得到完整仿真结果（见下方运行记录）。因此先前 License 故障没有阻止本次运行，但目前尚不能据此确认 `snpslmd` daemon 根因已彻底解决。

```bash
vcs -full64 -sverilog day1_data_types.sv -o simv
```

VCS 2018.09 启动后报告：

```text
Vendor daemon is down or not responding.
Failed to obtain license...
```

随后执行 `./simv` 报告文件不存在。原因是 VCS 编译未能完成，因此目前不能据此判断 SystemVerilog 源码是否通过编译。


### Day 1 实际仿真结果（2026-12-07）

用户提供的 VCS 运行截图显示，执行 `./simv` 后正常输出并结束：

```text
===== Day 1: SystemVerilog data types =====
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
$finish called from file "day1_data_types.sv", line 79.
$finish at simulation time 2000
Time: 2000 ps
```

判定：本次仿真可执行文件运行成功，逻辑输出与当前源代码预期一致，仿真正常调用 `$finish`。这份截图证明运行成功，但没有展示本轮 `vcs` 编译命令，因此不要把它误写成新的编译日志。

### Day 1 最终实践结果：pop_back（2026-12-07）

用户将队列操作改为 `data_q.pop_back()`，并运行更新后的 `./simv`。截图中的实际输出为：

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

结果与预期一致：从队尾取出 CC，队列剩余 AA、BB，并成功复制到动态数组。仿真正常结束。

### Day 1 随堂考核与完成判定

- 用户完成 5 道单选题，全部正确（5/5）。
- 用户正确解释并推理 `pop_back()`：原队列 AA、BB、CC，取出 CC，剩余 AA、BB。
- 用户完成代码修改并提交实际仿真截图，结果与预期一致。
- Day 1 的知识点、实践和考核均已完成，**Day 1 标记为完成**。

### 下一步

进入正式计划中的 Day 2：面向对象基础，学习 `class`、`new`、句柄和构造函数。

### Synopsys License 配置与服务检查结果

用户确认：

- `SNPSLMD_LICENSE_FILE=27000@IC_EDA`，且 `~/.bashrc` 第 183 行设置了该变量。
- `LM_LICENSE_FILE` 未设置；Synopsys 专用变量已设置。
- `hostname` 输出 `IC_EDA`。
- `getent hosts IC_EDA` 输出 `::1 IC_EDA`，且 `/etc/hosts` 将 `IC_EDA` 映射到 `127.0.0.1` 和 `::1`。当前配置把 License Server 名称指向这台 CentOS 虚拟机自身的回环地址。用户确认 CentOS 虚拟机文件存放在插入主机的硬盘中、由主机上的 VMware 运行；外接硬盘只是 VM 文件的存储介质，不会自动成为另一台 License Server。
- `ip -br addr` 显示虚拟机网卡 `ens33` 为 `192.168.188.129/24`；`nc -vz IC_EDA 27000` 显示连接到 `::1:27000` 成功，说明虚拟机本机回环地址的 TCP 27000 端口可连接。
- `lmutil lmstat -a -c "$SNPSLMD_LICENSE_FILE"` 显示：
  - `IC_EDA: license server UP (MASTER) v11.14.1`
  - License file path: `/home/synopsys/scl/2018.06/admin/license/Synopsys.dat`
  - `snpslmd: The desired vendor daemon is down. (-97,121)`
- `lmutil` 可执行文件位于 `/home/synopsys/scl/2018.06/linux64/bin/lmutil`。
- `lmutil lmver` 曾返回 `No binary specified`，因为 `lmver` 子命令需要待检查的二进制参数；这不是 License Server 状态诊断。

**当前结论：** 已确认虚拟机内的 Synopsys FlexNet License Manager（`lmgrd`）进程正在运行并在本机 27000 端口响应；但 `lmstat` 报告 Synopsys vendor daemon `snpslmd` DOWN（-97,121），进程列表也没有发现 `snpslmd`。因此当前主要故障不是外接硬盘或 VMware 存储位置，而是虚拟机内 Synopsys 授权服务的 vendor daemon 未运行。尚未确定 daemon 未启动的具体原因；需定位 daemon 可执行文件和 lmgrd debug log。不能仅凭现有证据断定 license 文件损坏或 hostid 错误。

### 下一步只做只读诊断

```bash
# 检查主机名映射
grep -nE '(^|[[:space:]])IC_EDA([[:space:]]|$)' /etc/hosts

# 查看 IP 地址配置
ip -br addr

# 查看 FlexNet manager / Synopsys daemon 进程
ps -ef | grep -E '[l]mgrd|[s]npslmd'
```

若 `lmgrd` 进程参数包含 debug log 路径，再查看该日志末尾的错误信息；注意不要公开粘贴 license 文件内容、密钥或完整授权文本。若 License Server 由实验室管理员维护，将 `lmstat` 中的 vendor daemon down（-97,121）和上述只读诊断结果交给管理员处理。不要擅自启动/重启 daemon、修改 license 文件或猜测服务器地址。


### 虚拟机存储位置与授权服务进程补充（2026-12-07）

用户说明：CentOS 虚拟机存放在插入主机的硬盘中，由主机上的 VMware 启动。该硬盘只是承载虚拟机文件；CentOS 客户机启动后，仍然是独立运行的 Linux 环境。当前截图进一步确认：
- `/etc/hosts` 中 `IC_EDA` 映射到 `127.0.0.1` 和 `::1`，因此 `27000@IC_EDA` 指向本虚拟机自身。
- `ens33` 地址为 `192.168.188.129/24`。
- 进程列表显示 Synopsys `lmgrd` PID 1768 正在运行，启动参数使用 `/home/synopsys/scl/2018.06/admin/license/Synopsys.dat`。
- 另有 Mentor/Questa 的 `lmgrd` PID 1820 和 `mgcld` PID 93094；它们属于另一套授权服务，不能替代 Synopsys 的 `snpslmd`。
- 进程列表没有显示 `snpslmd` 进程。
- 用户尝试 `tail -n 80 日志文件实际路径` 时把提示文字当作路径执行，因而没有读取到日志；尚未获得 Synopsys lmgrd 的 debug log。

下一步只读诊断（不输出 license 文件内容）：

```bash
# 查看 Synopsys lmgrd 进程信息
ps -p 1768 -o pid,ppid,user,lstart,args

# 查看该进程打开的文件描述符，寻找日志输出位置
ls -l /proc/1768/fd 2>/dev/null

# 在 Synopsys SCL 安装目录内查找 vendor daemon 可执行文件
find /home/synopsys/scl/2018.06 -type f -name snpslmd -print 2>/dev/null

# 查找 SCL admin 目录下的日志文件名（只列路径，不读取 license 文件）
find /home/synopsys/scl/2018.06/admin -maxdepth 4 -type f \\( -iname '*.log' -o -iname '*.debug' \\) -print 2>/dev/null
```

若查到日志路径，再用 `tail -n 80 /实际日志路径` 查看末尾。不要执行 `cat` 或上传 `Synopsys.dat` 的完整内容；如需检查其配置，只能安全地查看并遮蔽 SERVER/DAEMON 行中的敏感 hostid 或授权字符串。不要擅自启动/重启 daemon。

## Day 0：环境准备记录

以下信息来自用户在本对话中提供的 Linux 虚拟机终端截图。

### Git / GitHub

| 项目 | 已确认信息 |
|---|---|
| GitHub 仓库 | https://github.com/wsthth/UVM_project |
| 虚拟机本地路径 | `/home/ICer/th_projects/UVM_project` |
| remote origin | `https://github.com/wsthth/UVM_project.git` |
| 当前分支 | `main` |
| Clone | 已成功 |

### EDA 工具路径

| 工具 | 截图中确认的路径/版本 | 状态 |
|---|---|---|
| VCS | `/home/synopsys/vcs-mx/2018.09-1/bin/vcs`；VCS MX 2018.09-1 | 已找到；Day 1 编译因 License 授权服务故障而中断 |
| Verdi | `/home/synopsys/verdi/Verdi_0.2018.09-SP2/bin/verdi`；Verdi 2018.09 SP2 | 已找到；尚未记录本项目的实际波形调试结果 |
| QuestaSim | `/home/mentor/questasim/linux_x86_64/vsim` | 已找到 |
| Synopsys lmutil | `/home/synopsys/scl/2018.06/linux64/bin/lmutil` | 已找到 |

### 已看到的 License 环境变量

| 变量 | 截图中的值 | 归属/用途 |
|---|---|---|
| `SNPSLMD_LICENSE_FILE` | `27000@IC_EDA` | Synopsys License Server 地址 |
| `MGC_LICENSE_FILE` | `/home/mentor/license/license.dat` | Mentor 相关 |
| `MGLS_LICENSE_FILE` | `/home/mentor/questasim/mentor.dat` | Mentor Questa 相关 |
| `CDS_LIC_FILE` | `/home/cadence/license/cadence.dat` | Cadence 相关 |
| `LM_LICENSE_FILE` | 未设置 | Synopsys 专用变量已设置 |

### 尚待核实

- `IC_EDA` 是否应当解析为本机 loopback，还是应指向实验室中的另一台 License Server。
- `snpslmd` daemon 为什么处于 DOWN 状态；需查看 `lmgrd` 启动参数、debug log 或由管理员检查服务。
- 是否存在可用 VCS feature。
- `UVM_HOME`：此前 `echo $UVM_HOME` 没有输出；UVM 库是否安装及实际路径尚未确认。
- VCS/Verdi/QuestaSim 虽已找到可执行路径，但尚未以本项目测试用例完成端到端编译、仿真和波形检查。

## 每日归档要求

每个学习日都应记录：
- 对应的正式计划日次和教材章节/小节；
- 本日知识点与学习笔记；
- 用户独立完成的练习代码；
- 实际执行的编译/仿真命令；
- 真实终端日志、波形观察和问题分析；
- 考核结果及是否达到完成标准。

**严禁把预期输出写成实际仿真结果，也不得在用户尚未完成练习和考核时提前勾选完成。**


## Day 8 实操与考核记录（2026-12-10）

- 正式计划：第二周 UVM 基础，教材第 1 章、2.1～2.2 节；学习最简单的 UVM 验证平台、Driver、Factory、Phase、Objection、virtual interface/config_db 与日志 verbosity。
- Day 8 原始实验源码：用户在对话中提供完整 `day8_first_uvm.sv`，已按原文归档至 [`labs/day08/day8_first_uvm.sv`](../labs/day08/day8_first_uvm.sv)，并在 Day 8 笔记中加入源码链接；源码保留 `timescale 7ns/1ps`，未擅自修改实验逻辑。
- 基础 UVM 平台：用户确认后续编译运行成功并看到 Verdi 波形。
- Objection 错误注入：注释 raise/drop 后，截图显示 main_phase 在 0ns 被调用，未出现数据发送记录，仿真在 0ns 结束。
- Config DB 错误注入：set 使用 wrong_vif、get 使用 vif，截图报告 UVM_FATAL=1，仿真在 0ns 结束。
- 日志 verbosity：首次 LOW/HIGH grep 均为0，但当时旧 simv_uvm 仍是 Config DB 错误版本，不能用于判断日志过滤。重新编译后用户报告实验完成；最终计数截图未提供，不将预期数量写作实测结果。
- 随堂测试 85/100。逐题答案、评分、订正及参考答案见 [Day 8 笔记](../notes/day08/README.md)。
- 重要工程经验：修改 .sv 后必须重新编译生成新的 simv_uvm；恢复源代码不等于更新可执行文件。
- 新增 Day 8 面试题 10 道，已写入 [面试题库](interview-questions.md)。
- Day 8 讲解、实验和考核完成，整体进度 8/28。下一讲进入 Day 9：第 2.3 节 Transaction、Env、Monitor。

# Day 7：纯 SystemVerilog FIFO 综合验证（已完成）

日期：2026-12-09。第一周综合实验，属于独立项目而非《UVM实战》某小节原始例程。正式课程保持原顺序，Day 8 进入 UVM 基础。

## 1. 设计规格与验证架构

8-bit、深度4、同步 FIFO、10ns 时钟、低有效异步复位、posedge 执行读写；无有效读时 dout 保持。以操作前状态判断接受条件：满时拒绝写，空时拒绝读，同时请求时满只读、空只写、部分占用同时读写；非通用 FIFO 唯一规范。mem[0:3] 存储，2bit 读写指针自然回绕，3bit count 表示0～4。wr_ok=wr_en&&!full，rd_ok=rd_en&&!empty。count 仅有效写+1，仅有效读-1，两个有效或均无效保持。

Generator -> fifo_transaction -> gen2drv typed mailbox -> Driver -> virtual fifo_if.DRV -> DUT。
Monitor -> fifo_sample -> mon2scb typed mailbox -> Scoreboard（内含独立 Reference Model）。
Environment 创建并连接对象，fork/join 并行执行；Top 静态实例化接口及 DUT，构造 env，17ns 释放复位，40次检查，#1 结束，2000ns watchdog。

- Transaction: rand bit wr_en、rd_en、data；Generator 每次 new()，否则邮箱可能保留同一个被后续修改的对象的多个引用。
- Driver 在 negedge clocking block 驱动，下一个 posedge DUT 采集，分离读写调度。
- Monitor 对输入 #1step（边沿前值），输出 #0（Observed，NBA 后）采样；每次 new() 四态 sample，保留 X/Z。
- Scoreboard 使用队列 push_back/pop_front 模拟 FIFO，独立根据操作前 model.size() 计算两个接受条件，再更新队列；预测 dout 保持/更新及 full、empty，以 !== 比较所有输出，并检查输入未知值。
- 统计量来自参考模型，不是 DUT 内部真实计数；基于实测输入预测 DUT 行为，尚未独立比较 Generator 意图与 Monitor 实际输入，不能覆盖所有 Driver 缺陷。

## 2. Verification Plan

| 编号 | 场景 | 验证目标 |
|---|---|---|
| TC01 | Reset | 初始复位后空状态；首个检查间接验证，不含运行中复位或专门 reset 断言 |
| TC02 | Single Write | 单次写入 |
| TC03 | Single Read | 单次读取 |
| TC04 | Continuous Write | 连续写及保序 |
| TC05 | Continuous Read | 连续读及保序 |
| TC06 | Full | count=4 时 full |
| TC07 | Overflow | 满时拒绝写，不损坏存量 |
| TC08 | Empty | 读空时 empty |
| TC09 | Underflow | 空时拒绝读，dout 保持 |
| TC10 | Simultaneous R/W | 满、空、部分占用三种边界 |
| TC11 | Pointer Wrap | 多次读写导致循环回绕，间接以输出比对 |
| TC12 | Random Test | 20次随机读写组合，5种子回归 |

16次定向操作：空读、空同时读写A1、读A1、写11/22/33/44、溢出写EE、满同时读写F0、部分占用同时读写55、写66、连续四次读、空读。20次随机操作，最终4次固定读清空，总计40。暂无 covergroup 或完整覆盖率度量。

## 3. 项目及实验记录

[项目说明](../../projects/fifo/README.md)，[SystemVerilog 代码](../../projects/fifo/sv_tb/fifo_sv_tb.sv)，[实验日志摘录和实测结果](../../projects/fifo/sv_tb/results.md)。

VCS O-2018.09-1、Verdi O-2018.09-SP2。正常 DUT 40/40 PASS，0错误，421ns；模型统计有效写16、读16、拒写3、拒读7、同时有效读写4、剩余0。Verdi 波形已显示且用户确认 Tcl 自动添加信号成功。波形图精度有限，不能逐边沿独立复核。

错误 DUT：单独生成 fifo_bug.sv，把 DUT full 由 count==4 改为 count==3，保留正常版本。35/40 PASS，5个比较失败，最终 FAIL，415ns。75ns 实际 full=1、预期0；85ns 模型4、DUT实际按 RTL 推导仍3，两个 full 都为1，因此本周期 PASS，44 已被错误拒绝。145ns 实际55、预期44；395ns 实际A1、预期AD，empty=1、预期0。5次报错源自一个注入缺陷，不等于5个独立 Bug。模型统计在两次实验一致，不能将其当作 DUT 实际操作次数。中间两个未见完整错误行，不补造。

随机回归 seed 1～5 的 FINAL RESULT 均为 PASS（截图已核验）；未取得每个种子的完整统计。5/5 通过不等于100%功能覆盖率。

代码按课堂逻辑重建并精简排版，非虚拟机文件逐字备份。自动化脚本整理为 run.sh、wave.tcl、run_bug.sh、regression.sh、compare_seeds.sh，后3个封装脚本及 run.sh 归档版未独立在本地执行；其基础实验命令已经由用户运行。原始截图、二进制、VCD/FSDB、完整本地日志不上传；保留日志摘录。

## 4. 用户主动提问与解答

### “我不想手动添加verdi信号怎么办”

采用 Verdi Tcl：wvCreateWindow、wvOpenFile、wvAddSignal、wvZoomAll，wave.tcl 自动添加 clk、rst_n、wr_en、rd_en、din、dout、full、empty、wr_ptr、rd_ptr、count、wr_ok、rd_ok。通过 verdi -play wave.tcl 或 verdi -sv fifo_sv_tb.sv -top tb -play wave.tcl；vcd2fsdb fifo.vcd -o fifo.fsdb。用户随后明确确认自动加载脚本已经做了，波形截图即为该结果。以后优先提供自动加载脚本而非每次手工添加。可另存 nWave 配置并通过 -sswr 复用（本次未实测该替代方式）。

### “我不太理解你这个指令是什么意思，执行simv我理解，但是 +ntb_random_seed=$seed 是在哪里有写过吗？”

+ntb_random_seed 是 VCS 内置运行期随机种子参数，不需要用户在 SV 源文件中声明；$seed 是 Bash 循环变量，for seed in 1 2 3 4 5 依次展开。randomize() 的随机结果受种子及仿真环境影响。相同代码、工具、配置、随机调用与进程行为一致时相同种子用于复现；不同种子扩大激励多样性但不保证每次每字段都不同。16次定向、4次清空请求固定，20次随机受种子影响。

自定义 +NUM_TRANS=100 需要 SV 代码 $value$plusargs("NUM_TRANS=%d", num_trans) 读取；要应用于本项目还须同步所有组件次数。UVM 的 +UVM_TESTNAME、+UVM_VERBOSITY 由 UVM 库处理（后续学习）。Shell 的 > 重定向 stdout，2>&1 将 stderr 合并，grep 筛选 FINAL RESULT，反斜杠续行，${seed} 明确变量边界。

补充实验：正常 simv_fifo 分别用 seed1、seed1、seed2 生成 test_a/b/c.log，grep 'DRV:' 到 a/b/c.txt，diff a.txt b.txt 与 diff a.txt c.txt。预期相同种子日志相同、不同种子出现差异。**用户原话：“我补充实验也做完了  ，现在可以进行归档了吧”**，记录为用户确认完成；未取得实际 diff 输出，不将预期结果记作已截图核验。归档 compare_seeds.sh 便于复现。


### “这个verdi怎么看打印的信息？”

Verdi nWave 的 FSDB 保存的是信号变化；VCS 的 `$display`、Scoreboard 的 PASS/ERROR 与 Verification Summary 通常输出到仿真终端，不会因打开 FSDB 自动显示。Verdi 左下角 Message 主要是工具自身信息。

```bash
cd ~/th_projects/UVM_project/projects/fifo/sv_tb
./simv_fifo -l sim.log
less sim.log
tail -n 30 sim.log
grep -nE 'ERROR|FAIL|Fatal' sim.log
# 如安装了 gedit，可同时打开日志：
gedit sim.log &
```

VCS 编译也可使用 `-l compile.log`。归档 run.sh 增加这两个日志选项，保留自动加载 Verdi 的流程；不强制打开 gedit。日志已被 .gitignore 排除。重新仿真会覆盖 fifo.vcd；要对照同一次运行的日志和波形，重新转换、加载 FSDB。若日志报 195ns，而 nWave 时间单位为 ps，在时间定位框输入 195000。该日志版脚本尚未在 VM 单独实测。

### “SystemVerilog Assertion（SVA）是不是就是断言”

是。SVA 是 SystemVerilog 的断言机制，不是 UVM Component，也不依赖 UVM。断言检查预先定义的规则，与 Scoreboard 的功能/数据比对互补。例如 count 范围、满时写指针保持、空时读指针保持等适合断言；FIFO 数据顺序与完整性继续使用独立队列参考模型检查。

### “将立即断言和并发断言给我一个对比表”

| 项目 | 立即断言（Immediate Assertion） | 并发断言（Concurrent Assertion） |
|---|---|---|
| 基本语法 | `assert (expr)` | `assert property (property_expr)` |
| 触发 | 过程执行至断言语句 | 指定采样事件（通常为时钟边沿） |
| 时钟 | 不必指定 | 通常指定，可由上下文推断 |
| 跨周期 | 不直接支持时序属性，可通过过程代码自行保存历史 | 支持 |
| 常见位置 | initial、always、task、function | module、interface、checker 等，也支持特定过程上下文 |
| 调度 | 普通立即断言在所在过程执行区域检查；另有 deferred immediate assertion | 通常 Preponed 采样、Observed 求值、Reactive 执行动作 |
| sequence/property、蕴含、##n | 不支持这些时序属性语法 | 支持 |
| disable iff | 不支持，可用过程 if 控制 | 支持，通常用于复位期间禁用 |
| 应用 | 当前参数、变量范围、函数结果 | 协议、握手、信号跨周期关系 |

普通立即断言示例（在过程内执行）：

```systemverilog
assert (count <= 4)
else $error("FIFO count overflow");
```

如果在普通 posedge Active 过程中使用，它看到的是此时的值，而不是尚未发生的 NBA 更新。随机化必须执行的场景宜写 `if (!tr.randomize()) $fatal(1, "Randomization failed");`，不要依赖可能被关闭的断言执行有副作用的 randomize()。

并发断言示例（本 FIFO 满时拒绝写，包括满时同时读写）：

```systemverilog
assert property (@(posedge clk) disable iff (!rst_n)
    (full && wr_en) |=> $stable(wr_ptr))
else $error("Illegal FIFO write");
```

`|->` 从前件匹配结束的采样点开始检查后件；`|=>` 从下一采样点开始；`##n` 表示时钟事件间的周期延迟。此例前件在 T1 为真，T2 检查写指针与 T1 采样值相同；前件未匹配可能空真（vacuous pass），可用 cover property 检查前件命中。并发断言虽然在 Observed 求值，但使用 Preponed 对应的采样值，不等于 clocking input #0 的 NBA 后采样。disable iff 通常使用未采样的当前复位条件异步终止断言尝试。

**独立扩展（尚未实测）：** [fifo_sva.sv](../../projects/fifo/sv_tb/fifo_sva.sv) 使用 bind 给现有 fifo_dut 绑定独立 checker，包含 count 范围、full/empty 与 count 一致性、满空边界指针、有效同时读写 count 保持以及无有效读时 dout 保持等7项并发断言。旗标一致性断言依据本项目的规格。使用 $fatal 避免断言失败后仍将 Scoreboard 的 PASS 误当整轮通过；负向测试可能因此提前停止。原始40/40及5种子结果均不含此扩展。复现命令见项目说明。最后一个操作的跨周期后件还需要下一采样边沿才能检查，当前基线在421ns退出、未到425ns；末次输出仍由 Scoreboard 检查。若要完整收尾 SVA，应另在测试顶层延长至少一个采样边沿（此处未修改基线）。

## 5. 随堂测试：88/100（10题，每题10分）

用户完整原始提交：

> 1 2bit只能实现到3   2：3   3满时只允许读     4  产生数据对象的内容，driver产生实际硬件驱动信号，monitor监控DUT的输入与输出信号，scoreboard是来对比实际检测到的数据与预期的数据是否相等的   5  不重新创建的话传递的就是句柄，会修改同一段数据，重新创建就是创建新的数据，是不同的句柄    6   便于观测信号   7   input #1step是在预采样区域，`input #0`  是在observed区域     8  队列就满足fifo功能，防止Reference Model写错，和下面的9差不多    9防止DUT的和reference model都采用同一套的错误代码    10 假满信号

| 题目 | 用户原答 | 标准答案与扣分解释 | 得分 |
|---|---|---|---:|
| 1. FIFO 深度为4，为什么读写指针需要2bit，而 count 需要3bit？ | 2bit只能实现到3 | 指针0～3，count 0～4，需表示5种状态；未解释两个范围。 | 8 |
| 2. 当前3个数据，同时一次有效读和写，count多少？ | 3 | 3+1-1=3。指针及内容仍变化。 | 10 |
| 3. 本设计满时同时 wr_en=1、rd_en=1，执行什么？ | 满时只允许读 | 满拒写、非空允许读，count 4→3。 | 10 |
| 4. Generator、Driver、Monitor、Scoreboard 分别负责什么？ | 产生数据对象的内容，driver产生实际硬件驱动信号，monitor监控DUT的输入与输出信号，scoreboard是来对比实际检测到的数据与预期的数据是否相等的 | 角色描述正确；参考模型独立预测。 | 10 |
| 5. 为什么 Generator 每次生成 Transaction 都要重新创建对象？ | 不重新创建的话传递的就是句柄，会修改同一段数据，重新创建就是创建新的数据，是不同的句柄 | 邮箱传句柄，new/clone 独立对象，避免已入队对象被后续修改。 | 10 |
| 6. 为什么 Driver 下降沿驱动而 DUT 上升沿采样？ | 便于观测信号 | 主要是错开驱动/采样，提供稳定间隔，避免相关竞争；不是仅方便观察。 | 5 |
| 7. 为什么 Monitor 输入 #1step，输出 #0？ | input #1step是在预采样区域，input #0 是在observed区域 | 前者取 DUT 采样输入，后者观察当前边沿 NBA 更新后的输出，使输入和输出在同一 sample 对齐；只说区域未说用途。 | 8 |
| 8. 为什么 Reference Model 使用队列而非直接复制 RTL？ | 队列就满足fifo功能，防止Reference Model写错，和下面的9差不多 | 队列天然符合 FIFO，独立功能实现降低共因错误风险，不保证参考模型绝对正确。 | 10 |
| 9. 为什么 Scoreboard 用 model.size() 而不是 DUT full/empty 判断有效读写？ | 防止DUT的和reference model都采用同一套的错误代码 | 这里主要是避免将可能错误的 DUT 输出作为预测依据。假满会让依赖 DUT 标志的模型错误拒写；和第8题的实现共因错误不同。 | 7 |
| 10. 满判断 count==4 改为 count==3，检测什么？ | 假满信号 | count=3 提前满，阻止第四次写入，后续可能数据丢失。 | 10 |

重点复习 Q1、Q6、Q7、Q9。深度D>=2时指针通常 ceil(log2 D)，计数 ceil(log2(D+1))；非2幂深度要显式回绕。满/空同时读写政策由规格决定。

## 6. 面试题与结课

见 [累计面试题库](../../docs/interview-questions.md) Day 7：同步/异步FIFO、指针、满空边界、验证计划、组件职责、对象句柄、采样时序、参考模型独立性、Bug 注入及传播、随机种子和复现、覆盖率等。保存参考答案及追问。

Day 7 必做实验、理论考核均完成，随机种子补充实验用户确认完成。第一周7/7，整体7/28。下一讲严格按计划 Day 8：第1章、2.1～2.2，最简单 UVM 验证平台与 driver；不提前调整其他课程。

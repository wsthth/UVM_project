# Day 4：随机化机制（已完成）

学习日期：2026-12-08。对应正式 28 天计划第一周 Day 4：rand、randc、constraint、randomize。

## 一、知识点和课堂讲解

- `rand` 声明可参与随机化的成员；声明本身不触发随机化。
- `randomize()` 是 SystemVerilog 类的随机化方法。返回 1 表示求解成功，0 表示失败；调用者应检查返回值。随机化失败时不要将原有值当成本次新生成的合法值。
- `randc` 是循环随机变量。对于本实验无额外约束的 2 位 mode，同一对象每轮成功随机化遍历四种值，轮内不重复；不同轮的边界允许连续重复。复杂或改变的约束会影响循环行为。
- `constraint` 为求解器定义合法条件，而不是顺序执行的赋值。多个有效硬约束同时满足。`inside {[10:20]}` 表示闭区间。
- `randomize() with {...}` 是 SystemVerilog 内联约束，与类内部有效硬约束共同生效；约束冲突则返回 0。软约束的优先规则不在本日范围内。
- `post_randomize()` 是成功随机化后自动调用的回调，在 randomize() 返回前执行，可以计算依赖随机数据的字段。失败时不执行该回调。
- 对声明为 rand 的动态数组，求解器可按长度约束调整数组大小并随机化元素。这不同于 Day 3 的显式 new[] 与逐元素复制。
- UVM 的 `uvm_do_with` 是宏，可以执行序列项/序列创建、带内联约束的随机化及相应发送/执行流程；本日只预习该用途，完整握手留待后续课程。

## 二、教材配套源码分析

本日核对的是配套源码仓库的实际文件，未核对教材 PDF 正文或页码。

- [2.3.1 my_transaction.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.1/my_transaction.sv)：以太网事务的随机字段 dmac、smac、ether_type、pload、crc；pload.size 限制在 46～1500；post_randomize() 更新 crc。
- [6.4.1 my_transaction.sv](https://github.com/a2911577248/uvm/blob/main/src/ch6/section6.4/6.4.1/start/my_transaction.sv)：增加 rand bit crc_err，crc_err 为 0 时调用 calc_crc() 更新 CRC，值为 1 时保留随机 CRC。原例 calc_crc() 返回固定的 0，是占位算法，不保证真实以太网 CRC 正确；随机 CRC 也不保证必然错误。
- [6.4.1 my_case0.sv](https://github.com/a2911577248/uvm/blob/main/src/ch6/section6.4/6.4.1/uvm_do/my_case0.sv)：long_seq 通过 uvm_do_with 将 crc_err 约束为 0、pload 长度约束为 1500、dmac 约束为 48'hF675；crc_seq 则将 crc_err 约束为 1。
- [6.4.2 my_case0.sv](https://github.com/a2911577248/uvm/blob/main/src/ch6/section6.4/6.4.2/rand/my_case0.sv)：外层 case0_sequence 约束 long_seq 的 ldmac 为 48'hFFFF，内层 long_seq 将 tr.dmac 约束为 ldmac。Sequence 的参数可以随机或定向约束，Transaction 类无需改动。
- [6.8.2 my_case0.sv](https://github.com/a2911577248/uvm/blob/main/src/ch6/section6.8/6.8.2/randc/my_case0.sv)：UVM_SEQ_LIB_RANDC 是序列库的循环随机选择模式，不是 SV class 成员的 randc 声明。

### 动态数组长度约束（联系 Day 3）

```systemverilog
rand byte pload[];
constraint pload_cons {
    pload.size() inside {[46:1500]};
}
```

上面是等效教学示例，不是教材逐字摘录。若 `tr.randomize() with { pload.size() == 200; }` 成功，则数组自动调整至 200 个元素并随机化字节；若临时要求 2000，两个硬约束无交集，求解失败。Day 3 my_copy 的 new[] 用于显式准备复制空间；动态数组整体值赋值也能复制 byte 数组并调整大小，而 class 句柄元素仍需考虑共享引用。

## 三、第一次随堂测试（95/100）

以下原始回答保留用户措辞；评分为课堂原判。

### 第 1 题（20/20）

题目：声明 rand 后为什么还需要调用 randomize()？

用户原始回答：“`randomize()`  是随机化方法，rand只是随机变量”

标准答案：rand 指定随机变量，randomize() 才实际触发求解并尝试生成满足约束的值。回答正确。

### 第 2 题（20/20）

题目：data inside {[10:20]} 可以取哪些值？10 和 20 能不能取？

用户原始回答：“10到20 ，可以”

标准答案：整数变量可取 10～20 共 11 个值，包含两端。回答正确。

### 第 3 题（15/20）

题目：rand 和 randc 最核心的区别是什么？

用户原始回答：“randc循环随机遍历”

标准答案：rand 普通随机，允许重复；本实验中 randc 一轮内遍历所有四种值且不重复，跨轮边界可以重复。回答抓住 randc 特点，但缺少 rand 的对比，扣 5 分。

### 第 4 题（20/20）

题目：addr 被约束为 10～20，data == addr * 2，若 addr=15，data 必须是多少？为什么？

用户原始回答：“30，constraint”

标准答案：30，两个约束同时生效，data 必须满足 addr×2。回答正确。

### 第 5 题（20/20）

题目：教材 post_randomize() 在何时自动执行？有何作用？

用户原始回答：“randomize()之后，有依赖关系，这里是进行计算crc”

标准答案：随机化成功后、randomize() 返回前自动执行，可用于计算依赖字段，如 CRC。原教材示例的 calc_crc() 是占位实现。回答正确。

## 四、VCS 实验：随机化综合实验

代码：[day4_randomization.sv](../../labs/day04/day4_randomization.sv)。

本日实验使用纯 SystemVerilog，不依赖 UVM 库。归档代码依据课堂提供版本整理，注释、空行与用户虚拟机本地文件可能不同；未直接读取本地文件进行字节级比对。

```bash
cd ~/th_projects/UVM_project/labs/day04
vcs -full64 -sverilog day4_randomization.sv -o simv_day4
./simv_day4
```

上述为课堂编译命令和截图所示运行命令。截图可见编译、elaboration、链接完成信息及运行结果，未显示完整的 vcs 命令行。

### 实际仿真输出（用户截图，2026-12-08）

```text
../simv_day4 up to date
CPU time: 2.138 seconds to compile + 2.531 seconds to elab + .492 seconds to link
addr=16 data=32 mode=11 crc=30
addr=11 data=22 mode=01 crc=1d
addr=17 data=34 mode=00 crc=33
addr=11 data=22 mode=10 crc=1d
addr=10 data=20 mode=10 crc=1e
addr=13 data=26 mode=00 crc=17
addr=10 data=20 mode=01 crc=1e
addr=14 data=28 mode=11 crc=12
$finish called from file "day4_randomization.sv", line 57.
$finish at simulation time 0
Time: 0
```

addr、data 以十进制打印，mode 为二进制，crc 为十六进制。

| 次数 | addr | data | mode | crc (hex) | 验收 |
|---|---:|---:|---|---|---|
| 1 | 16 | 32 | 11 | 30 | 正确 |
| 2 | 11 | 22 | 01 | 1d | 正确 |
| 3 | 17 | 34 | 00 | 33 | 正确 |
| 4 | 11 | 22 | 10 | 1d | 正确 |
| 5 | 10 | 20 | 10 | 1e | 正确 |
| 6 | 13 | 26 | 00 | 17 | 正确 |
| 7 | 10 | 20 | 01 | 1e | 正确 |
| 8 | 14 | 28 | 11 | 12 | 正确 |

全部 8 组满足 addr 范围、data=addr×2、crc=addr XOR data。前四次 mode 为 11、01、00、10，后四次为 10、00、01、11，每轮各遍历四个值。第 4、5 次均为 10，是两个随机循环的边界，允许重复。示例 crc 只是按位异或值，不是真正 CRC。仿真正常 $finish；没有延时，仿真时间为 0。

**实验通过。**

## 五、三道课后思考题（24/30）

### 第 1 题（7/10）

题目：uvm_do_with 中的 tr.pload.size() == 1500 与 Transaction 类原来的 46～1500 长度约束是什么关系？

用户原始回答：“内联约束”

标准答案：两者为类内硬约束与内联硬约束，同时生效，取合法解的交集；此处唯一合法长度为 1500。回答识别约束类型，但未说明共同生效。

### 第 2 题（9/10）

题目：为什么在 Sequence 中定义 rand bit [47:0] ldmac，而不是在 Transaction 中固定 MAC 地址？

用户原始回答：“这样是随机的传入，而不是固定的MAC”

标准答案：Sequence 参数可随机生成或用内联约束定向设置，再传递给 Transaction，使同一个 Transaction 类适应多个测试场景。核心正确；教材当前例中外层明确约束 ldmac 为固定值，并非每次生成不同 MAC。

### 第 3 题（8/10）

题目：randc bit [1:0] mode 与 UVM_SEQ_LIB_RANDC 有什么区别？

用户原始回答：“`UVM_SEQ_LIB_RANDC`  是对sequence进行循环随机选择”

标准答案：前者是 SystemVerilog 成员变量循环随机化；后者是 UVM 序列库循环随机选择模式。回答正确描述后者，缺少前者的对照。

## 六、用户的思考、问题与解答

- 用户理解 randc 为“循环随机遍历”。结合实际截图补充：同轮内不重复，但第 4 与第 5 次 mode 都为 10，属于跨周期重复，不是错误。
- 用户将额外长度条件识别为“内联约束”。补充：有效硬约束共同生效，并非临时条件覆盖类内条件。
- 用户认为 Sequence 参数“随机的传入，而不是固定的MAC”。补充：参数化的意义是可复用、可随机也可定向；教材当前 ldmac 被约束为 48'hFFFF。
- 用户指出 post_randomize() 涉及依赖关系及 CRC 计算。补充：应在成功随机化后计算依赖数据，示例异或与教材返回 0 都不是真实以太网 CRC。
- 结合 Day 3 的数组空间分配薄弱点，课堂补充 rand 动态数组受长度约束时可由求解器自动调整大小。
- 用户要求测试提交后直接显示答案、评分和解析，不另开对话。后续延续这一学习方式，并在归档中保存实际提交的作答记录。

## 七、额外最终考核（未提交，不计成绩）

课堂另给出 7 道选择复习题，用户尚未提交该次作答记录，因此不编造答案或考试成绩。保留题目要点及参考答案如下：

| 题号 | 题目要点 | 分值 | 参考答案 |
|---|---|---:|---|
| 1 | rand 声明后是否自动随机变化？ | 10 | B：不会，需要调用 randomize() |
| 2 | 实测第4、5次 mode 都是10，是否违反 randc？ | 15 | B：不违反，属于不同循环 |
| 3 | addr 约束10～20，内联要求25，返回值？ | 15 | C：0，硬约束冲突 |
| 4 | rand byte pload[] 约束长度100，随机化成功后如何？ | 15 | A：调整长度为100并随机化元素 |
| 5 | crc_err 为1为何不重新计算 CRC？ | 15 | B：保留随机 CRC 以尝试注入异常 |
| 6 | 本实验 addr=15，data 与 crc(hex)？ | 15 | A：30、11 |
| 7 | 为什么检查 randomize() 返回值？ | 15 | B：判断求解是否成功，避免使用不符合要求的数据 |

## 八、结课与后续

正式学习计划要求完成考核及实践。本日两轮已完成的理论考核（95/100、24/30）及通过的 VCS 实验足以作为本次结课依据；用户提出归档并进入下一讲，因此额外最终考核保留为未作答的复习题，不把它记为已完成。

**Day 4：已完成。** 下一讲按原计划进入 Day 5：进程与通信（fork join、mailbox、event、semaphore）。

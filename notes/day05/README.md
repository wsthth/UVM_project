# Day 5：进程与通信（已完成）

学习日期：2026-12-08。正式 28 天计划第一周 Day 5：fork join、mailbox、event、semaphore。本日增加 UVM 验证平台架构预习，以回答用户对 Transaction 的疑问，不改变原课程顺序。

## 一、知识点

### 1. 并发进程

并发仿真由仿真器按事件和仿真时间调度，不等于一定使用多个 CPU 核心。fork 内每条独立语句形成一个子进程，begin/end 可把多条语句组成一个子进程。

- join：等待全部子进程结束；若三个子进程分别耗时 10、20、30ns，父进程在 30ns 继续。
- join_any：等待任一子进程结束；本例 10ns 继续，其他子进程不会自动结束。
- join_none：父进程不等待；子进程在父进程阻塞或结束之后才开始执行。若需等待子进程可使用 wait fork。
- 扩展提醒：超时检测常用 join_any，但应按需要明确清理剩余进程；disable fork 的作用范围需谨慎处理。

### 2. mailbox

`mailbox #(transaction) mbx;` 声明类型化邮箱句柄，`mbx = new();` 创建无指定容量上限的邮箱，`new(N)` 则指定有限容量（N>0）。

- put：放入数据，有界邮箱满时阻塞。
- get：先进先出取出并删除，空时阻塞当前进程，不阻塞整个仿真器。
- peek：查看头部而不删除，空时阻塞。
- try_put、try_get：非阻塞尝试；num 返回当前元素数量。

mailbox 传递 class 类型时传递对象句柄，不自动复制对象。若循环中反复随机化同一对象并 put 同一句柄，所有条目引用同一对象，可能观察到后来修改后的值。需要独立事务时，每轮 new 或进行适当的对象复制。发送后还应约定所有权，避免继续修改共享对象。

### 3. event

`event done;` 声明事件；`-> done;` 触发；`@done;` 等待下一次触发。event 是通知机制，不是数据存储队列。若等待进程启动太晚可能错过通知。`wait(done.triggered);` 可检查本时间步内是否已经触发，缓解同一时间步的触发/等待竞争，但不保存跨时间步历史。

### 4. semaphore

`semaphore sem;` 声明句柄；`sem = new(1);` 创建一把钥匙；`sem.get(1);` 取得钥匙，不足时阻塞；`sem.put(1);` 归还。正确使用并归还钥匙可实现互斥或控制并发访问数量。属于验证平台同步机制，不等同于 RTL 硬件仲裁器。

### 5. task 与 function（基础补充）

task 可使用延时和阻塞等待，适合驱动、采集与通信；function 不允许阻塞消耗仿真时间，适合计算。automatic task 每次调用具有独立的自动局部变量存储空间。仿真器中同一时间点的无先后约束进程打印顺序可能变化。

## 二、教材配套源码分析

核对了《UVM实战（卷Ⅰ）》配套源码仓库的第 2 章 2.3.6 示例文件，未核对教材 PDF 正文与页码。mailbox、event、semaphore 的具体语法是 SystemVerilog 基础补充，并非声称来自该小节原文。

- [my_scoreboard.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_scoreboard.sv)：fork/join 启动两条循环，第一条阻塞接收预期 Transaction 并 push_back 到 expect_queue；第二条阻塞接收实际 Transaction，队列非空则 pop_front，调用 my_compare 比较；队列为空时原例报告错误。该实现依赖预期结果能及时入队，不能认为对任意到达顺序均安全。两个循环本身不主动结束，在 UVM phase 生命周期内运行。
- [my_driver.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_driver.sv)：驱动逻辑等待复位和时钟，创建及随机化 Transaction，并转换为接口信号。
- [my_monitor.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_monitor.sv)：循环创建新 Transaction，采集接口数据并用 analysis port 发布。
- [top_tb.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/top_tb.sv)：时钟、复位、run_test 等 initial 进程并发运行。

注意教材中的 exp_port.get / act_port.get 是 UVM TLM 阻塞接口，不是 SystemVerilog mailbox。两者都体现阻塞通信思想，但接口与实现不同。

## 三、用户主动提出的问题与解答：Transaction 和 UVM 架构

**用户原话：**

> 其实我现在不太懂**Transaction**  到底是什么？是组件吗？这一块的内容是不是实际上是第二阶段UVM平台搭建这一块的，是不是可以先给我介绍一下

**解答与学习认识：**

Transaction 是对一次操作的数据描述对象，不是 UVM Component，也不是 RTL 硬件信号。典型用户事务类继承 uvm_sequence_item。以 FIFO 写入 A5 为例，事务保存写使能、读使能和数据；Driver 才负责将它变成符合时序的硬件信号，DUT 执行操作。Monitor 反向采集接口信号并封装为事务。

简化继承体系：

```text
uvm_object
├── uvm_transaction
│   └── uvm_sequence_item
│       └── 用户自定义 Transaction
└── uvm_report_object
    └── uvm_component
        └── 各类验证组件（省略中间基类）
```

Sequence 也属于 Object 体系而非 Component。Transaction 不属于 Component 层次树，不参与 Component phase 调度；组件通常在平台构建阶段创建，事务可按需反复创建。

| 名称 | 职责 |
|---|---|
| Transaction | 描述一次传输或操作 |
| Sequence | 组织一系列事务 |
| Sequencer | 协调和仲裁事务，并与 Driver 握手 |
| Driver | 将事务转换为接口时序信号 |
| Monitor | 被动采集信号并生成事务 |
| Reference Model | 根据输入及功能规则计算预期结果 |
| Scoreboard | 比较实际与预期结果 |
| Agent | 组织接口相关组件；被动 Agent 通常只含 Monitor |
| Env | 组织多个 Agent、参考模型和计分板 |
| Test | 配置环境并选择、启动测试场景 |
| Top_tb | SV 顶层 module，实例化 DUT/interface 并启动 UVM |

典型数据流：Sequence → Sequencer ↔ Driver → Interface/DUT；输入 Monitor → Reference Model → Scoreboard（预期）；输出 Monitor → Scoreboard（实际）。这是典型架构示意，具体项目可有不同拓扑。

**为什么现在学习这些内容？** Day 1 队列保存期望数据；Day 2 句柄创建与传递事务；Day 3 复制和比较事务；Day 4 随机生成激励；Day 5 进程间传递数据；Day 6 接口连接 DUT；Day 7 用纯 SV 搭建 FIFO 验证平台。第二周再系统学习 UVM 标准组件及接口。本日仅预习，不调整正式路线。

### UVM 架构预习测试

此前课堂回复记录为 100/100（5/5），本次未取得该次测试的逐题原始选项状态，因此保留此前报告成绩及题目/标准答案，不将推测作答冒充原始回答。

| 题目 | 标准答案 |
|---|---|
| Transaction 属于哪一类？ | A：数据对象 |
| 谁组织 FIFO 连续写 AA、BB、CC？ | B：Sequence |
| 谁将事务转换为实际硬件时序信号？ | C：Driver |
| 谁将采集到的硬件信号重新封装为事务？ | A：Monitor |
| 实际 AA、预期 BB，谁负责判定错误？ | B：Scoreboard |

## 四、VCS 综合实验

实验文件：[day5_process_communication.sv](../../labs/day05/day5_process_communication.sv)。

实验代码按课堂版整理，未直接读取用户虚拟机中的源文件，故注释、空行和行号可能不同。该纯 SV 实验不依赖 UVM 库。

```bash
cd ~/th_projects/UVM_project/labs/day05
vcs -full64 -sverilog day5_process_communication.sv -o simv_day5 && ./simv_day5
```

上面是课堂命令。用户截图显示编译、展开、链接完成及运行输出，但没有完整展示编译命令行。

### 用户实际输出（2026-12-08）

```text
../simv_day5 up to date
CPU time: 16.226 seconds to compile + 3.381 seconds to elab + 1.431 seconds to link
===== Mailbox test =====
[5 ns] Generator: data=12
[5 ns] Driver: data=12
[10 ns] Generator: data=11
[15 ns] Driver: data=11
[15 ns] Generator: data=17
[25 ns] Driver: data=17
===== Event test =====
[40 ns] Trigger event
[40 ns] Event received
===== Semaphore test =====
[40 ns] A gets key
[50 ns] A releases key
[50 ns] B gets key
[60 ns] B releases key
[60 ns] Simulation finished
$finish called from file "day5_process_communication.sv", line 128.
$finish at simulation time 60 ns
Time: 60000 ps
CPU Time: 3.920 seconds
```

| 项目 | 实测结果 | 判定 |
|---|---|---|
| Generator | 5、10、15ns 生成 12、11、17，均在约束 10～20 内 | 通过 |
| Driver | 5、15、25ns 接收 12、11、17 | 通过 |
| mailbox | FIFO 顺序一致，生产与消费速度不同仍能通信 | 通过 |
| fork join | Driver 最后一次接收后再等待 10ns，35ns 结束 mailbox 段（由代码和输出推导） | 通过 |
| event | 40ns 触发并接收 | 通过 |
| semaphore | A 40～50ns 持钥匙；B 50～60ns 持钥匙 | 通过 |
| 仿真结束 | 60ns，即 60000ps | 通过 |

重点观察：10ns 生成的数据 11 到 15ns 才被取走，15ns 生成的数据 17 到 25ns 才被取走，说明邮箱实现缓存及解耦。15ns 时 Driver 打印在 Generator 之前，是实际调度结果，不要求同一时间步中的两个独立进程固定顺序。

**实验全部通过。** join_any、join_none、event 错过通知等边界机制本次仅进行理论讲解，未单独实测。

## 五、Day 5 随堂测试（7/7，100/100）

用户在重新发送的七道选择题中完成全部作答并提交。每题等权计分，七题均正确。

### 第 1 题
题目：fork 中三个子进程分别需要 10ns、20ns、30ns，使用 join，父进程什么时候继续执行？
选项：A. 0ns；B. 10ns；C. 30ns。
用户原始选择：C。标准答案：C（30ns）。
解析：join 等待所有子进程结束。判定：正确。

### 第 2 题
题目：使用 join_any，第一个子进程完成后，其他子进程会怎样？
选项：A. 自动终止；B. 仍然可以继续运行；C. 重新开始执行。
用户原始选择：B。标准答案：B。
解析：join_any 仅解除父进程等待，不自动终止其他子进程。判定：正确。

### 第 3 题
题目：当 mailbox 为空时，执行 mbx.get(tr)，会发生什么？
选项：A. 当前进程阻塞，等待数据；B. 整个仿真器停止；C. 自动创建 Transaction 对象。
用户原始选择：A。标准答案：A。
解析：get 是阻塞操作，只阻塞当前进程，其他进程仍能运行。判定：正确。

### 第 4 题
题目：向 mailbox 连续放入同一个 Transaction 句柄三次，会自动产生三个独立对象吗？
选项：A. 会，mailbox 自动深拷贝；B. 不会，只传递对象句柄；C. 会，randomize() 自动创建对象。
用户原始选择：B。标准答案：B。
解析：传递句柄不是复制对象，需要独立对象时应分别创建或复制。判定：正确。

### 第 5 题
题目：event 的主要作用是什么？
选项：A. 保存多个 Transaction；B. 生成随机数据；C. 通知和同步进程。
用户原始选择：C。标准答案：C。
解析：event 用于进程通知和同步，不直接携带事务数据。判定：正确。

### 第 6 题
题目：使用 sem = new(1) 创建信号量，两个进程都需要一把钥匙，它们能同时取得钥匙吗？
选项：A. 不能，另一个进程需要等待；B. 可以；C. 取决于 randc。
用户原始选择：A。标准答案：A。
解析：只有一把钥匙，正确归还后另一个进程才能取得。判定：正确。

### 第 7 题
题目：为什么 Driver 中使用 task 而不是 function 来执行 #10 延时？
选项：A. 只有 task 可以声明变量；B. task 可以消耗仿真时间；C. function 不能访问 class。
用户原始选择：B。标准答案：B。
解析：task 可以包含延时、阻塞等待，function 不可消耗仿真时间。判定：正确。

## 六、学习总结及结课

- 并发、邮箱、事件、信号量基础讲解已完成。
- 教材配套 Scoreboard 等源码已分析。
- UVM 架构预习已讲解，用户主动提出 Transaction 是否为组件的疑问，已记录与解答。
- 七道正式随堂测试 7/7，100/100，全部答对。
- VCS 综合实验实际输出符合预期，60ns 正常结束。
- 先前试题显示乱码，已重新发送；以后继续在题目下直接显示答案、评分和解析。
- 依据正式计划的考核与实践要求，Day 5 已完成，不另设重复结课考试。
- 下一讲：Day 6 接口与时序（interface、modport、clocking block）。正式计划保持不变。

# Day 10 实验记录（2026-12-11）

证据来自用户终端、Verdi 波形及其标注。下面区分截图证实的内容和代码推导的预期。未上传完整 sim.log；不把推导写成实测。课堂代码整理版压缩空行，未与 VM 源文件逐字比较，新增 run.sh 封装未复测。

## 实验一：正常 DUT
波形实际显示八笔输入与输出完全一致：B0 C8 91 3F 20 53 C1 45；输出相差一周期。截图确认仿真 $finish at 125 ns；日志完整可见 PASS[1..4]，PASS[5] 部分可见，后续及最终统计未展示。预计 Compared=8 PASS=8 FAIL=0，UVM_ERROR=0、UVM_FATAL=0，待最终日志核验。

实际第一笔：15ns Driver B0；20ns Input Monitor B0、Model Expected B0；25ns DUT 输出 B0（波形）；30ns Output Monitor B0、Input Monitor 第二笔 C8、SCB PASS[1]、Model Expected C8。不同运行环境/组件层次会改变随机序列，同 seed 不保证与 Day9 数据相同。
组件树确认 i_agt 有 drv/mon/ap，o_agt 有 mon/ap 无 drv，两个 mon 自带 ap；mdl 有 ap/port，scb 有 act_port/exp_port；三个 analysis FIFO 有 analysis_export (uvm_analysis_imp)、get_ap、get_peek_export、put_ap、put_export 等。

## 实验二：+define+DUT_BUG
终端截图确认 @30/40/50ns 三次 SCB UVM_ERROR FAIL[1..3]（B0/B1、C8/C9、91/90），@60ns 第四笔实际3E、预期3F，出现 MISCMP；后四笔及最终汇总未展示。MISCMP 显示 lhs 实际值、rhs 预期值；compare 返回0后进入 SCB 错误分支。预期8笔 FAIL，待最终日志核验。

## 实验三：+define+DROP_LAST
完整截图确认：
|序号|Expected|Actual|结果|比较时间(ns)|
|---|---|---|---|---:|
|1|B0|B0|PASS|30|
|2|C8|C8|PASS|40|
|3|91|91|PASS|50|
|4|3F|3F|PASS|60|
|5|20|20|PASS|70|
|6|53|53|PASS|80|
|7|C1|C1|PASS|90|
|8|45|未收到|遗漏|—|

90ns Model Expected=45。125ns：
```text
[SCB] Expected 8 comparisons, actual=7
[SCB] Expected transaction has no actual match
i_agt.mon [MON] Total received = 8
o_agt.mon [MON] Total received = 7
[SCB] Compared=7 PASS=7 FAIL=0
UVM_ERROR : 2
UVM_FATAL : 0
$finish at simulation time 125 ns
```
两条错误对应同一笔缺失，不是两个遗漏。pending_expected=1 为代码与错误信息推导；没有剩余 FIFO 报错，但未单独打印 FIFO 数值。第8笔 txd 可更新但 tx_en 被抑制，因而不是有效事务。

## 实验四：+define+DUT_BUG 与运行参数 +WRONG_MON_IF
exp_wrong_mon 的 Verdi 波形确认8笔错误输出：
|输入|实际输出|
|---|---|
|B0|B1|
|C8|C9|
|91|90|
|3F|3E|
|20|21|
|53|52|
|C1|C0|
|45|44|

按课堂配置，两个 Monitor 都绑定 input_if，Expected 和“Actual”均为输入，第一笔比较预计20ns，预计8 PASS、0 FAIL、UVM_ERROR=0、UVM_FATAL=0；本次仅提供波形，未提供 SCB 日志，不把以上预计值记为实测。波形本身确认 DUT 错误生效。需要补取日志来直接证明漏检。

## 复现
```bash
cd ~/th_projects/UVM_project/labs/day10
bash run.sh normal
bash run.sh dut_bug
bash run.sh drop_last
bash run.sh wrong_mon
```
封装依照课堂实际命令，尚未独立复测。不要将脚本退出码等同于 DUT 功能通过；以 SCB 和 UVM 严重级别统计及测试预期判定。错误注入用例的目标是检出错误或演示漏检，而非 DUT 无错。

一次性补取统计（VM中执行）：
```bash
grep -E 'Compared=|Total received|UVM_ERROR[[:space:]]*:|UVM_FATAL[[:space:]]*:' sim.log exp_dut_bug/sim.log exp_drop_last/sim.log exp_wrong_mon/sim.log
grep -E '\[SCB\].*PASS\[1\]' exp_wrong_mon/sim.log
```

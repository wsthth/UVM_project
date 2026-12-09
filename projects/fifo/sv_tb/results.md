# Day 7 实验结果（2026-12-09）

证据：用户提交的 VCS 终端、Verdi 波形截图和文字确认。以下为截图可见日志摘录及统计整理，不是完整原始日志。代码按课堂版本重建，未直接读取 VM 文件；新增自动化脚本尚未逐一在 VM 实测。

## 正常 DUT

```text
[380 ns] DRV: wr=0 rd=1 din=00
[385 ns] PASS: dout=2c count=2 full=0 empty=0
[390 ns] DRV: wr=0 rd=1 din=00
[395 ns] PASS: dout=ad count=1 full=0 empty=0
[400 ns] DRV: wr=0 rd=1 din=00
[405 ns] PASS: dout=a1 count=0 full=0 empty=1
[410 ns] DRV: wr=0 rd=1 din=00
[415 ns] PASS: dout=a1 count=0 full=0 empty=1
===== Verification Summary =====
Total checks       = 40
Passed             = 40
Errors             = 0
Accepted writes    = 16
Accepted reads     = 16
Blocked writes     = 3
Blocked reads      = 7
Simultaneous R/W   = 4
Remaining elements = 0
FINAL RESULT: PASS
$finish at simulation time 421 ns
Time: 421000 ps
```

## 错误 DUT（假满）

仅将 DUT 的 full 判断 count==4 改为 count==3；使用独立 fifo_bug.sv/simv_bug，不覆盖正常版本。

```text
[70 ns] DRV: wr=1 rd=0 din=33
[75 ns] ERROR: dout=a1 exp=a1
full=1 exp_full=0 empty=0 exp_empty=0
[80 ns] DRV: wr=1 rd=0 din=44
[85 ns] PASS: dout=a1 count=4 full=1 empty=0
[135 ns] PASS: dout=33 count=3 full=0 empty=0
[140 ns] DRV: wr=0 rd=1 din=00
[145 ns] ERROR: dout=55 exp=44
[390 ns] DRV: wr=0 rd=1 din=00
[395 ns] ERROR: dout=a1 exp=ad
full=0 exp_full=0 empty=1 exp_empty=0
===== Verification Summary =====
Total checks       = 40
Passed             = 35
Errors             = 5
Accepted writes    = 16
Accepted reads     = 16
Blocked writes     = 3
Blocked reads      = 7
Simultaneous R/W   = 4
Remaining elements = 0
FINAL RESULT: FAIL
$finish at simulation time 415 ns
Time: 415000 ps
```

中间不连续行是摘录，并非原日志相邻行；5 次错误中截图可见 75ns、145ns、395ns，另两次具体时刻未取得，不推测。错误 DUT 的 FAIL 是负向实验预期，说明检测到注入缺陷。统计 count、accepted/blocked、remaining 均来自 reference model，并不代表 DUT 内部状态。

## 回归

```text
Running seed 1
FINAL RESULT: PASS
Running seed 2
FINAL RESULT: PASS
Running seed 3
FINAL RESULT: PASS
Running seed 4
FINAL RESULT: PASS
Running seed 5
FINAL RESULT: PASS
```

5/5 PASS；每轮按平台设计为40次检查，截图仅展示最终结果，未提供各 seed 完整统计。不能据此宣称100%功能覆盖率。

## Verdi 和补充实验

- Verdi 截图显示接口及内部指针、计数器等波形；用户明确确认通过 Tcl 自动加载信号。截图分辨率限制逐边沿复核。
- 随机种子对照：用户明确确认补充实验做完；未提供 diff 原始输出，不记录未核验的具体差异。复现方式见 compare_seeds.sh；相同种子预期相同激励，不同种子预期有差异。

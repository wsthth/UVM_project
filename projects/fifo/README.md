# FIFO 验证项目（Day 7，纯 SystemVerilog）

8-bit × 4-entry 同步 FIFO；低有效异步复位；单时钟 10ns。基于操作前的满空状态独立决定读写是否有效：满时同时请求只读，空时同时请求只写；无有效读取时 dout 保持。

## 架构
Generator -> typed mailbox -> Driver -> virtual interface -> DUT；
Monitor -> typed mailbox -> Scoreboard（内含独立 queue reference model）。
Monitor 在 posedge 用 #1step 采样输入、#0 采样更新后的输出；Driver 在 negedge 驱动。

## 运行

在 VCS 2018.09 / Verdi 2018.09-SP2 环境执行：

```bash
cd projects/fifo/sv_tb
bash run.sh
bash run_bug.sh
bash regression.sh
bash compare_seeds.sh
```

run.sh 编译（compile.log）、仿真（sim.log）、VCD 转 FSDB、启动 Verdi Tcl 自动加载；run_bug.sh 生成独立假满错误版本，只有 Scoreboard 明确报错才判定负向实验成功；regression.sh 重新编译正常版本并跑5个种子；compare_seeds.sh 使用正常 simv_fifo 比较两次 seed=1 与一次 seed=2。也可分别运行对应命令。每次正常仿真会覆盖 fifo.vcd；若需观察特定 seed 波形，在该 seed 仿真后重新转换 FSDB。

课堂源代码按原逻辑整理为紧凑版本，未与本地 VM 文件逐字对比或重新编译。wave.tcl 是课堂提供版本，用户确认自动加载成功；run.sh、run_bug.sh、regression.sh、compare_seeds.sh 为归档整理/加强版本，具体封装脚本未单独实测。使用 bash 执行不要求 Git 文件可执行位。

## 结果和边界

- [实验结果摘录](sv_tb/results.md)：正常 40/40 PASS，假满注入 35/40（5次错误），seed 1–5 全 PASS；Verdi 自动加载成功；补充实验用户确认完成。
- [学习笔记与验证计划](../../notes/day07/README.md)
- 原始实测尚未建立功能覆盖率、SVA、运行中复位测试、独立 Generator→Monitor 激励一致性比较；不宣称完整验证或100%覆盖。
- Day 14 将以 UVM 方式重新搭建 FIFO 验证环境，保留本项目作为对照。

## 日志与波形联合调试

`bash run.sh` 生成 compile.log 与 sim.log；查看日志：

```bash
tail -n 30 sim.log
grep -nE 'ERROR|FAIL|Fatal' sim.log
less sim.log
# 如安装 gedit：
gedit sim.log &
```

FSDB 不会自动展示 VCS 的 $display 输出。根据 sim.log 中的报错时间，在 nWave 定位同一仿真波形。每次重新仿真会覆盖 fifo.vcd，需重新转换才能保证对应。日志版 run.sh 尚未在用户 VM 单独复测。

## 可选 SVA 扩展（尚未实测）

[fifo_sva.sv](sv_tb/fifo_sva.sv) 通过 bind 为原 FIFO 增加7项并发断言，不修改原 fifo_sv_tb.sv。原始回归与 Bug 注入成绩均不含 SVA。

```bash
cd projects/fifo/sv_tb
vcs -full64 -sverilog -debug_access+all fifo_sv_tb.sv fifo_sva.sv -o simv_fifo_sva -l compile_sva.log
./simv_fifo_sva -l sim_sva.log
```

预期正常 FIFO 无 SVA 错误；具体编译与仿真须在 VCS 2018.09 环境验证。若断言失败，$fatal 提前终止，因此不可与原 Scoreboard 的40次检查结果混同。此运行同样会覆盖 fifo.vcd。基线421ns结束，最后一个操作的跨周期后件需要425ns采样点，未被该基线完全检查；如需完整 SVA 收尾，应在独立扩展实验中延长结束等待，未改动已归档基线。

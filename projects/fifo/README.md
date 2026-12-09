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

run.sh 编译、仿真、VCD 转 FSDB、启动 Verdi Tcl 自动加载；run_bug.sh 生成独立假满错误版本，只有 Scoreboard 明确报错才判定负向实验成功；regression.sh 重新编译正常版本并跑5个种子；compare_seeds.sh 使用正常 simv_fifo 比较两次 seed=1 与一次 seed=2。也可分别运行对应命令。每次正常仿真会覆盖 fifo.vcd；若需观察特定 seed 波形，在该 seed 仿真后重新转换 FSDB。

课堂源代码按原逻辑整理为紧凑版本，未与本地 VM 文件逐字对比或重新编译。wave.tcl 是课堂提供版本，用户确认自动加载成功；run.sh、run_bug.sh、regression.sh、compare_seeds.sh 为归档整理/加强版本，具体封装脚本未单独实测。使用 bash 执行不要求 Git 文件可执行位。

## 结果和边界

- [实验结果摘录](sv_tb/results.md)：正常 40/40 PASS，假满注入 35/40（5次错误），seed 1–5 全 PASS；Verdi 自动加载成功；补充实验用户确认完成。
- [学习笔记与验证计划](../../notes/day07/README.md)
- 尚未建立功能覆盖率、SVA、运行中复位测试、独立 Generator→Monitor 激励一致性比较；不宣称完整验证或100%覆盖。
- Day 14 将以 UVM 方式重新搭建 FIFO 验证环境，保留本项目作为对照。

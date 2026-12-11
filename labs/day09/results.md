# Day 9 实测结果（2026-12-11）

证据：用户提交的正常实验 Verdi 波形和终端截图、错接接口终端截图、DUT Bug 注入终端截图。以下为日志逐项摘录，不是完整原始日志文件。三组均使用课堂给出的 seed=1 命令，截图中数据序列一致。仿真报告在125ns开始，最终 UVM_ERROR/UVM_FATAL 汇总未完整显示，不填写具体实测数字。

| 序号 | Driver 发送(ns) | 输入(HEX) | 正常输出 Monitor 时间(ns) | 正常输出 | 错接输入 Monitor 时间(ns) | 错接采集 | Bug 输出 Monitor 时间(ns) | Bug 采集 |
|---|---:|---|---:|---|---:|---|---:|---|
|1|15|87|30|87|20|87|30|86|
|2|25|AE|40|AE|30|AE|40|AF|
|3|35|D0|50|D0|40|D0|50|D1|
|4|45|DA|60|DA|50|DA|60|DB|
|5|55|0E|70|0E|60|0E|70|0F|
|6|65|20|80|20|70|20|80|21|
|7|75|17|90|17|80|17|90|16|
|8|85|F6|100|F6|90|F6|100|F7|

三组均显示 Total received = 8 @125ns。正常数据人工比对8/8一致；错接输入8/8一致但并未观察输出；Bug组0/8一致，8笔最低位翻转被如实采集。没有 Scoreboard，不应写成自动检出8个错误，亦非功能覆盖率。

## 实验操作
- 正常：编译源文件，运行 VCS，VCD转FSDB并用 Verdi Tcl 加载波形。用户正常波形显示输入、输出相差一个10ns周期；输出 valid 拉低后 data 保持最后的 F6。
- 错接：从正常文件复制至 exp_wrong_if，将 monitor 配置的独立一行 output_if 改为 input_if；类型、路径、field name 不变。
- Bug：从正常文件复制至 exp_dut_bug，txd <= rxd 改为 txd <= rxd ^ 8'h01；monitor 恢复 output_if。
- 基准及两种变体均由用户实际运行；仓库源码按课堂代码整理、压缩空行，未与 VM 文件逐字比对。run.sh、wave.tcl 按课堂命令整理；新增 run_experiment.sh 封装此前实际命令，封装本身尚未复测。

## 组件树实测
```text
uvm_test_top       my_test
  env              my_env
    drv            my_driver
      rsp_port     uvm_analysis_port
      seq_item_port uvm_seq_item_pull_port
    mon            my_monitor
```
两个端口为 uvm_driver 自带，本日不连接 sequencer；无 analysis port 输出事务给 scoreboard。

## 运行方式
```bash
cd ~/th_projects/UVM_project/labs/day09
bash run.sh
bash run_experiment.sh wrong_if
bash run_experiment.sh dut_bug
```

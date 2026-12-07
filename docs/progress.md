# 学习进度

## 当前状态

- **正式学习计划：** [28 天 UVM 学习计划](study-plan.md)
- **当前阶段：** Day 1 — 第一周：SystemVerilog
- **当前进度：** 0 / 28 天完成
- **Day 1 状态：** 进行中（代码已准备；VCS 编译被 License 获取失败阻断，尚未产生 simv；等待排查 License 后重新编译、运行和考核）
- **Day 1 笔记：** [notes/day01/README.md](../notes/day01/README.md)
- **Day 1 实验代码：** [labs/day01/day1_data_types.sv](../labs/day01/day1_data_types.sv)
- **最新实操记录（2026-12-07）：** 用户在 Linux 虚拟机执行 `vcs -full64 -sverilog day1_data_types.sv -o simv`；VCS 2018.09 启动后报告 `Vendor daemon is down or not responding`、`Failed to obtain license`。随后执行 `./simv` 报告文件不存在。当前判断为许可证获取失败导致编译未完成；尚不能据此判断 SystemVerilog 源码是否通过编译。需要先检查 `SNPSLMD_LICENSE_FILE`、`LM_LICENSE_FILE` 和 License Server/daemon 状态。
- **说明：** 此前临时讲解不计入完成；Day 1 必须覆盖 logic、wire、数组、队列、关联数组，并完成练习、EDA 实践和考核。

## Day 0：环境准备记录

以下信息来自用户在本对话中提供的 Linux 虚拟机终端截图。

### Git / GitHub

| 项目 | 已确认信息 |
|---|---|
| GitHub 仓库 | https://github.com/wsthth/UVM_project |
| 虚拟机本地路径 | `/home/ICer/th_projects/UVM_project` |
| remote origin | `https://github.com/wsthth/UVM_project.git` |
| 当前分支 | `main` |
| 截图时工作区状态 | clean，无待提交文件 |
| Clone | 已成功 |

查看当前分支的正确命令：

```bash
git branch --show-current
```

注意：`--show-current` 中间不能插入空格。

### EDA 工具路径

| 工具 | 截图中确认的路径/版本 | 状态 |
|---|---|---|
| VCS | `/home/synopsys/vcs-mx/2018.09-1/bin/vcs`；VCS MX 2018.09-1 | 已找到；Day 1 编译因 License 获取失败而中断 |
| Verdi | `/home/synopsys/verdi/Verdi_0.2018.09-SP2/bin/verdi`；Verdi 2018.09 SP2 | 已找到；尚未记录本项目的实际波形调试结果 |
| QuestaSim | `/home/mentor/questasim/linux_x86_64/vsim` | 已找到 |

### 尚待核实

- `UVM_HOME`：此前截图中 `echo $UVM_HOME` 没有输出；UVM 库是否安装及实际路径尚未确认。
- License：此前未确认 `LM_LICENSE_FILE` 的实际值；2026-12-07 VCS 报告 Vendor daemon down / Failed to obtain license。License 环境变量、License Server 可达性、vendor daemon 状态及 license checkout 均待核实。
- VCS/Verdi/QuestaSim 虽已找到可执行路径，但尚未以本项目测试用例完成端到端编译、仿真和波形检查。

## 下一步

1. 在虚拟机执行下方 License 环境诊断命令，确认环境变量是否设置；不要猜测或自行填写 License Server 地址。
2. 根据真实配置检查 License Server 和 vendor daemon；如服务器由学校/实验室管理员维护，将诊断信息交给管理员处理。
3. License 恢复后重新运行 Day 1 VCS 编译与仿真，保存真实终端结果。
4. 完成 Day 1 考核后，再将状态更新为完成。

建议诊断命令：

```bash
echo "SNPSLMD_LICENSE_FILE=$SNPSLMD_LICENSE_FILE"
echo "LM_LICENSE_FILE=$LM_LICENSE_FILE"
env | grep -iE 'license|synopsys|snps'
which vcs
which lmutil
```

## 每日归档要求

每个学习日都应记录：
- 对应的正式计划日次和教材章节/小节；
- 本日知识点与学习笔记；
- 用户独立完成的练习代码；
- 实际执行的编译/仿真命令；
- 真实终端日志、波形观察和问题分析；
- 考核结果及是否达到完成标准。

**严禁把预期输出写成实际仿真结果，也不得在用户尚未完成练习和考核时提前勾选完成。**

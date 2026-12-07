# 学习进度

## 当前状态

- **正式学习计划：** [28 天 UVM 学习计划](study-plan.md)
- **当前阶段：** Day 1 — 第一周：SystemVerilog
- **当前进度：** 0 / 28 天完成
- **Day 1 状态：** 进行中（代码已准备；VCS 编译被 License 获取失败阻断，尚未产生 simv；等待排查 License 后重新编译、运行和考核）
- **Day 1 笔记：** [notes/day01/README.md](../notes/day01/README.md)
- **Day 1 实验代码：** [labs/day01/day1_data_types.sv](../labs/day01/day1_data_types.sv)
- **最新实操记录（2026-12-07）：** 用户执行 `vcs -full64 -sverilog day1_data_types.sv -o simv`；VCS 2018.09 启动后报告 `Vendor daemon is down or not responding`、`Failed to obtain license`。随后执行 `./simv` 报告文件不存在。原因是编译未能完成；目前不能据此判断 SV 源码是否通过编译。
- **License 环境检查（2026-12-07）：** 截图显示 `MGC_LICENSE_FILE=/home/mentor/license/license.dat`、`MGLS_LICENSE_FILE=/home/mentor/questasim/mentor.dat`（Mentor/Questa 相关），以及 `CDS_LIC_FILE=/home/cadence/license/cadence.dat`（Cadence 相关）。同时确认 `VCS_HOME=/home/synopsys/vcs-mx/2018.09-1`、`VERDI_HOME=/home/synopsys/verdi/Verdi_0.2018.09-SP2`，并找到 `lmutil`：`/home/synopsys/scl/2018.06/linux64/bin/lmutil`。截图中未看到 `SNPSLMD_LICENSE_FILE` 或 `LM_LICENSE_FILE` 的配置行；仍需通过直接 echo 确认它们是否为空。不能把 Mentor 或 Cadence 的 License 路径当作 Synopsys VCS License。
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

### EDA 工具路径

| 工具 | 截图中确认的路径/版本 | 状态 |
|---|---|---|
| VCS | `/home/synopsys/vcs-mx/2018.09-1/bin/vcs`；VCS MX 2018.09-1 | 已找到；Day 1 编译因 License 获取失败而中断 |
| Verdi | `/home/synopsys/verdi/Verdi_0.2018.09-SP2/bin/verdi`；Verdi 2018.09 SP2 | 已找到；尚未记录本项目的实际波形调试结果 |
| QuestaSim | `/home/mentor/questasim/linux_x86_64/vsim` | 已找到 |
| Synopsys lmutil | `/home/synopsys/scl/2018.06/linux64/bin/lmutil` | 已找到 |

### 已看到的 License 环境变量

| 变量 | 截图中的值 | 归属/用途 |
|---|---|---|
| `MGC_LICENSE_FILE` | `/home/mentor/license/license.dat` | Mentor 相关 |
| `MGLS_LICENSE_FILE` | `/home/mentor/questasim/mentor.dat` | Mentor Questa 相关 |
| `CDS_LIC_FILE` | `/home/cadence/license/cadence.dat` | Cadence 相关 |

截图中没有看到 `SNPSLMD_LICENSE_FILE` 或 `LM_LICENSE_FILE` 配置行，但需使用直接 echo 最终确认。不要将其他厂商的 License 路径当作 VCS 的 Synopsys License。

### 尚待核实

- `SNPSLMD_LICENSE_FILE` 和 `LM_LICENSE_FILE` 的实际值。
- Synopsys License Server 地址/端口是否由实验室提供、当前是否可达，以及 Synopsys vendor daemon 是否正常。
- `UVM_HOME`：此前截图中 `echo $UVM_HOME` 没有输出；UVM 库是否安装及实际路径尚未确认。
- VCS/Verdi/QuestaSim 虽已找到可执行路径，但尚未以本项目测试用例完成端到端编译、仿真和波形检查。

## 下一步

1. 直接查看 `SNPSLMD_LICENSE_FILE` 和 `LM_LICENSE_FILE`，并检查当前 shell 初始化文件是否设置了它们。
2. 如果没有 Synopsys License Server 配置，向 EDA 环境管理员确认 VCS/Synopsys SCL 使用的 license server 地址/端口或授权文件路径。
3. 配置来源确认后，再使用 Synopsys `lmutil lmstat` 查询 license server 与 vendor daemon 状态；不要猜测地址、修改许可证文件或启动未经授权的 daemon。
4. License 恢复后重新运行 Day 1 VCS 编译与仿真，保存真实终端结果。
5. 完成 Day 1 考核后，再将状态更新为完成。

建议下一步诊断命令：

```bash
echo "SNPSLMD_LICENSE_FILE=${SNPSLMD_LICENSE_FILE:-<未设置>}"
echo "LM_LICENSE_FILE=${LM_LICENSE_FILE:-<未设置>}"
grep -nEi 'SNPSLMD_LICENSE_FILE|LM_LICENSE_FILE' ~/.bashrc ~/.bash_profile ~/.profile 2>/dev/null
```

若变量已设置，再根据其真实值查询状态。不要把 license 文件内容、密钥或完整授权文本贴到公开仓库。

## 每日归档要求

每个学习日都应记录：
- 对应的正式计划日次和教材章节/小节；
- 本日知识点与学习笔记；
- 用户独立完成的练习代码；
- 实际执行的编译/仿真命令；
- 真实终端日志、波形观察和问题分析；
- 考核结果及是否达到完成标准。

**严禁把预期输出写成实际仿真结果，也不得在用户尚未完成练习和考核时提前勾选完成。**

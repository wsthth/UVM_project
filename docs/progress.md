# 学习进度

## 当前状态

- **正式学习计划：** [28 天 UVM 学习计划](study-plan.md)
- **当前阶段：** Day 1 — 第一周：SystemVerilog
- **当前进度：** 0 / 28 天完成
- **Day 1 状态：** 进行中（代码已准备；等待用户在虚拟机完成 VCS 实际编译、运行和考核）
- **Day 1 笔记：** [notes/day01/README.md](../notes/day01/README.md)
- **Day 1 实验代码：** [labs/day01/day1_data_types.sv](../labs/day01/day1_data_types.sv)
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
| VCS | `/home/synopsys/vcs-mx/2018.09-1/bin/vcs`；VCS MX 2018.09-1 | 已找到；尚未记录本项目的实际编译/仿真结果 |
| Verdi | `/home/synopsys/verdi/Verdi_0.2018.09-SP2/bin/verdi`；Verdi 2018.09 SP2 | 已找到；尚未记录本项目的实际波形调试结果 |
| QuestaSim | `/home/mentor/questasim/linux_x86_64/vsim` | 已找到 |

### 尚待核实

- `UVM_HOME`：截图中 `echo $UVM_HOME` 没有输出；UVM 库是否安装及实际路径尚未确认。
- License：`LM_LICENSE_FILE` 的命令已输入，但截图未显示其执行结果；License 环境变量和实际 checkout 状态均尚未确认。
- VCS/Verdi/QuestaSim 虽已找到可执行路径，但尚未以本项目的测试用例完成端到端编译、仿真和波形检查。

## 下一步

1. 在虚拟机本地仓库执行 `git pull origin main`，同步本次新增的计划、笔记和实验代码。
2. 运行 `labs/day01/day1_data_types.sv`，保存真实编译与仿真结果。
3. 完成 Day 1 考核后，再将状态更新为完成。

## 每日归档要求

每个学习日都应记录：
- 对应的正式计划日次和教材章节/小节；
- 本日知识点与学习笔记；
- 用户独立完成的练习代码；
- 实际执行的编译/仿真命令；
- 真实终端日志、波形观察和问题分析；
- 考核结果及是否达到完成标准。

**严禁把预期输出写成实际仿真结果，也不得在用户尚未完成练习和考核时提前勾选完成。**

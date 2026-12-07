# 学习进度

## 当前状态

- **正式学习计划：** [28 天 UVM 学习计划](study-plan.md)
- **当前阶段：** Day 1 — 第一周：SystemVerilog
- **当前进度：** 0 / 28 天完成
- **Day 1 状态：** 进行中（代码已准备；VCS 编译被 License 服务异常阻断，尚未产生 simv；等待检查服务器连通性和 Vendor Daemon 后重新编译、运行和考核）
- **Day 1 笔记：** [notes/day01/README.md](../notes/day01/README.md)
- **Day 1 实验代码：** [labs/day01/day1_data_types.sv](../labs/day01/day1_data_types.sv)

### 最新实操记录（2026-12-07）

用户在虚拟机的 `labs/day01` 目录执行：

```bash
vcs -full64 -sverilog day1_data_types.sv -o simv
```

VCS 2018.09 启动后报告：

```text
Vendor daemon is down or not responding.
Failed to obtain license...
```

随后执行 `./simv` 报告文件不存在。原因是 VCS 编译未能完成，因此目前不能据此判断 SystemVerilog 源码是否通过编译。

### Synopsys License 检查结果（2026-12-07）

用户随后确认：

- `SNPSLMD_LICENSE_FILE=27000@IC_EDA`
- `~/.bashrc` 第 183 行存在：`export SNPSLMD_LICENSE_FILE=27000@IC_EDA`
- License Server 主机名：`IC_EDA`
- License 服务端口：`27000`
- `LM_LICENSE_FILE` 当前为空；但 Synopsys 专用变量 `SNPSLMD_LICENSE_FILE` 已设置。
- `lmutil` 路径：`/home/synopsys/scl/2018.06/linux64/bin/lmutil`
- 用户执行 `lmutil lmver` 得到 `No binary specified`，这是因为 `lmver` 子命令需要指定待检查的二进制文件；不能据此判断 License Server 状态。

**当前判断：** License 地址已经配置，VCS 报错指向授权服务端/连接问题，尤其需要确认主机名 `IC_EDA` 是否解析到正确地址、TCP 27000 是否可达，以及 Synopsys license manager/vendor daemon 是否运行。以上原因尚未最终区分。

下一步诊断命令：

```bash
hostname
getent hosts IC_EDA
/home/synopsys/scl/2018.06/linux64/bin/lmutil lmstat -a -c "$SNPSLMD_LICENSE_FILE"
```

如需检查 TCP 端口，若系统有 netcat 可运行：

```bash
nc -vz IC_EDA 27000
```

不要猜测或替换 License Server 地址，不要修改 license 文件，也不要擅自启动/重启授权 daemon。若服务由实验室管理员维护，应将上述诊断结果交由管理员处理。

## Day 0：环境准备记录

以下信息来自用户在本对话中提供的 Linux 虚拟机终端截图。

### Git / GitHub

| 项目 | 已确认信息 |
|---|---|
| GitHub 仓库 | https://github.com/wsthth/UVM_project |
| 虚拟机本地路径 | `/home/ICer/th_projects/UVM_project` |
| remote origin | `https://github.com/wsthth/UVM_project.git` |
| 当前分支 | `main` |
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
| `SNPSLMD_LICENSE_FILE` | `27000@IC_EDA` | Synopsys License Server 地址 |
| `MGC_LICENSE_FILE` | `/home/mentor/license/license.dat` | Mentor 相关 |
| `MGLS_LICENSE_FILE` | `/home/mentor/questasim/mentor.dat` | Mentor Questa 相关 |
| `CDS_LIC_FILE` | `/home/cadence/license/cadence.dat` | Cadence 相关 |
| `LM_LICENSE_FILE` | 未设置 | 不影响已设置 Synopsys 专用变量这一事实 |

### 尚待核实

- 主机名 `IC_EDA` 是否解析到预期 License Server 地址。
- TCP 27000 是否可达。
- License manager 与 Synopsys vendor daemon 是否正常运行，以及是否存在可用 VCS feature。
- `UVM_HOME`：此前 `echo $UVM_HOME` 没有输出；UVM 库是否安装及实际路径尚未确认。
- VCS/Verdi/QuestaSim 虽已找到可执行路径，但尚未以本项目测试用例完成端到端编译、仿真和波形检查。

## 每日归档要求

每个学习日都应记录：
- 对应的正式计划日次和教材章节/小节；
- 本日知识点与学习笔记；
- 用户独立完成的练习代码；
- 实际执行的编译/仿真命令；
- 真实终端日志、波形观察和问题分析；
- 考核结果及是否达到完成标准。

**严禁把预期输出写成实际仿真结果，也不得在用户尚未完成练习和考核时提前勾选完成。**

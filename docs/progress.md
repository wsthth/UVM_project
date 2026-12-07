# 学习进度

## 当前状态

- **正式学习计划：** [28 天 UVM 学习计划](study-plan.md)
- **当前阶段：** Day 1 — 第一周：SystemVerilog
- **当前进度：** 0 / 28 天完成
- **Day 1 状态：** 进行中（代码已准备；VCS 编译被 Synopsys Vendor Daemon 故障阻断，尚未产生 simv；等待授权服务恢复后重新编译、运行和考核）
- **Day 1 笔记：** [notes/day01/README.md](../notes/day01/README.md)
- **Day 1 实验代码：** [labs/day01/day1_data_types.sv](../labs/day01/day1_data_types.sv)

## 最新实操记录（2026-12-07）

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

### Synopsys License 配置与服务检查结果

用户确认：

- `SNPSLMD_LICENSE_FILE=27000@IC_EDA`，且 `~/.bashrc` 第 183 行设置了该变量。
- `LM_LICENSE_FILE` 未设置；Synopsys 专用变量已设置。
- `hostname` 输出 `IC_EDA`。
- `getent hosts IC_EDA` 输出 `::1 IC_EDA`，即当前主机名解析到 IPv6 loopback（本机回环地址）。这可能是本机 License Server 的预期配置，也可能意味着本应指向远端服务器的主机名被错误映射；需确认 License Server 的实际部署位置。
- `nc -vz IC_EDA 27000` 显示连接到 `::1:27000` 成功，说明本机回环地址的 TCP 27000 端口可连接；这并不证明远端服务器网络可达。
- `lmutil lmstat -a -c "$SNPSLMD_LICENSE_FILE"` 显示：
  - `IC_EDA: license server UP (MASTER) v11.14.1`
  - License file path: `/home/synopsys/scl/2018.06/admin/license/Synopsys.dat`
  - `snpslmd: The desired vendor daemon is down. (-97,121)`
- `lmutil` 可执行文件位于 `/home/synopsys/scl/2018.06/linux64/bin/lmutil`。
- `lmutil lmver` 曾返回 `No binary specified`，因为 `lmver` 子命令需要待检查的二进制参数；这不是 License Server 状态诊断。

**当前结论：** 已经确认 FlexNet License Manager 在 `IC_EDA:27000` 响应，但 Synopsys vendor daemon `snpslmd` 报告 DOWN（-97,121）。VCS 无法获得所需授权，编译因此失败。尚未确定 `snpslmd` 为什么没有启动/保持运行；需要查看授权服务器进程及其 debug log。不能仅凭现有证据断定是 license 文件损坏、hostid 错误或网络故障。

### 下一步只做只读诊断

```bash
# 检查主机名映射
grep -nE '(^|[[:space:]])IC_EDA([[:space:]]|$)' /etc/hosts

# 查看 IP 地址配置
ip -br addr

# 查看 FlexNet manager / Synopsys daemon 进程
ps -ef | grep -E '[l]mgrd|[s]npslmd'
```

若 `lmgrd` 进程参数包含 debug log 路径，再查看该日志末尾的错误信息；注意不要公开粘贴 license 文件内容、密钥或完整授权文本。若 License Server 由实验室管理员维护，将 `lmstat` 中的 vendor daemon down（-97,121）和上述只读诊断结果交给管理员处理。不要擅自启动/重启 daemon、修改 license 文件或猜测服务器地址。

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
| VCS | `/home/synopsys/vcs-mx/2018.09-1/bin/vcs`；VCS MX 2018.09-1 | 已找到；Day 1 编译因 License 授权服务故障而中断 |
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
| `LM_LICENSE_FILE` | 未设置 | Synopsys 专用变量已设置 |

### 尚待核实

- `IC_EDA` 是否应当解析为本机 loopback，还是应指向实验室中的另一台 License Server。
- `snpslmd` daemon 为什么处于 DOWN 状态；需查看 `lmgrd` 启动参数、debug log 或由管理员检查服务。
- 是否存在可用 VCS feature。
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

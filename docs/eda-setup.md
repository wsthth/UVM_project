# EDA 环境与实验流程

## 虚拟机项目目录

用户的 Linux 虚拟机本地仓库路径：

```bash
/home/ICer/th_projects/UVM_project
```

进入仓库：

```bash
cd ~/th_projects/UVM_project
```

## 已从终端截图确认的工具

| 工具 | 路径 |
|---|---|
| VCS | `/home/synopsys/vcs-mx/2018.09-1/bin/vcs` |
| Verdi | `/home/synopsys/verdi/Verdi_0.2018.09-SP2/bin/verdi` |
| QuestaSim | `/home/mentor/questasim/linux_x86_64/vsim` |

已看到的版本信息：VCS MX 2018.09-1、Verdi 2018.09 SP2。

## 尚未确认的环境项

在开始 UVM 仿真前，需要在虚拟机中继续确认：

```bash
echo "UVM_HOME=$UVM_HOME"
echo "LM_LICENSE_FILE=$LM_LICENSE_FILE"
```

此前截图中 `UVM_HOME` 没有输出；License 命令的执行结果未被完整记录。因此不要自行猜测 UVM 库路径或 License 配置，也不要在没有确认前覆盖用户现有环境变量。

## Git 同步

从 GitHub 更新远程仓库内容：

```bash
cd ~/th_projects/UVM_project
git pull origin main
```

检查状态：

```bash
git status
git branch --show-current
git remote -v
```

本次计划和进度文件由 GitHub 远程端新增；用户虚拟机的本地克隆需要执行上述 `git pull` 后才会出现这些文件。

## 实验原则

- 每次实验使用独立目录保存源代码、编译脚本和日志。
- 优先使用 VCS 进行 SystemVerilog/UVM 编译仿真；按实验需要使用 Verdi 查看波形。
- 实际命令和选项应结合当前安装版本及 License 状态确认。
- 只记录用户实际运行得到的结果。预期输出必须明确标注为预期，不能当作已通过的仿真结果。
- 不要将商业 EDA 软件、License 文件/密钥、账号凭据或未授权教材提交到公开 GitHub 仓库。

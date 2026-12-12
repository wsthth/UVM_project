# Day 11 实验结果（2026-12-12）
证据来自对话中用户提供的终端/Verdi截图、手写标注与完成确认；未获得原始完整日志或VM源文件。以下分别标明实测与预计。

## 实验设计及工程意义
|实验|为什么做|知识关联|设计与控制变量|希望理解/判定标准|工程意义|
|---|---|---|---|---|---|
|一 基线握手|解耦激励与驱动|Sequence、Sequencer、四个方法、Objection|沿用Day10透传DUT及监测比较；加入握手日志；Driver每笔有效1周期、间隔1周期|8笔授权、提交、完成；观察授权及完成阻塞时间、握手与比较不同步|通用驱动与测试生命周期管理|
|二 模式切换|验证复用性|Sequence组织激励、运行参数|同一可执行程序，random/zero/ones/alternate，只改变Sequence数据|预计每组8笔、205ns结束，valid节奏相同；还需独立核验指定激励|复用Agent，降低测试开发成本|
|三 握手注错|检验完成通知必要性|get_next_item、finish_item、item_done、Objection、Watchdog|normal/skip/retry；跳过第一笔item_done，retry额外重复请求；随后刻意等待，不再驱动|normal 8 PASS；skip/retry 预计1 PASS后超时；retry额外握手错误|诊断停滞、重复请求、回归超时|
|四 断开连接|区分组件创建和通信|build/connect/end_of_elaboration、TLM port/export|normal/disconnect/guarded，切换连接和主动检查，其他逻辑不变|连接数1/0/0；guarded 0ns明确fatal，disconnect故障表现待实际核验|提前发现集成漏接，避免难定位运行错误|

## 实验一
真实波形：AA B3 7F 9A 2F 60 C3 3F，8笔输入/输出人工比对一致；输入上升沿15、35、55、75、95、115、135、155ns，输出相应延迟10ns；valid高10ns、低10ns。终端实测 Time=205000 ps，VCD转FSDB成功。
第一笔实测：0ns Test start、SEQ Request grant；12ns DRV Waiting for next item、SEQ Grant received、Submit data=aa、DRV Got item；15ns Send aa；25ns Calling item_done、Waiting for next item、finish_item returned、第二笔 Request grant/Grant received/Submit b3/Got item；30ns SCB PASS[1]；35ns Send b3；45ns第二笔完成握手。start_item等待12ns、第一笔finish_item等待13ns，握手与比较相差5ns。第一笔完整日志可见；最终统计、完整组件树及握手次数未截图，不将预测8 PASS冒充汇总实测。
## 实验二
用户确认实验完成。alternate Verdi截图显示8笔 AA 55 AA 55 AA 55 AA 55，输入输出一致、输出晚10ns、valid节奏一致。random/zero/ones的完整波形与四组最终统计未提供；预期各8 PASS、205ns结束，待补核验。没有提交五题答案，不计分。
## 实验三
正常组实际日志：85/105/125/145/165ns分别完成第4～8笔握手；90/110/130/150/170ns PASS[4..8]，最后数据3F；165ns Sequence finished，205ns Drop objection，Compared=8 PASS=8 FAIL=0。最终UVM严重级别统计未展示。
Skip：12ns Submit aa；25ns Skip item_done intentionally；30ns PASS[1] exp=aa act=aa；Simulation timeout。Retry：同样12ns Submit aa、25ns skip；25ns UVM_ERROR 'Get_next_item called twice without item_done or get in between'；Repeated get_next_item returned data=aa；30ns PASS[1]；Simulation timeout。两个异常分支代码中刻意在握手未完成时等待时钟，未继续驱动，不应推广为任意遗漏item_done时必然只发一笔。Watchdog设1000ns，截图未展示异常终止精确时间及退出码。未见正常Sequence结束和Drop日志；没有完整UVM报告，不能断言异常组最终错误统计。
## 实验四
实测使用新克隆 ~/th_projects/UVM_project_sync 中已提交的 exp_connection/run.sh。用户截图显示脚本结束；Guarded 0ns：
```text
[LINK] Driver-Sequencer connection skipped
[LINK] seq_item_port.size() = 0
UVM_FATAL @ 0 ns [LINK] Driver-Sequencer connection is invalid
UVM_INFO : 6
UVM_WARNING : 0
UVM_ERROR : 0
UVM_FATAL : 1
$finish at simulation time 0 ns
Simulator exit status: 0
All connection experiments finished; inspect each log for expected behavior.
```
这确认主动检查能在0ns发现漏接；特别是 UVM_FATAL 与进程退出码不是一回事。正常和disconnect组日志未展示：预期 normal size=1、8 PASS/205ns，disconnect size=0、运行期取事务异常；实际具体错误、时刻和统计待补，不写成实测。五道思考题未提交，保留复习，不计分。用户要求现阶段归档。
## 补充核验命令（无需重新仿真）
原仓库保存实验1～3实际日志；新同步仓库保存实验4：
```bash
cd ~/th_projects/UVM_project/labs/day11
grep -E 'Compared=|Total received|UVM_ERROR[[:space:]]*:|UVM_FATAL[[:space:]]*:' sim.log exp_patterns/{random,zero,ones,alternate}/sim.log
cd ~/th_projects/UVM_project_sync/labs/day11/exp_connection
for mode in normal disconnect guarded; do
    echo "===== $mode ====="
    grep -Ei '\[LINK\]|Compared=|Sequence start|Waiting for next item|UVM_ERROR|UVM_FATAL|null|fatal|timeout|error' "$mode/sim.log"
    cat "$mode/exit_status.txt"
done
```
## 源码和脚本说明
实验1～3是按课堂完整代码重建的等价整理版（压缩空行/日志格式，未与VM逐字核对；封装脚本未再次独立运行）。实验4保留用户从GitHub拉取运行的源码和脚本，不修改其逻辑。只记录截图摘录，不声称上传原始sim.log/FSDB。异常用例脚本允许继续执行后续模式；不能用Shell退出码单独判断验证结论。

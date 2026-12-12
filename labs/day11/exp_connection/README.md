# Day 11 实验四：Driver / Sequencer 连接
状态：用户已在新同步仓库运行；Guarded 0ns UVM_FATAL=1、exit status=0 已实测，normal/disconnect完整日志待补。Day11按用户要求归档。

## 为什么做 / 与本次学习的关系
验证组件创建与 TLM 通信是两回事。联系 build_phase、connect_phase、end_of_elaboration_phase、port/export 和 Sequence 握手。保持同一个 DUT、Sequence、Driver、Monitor、Model、Scoreboard，切换连接和主动检查。希望理解端口未连接如何影响获取事务，以及为何在启动前检查已解析的端口更利于定位大型环境集成问题。

## 操作
```bash
cd ~/th_projects/UVM_project_sync/labs/day11/exp_connection
bash run.sh
for mode in normal disconnect guarded; do
    echo "===== $mode ====="
    grep -Ei '\[LINK\]|Sequence start|Request grant|Waiting for next item|Got item|Sequence finished|Compared=|UVM_ERROR|UVM_FATAL|null|fatal|timeout|error' "$mode/sim.log"
done
```
可选波形：进入 normal 后 verdi -play wave.tcl &。异常用例可能没有有效波形。

## 预期结果（非实测）
- normal: +CHECK_LINK，连接数1，8/8 PASS，205ns结束。
- disconnect: +DISCONNECT，连接数0，0ns仍可见组件树；12ns调用 get_next_item，可能报告空对象访问或其他运行错误，具体取决于仿真器。
- guarded: +DISCONNECT +CHECK_LINK，连接数0，0ns UVM_FATAL，未开始发送。
脚本记录各进程退出码，不以脚本执行结束作为 DUT 功能通过判据。异常用例预期报错。
源码与前一讲完整课堂版等价整理（压缩空行及部分日志空格）；新增脚本清理旧波形并保存退出码。用户已拉取此源码与脚本并执行，实测证据及限制见 [results.md](../results.md)。

## 思考题
1. 为什么断开连接后组件树中仍能看到 Driver 和 Sequencer？
2. 为什么 Sequencer 存在仍无法 get_next_item？
3. port.size() 为0/1分别说明什么？能否证明数据正确？
4. 为什么在 end_of_elaboration_phase 而非 build_phase 检查？
5. Guarded 模式提前报错有什么工程价值？

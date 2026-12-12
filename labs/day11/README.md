# Day 11 实验
四组独立完整源码，使用 VCS UVM 1.2、Verdi。先在 ~/th_projects/UVM_project_sync 执行 git pull --ff-only origin main。历史实测日志仍在原 UVM_project。进入对应目录 bash run.sh。运行脚本可能重写该实验的日志/波形，若要保留历史请先备份。
|实验|目录/源码|运行|
|---|---|---|
|1 基线|[day11_uvm_sequence.sv](day11_uvm_sequence.sv)|bash run.sh|
|2 模式|[exp_patterns](exp_patterns/)|cd exp_patterns && bash run.sh|
|3 握手注错|[exp_handshake](exp_handshake/)|cd exp_handshake && bash run.sh|
|4 连接|[exp_connection](exp_connection/)|cd exp_connection && bash run.sh|

[实验目的与实测结果](results.md)；[笔记、考核及面试题](../../notes/day11/README.md)。各组运行命令独立执行，勿在错误目录重复 cd。实验1～3源码与脚本按课堂内容整理，未与VM逐字核对/独立重跑。实验4实际拉取执行，Guarded已核验，另外两组完整日志待补。异常用例出现预期错误是实验成功，不等同 DUT 正常。

# Day 2：面向对象基础（已完成）

## 学习目标

对应 28 天正式计划第一周 Day 2：面向对象基础，学习 `class`、`new`、句柄（handle）和构造函数。

## 一、核心知识点

### 1. Class 与 Object

- `class packet; ... endclass` 定义一个类，类描述对象具有的数据和行为。
- 类定义本身只是类型/模板，不会因为写出 `class` 就自动创建对象。
- Object 是根据类创建出来的实例。

本日练习中，`packet` 类包含：
- `addr`：32 位地址成员变量。
- `data`：32 位数据成员变量。
- `new()`：构造函数。
- `show()`：打印对象成员的类方法。

### 2. Handle（句柄）

```systemverilog
packet pkt1;
packet pkt2;
```

这两行声明两个 class 类型句柄。声明时尚未创建对象，句柄初始为 `null`。本次仿真输出 `pkt1 is null` 验证了这一点。

### 3. new() 与构造函数

```systemverilog
pkt1 = new(32'h1000, 32'hA5);
```

`new()` 创建一个 packet 对象，并把新对象的引用赋给 `pkt1`。创建对象时自动调用类中的构造函数：

```systemverilog
function new(bit [31:0] a = 0,
             bit [31:0] d = 0);
    addr = a;
    data = d;
    $display("Constructor called");
endfunction
```

参数 `a` 和 `d` 分别初始化 `addr` 和 `data`。默认参数允许调用者省略相应实参。

### 4. 句柄赋值：多个句柄可以指向同一个对象

```systemverilog
pkt2 = pkt1;
pkt2.data = 32'h5A;
```

`pkt2 = pkt1` 复制的是句柄引用，不是创建第二个 packet 对象，也不是把对象成员逐项复制一份。因此 `pkt1` 和 `pkt2` 指向同一个对象。通过 `pkt2` 把 `data` 改成 `5A` 后，通过 `pkt1` 读取也会看到 `5A`。

这是本日最重要的结论：**句柄变量保存对象引用；句柄赋值可能让多个句柄共享同一个对象。**

## 二、与《UVM实战（卷Ⅰ）》例程的联系

教材配套示例中，事务类采用类似的面向对象写法：

```systemverilog
class my_transaction extends uvm_sequence_item;
    function new(string name = "my_transaction");
        super.new();
    endfunction
endclass
```

这里：
- `my_transaction` 是用户定义的子类。
- `uvm_sequence_item` 是父类。
- `super.new()` 调用父类构造函数。

教材 Driver 例程中声明事务句柄并创建事务对象的写法，也体现了本日学习的句柄与对象创建概念。继承、父类构造函数的完整机制安排在 Day 3 继续学习。

## 三、实验代码

文件：[`labs/day02/day2_class_handle.sv`](../../labs/day02/day2_class_handle.sv)

实验内容：
1. 声明 `pkt1`、`pkt2` 两个句柄。
2. 检查 `pkt1` 初始值是否为 `null`。
3. 使用 `new(32'h1000, 32'hA5)` 创建对象并初始化成员。
4. 执行 `pkt2 = pkt1`。
5. 通过 `pkt2` 修改共享对象的 `data` 成员。
6. 分别通过两个句柄打印对象内容。

## 四、VCS 实际运行记录（2026-12-07）

用户提供的终端截图显示，执行 `./simv` 后得到以下输出：

```text
pkt1 is null
Constructor called
pkt1: addr=00001000 data=000000a5
pkt1 after pkt2 update: addr=00001000 data=0000005a
pkt2: addr=00001000 data=0000005a
$finish called from file "day2_class_handle.sv", line 54.
$finish at simulation time 0
Time: 0
```

### 实测结果分析

- 首先输出 `pkt1 is null`：验证句柄声明后初始为空。
- 输出一次 `Constructor called`：验证本次只创建了一个 packet 对象，并调用一次构造函数。
- 第一次打印 `addr=00001000 data=000000a5`：构造函数参数已用于初始化对象。
- 通过 `pkt2` 将 data 修改为 `5A` 后，两个句柄打印的 data 都是 `0000005a`：验证两个句柄指向同一个对象。
- 仿真在 time 0 结束：本例没有使用延时或时钟等待，故没有推进仿真时间；`$finish` 正常结束仿真。

截图展示了 `./simv` 的运行输出，没有展示本次 `vcs` 编译命令及编译日志。因此归档结论限定为：**仿真可执行文件成功运行，输出符合实验预期**；不将截图未展示的编译日志另行声称为已核验。

建议的编译与运行命令：

```bash
cd ~/th_projects/UVM_project/labs/day02
vcs -full64 -sverilog day2_class_handle.sv -o simv
./simv
```

## 五、随堂考核

用户完成 5 道理论题，得分 **4/5**。

- 正确：class 句柄声明、`new()` 创建对象并传参、句柄别名共享对象、`super.new()` 调用父类构造函数。
- 错题订正：`class my_transaction extends uvm_sequence_item` 中，`my_transaction` 是子类，`uvm_sequence_item` 才是父类。用户最初将父类答成了 transaction，已在讲解中指出并纠正。

## 六、完成情况与下一步

Day 2 的四个核心概念已讲解，用户完成理论测试并在虚拟机成功运行句柄实验。**Day 2 标记为完成。**

下一讲按正式计划进入 Day 3：面向对象进阶——继承、多态、virtual、深浅拷贝。

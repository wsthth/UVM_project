# Day 3：面向对象进阶——继承、多态、virtual、深浅拷贝

## 一、学习目标与计划对应

对应 28 天学习计划第一周 SystemVerilog 的 Day 3：

1. 继承（Inheritance）：`extends`
2. 构造函数与父类构造函数：`new()`、`super.new()`
3. 多态（Polymorphism）与动态绑定：`virtual`
4. 浅拷贝与深拷贝（Shallow Copy / Deep Copy）

本日采用“概念讲解—随堂测试—VCS 实验—实验结果分析”的方式完成。

## 二、知识点总结

### 1. 继承

```systemverilog
class eth_packet extends packet;
```

表示 `eth_packet` 继承 `packet`。extends 右侧是父类，左侧是子类。子类继承父类可访问的成员，并可以增加自己的成员或重写方法。

### 2. super.new()

```systemverilog
function new(bit [31:0] a, bit [15:0] t);
    super.new(a);
    ether_type = t;
endfunction
```

`super.new(a)` 调用父类构造函数，初始化当前子类对象中继承自父类的部分；它不是另外创建一个父类对象。

### 3. 多态与 virtual

父类方法声明为 virtual 后，通过父类句柄调用该方法时，会根据句柄实际指向的对象类型进行动态分派。若父类句柄指向子类对象，并且子类重写该 virtual 方法，则执行子类版本。

### 4. 句柄赋值、浅拷贝与深拷贝

- `p = ep`：将对象句柄赋值给另一个兼容的父类句柄，两个句柄指向同一个对象。
- 浅拷贝：创建/使用独立的外层对象，但内部 class 句柄直接赋值，可能仍指向同一个内部对象。
- 深拷贝：不仅复制外层数据，还要为内部对象分配新对象并复制其数据，使内部对象也相互独立。

注意：是否为深拷贝要看对象成员的实际类型与复制方式。若成员是 class 句柄，只复制句柄并不构成该成员的深拷贝。

## 三、随堂测试与用户答案

### A. 多态选择题一

**题目：** 父类 `packet` 的 `show()` 声明为 virtual，子类 `eth_packet` 重写了 `show()`。执行 `ep = new(); p = ep; p.show();`，输出哪一个？

**用户答案：** B

**正确答案：** B. `This is eth_packet`

**解析：** p 是父类句柄，但实际指向的对象是 eth_packet。因为父类方法为 virtual，调用动态绑定到子类重写的方法。

### B. 多态巩固题

**题目：** 执行 `p = new(); ep = new(); p.show(); p = ep; p.show();`，父类 show() 为 virtual，两次调用分别输出什么？

**用户答案：** C

**正确答案：** C. 第一次 `This is packet`，第二次 `This is eth_packet`。

**解析：** 第一次 p 指向 packet 对象，执行父类方法；执行 `p = ep` 后，p 改为指向 eth_packet 对象，第二次执行子类重写的方法。

### C. 四道理论测试

| 题目 | 用户原始回答 | 批改与标准答案 |
|---|---|---|
| 1. `class eth_packet extends packet` 中谁是父类、谁是子类？ | “packet” | 部分正确。packet 是父类；eth_packet 是子类。用户漏答子类名称。 |
| 2. `super.new()` 的作用？ | “调用父类构造函数” | 正确。调用父类构造函数，初始化当前子类对象继承自父类的部分。 |
| 3. 父类句柄指向子类对象时，为什么需要 virtual？ | “动态绑定fe分配” | 核心正确。准确术语是动态绑定/动态分派，不是动态分配。virtual 使方法调用按实际对象类型选择重写版本。 |
| 4. 浅拷贝与深拷贝最核心的区别？ | “看内部对象是否g共享，是否独立fu'zh复制” | 正确。浅拷贝可能共享内部对象；深拷贝需要为内部对象创建独立副本并复制数据。 |

**理论测试成绩：3.5/4（87.5%）。**

第 1 题得 0.5 分（只写出父类）；第 2、3、4 题各 1 分。

## 四、实验一：继承与多态

### 实验文件

`labs/day03/day3_inheritance_polymorphism.sv`

### 实验代码

```systemverilog
class packet;
    bit [31:0] addr;

    function new(bit [31:0] a = 0);
        addr = a;
        $display("packet constructor: addr=%08h", addr);
    endfunction

    virtual function void show();
        $display("packet::show addr=%08h", addr);
    endfunction
endclass

class eth_packet extends packet;
    bit [15:0] ether_type;

    function new(bit [31:0] a = 0, bit [15:0] t = 0);
        super.new(a);
        ether_type = t;
        $display("eth_packet constructor: ether_type=%04h", ether_type);
    endfunction

    function void show();
        $display("eth_packet::show addr=%08h ether_type=%04h",
                 addr, ether_type);
    endfunction
endclass

module tb;
    packet p;
    eth_packet ep;

    initial begin
        $display("===== Create parent object =====");
        p = new(32'h1000);
        p.show();

        $display("===== Create child object =====");
        ep = new(32'h2000, 16'h0800);

        $display("===== Parent handle points to child object =====");
        p = ep;
        p.show();

        $finish;
    end
endmodule
```

### VCS 编译与运行

```bash
vcs -full64 -sverilog day3_inheritance_polymorphism.sv -o simv
./simv
```

### 用户实际仿真结果

```text
===== Create parent object =====
packet constructor: addr=00001000
packet::show addr=00001000
===== Create child object =====
packet constructor: addr=00002000
eth_packet constructor: ether_type=0800
===== Parent handle points to child object =====
eth_packet::show addr=00002000 ether_type=0800
$finish called from file "day3_inheritance_polymorphism.sv", line 79.
```

### 结果分析

1. 创建父类对象时，父类构造函数输出地址 `00001000`，父类 show() 正常执行。
2. 创建子类对象时，先输出父类构造函数的 `addr=00002000`，再输出子类构造函数的 `ether_type=0800`，验证了 `super.new(a)`。
3. `p = ep` 后，通过父类句柄 p 调用 show()，实际输出 `eth_packet::show`，验证了 virtual 动态绑定。

**实验一结论：通过。**

## 五、实验二：浅拷贝与深拷贝

### 实验文件

`labs/day03/day3_copy.sv`

### 实验代码

```systemverilog
class payload;
    int data;

    function new(int d = 0);
        data = d;
    endfunction
endclass

class transaction;
    int id;
    payload pl;

    function new(int i = 0);
        id = i;
        pl = null;
    endfunction

    function void shallow_copy(transaction src);
        if (src == null)
            $fatal(1, "Source is null");

        id = src.id;
        pl = src.pl;
    endfunction

    function void deep_copy(transaction src);
        if (src == null)
            $fatal(1, "Source is null");

        id = src.id;

        if (src.pl == null)
            pl = null;
        else
            pl = new(src.pl.data);
    endfunction
endclass

module tb;
    transaction tr1;
    transaction tr_shallow;
    transaction tr_deep;

    initial begin
        tr1 = new(1);
        tr1.pl = new(100);

        tr_shallow = new();
        tr_deep = new();

        tr_shallow.shallow_copy(tr1);
        tr_deep.deep_copy(tr1);

        $display("===== Before Modification =====");
        $display("tr1 payload = %0d", tr1.pl.data);
        $display("shallow payload = %0d", tr_shallow.pl.data);
        $display("deep payload = %0d", tr_deep.pl.data);
        $display("shallow shared = %0b", tr1.pl == tr_shallow.pl);
        $display("deep shared = %0b", tr1.pl == tr_deep.pl);

        tr1.pl.data = 200;

        $display("===== After Modification =====");
        $display("tr1 payload = %0d", tr1.pl.data);
        $display("shallow payload = %0d", tr_shallow.pl.data);
        $display("deep payload = %0d", tr_deep.pl.data);

        $finish;
    end
endmodule
```

### VCS 编译与运行

```bash
vcs -full64 -sverilog day3_copy.sv -o simv_copy
./simv_copy
```

### 用户实际仿真结果

```text
===== Before Modification =====
tr1 payload = 100
shallow payload = 100
deep payload = 100
shallow shared = 1
deep shared = 0
===== After Modification =====
tr1 payload = 200
shallow payload = 200
deep payload = 100
$finish called from file "day3_copy.sv", line 99.
```

### 结果分析

- `shallow shared = 1`：tr1.pl 与 tr_shallow.pl 是同一个 Payload 对象。
- `deep shared = 0`：tr1.pl 与 tr_deep.pl 是不同的 Payload 对象。
- 修改 `tr1.pl.data = 200` 后，浅拷贝也变为 200；深拷贝仍为 100。

**实验二结论：通过。**

## 六、用户的思考与问题记录

### 思考 1：父类句柄为什么能调用子类的方法？

**用户的选择：** 多态题选择 B；巩固题选择 C。

**解答：** 父类句柄可以指向子类对象。父类方法声明为 virtual 后，方法调用根据实际对象类型动态分派。句柄声明类型与对象实际类型需要区分。

### 思考 2：为什么两次 p.show() 可以输出不同结果？

**用户的选择：** C。

**解答：** 第一次 p 指向 packet 对象，所以执行 packet::show()；第二次执行 `p = ep` 后，p 指向 eth_packet 对象，因此执行 eth_packet::show()。关键不是句柄变量 p 发生了变化，而是 p 当前引用的对象发生了变化。

### 思考 3：浅拷贝和深拷贝到底差在哪里？

**实验前理解：** 关注内部对象是否共享、是否独立复制。

**实验验证：** 修改原始 Transaction 的 Payload 数据后，浅拷贝对象的数据跟随变化，深拷贝对象的数据保持不变。

**最终认识：** 对 class 句柄成员而言，直接赋值只是共享引用；要实现深拷贝，需要创建新的内部对象并复制其数据。

## 七、Day 3 完成情况

| 项目 | 状态 |
|---|---|
| 继承 extends | 已学习 |
| super.new() | 已学习并仿真验证 |
| virtual 多态 | 已学习并仿真验证 |
| 浅拷贝与深拷贝 | 已学习并仿真验证 |
| 两道多态选择题 | 均答对 |
| 四道理论测试 | 3.5/4 |
| 实验一 | 通过 |
| 实验二 | 通过 |
| 实验代码与运行结果 | 已保存 |

**Day 3 实验全部通过。**

## 八、下一步学习

下一步结合《UVM实战（卷Ⅰ）》配套代码，进一步分析 Transaction 中的 `my_copy()`、`my_compare()` 等方法，并明确本日独立练习与 UVM 类库实现之间的区别。完成教材代码分析后，再进行 Day 3 最终复习和归档。

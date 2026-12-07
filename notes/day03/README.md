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

## 八、教材配套源码分析（2026-12-07）

已核对教材配套代码仓库中的原始文件：

- [2.3.5/my_transaction.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.5/my_transaction.sv)：包含 `my_transaction`、动态数组 `pload`、`my_copy()`。
- [2.3.6/my_transaction.sv](https://github.com/a2911577248/uvm/blob/main/src/ch2/section2.3/2.3.6/my_transaction.sv)：在上述代码基础上增加 `my_compare()`。

### 1. Transaction 的数据成员

```systemverilog
class my_transaction extends uvm_sequence_item;
   rand bit[47:0] dmac;
   rand bit[47:0] smac;
   rand bit[15:0] ether_type;
   rand byte      pload[];
   rand bit[31:0] crc;
endclass
```

`my_transaction` 继承 `uvm_sequence_item`。其中 `dmac`、`smac`、`ether_type`、`crc` 是位向量数据成员；`pload` 是元素类型为 byte 的动态数组。

### 2. my_copy()

教材源码的核心逻辑：

```systemverilog
function void my_copy(my_transaction tr);
   if(tr == null)
      `uvm_fatal("my_transaction", "tr is null!!!!")
   dmac = tr.dmac;
   smac = tr.smac;
   ether_type = tr.ether_type;
   pload = new[tr.pload.size()];
   for(int i = 0; i < pload.size(); i++) begin
      pload[i] = tr.pload[i];
   end
   crc = tr.crc;
endfunction
```

- 调用形式 `tr_dst.my_copy(tr_src)` 中，调用方法的对象 `tr_dst` 是目标对象，参数 `tr_src` 是源对象。
- 在实例方法中，未显式写出的成员访问隐含使用当前对象 `this`；因此 `dmac = tr.dmac` 等价于 `this.dmac = tr.dmac`。
- `pload` 声明为动态数组，不代表声明时已经有可访问元素。初始数组长度为 0；`new[tr.pload.size()]` 为目标数组分配与源数组相同的元素个数，再通过循环逐个复制 byte 值。
- 若不先分配目标数组空间，就直接访问 `pload[i]`，目标数组没有对应元素，会发生越界/无效访问，不能完成预期复制。
- 因为元素类型是 byte，逐个赋值复制的是值，源数组与目标数组拥有独立数组存储。
- 若动态数组元素改为 class 句柄，逐个赋值仍只是复制句柄；若要深拷贝，还要为每个非 null 元素创建新的对象并复制对象成员，必要时递归复制其内部句柄成员。

### 3. my_compare()

教材源码的核心逻辑：

```systemverilog
function bit my_compare(my_transaction tr);
   bit result;

   if(tr == null)
      `uvm_fatal("my_transaction", "tr is null!!!!")

   result = ((dmac == tr.dmac) &&
             (smac == tr.smac) &&
             (ether_type == tr.ether_type) &&
             (crc == tr.crc));

   if(pload.size() != tr.pload.size())
      result = 0;
   else
      for(int i = 0; i < pload.size(); i++) begin
         if(pload[i] != tr.pload[i])
            result = 0;
      end

   return result;
endfunction
```

- 先比较普通成员值。
- 先检查两个动态数组长度，是因为长度不同就不可能完全相等；也避免按一个数组长度访问另一个较短数组。
- 长度相同时逐个比较 byte 元素；任何一个元素不同，最终结果设为 0。
- 所有被检查成员都相等时返回 1，否则返回 0。

### 4. 对象身份比较与内容比较

本日实验中的 `tr1.pl == tr_shallow.pl` 比较两个 class 句柄是否引用同一个对象（对象身份/引用关系），不比较 Payload 内部数据值。

教材中的 `my_compare()` 则逐个比较 Transaction 的数据成员与动态数组元素（对象内容/字段值）。

因此两个不同的 Payload 对象可以拥有相同数据：句柄比较为 0，但内容比较可以相等。反之，不能把句柄身份比较称为深浅拷贝操作本身。

### 5. 自定义方法与 UVM 标准方法的区别

本例中的 `my_copy()` 和 `my_compare()` 是作者在 `my_transaction` 中定义的自定义成员函数，不是 UVM 内置标准方法。它们用于演示/实现本 Transaction 数据成员的复制和比较逻辑。

UVM 还提供标准的 `copy()`、`compare()` 等接口，并通过 `do_copy()`、`do_compare()` 等回调机制扩展；这些标准接口不能与本例的自定义 `my_copy()`、`my_compare()` 混为一谈。

## 九、Day 3 最终考核记录（2026-12-07）

### 考核成绩

**最终得分：75/100，达到本次学习计划的通过要求。**

| 题号 | 考核主题 | 满分 | 得分 |
|---|---|---:|---:|
| 1 | 源对象、目标对象与隐含 this | 15 | 15 |
| 2 | 动态数组空间分配 | 15 | 5 |
| 3 | byte 数组与 class 句柄复制 | 20 | 20 |
| 4 | 动态数组长度与元素比较 | 15 | 15 |
| 5 | 数组元素不同时的比较结果 | 15 | 15 |
| 6 | 句柄身份比较与成员内容比较 | 10 | 0 |
| 7 | 自定义方法与 UVM 标准方法 | 10 | 5 |
| **总分** | | **100** | **75** |

### 用户原始答案、批改与标准答案

#### 第 1 题（15/15）

**题目：** 调用 `tr_dst.my_copy(tr_src)` 时，谁是源对象？谁是目标对象？my_copy() 中没有显式写 this，为什么仍然能修改目标对象？

**用户原始答案：** “tr_src tr_dst”。

**批改：** 源对象和目标对象识别正确。

**标准答案：** `tr_src` 是源对象，`tr_dst` 是目标对象。调用 `tr_dst.my_copy(tr_src)` 时，当前对象隐含为 `this`，也就是 `tr_dst`。所以方法内未显式限定的成员赋值（如 `dmac = tr.dmac`）实际修改的是 `this.dmac`，即目标对象的成员。

#### 第 2 题（5/15）

**题目：** 为什么先执行 `pload = new[tr.pload.size()]` 再循环复制？如果不分配空间，直接访问 `pload[i]` 会有什么问题？

**用户原始答案：** “直接访问，那就成动态数组了，长度不固定”。

**批改：** 知道 pload 与动态长度有关，但没有说清楚动态数组声明和分配空间的区别。

**标准答案：** `pload` 声明时已经是动态数组；声明本身不分配可访问元素空间，初始长度为 0。执行 `new[tr.pload.size()]` 后，目标数组获得与源数组相同的长度，之后才能逐项访问和赋值。不先分配空间就访问 `pload[i]`，会访问不存在的数组元素，产生越界/无效访问。

**需要记住：** 动态数组的长度可以变化，但访问元素之前必须保证已经分配对应空间。

#### 第 3 题（20/20）

**题目：** byte 动态数组逐个复制为什么能独立复制？元素若改为 class 句柄还能保证深拷贝吗？

**用户原始答案：** “因为是元素，赋值就是把数据给复制过去了。不能，class指向的是同一个，不是深拷贝”。

**批改：** 完全正确。

**标准答案：** byte 是值类型，逐个赋值复制的是元素值；目标动态数组已经通过 new 分配独立空间，因此两数组存储独立。如果元素改为 class 句柄，逐个赋值只复制句柄，两个数组元素可能指向同一对象，不能实现内部对象的深拷贝。必须为每个内部对象重新创建对象并复制成员数据。

#### 第 4 题（15/15）

**题目：** 为什么先比较 pload.size() 再比较元素？

**用户原始答案：** “先比较长度，再比较元素。长度不同，就是不一样”。

**批改：** 正确。

**标准答案：** 两个数组长度不同就不可能完全相等，因此先比较长度；长度相同后再逐个比较元素，避免对较短数组进行越界访问。

#### 第 5 题（15/15）

**题目：** 普通成员相同但 pload[5] 不同，my_compare() 返回什么？

**用户原始答案：** “0”。

**批改：** 正确。

**标准答案：** 返回 0。源码循环逐个比较 pload 元素，只要发现一个元素不相等就执行 `result = 0`，最终返回 0。

#### 第 6 题（0/10）

**题目：** `tr1.pl == tr_shallow.pl` 与教材 `my_compare()` 的区别？

**用户原始答案：** “前者深浅拷贝”。

**批改：** 未回答比较对象，概念混淆，因此本题未得分。

**标准答案：** `tr1.pl == tr_shallow.pl` 比较两个 class 句柄是否指向同一个对象，是对象身份/引用关系比较；`my_compare()` 比较 Transaction 的成员值和 pload 元素，是对象内容比较。不同对象可以具有完全相同的数据，因此句柄比较为 0 不代表内容不同。

#### 第 7 题（5/10）

**题目：** my_copy() 和 my_compare() 是 UVM 内置方法吗？为什么自己实现？

**用户原始答案：** “不是，教学”。

**批改：** “不是”正确；“教学”说明了学习用途，但没有完整说明方法的功能。

**标准答案：** 它们是教材作者自定义的成员函数，不是 UVM 内置标准方法。作者通过它们演示并实现 Transaction 的成员数据复制和逐项比较逻辑。UVM 另有标准的 `copy()`、`compare()` 以及 `do_copy()`、`do_compare()` 扩展接口。

### 最终考核薄弱点与后续复习

1. **动态数组分配：** 复习声明动态数组后初始长度为 0，以及 `new[size]` 分配元素空间的过程。
2. **句柄身份与对象内容：** 牢记 `handle_a == handle_b` 比较引用关系，不能代替成员数据比较。
3. **自定义方法与 UVM 标准接口：** 区分教材示例中的自定义方法和 UVM 提供的标准对象方法。

## 十、Day 3 最终结课判定

| 项目 | 结果 |
|---|---|
| 继承、super.new() | 已学习并通过 VCS 实验 |
| virtual 与多态 | 已学习并通过 VCS 实验 |
| 浅拷贝与深拷贝 | 已学习并通过 VCS 实验 |
| 教材 my_copy() 分析 | 已完成 |
| 教材 my_compare() 分析 | 已完成 |
| 随堂测试 | 已完成 |
| 最终考核 | 75/100，通过 |
| 实验代码与实际运行结果 | 已归档 |
| 用户原始答案、标准答案与错题解释 | 已归档 |

**Day 3：正式结课。**

下一讲按正式 28 天计划进入 **Day 4：随机化机制——rand、randc、constraint、randomize**。
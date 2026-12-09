`timescale 1ns/1ps

interface fifo_if(input logic clk, input logic rst_n);
    logic wr_en, rd_en;
    logic [7:0] din, dout;
    logic full, empty;

    clocking drv_cb @(negedge clk);
        default output #0;
        output wr_en, rd_en, din;
    endclocking
    clocking mon_cb @(posedge clk);
        default input #1step;
        input wr_en, rd_en, din;
        input #0 dout, full, empty;
    endclocking
    modport DUT (input clk, rst_n, wr_en, rd_en, din,
                 output dout, full, empty);
    modport DRV (clocking drv_cb);
    modport MON (clocking mon_cb);
endinterface

module fifo_dut(fifo_if.DUT bus);
    logic [7:0] mem [0:3];
    logic [1:0] wr_ptr, rd_ptr;
    logic [2:0] count;
    logic wr_ok, rd_ok;
    assign bus.full = (count == 4);
    assign bus.empty = (count == 0);
    assign wr_ok = bus.wr_en && !bus.full;
    assign rd_ok = bus.rd_en && !bus.empty;

    always_ff @(posedge bus.clk or negedge bus.rst_n) begin
        if (!bus.rst_n) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count <= 0;
            bus.dout <= 0;
        end else begin
            if (wr_ok) begin
                mem[wr_ptr] <= bus.din;
                wr_ptr <= wr_ptr + 1'b1;
            end
            if (rd_ok) begin
                bus.dout <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end
            case ({wr_ok, rd_ok})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end
endmodule

class fifo_transaction;
    rand bit wr_en;
    rand bit rd_en;
    rand bit [7:0] data;
    function new(bit w=0, bit r=0, bit [7:0] d=0);
        wr_en = w;
        rd_en = r;
        data = d;
    endfunction
endclass

class fifo_sample;
    logic wr_en, rd_en;
    logic [7:0] din, dout;
    logic full, empty;
endclass

class fifo_generator;
    mailbox #(fifo_transaction) gen2drv;
    function new(mailbox #(fifo_transaction) mbx);
        gen2drv = mbx;
    endfunction
    task send_directed(bit w, bit r, bit [7:0] d=0);
        fifo_transaction tr;
        tr = new(w, r, d);
        gen2drv.put(tr);
    endtask
    task run();
        fifo_transaction tr;
        $display("===== Directed Test =====");
        send_directed(0, 1);              // empty read
        send_directed(1, 1, 8'hA1);        // simultaneous at empty
        send_directed(0, 1);              // read A1
        send_directed(1, 0, 8'h11);
        send_directed(1, 0, 8'h22);
        send_directed(1, 0, 8'h33);
        send_directed(1, 0, 8'h44);        // full
        send_directed(1, 0, 8'hEE);        // overflow
        send_directed(1, 1, 8'hF0);        // simultaneous at full
        send_directed(1, 1, 8'h55);        // simultaneous at partial
        send_directed(1, 0, 8'h66);
        repeat (4) send_directed(0, 1);   // drain
        send_directed(0, 1);              // underflow
        $display("===== Random Test =====");
        repeat (20) begin
            tr = new();
            if (!tr.randomize())
                $fatal(1, "Randomization failed");
            gen2drv.put(tr);
        end
        repeat (4) send_directed(0, 1);   // final drain
    endtask
endclass

class fifo_driver;
    virtual fifo_if.DRV vif;
    mailbox #(fifo_transaction) gen2drv;
    function new(virtual fifo_if.DRV v, mailbox #(fifo_transaction) mbx);
        vif = v;
        gen2drv = mbx;
    endfunction
    task run(int num);
        fifo_transaction tr;
        repeat (num) begin
            gen2drv.get(tr);
            @(vif.drv_cb);
            vif.drv_cb.wr_en <= tr.wr_en;
            vif.drv_cb.rd_en <= tr.rd_en;
            vif.drv_cb.din <= tr.data;
            $display("[%0t] DRV: wr=%b rd=%b din=%02h",
                     $time, tr.wr_en, tr.rd_en, tr.data);
        end
        @(vif.drv_cb);
        vif.drv_cb.wr_en <= 0;
        vif.drv_cb.rd_en <= 0;
        vif.drv_cb.din <= 0;
    endtask
endclass

class fifo_monitor;
    virtual fifo_if.MON vif;
    mailbox #(fifo_sample) mon2scb;
    function new(virtual fifo_if.MON v, mailbox #(fifo_sample) mbx);
        vif = v;
        mon2scb = mbx;
    endfunction
    task run(int num);
        fifo_sample s;
        repeat (num) begin
            @(vif.mon_cb);
            s = new();
            s.wr_en = vif.mon_cb.wr_en;
            s.rd_en = vif.mon_cb.rd_en;
            s.din = vif.mon_cb.din;
            s.dout = vif.mon_cb.dout;
            s.full = vif.mon_cb.full;
            s.empty = vif.mon_cb.empty;
            mon2scb.put(s);
        end
    endtask
endclass

class fifo_scoreboard;
    mailbox #(fifo_sample) mon2scb;
    logic [7:0] model[$];
    logic [7:0] expected_dout = 0;
    int total = 0, passed = 0, errors = 0;
    int write_count = 0, read_count = 0;
    int overflow_count = 0, underflow_count = 0, simultaneous_count = 0;

    function new(mailbox #(fifo_sample) mbx);
        mon2scb = mbx;
    endfunction
    task run(int num);
        fifo_sample s;
        bit take_wr, take_rd;
        bit expected_full, expected_empty;
        repeat (num) begin
            mon2scb.get(s);
            total++;
            if ($isunknown({s.wr_en, s.rd_en}))
                $fatal(1, "Unknown control signal");
            // Determine acceptance independently using PRE-operation state.
            take_wr = s.wr_en && (model.size() < 4);
            take_rd = s.rd_en && (model.size() > 0);
            if (s.wr_en && !take_wr) overflow_count++;
            if (s.rd_en && !take_rd) underflow_count++;
            if (take_wr && take_rd) simultaneous_count++;
            if (take_rd) begin
                expected_dout = model.pop_front();
                read_count++;
            end
            if (take_wr) begin
                if ($isunknown(s.din))
                    $fatal(1, "Unknown write data");
                model.push_back(s.din);
                write_count++;
            end
            expected_full = (model.size() == 4);
            expected_empty = (model.size() == 0);
            if ((s.dout !== expected_dout) ||
                (s.full !== expected_full) ||
                (s.empty !== expected_empty)) begin
                errors++;
                $display("[%0t] ERROR: dout=%02h exp=%02h",
                         $time, s.dout, expected_dout);
                $display("full=%b exp_full=%b empty=%b exp_empty=%b",
                         s.full, expected_full, s.empty, expected_empty);
            end else begin
                passed++;
                $display("[%0t] PASS: dout=%02h count=%0d full=%b empty=%b",
                         $time, s.dout, model.size(), s.full, s.empty);
            end
        end
        $display("===== Verification Summary =====");
        $display("Total checks       = %0d", total);
        $display("Passed             = %0d", passed);
        $display("Errors             = %0d", errors);
        $display("Accepted writes    = %0d", write_count);
        $display("Accepted reads     = %0d", read_count);
        $display("Blocked writes     = %0d", overflow_count);
        $display("Blocked reads      = %0d", underflow_count);
        $display("Simultaneous R/W   = %0d", simultaneous_count);
        $display("Remaining elements = %0d", model.size());
        if ((errors == 0) && (model.size() == 0))
            $display("FINAL RESULT: PASS");
        else
            $fatal(1, "FINAL RESULT: FAIL");
    endtask
endclass

class fifo_env;
    fifo_generator gen;
    fifo_driver drv;
    fifo_monitor mon;
    fifo_scoreboard scb;
    mailbox #(fifo_transaction) gen2drv;
    mailbox #(fifo_sample) mon2scb;
    function new(virtual fifo_if.DRV drv_vif, virtual fifo_if.MON mon_vif);
        gen2drv = new();
        mon2scb = new();
        gen = new(gen2drv);
        drv = new(drv_vif, gen2drv);
        mon = new(mon_vif, mon2scb);
        scb = new(mon2scb);
    endfunction
    task run(int num);
        fork
            gen.run();
            drv.run(num);
            mon.run(num);
            scb.run(num);
        join
    endtask
endclass

module tb;
    bit clk = 0;
    logic rst_n = 0;
    always #5 clk = ~clk;
    fifo_if intf(clk, rst_n);
    fifo_dut dut(intf);
    fifo_env env;
    localparam int NUM = 40;
    initial begin
        $timeformat(-9, 0, " ns", 8);
        $dumpfile("fifo.vcd");
        $dumpvars(0, tb);
        env = new(intf, intf);
        #17;
        rst_n = 1;
        env.run(NUM);
        #1;
        $finish;
    end
    initial begin
        #2000;
        $fatal(1, "Simulation timeout");
    end
endmodule

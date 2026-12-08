`timescale 1ns/1ps

interface demo_if(input logic clk, input logic rst_n);
    logic [7:0] data;
    logic valid;
    logic [7:0] q;
    logic q_valid;

    clocking drv_cb @(posedge clk);
        default input #1step output #0;
        output data;
        output valid;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #0;
        input data;
        input valid;
        input q;
        input q_valid;
    endclocking

    modport DUT (input clk, rst_n, data, valid, output q, q_valid);
    modport DRV (clocking drv_cb);
    modport MON (clocking mon_cb);
endinterface

module reg_dut(demo_if.DUT bus);
    always_ff @(posedge bus.clk or negedge bus.rst_n) begin
        if (!bus.rst_n) begin
            bus.q <= 0;
            bus.q_valid <= 0;
        end else begin
            bus.q_valid <= bus.valid;
            if (bus.valid)
                bus.q <= bus.data;
        end
    end
endmodule

class driver;
    virtual demo_if.DRV vif;

    function new(virtual demo_if.DRV v);
        this.vif = v;
    endfunction

    task send(bit [7:0] d);
        @(vif.drv_cb);
        vif.drv_cb.valid <= 1;
        vif.drv_cb.data <= d;
        $display("[%0t] Driver sends: %02h", $time, d);
    endtask

    task run();
        @(vif.drv_cb);
        vif.drv_cb.valid <= 0;
        vif.drv_cb.data <= 0;
        send(8'hA5);
        send(8'h5A);
        send(8'hFF);
        @(vif.drv_cb);
        vif.drv_cb.valid <= 0;
    endtask
endclass

class monitor;
    virtual demo_if.MON vif;

    function new(virtual demo_if.MON v);
        this.vif = v;
    endfunction

    task run();
        bit [7:0] expected[3];
        int count = 0;
        expected[0] = 8'hA5;
        expected[1] = 8'h5A;
        expected[2] = 8'hFF;

        repeat (5) begin
            @(vif.mon_cb);
            if (vif.mon_cb.q_valid === 1'b1) begin
                $display("[%0t] Monitor receives: %02h", $time, vif.mon_cb.q);
                if (count >= 3)
                    $fatal(1, "Unexpected extra data");
                if (vif.mon_cb.q !== expected[count])
                    $fatal(1, "Data mismatch");
                count++;
            end
        end
        if (count != 3)
            $fatal(1, "Missing data");
        $display("PASS: All three data values matched");
    endtask
endclass

module tb;
    bit clk = 0;
    logic rst_n;
    always #5 clk = ~clk;

    demo_if intf(clk, rst_n);
    reg_dut dut(intf);
    driver drv;
    monitor mon;

    initial begin
        rst_n = 0;
        #10;
        rst_n = 1;
    end

    initial begin
        $dumpfile("day6_input0.vcd");
        $dumpvars(0, tb);
        $timeformat(-9, 0, " ns", 8);
        drv = new(intf);
        mon = new(intf);
        fork
            drv.run();
            begin
                wait (rst_n == 1);
                mon.run();
            end
        join
        #1;
        $finish;
    end
endmodule

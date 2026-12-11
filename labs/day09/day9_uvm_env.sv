`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

// 1. Interface
interface my_if(input logic clk, input logic rst_n);
    logic [7:0] data;
    logic valid;
endinterface

// 2. DUT
module dut(
    input logic clk, input logic rst_n,
    input logic [7:0] rxd, input logic rx_dv,
    output logic [7:0] txd, output logic tx_en
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            txd <= 0;
            tx_en <= 0;
        end else begin
            tx_en <= rx_dv;
            if (rx_dv)
                txd <= rxd;
        end
    end
endmodule

// 3. Transaction
class my_transaction extends uvm_sequence_item;
    rand bit [7:0] data;
    `uvm_object_utils_begin(my_transaction)
        `uvm_field_int(data, UVM_ALL_ON)
    `uvm_object_utils_end
    function new(string name = "my_transaction");
        super.new(name);
    endfunction
endclass

// 4. Driver
class my_driver extends uvm_driver #(my_transaction);
    virtual my_if vif;
    `uvm_component_utils(my_driver)
    function new(string name = "my_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual my_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "Cannot get vif")
    endfunction
    task drive_one_pkt(my_transaction tr);
        @(posedge vif.clk);
        vif.data <= tr.data;
        vif.valid <= 1;
        `uvm_info("DRV", $sformatf("Send data = %02h", tr.data), UVM_LOW)
    endtask
    virtual task main_phase(uvm_phase phase);
        my_transaction tr;
        phase.raise_objection(this);
        vif.data <= 0;
        vif.valid <= 0;
        wait (vif.rst_n === 1'b1);
        repeat (8) begin
            tr = my_transaction::type_id::create("tr");
            if (!tr.randomize())
                `uvm_fatal("DRV", "Randomization failed")
            drive_one_pkt(tr);
        end
        @(posedge vif.clk);
        vif.valid <= 0;
        repeat (3) @(posedge vif.clk);
        phase.drop_objection(this);
    endtask
endclass

// 5. Monitor
class my_monitor extends uvm_monitor;
    virtual my_if vif;
    int received_count = 0;
    `uvm_component_utils(my_monitor)
    function new(string name = "my_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual my_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Cannot get vif")
    endfunction
    virtual task main_phase(uvm_phase phase);
        my_transaction tr;
        forever begin
            @(negedge vif.clk);
            if (vif.rst_n && vif.valid) begin
                if ($isunknown(vif.data))
                    `uvm_fatal("MON", "Unknown data detected")
                tr = my_transaction::type_id::create("tr");
                tr.data = vif.data;
                received_count++;
                `uvm_info("MON", $sformatf("Receive[%0d] data = %02h", received_count, tr.data), UVM_LOW)
            end
        end
    endtask
    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("MON", $sformatf("Total received = %0d", received_count), UVM_LOW)
        if (received_count != 8)
            `uvm_error("MON", "Unexpected transaction count")
    endfunction
endclass

// 6. Environment
class my_env extends uvm_env;
    my_driver drv;
    my_monitor mon;
    `uvm_component_utils(my_env)
    function new(string name = "my_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        drv = my_driver::type_id::create("drv", this);
        mon = my_monitor::type_id::create("mon", this);
    endfunction
endclass

// 7. Test (minimal entry; detailed treatment in Day 12)
class my_test extends uvm_test;
    my_env env;
    `uvm_component_utils(my_test)
    function new(string name = "my_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = my_env::type_id::create("env", this);
    endfunction
    virtual function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction
endclass

// 8. Top Testbench
module top_tb;
    bit clk = 0;
    logic rst_n = 0;
    always #5 clk = ~clk;
    my_if input_if(clk, rst_n);
    my_if output_if(clk, rst_n);
    dut my_dut(
        .clk(clk), .rst_n(rst_n),
        .rxd(input_if.data), .rx_dv(input_if.valid),
        .txd(output_if.data), .tx_en(output_if.valid)
    );
    initial begin
        #12;
        rst_n = 1;
    end
    initial begin
        $timeformat(-9, 0, " ns", 8);
        $dumpfile("day9.vcd");
        $dumpvars(0, top_tb);
        uvm_config_db#(virtual my_if)::set(
            null,
            "uvm_test_top.env.drv",
            "vif",
            input_if
        );
        uvm_config_db#(virtual my_if)::set(
            null,
            "uvm_test_top.env.mon",
            "vif",
            output_if
        );
        run_test("my_test");
    end
    initial begin
        #1000;
        $fatal(1, "Simulation timeout");
    end
endmodule

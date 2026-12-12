`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

interface my_if(input logic clk, input logic rst_n);
    logic [7:0] data;
    logic valid;
endinterface

module dut(
    input logic clk, input logic rst_n,
    input logic [7:0] rxd, input logic rx_dv,
    output logic [7:0] txd, output logic tx_en
);
    int accepted_count;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            txd <= 0;
            tx_en <= 0;
            accepted_count <= 0;
        end else begin
            tx_en <= rx_dv;
            if (rx_dv) begin
                accepted_count <= accepted_count + 1;
`ifdef DUT_BUG
                txd <= rxd ^ 8'h01;
`else
                txd <= rxd;
`endif
`ifdef DROP_LAST
                if (accepted_count == 7)
                    tx_en <= 0;
`endif
            end
        end
    end
endmodule

class my_transaction extends uvm_sequence_item;
    rand bit [7:0] data;
    `uvm_object_utils_begin(my_transaction)
        `uvm_field_int(data, UVM_ALL_ON)
    `uvm_object_utils_end
    function new(string name = "my_transaction");
        super.new(name);
    endfunction
endclass

class my_sequence extends uvm_sequence #(my_transaction);
    `uvm_object_utils(my_sequence)
    function new(string name = "my_sequence");
        super.new(name);
    endfunction
    virtual task body();
        my_transaction tr;
        string pattern;
        if (!$value$plusargs("PATTERN=%s", pattern))
            pattern = "random";
        `uvm_info("SEQ", $sformatf("Pattern mode = %s", pattern), UVM_LOW)
        for (int i = 0; i < 8; i++) begin
            tr = my_transaction::type_id::create("tr");
            `uvm_info("SEQ", $sformatf("[%0d] Request grant", i+1), UVM_LOW)
            start_item(tr);
            `uvm_info("SEQ", $sformatf("[%0d] Grant received", i+1), UVM_LOW)
            case (pattern)
                "random": begin
                    if (!tr.randomize())
                        `uvm_fatal("SEQ", "Randomization failed")
                end
                "zero": tr.data = 8'h00;
                "ones": tr.data = 8'hFF;
                "alternate": tr.data = (i % 2 == 0) ? 8'hAA : 8'h55;
                default: `uvm_fatal("SEQ", $sformatf("Unknown pattern: %s", pattern))
            endcase
            `uvm_info("SEQ", $sformatf("[%0d] Submit data=%02h", i+1, tr.data), UVM_LOW)
            finish_item(tr);
            `uvm_info("SEQ", $sformatf("[%0d] finish_item returned", i+1), UVM_LOW)
        end
    endtask
endclass

class my_sequencer extends uvm_sequencer #(my_transaction);
    `uvm_component_utils(my_sequencer)
    function new(string name = "my_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction
endclass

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
        int count = 0;
        vif.data <= 0;
        vif.valid <= 0;
        wait (vif.rst_n === 1'b1);
        forever begin
            `uvm_info("DRV", "Waiting for next item", UVM_LOW)
            seq_item_port.get_next_item(req);
            count++;
            `uvm_info("DRV", $sformatf("[%0d] Got item data=%02h", count, req.data), UVM_LOW)
            drive_one_pkt(req);
            @(posedge vif.clk);
            vif.valid <= 0;
            `uvm_info("DRV", $sformatf("[%0d] Calling item_done", count), UVM_LOW)
            seq_item_port.item_done();
        end
    endtask
endclass

class my_monitor extends uvm_monitor;
    virtual my_if vif;
    uvm_analysis_port #(my_transaction) ap;
    int received_count = 0;
    `uvm_component_utils(my_monitor)
    function new(string name = "my_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual my_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Cannot get vif")
        ap = new("ap", this);
    endfunction
    virtual task main_phase(uvm_phase phase);
        my_transaction tr;
        forever begin
            @(negedge vif.clk);
            if (vif.rst_n === 1'b1) begin
                if ($isunknown(vif.valid))
                    `uvm_fatal("MON", "Unknown valid")
                if (vif.valid) begin
                    if ($isunknown(vif.data))
                        `uvm_fatal("MON", "Unknown data")
                    tr = my_transaction::type_id::create("tr");
                    tr.data = vif.data;
                    received_count++;
                    `uvm_info("MON", $sformatf("Receive[%0d] data = %02h", received_count, tr.data), UVM_LOW)
                    ap.write(tr);
                end
            end
        end
    endtask
    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("MON", $sformatf("Total received = %0d", received_count), UVM_LOW)
    endfunction
endclass

class my_agent extends uvm_agent;
    my_driver drv;
    my_monitor mon;
    my_sequencer sqr;
    uvm_analysis_port #(my_transaction) ap;
    `uvm_component_utils(my_agent)
    function new(string name = "my_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (get_is_active() == UVM_ACTIVE) begin
            drv = my_driver::type_id::create("drv", this);
            sqr = my_sequencer::type_id::create("sqr", this);
        end
        mon = my_monitor::type_id::create("mon", this);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        mon.ap.connect(ap);
        if (get_is_active() == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction
endclass

class my_model extends uvm_component;
    uvm_blocking_get_port #(my_transaction) port;
    uvm_analysis_port #(my_transaction) ap;
    `uvm_component_utils(my_model)
    function new(string name = "my_model", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        port = new("port", this);
        ap = new("ap", this);
    endfunction
    virtual task main_phase(uvm_phase phase);
        my_transaction input_tr;
        my_transaction expect_tr;
        forever begin
            port.get(input_tr);
            expect_tr = my_transaction::type_id::create("expect_tr");
            // Golden reference: identity mapping
            expect_tr.copy(input_tr);
            `uvm_info("MDL", $sformatf("Expected data = %02h", expect_tr.data), UVM_LOW)
            ap.write(expect_tr);
        end
    endtask
endclass

class my_scoreboard extends uvm_scoreboard;
    uvm_blocking_get_port #(my_transaction) exp_port;
    uvm_blocking_get_port #(my_transaction) act_port;
    int pass_count = 0;
    int fail_count = 0;
    int compare_count = 0;
    bit pending_expected = 0;
    `uvm_component_utils(my_scoreboard)
    function new(string name = "my_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        exp_port = new("exp_port", this);
        act_port = new("act_port", this);
    endfunction
    virtual task main_phase(uvm_phase phase);
        my_transaction expect_tr;
        my_transaction actual_tr;
        forever begin
            exp_port.get(expect_tr);
            pending_expected = 1;
            act_port.get(actual_tr);
            pending_expected = 0;
            compare_count++;
            if (actual_tr.compare(expect_tr)) begin
                pass_count++;
                `uvm_info("SCB", $sformatf("PASS[%0d] exp=%02h act=%02h", compare_count, expect_tr.data, actual_tr.data), UVM_LOW)
            end else begin
                fail_count++;
                `uvm_error("SCB", $sformatf("FAIL[%0d] exp=%02h act=%02h", compare_count, expect_tr.data, actual_tr.data))
            end
        end
    endtask
    virtual function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        if (compare_count != 8)
            `uvm_error("SCB", $sformatf("Expected 8 comparisons, actual=%0d", compare_count))
        if (pending_expected)
            `uvm_error("SCB", "Expected transaction has no actual match")
    endfunction
    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCB", $sformatf("Compared=%0d PASS=%0d FAIL=%0d", compare_count, pass_count, fail_count), UVM_LOW)
    endfunction
endclass

class my_env extends uvm_env;
    my_agent i_agt;
    my_agent o_agt;
    my_model mdl;
    my_scoreboard scb;
    uvm_tlm_analysis_fifo #(my_transaction) agt_mdl_fifo;
    uvm_tlm_analysis_fifo #(my_transaction) mdl_scb_fifo;
    uvm_tlm_analysis_fifo #(my_transaction) agt_scb_fifo;
    `uvm_component_utils(my_env)
    function new(string name = "my_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        i_agt = my_agent::type_id::create("i_agt", this);
        o_agt = my_agent::type_id::create("o_agt", this);
        i_agt.is_active = UVM_ACTIVE;
        o_agt.is_active = UVM_PASSIVE;
        mdl = my_model::type_id::create("mdl", this);
        scb = my_scoreboard::type_id::create("scb", this);
        agt_mdl_fifo = new("agt_mdl_fifo", this);
        mdl_scb_fifo = new("mdl_scb_fifo", this);
        agt_scb_fifo = new("agt_scb_fifo", this);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        i_agt.ap.connect(agt_mdl_fifo.analysis_export);
        mdl.port.connect(agt_mdl_fifo.blocking_get_export);
        mdl.ap.connect(mdl_scb_fifo.analysis_export);
        scb.exp_port.connect(mdl_scb_fifo.blocking_get_export);
        o_agt.ap.connect(agt_scb_fifo.analysis_export);
        scb.act_port.connect(agt_scb_fifo.blocking_get_export);
    endfunction
    virtual function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        if (agt_mdl_fifo.used() != 0 ||
            mdl_scb_fifo.used() != 0 ||
            agt_scb_fifo.used() != 0)
            `uvm_error("ENV", $sformatf("Remaining FIFO entries: input=%0d exp=%0d act=%0d", agt_mdl_fifo.used(), mdl_scb_fifo.used(), agt_scb_fifo.used()))
    endfunction
endclass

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
    virtual task main_phase(uvm_phase phase);
        my_sequence seq;
        phase.raise_objection(this);
        seq = my_sequence::type_id::create("seq");
        `uvm_info("TEST", "Sequence start", UVM_LOW)
        seq.start(env.i_agt.sqr);
        `uvm_info("TEST", "Sequence finished", UVM_LOW)
        #40;
        `uvm_info("TEST", "Drop objection", UVM_LOW)
        phase.drop_objection(this);
    endtask
endclass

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
        $dumpfile("day11.vcd");
        $dumpvars(0, top_tb);
        uvm_config_db#(virtual my_if)::set(null, "uvm_test_top.env.i_agt.drv", "vif", input_if);
        uvm_config_db#(virtual my_if)::set(null, "uvm_test_top.env.i_agt.mon", "vif", input_if);
        if ($test$plusargs("WRONG_MON_IF")) begin
            uvm_config_db#(virtual my_if)::set(null, "uvm_test_top.env.o_agt.mon", "vif", input_if);
        end
        run_test("my_test");
    end
    initial begin
        #1000;
        $fatal(1, "Simulation timeout");
    end
endmodule

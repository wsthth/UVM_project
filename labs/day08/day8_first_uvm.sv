timescale 7ns/1ps

\`include "uvm_macros.svh"

import uvm_pkg::*;

 
// ====================================
// 1. Interface
// ====================================

interface my_if(
    input logic clk,
    input logic rst_n
);

    logic [7:0] data;
    logic valid;

endinterface


// ====================================
// 2. DUT
// ====================================

module dut(
    input  logic clk,
    input  logic rst_n,

    input  logic [7:0] rxd,
    input  logic rx_dv,

    output logic [7:0] txd,
    output logic tx_en
);

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            txd   <= 0;
            tx_en <= 0;

        end
        else begin

            tx_en <= rx_dv;

            if (rx_dv)
                txd <= rxd;

        end

    end

endmodule


// ====================================
// 3. UVM Driver
// ====================================

class my_driver extends uvm_driver;

    // Virtual interface
    virtual my_if vif;

    // Factory registration
    \`uvm_component_utils(my_driver)


    // Constructor
    function new(
        string name = "my_driver",
        uvm_component parent = null
    );

        super.new(name, parent);

        \`uvm_info("DRV",
                  "Constructor is called",
                  UVM_LOW)

    endfunction


    // Build phase
    virtual function void build_phase(
        uvm_phase phase
    );

        super.build_phase(phase);

        \`uvm_info("DRV",
                  "Build phase is called",
                  UVM_LOW)

        if (!uvm_config_db#(virtual my_if)::get(
            this, "", "vif", vif
        )) begin

            \`uvm_fatal("DRV",
                       "Cannot get virtual interface")

        end

        \`uvm_info("DRV",
                  "Virtual interface configured",
                  UVM_LOW)

    endfunction


    // Main phase
    virtual task main_phase(uvm_phase phase);

        bit [7:0] d;

        phase.raise_objection(this);

        \`uvm_info("DRV",
                  "Main phase is called",
                  UVM_LOW)

        vif.data  <= 0;
        vif.valid <= 0;

        // Wait for reset release
        wait (vif.rst_n === 1'b1);

        // Drive eight random bytes
        for (int i = 0; i < 8; i++) begin

            @(posedge vif.clk);

            d = $urandom_range(255, 0);

            vif.data  <= d;
            vif.valid <= 1;

            \`uvm_info(
                "DRV",
                $sformatf(
                    "Send[%0d] data=%02h",
                    i, d
                ),
                UVM_LOW
            )

            \`uvm_info(
                "DEBUG",
                "Detailed driver information",
                UVM_HIGH
            )

        end

        // Stop driving valid
        @(posedge vif.clk);

        vif.valid <= 0;

        // Wait for DUT output to settle
        @(posedge vif.clk);
        #1;

        \`uvm_info("DRV",
                  "Driver finished",
                  UVM_LOW)

        phase.drop_objection(this);

    endtask

endclass


// ====================================
// 4. Top Testbench
// ====================================

module top_tb;

    bit clk = 0;

    logic rst_n = 0;

    always #5 clk = ~clk;


    // Interface instances
    my_if input_if(clk, rst_n);
    my_if output_if(clk, rst_n);


    // DUT instance
    dut my_dut(
        .clk   (clk),
        .rst_n (rst_n),

        .rxd   (input_if.data),
        .rx_dv (input_if.valid),

        .txd   (output_if.data),
        .tx_en (output_if.valid)
    );


    // Reset
    initial begin

        #12;

        rst_n = 1;

    end


    // UVM configuration and startup
    initial begin

        $timeformat(-9, 0, " ns", 8);

        $dumpfile("day8.vcd");
        $dumpvars(0, top_tb);

        uvm_config_db#(virtual my_if)::set(
            null,
            "uvm_test_top",
            "vif",
            input_if
        );

        run_test("my_driver");

    end


    // Simulation watchdog
    initial begin

        #1000;

        $fatal(1, "Simulation timeout");

    end

endmodule

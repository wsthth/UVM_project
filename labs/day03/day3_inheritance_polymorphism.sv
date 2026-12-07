class packet;

    bit [31:0] addr;

    // Parent class constructor
    function new(bit [31:0] a = 0);
        addr = a;
        $display("packet constructor: addr=%08h", addr);
    endfunction

    // Virtual method
    virtual function void show();
        $display("packet::show addr=%08h", addr);
    endfunction

endclass


class eth_packet extends packet;

    bit [15:0] ether_type;

    // Child class constructor
    function new(bit [31:0] a = 0,
                 bit [15:0] t = 0);

        super.new(a);
        ether_type = t;

        $display("eth_packet constructor: ether_type=%04h",
                 ether_type);
    endfunction

    // Override parent method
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

class packet;

    bit [31:0] addr;
    bit [31:0] data;

    // Constructor
    function new(bit [31:0] a = 0,
                 bit [31:0] d = 0);
        addr = a;
        data = d;
        $display("Constructor called");
    endfunction

    // Display method
    function void show(string tag);
        $display("%s: addr=%08h data=%08h",
                 tag, addr, data);
    endfunction

endclass


module tb;

    packet pkt1;
    packet pkt2;

    initial begin

        // Check initial handle
        if (pkt1 == null)
            $display("pkt1 is null");

        // Create object
        pkt1 = new(32'h1000, 32'hA5);
        pkt1.show("pkt1");

        // Handle assignment: pkt2 and pkt1 refer to the same object
        pkt2 = pkt1;

        // Modify the shared object through pkt2
        pkt2.data = 32'h5A;

        pkt1.show("pkt1 after pkt2 update");
        pkt2.show("pkt2");

        $finish;
    end

endmodule

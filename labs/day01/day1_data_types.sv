\`timescale 1ns/1ps

module day1_data_types;

    // logic: 4-state variable; wire: net driven by continuous assignment
    logic [7:0] src;
    wire  [7:0] wire_view;
    assign wire_view = src;

    // Fixed-size unpacked array: 4 elements, 8 bits per element
    logic [7:0] fixed_array [0:3];

    // Dynamic array
    byte unsigned dynamic_array[];

    // Queue
    byte unsigned data_q[$];

    // Associative array: address key -> byte data
    byte unsigned mem_by_addr[int unsigned];

    int unsigned addr;
    byte unsigned popped;

    initial begin
        $display("===== Day 1: SystemVerilog data types =====");

        // 1. logic and wire
        src = 8'hA5;
        #1;
        $display("logic src = %02h, wire_view = %02h", src, wire_view);

        src = 8'hx;
        #1;
        $display("after src=X: logic src = %b, wire_view = %b", src, wire_view);

        // 2. Fixed-size array
        foreach (fixed_array[i]) begin
            fixed_array[i] = 8'h10 + i;
            $display("fixed_array[%0d] = %02h", i, fixed_array[i]);
        end

        // 3. Dynamic array: allocate 4 elements before use
        dynamic_array = new[4];
        foreach (dynamic_array[i]) begin
            dynamic_array[i] = 8'h20 + i;
            $display("dynamic_array[%0d] = %02h", i, dynamic_array[i]);
        end

        // 4. Queue: collect bytes and remove the oldest byte
        data_q.push_back(8'hAA);
        data_q.push_back(8'hBB);
        data_q.push_back(8'hCC);
        $display("queue size before pop = %0d", data_q.size());

        popped = data_q.pop_front();
        $display("pop_front = %02h", popped);
        $display("queue size after pop = %0d", data_q.size());

        // Copy remaining queue data into a dynamic array
        dynamic_array = new[data_q.size()];
        foreach (data_q[i])
            dynamic_array[i] = data_q[i];

        foreach (dynamic_array[i])
            $display("copied dynamic_array[%0d] = %02h", i, dynamic_array[i]);

        // 5. Associative array (extension topic)
        mem_by_addr[32'h1000] = 8'h5A;
        mem_by_addr[32'h2000] = 8'hA5;

        addr = 32'h1000;
        if (mem_by_addr.exists(addr))
            $display("mem_by_addr[%04h] = %02h", addr, mem_by_addr[addr]);

        $display("associative array entries = %0d", mem_by_addr.num());

        $display("===== Simulation finished =====");
        $finish;
    end

endmodule

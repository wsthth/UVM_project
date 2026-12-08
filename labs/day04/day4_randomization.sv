class day4_transaction;

    // 普通随机变量
    rand bit [7:0] addr;
    rand bit [7:0] data;

    // 循环随机变量
    randc bit [1:0] mode;

    // 随机化后计算的变量（示例异或值，不是真正的 CRC）
    bit [7:0] crc;

    constraint addr_cons {
        addr inside {[10:20]};
    }

    constraint data_cons {
        data == addr * 2;
    }

    function void post_randomize();
        crc = addr ^ data;
    endfunction

endclass

module tb;

    day4_transaction tr;

    initial begin
        tr = new();

        repeat (8) begin
            if (!tr.randomize())
                $fatal(1, "Randomization failed");

            $display(
                "addr=%0d data=%0d mode=%b crc=%h",
                tr.addr, tr.data, tr.mode, tr.crc
            );
        end

        $finish;
    end

endmodule

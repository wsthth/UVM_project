`timescale 1ns/1ps
class transaction;
    rand bit [7:0] data;
    constraint data_cons {
        data inside {[10:20]};
    }
endclass

module tb;
    mailbox #(transaction) mbx;
    event done;
    semaphore sem;

    task automatic generator();
        transaction tr;
        repeat (3) begin
            #5;
            tr = new();
            if (!tr.randomize())
                $fatal(1, "Randomization failed");
            mbx.put(tr);
            $display("[%0t] Generator: data=%0d", $time, tr.data);
        end
    endtask

    task automatic driver();
        transaction tr;
        repeat (3) begin
            mbx.get(tr);
            $display("[%0t] Driver: data=%0d", $time, tr.data);
            #10;
        end
    endtask

    initial begin
        $timeformat(-9, 0, " ns", 8);
        mbx = new();
        sem = new(1);

        $display("===== Mailbox test =====");
        fork
            generator();
            driver();
        join

        $display("===== Event test =====");
        fork
            begin
                #5;
                $display("[%0t] Trigger event", $time);
                -> done;
            end
            begin
                @done;
                $display("[%0t] Event received", $time);
            end
        join

        $display("===== Semaphore test =====");
        fork
            begin
                sem.get(1);
                $display("[%0t] A gets key", $time);
                #10;
                sem.put(1);
                $display("[%0t] A releases key", $time);
            end
            begin
                #1;
                sem.get(1);
                $display("[%0t] B gets key", $time);
                #10;
                sem.put(1);
                $display("[%0t] B releases key", $time);
            end
        join

        $display("[%0t] Simulation finished", $time);
        $finish;
    end
endmodule

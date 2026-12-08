`timescale 1ns/1ps
// Optional extension; expected output only, not yet run by learner.
module tb;
    int a = 10;
    int b = 20;

    initial begin
        #10;
        a <= b;
        b <= a;
        $display("Active: a=%0d b=%0d time=%0t", a, b, $time);
        $strobe("Postponed: a=%0d b=%0d time=%0t", a, b, $time);
        #1;
        $finish;
    end
endmodule

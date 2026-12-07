class payload;

    int data;

    function new(int d = 0);
        data = d;
    endfunction

endclass


class transaction;

    int id;
    payload pl;

    function new(int i = 0);
        id = i;
        pl = null;
    endfunction

    // Shallow Copy
    function void shallow_copy(transaction src);

        if (src == null)
            $fatal(1, "Source is null");

        id = src.id;

        // Copy the handle, not the payload object
        pl = src.pl;

    endfunction

    // Deep Copy
    function void deep_copy(transaction src);

        if (src == null)
            $fatal(1, "Source is null");

        id = src.id;

        if (src.pl == null)
            pl = null;
        else
            pl = new(src.pl.data);

    endfunction

endclass


module tb;

    transaction tr1;
    transaction tr_shallow;
    transaction tr_deep;

    initial begin

        // Create original transaction
        tr1 = new(1);
        tr1.pl = new(100);

        // Create destination transactions
        tr_shallow = new();
        tr_deep = new();

        // Perform copies
        tr_shallow.shallow_copy(tr1);
        tr_deep.deep_copy(tr1);

        $display("===== Before Modification =====");

        $display("tr1 payload = %0d", tr1.pl.data);
        $display("shallow payload = %0d", tr_shallow.pl.data);
        $display("deep payload = %0d", tr_deep.pl.data);

        $display("shallow shared = %0b",
                 tr1.pl == tr_shallow.pl);

        $display("deep shared = %0b",
                 tr1.pl == tr_deep.pl);

        // Modify original payload
        tr1.pl.data = 200;

        $display("===== After Modification =====");

        $display("tr1 payload = %0d", tr1.pl.data);
        $display("shallow payload = %0d", tr_shallow.pl.data);
        $display("deep payload = %0d", tr_deep.pl.data);

        $finish;

    end

endmodule

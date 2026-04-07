class router_seq extends uvm_sequence #(router_pkt);

    uvm_object_utils(router_seq)

    function new(string name = "router_seq");
        super.new(name);
    endfunction

    task body();
        router_pkt pkt;
        uvm_do(pkt)
    endtask

endclass

class router_gen_seq extends uvm_sequence #(router_pkt);

    rand int num_packets;

    uvm_object_utils(router_gen_seq)

    constraint c_num { num_packets inside {[5:20]}; }

    function new(string name = "router_gen_seq");
        super.new(name);
    endfunction

    task body();
        router_pkt pkt;
        repeat (num_packets) begin
            uvm_do(pkt)
        end
    endtask

endclass

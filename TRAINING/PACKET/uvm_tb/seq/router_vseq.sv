class router_vseq extends uvm_sequence;

    uvm_object_utils(router_vseq)
    uvm_declare_p_sequencer(router_vseqr)

    function new(string name = "router_vseq");
        super.new(name);
    endfunction

    task body();
        router_gen_seq gen_seq;
        gen_seq = router_gen_seq::type_id::create("gen_seq");
        gen_seq.start(p_sequencer.seqr);
    endtask

endclass

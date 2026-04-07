class router_vseqr extends uvm_sequencer;

    router_sequencer seqr;

    uvm_component_utils(router_vseqr)

    function new(string name = "router_vseqr", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

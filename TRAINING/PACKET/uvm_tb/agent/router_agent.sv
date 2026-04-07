class router_agent extends uvm_agent;

    uvm_component_utils(router_agent)

    router_sequencer seqr;
    router_driver    drv;
    router_in_monitor mon_in;

    function new(string name = "router_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        seqr = router_sequencer::type_id::create("seqr", this);
        drv  = router_driver::type_id::create("drv", this);
        mon_in = router_in_monitor::type_id::create("mon_in", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        drv.seq_item_port.connect(seqr.seq_item_export);
    endfunction

endclass

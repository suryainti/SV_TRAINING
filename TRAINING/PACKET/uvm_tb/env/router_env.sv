class router_env extends uvm_env;

    uvm_component_utils(router_env)

    router_agent agent;
    router_vseqr vseqr;
    router_scoreboard scb;
    router_cov cov;
    router_out_monitor out_mon[4];

    function new(string name = "router_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        agent = router_agent::type_id::create("agent", this);
        vseqr = router_vseqr::type_id::create("vseqr", this);
        scb = router_scoreboard::type_id::create("scb", this);
        cov = router_cov::type_id::create("cov", this);

        foreach (out_mon[i]) begin
            out_mon[i] = router_out_monitor::type_id::create(("out_mon%0d", i), this);
            uvm_config_db#(int)::set(this, ("out_mon%0d", i), "port_id", i);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.mon_in.ap.connect(scb.exp_in);
        agent.mon_in.ap.connect(cov.analysis_export);

        foreach (out_mon[i])
            out_mon[i].ap.connect(scb.exp_out[i]);

        vseqr.seqr = agent.seqr;
    endfunction

endclass

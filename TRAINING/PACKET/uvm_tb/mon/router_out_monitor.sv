class router_out_monitor extends uvm_monitor;

    uvm_component_utils(router_out_monitor)

    virtual router_if vif;
    uvm_analysis_port #(router_pkt) ap;

    int port_id;

    function new(string name = "router_out_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual router_if)::get(this, "", "vif", vif))
            uvm_fatal("NOVIF", "Virtual interface not set for output monitor")
        if (!uvm_config_db#(int)::get(this, "", "port_id", port_id))
            uvm_fatal("NOPORT", "port_id not set for output monitor")
    endfunction

    task run_phase(uvm_phase phase);
        router_pkt pkt;
        forever begin
            @(posedge vif.clk);
            if (vif.valid_out[port_id]) begin
                pkt = router_pkt::type_id::create(("pkt_p%0d", port_id));

                // First byte is payload[0]
                pkt.payload = new[1];
                pkt.payload[0] = vif.data_out[port_id];

                // Continue until last_out
                while (!vif.last_out[port_id]) begin
                    @(posedge vif.clk);
                    pkt.payload.push_back(vif.data_out[port_id]);
                end

                pkt.len = pkt.payload.size();
                pkt.src = 0; // unknown at output
                pkt.dst = port_id;
                pkt.post_randomize();

                ap.write(pkt);
            end
        end
    endtask

endclass

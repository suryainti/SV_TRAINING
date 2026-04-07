class router_in_monitor extends uvm_monitor;

    uvm_component_utils(router_in_monitor)

    virtual router_if vif;
    uvm_analysis_port #(router_pkt) ap;

    function new(string name = "router_in_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual router_if)::get(this, "", "vif", vif))
            uvm_fatal("NOVIF", "Virtual interface not set for input monitor")
    endfunction

    task run_phase(uvm_phase phase);
        router_pkt pkt;
        forever begin
            @(posedge vif.clk);
            if (vif.valid_in) begin
                pkt = router_pkt::type_id::create("pkt");

                // Header
                pkt.src = vif.data_in;
                @(posedge vif.clk);

                pkt.dst = vif.data_in;
                @(posedge vif.clk);

                pkt.len = vif.data_in;
                pkt.payload = new[pkt.len];
                @(posedge vif.clk);

                // Payload
                foreach (pkt.payload[i]) begin
                    pkt.payload[i] = vif.data_in;
                    @(posedge vif.clk);
                end

                pkt.post_randomize(); // compute CRC
                ap.write(pkt);
            end
        end
    endtask

endclass

class router_driver extends uvm_driver #(router_pkt);

    uvm_component_utils(router_driver)

    virtual router_if vif;

    function new(string name = "router_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual router_if)::get(this, "", "vif", vif))
            uvm_fatal("NOVIF", "Virtual interface not set for driver")
    endfunction

    task run_phase(uvm_phase phase);
        router_pkt pkt;
        forever begin
            seq_item_port.get_next_item(pkt);
            drive_packet(pkt);
            seq_item_port.item_done();
        end
    endtask

    task drive_packet(router_pkt pkt);
        // Drive header
        vif.valid_in <= 1;
        vif.data_in  <= pkt.src;
        vif.last_in  <= 0;
        @(posedge vif.clk);

        vif.data_in <= pkt.dst;
        @(posedge vif.clk);

        vif.data_in <= pkt.len;
        @(posedge vif.clk);

        // Drive payload
        foreach (pkt.payload[i]) begin
            vif.data_in <= pkt.payload[i];
            vif.last_in <= (i == pkt.len-1);
            @(posedge vif.clk);
        end

        // Idle
        vif.valid_in <= 0;
        vif.last_in  <= 0;
        @(posedge vif.clk);
    endtask

endclass

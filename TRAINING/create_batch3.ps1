$router_driver = @"
class router_driver extends uvm_driver #(router_pkt);

    `uvm_component_utils(router_driver)

    virtual router_if vif;

    function new(string name = "router_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual router_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for driver")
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
"@
Write-File "$root\uvm_tb\drv\router_driver.sv" $router_driver
$router_in_monitor = @"
class router_in_monitor extends uvm_monitor;

    `uvm_component_utils(router_in_monitor)

    virtual router_if vif;
    uvm_analysis_port #(router_pkt) ap;

    function new(string name = "router_in_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual router_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for input monitor")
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
"@
Write-File "$root\uvm_tb\mon\router_in_monitor.sv" $router_in_monitor
$router_out_monitor = @"
class router_out_monitor extends uvm_monitor;

    `uvm_component_utils(router_out_monitor)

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
            `uvm_fatal("NOVIF", "Virtual interface not set for output monitor")
        if (!uvm_config_db#(int)::get(this, "", "port_id", port_id))
            `uvm_fatal("NOPORT", "port_id not set for output monitor")
    endfunction

    task run_phase(uvm_phase phase);
        router_pkt pkt;
        forever begin
            @(posedge vif.clk);
            if (vif.valid_out[port_id]) begin
                pkt = router_pkt::type_id::create($sformatf("pkt_p%0d", port_id));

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
"@
Write-File "$root\uvm_tb\mon\router_out_monitor.sv" $router_out_monitor
$router_agent = @"
class router_agent extends uvm_agent;

    `uvm_component_utils(router_agent)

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
"@
Write-File "$root\uvm_tb\agent\router_agent.sv" $router_agent

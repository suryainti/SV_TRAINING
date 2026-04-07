$router_scoreboard = @"
class router_scoreboard extends uvm_component;

    `uvm_component_utils(router_scoreboard)

    uvm_analysis_export #(router_pkt) exp_in;
    uvm_analysis_export #(router_pkt) exp_out[4];

    mailbox #(router_pkt) in_mb;
    mailbox #(router_pkt) out_mb[4];

    function new(string name = "router_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        in_mb = new();
        foreach (out_mb[i]) out_mb[i] = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        exp_in = new("exp_in", this);
        foreach (exp_out[i]) exp_out[i] = new($sformatf("exp_out%0d", i), this);
    endfunction

    function void connect_phase(uvm_phase phase);
        exp_in.connect(new router_in_export(in_mb));
        foreach (exp_out[i]) exp_out[i].connect(new router_out_export(out_mb[i]));
    endfunction

    task run_phase(uvm_phase phase);
        router_pkt in_pkt;
        router_pkt out_pkt;

        forever begin
            in_mb.get(in_pkt);
            int port = in_pkt.dst[1:0];
            out_mb[port].get(out_pkt);

            if (in_pkt.len != out_pkt.len)
                `uvm_error("SCB", $sformatf("Length mismatch: IN=%0d OUT=%0d", in_pkt.len, out_pkt.len))

            foreach (in_pkt.payload[i]) begin
                if (in_pkt.payload[i] != out_pkt.payload[i])
                    `uvm_error("SCB", $sformatf("Payload mismatch at byte %0d", i))
            end
        end
    endtask

endclass


// ------------------------------
// Analysis exports → mailboxes
// ------------------------------
class router_in_export extends uvm_analysis_imp #(router_pkt, router_in_export);
    mailbox #(router_pkt) mb;
    function new(mailbox #(router_pkt) mb);
        this.mb = mb;
    endfunction
    function void write(router_pkt pkt);
        mb.put(pkt);
    endfunction
endclass

class router_out_export extends uvm_analysis_imp #(router_pkt, router_out_export);
    mailbox #(router_pkt) mb;
    function new(mailbox #(router_pkt) mb);
        this.mb = mb;
    endfunction
    function void write(router_pkt pkt);
        mb.put(pkt);
    endfunction
endclass
"@
Write-File "$root\uvm_tb\scb\router_scoreboard.sv" $router_scoreboard
$router_cov = @"
class router_cov extends uvm_subscriber #(router_pkt);

    `uvm_component_utils(router_cov)

    covergroup cg;
        coverpoint pkt.src { bins srcs[] = {[0:255]}; }
        coverpoint pkt.dst { bins dsts[] = {[0:3]}; }
        coverpoint pkt.len { bins lengths[] = {[1:32]}; }
        coverpoint pkt.payload.size() { bins sizes[] = {[1:32]}; }
    endgroup

    router_pkt pkt;

    function new(string name = "router_cov", uvm_component parent = null);
        super.new(name, parent);
        cg = new();
    endfunction

    function void write(router_pkt t);
        pkt = t;
        cg.sample();
    endfunction

endclass
"@
Write-File "$root\uvm_tb\cov\router_cov.sv" $router_cov
$router_env = @"
class router_env extends uvm_env;

    `uvm_component_utils(router_env)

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
            out_mon[i] = router_out_monitor::type_id::create($sformatf("out_mon%0d", i), this);
            uvm_config_db#(int)::set(this, $sformatf("out_mon%0d", i), "port_id", i);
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
"@
Write-File "$root\uvm_tb\env\router_env.sv" $router_env

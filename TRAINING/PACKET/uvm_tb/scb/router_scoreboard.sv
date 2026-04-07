class router_scoreboard extends uvm_component;

    uvm_component_utils(router_scoreboard)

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
        foreach (exp_out[i]) exp_out[i] = new(("exp_out%0d", i), this);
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
                uvm_error("SCB", ("Length mismatch: IN=%0d OUT=%0d", in_pkt.len, out_pkt.len))

            foreach (in_pkt.payload[i]) begin
                if (in_pkt.payload[i] != out_pkt.payload[i])
                    uvm_error("SCB", ("Payload mismatch at byte %0d", i))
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

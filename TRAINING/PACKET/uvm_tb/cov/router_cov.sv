class router_cov extends uvm_subscriber #(router_pkt);

    uvm_component_utils(router_cov)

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

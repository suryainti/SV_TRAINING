$router_pkt = @"
class router_pkt extends uvm_sequence_item;

    rand bit [7:0] src;
    rand bit [7:0] dst;
    rand bit [7:0] len;
    rand bit [7:0] payload[];

    bit [15:0] crc;

    `uvm_object_utils(router_pkt)

    function new(string name = "router_pkt");
        super.new(name);
    endfunction

    constraint c_len { len inside {[1:32]}; }
    constraint c_payload { payload.size() == len; }

    function void post_randomize();
        crc = crc_pkg::calc_crc(src, dst, len, payload);
    endfunction

    function string convert2string();
        return $sformatf("SRC=%0d DST=%0d LEN=%0d CRC=%0h", src, dst, len, crc);
    endfunction

endclass
"@
Write-File "$root\uvm_tb\pkt\router_pkt.sv" $router_pkt
$router_seq = @"
class router_seq extends uvm_sequence #(router_pkt);

    `uvm_object_utils(router_seq)

    function new(string name = "router_seq");
        super.new(name);
    endfunction

    task body();
        router_pkt pkt;
        `uvm_do(pkt)
    endtask

endclass
"@
Write-File "$root\uvm_tb\seq\router_seq.sv" $router_seq
$router_gen_seq = @"
class router_gen_seq extends uvm_sequence #(router_pkt);

    rand int num_packets;

    `uvm_object_utils(router_gen_seq)

    constraint c_num { num_packets inside {[5:20]}; }

    function new(string name = "router_gen_seq");
        super.new(name);
    endfunction

    task body();
        router_pkt pkt;
        repeat (num_packets) begin
            `uvm_do(pkt)
        end
    endtask

endclass
"@
Write-File "$root\uvm_tb\seq\router_gen_seq.sv" $router_gen_seq
$router_vseq = @"
class router_vseq extends uvm_sequence;

    `uvm_object_utils(router_vseq)
    `uvm_declare_p_sequencer(router_vseqr)

    function new(string name = "router_vseq");
        super.new(name);
    endfunction

    task body();
        router_gen_seq gen_seq;
        gen_seq = router_gen_seq::type_id::create("gen_seq");
        gen_seq.start(p_sequencer.seqr);
    endtask

endclass
"@
Write-File "$root\uvm_tb\seq\router_vseq.sv" $router_vseq
$router_sequencer = @"
class router_sequencer extends uvm_sequencer #(router_pkt);

    `uvm_component_utils(router_sequencer)

    function new(string name = "router_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass
"@
Write-File "$root\uvm_tb\seqr\router_sequencer.sv" $router_sequencer
$router_vseqr = @"
class router_vseqr extends uvm_sequencer;

    router_sequencer seqr;

    `uvm_component_utils(router_vseqr)

    function new(string name = "router_vseqr", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass
"@
Write-File "$root\uvm_tb\seqr\router_vseqr.sv" $router_vseqr
class router_pkt extends uvm_sequence_item;

    rand bit [7:0] src;
    rand bit [7:0] dst;
    rand bit [7:0] len;
    rand bit [7:0] payload[];

    bit [15:0] crc;

    uvm_object_utils(router_pkt)

    function new(string name = "router_pkt");
        super.new(name);
    endfunction

    constraint c_len { len inside {[1:32]}; }
    constraint c_payload { payload.size() == len; }

    function void post_randomize();
        crc = crc_pkg::calc_crc(src, dst, len, payload);
    endfunction

    function string convert2string();
        return ("SRC=%0d DST=%0d LEN=%0d CRC=%0h", src, dst, len, crc);
    endfunction

endclass

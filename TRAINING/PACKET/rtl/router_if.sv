interface router_if(input bit clk);

    logic rst_n;

    // Input stream
    logic        valid_in;
    logic [7:0]  data_in;
    logic        last_in;

    // Output streams (4 ports)
    logic [3:0]        valid_out;
    logic [3:0][7:0]   data_out;
    logic [3:0]        last_out;

endinterface

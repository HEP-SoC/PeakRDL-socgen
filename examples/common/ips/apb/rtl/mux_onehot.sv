module mux_onehot #(
    parameter WIDTH = 32,
    parameter N = 2
) (
    input wire [WIDTH*N-1:0] data_i,
    output wire [WIDTH-1:0] data_o,
    input wire [N-1:0] sel_i
);
    // Credit https://www.eevblog.com/forum/microcontrollers/simplify-verilog-code-(bus-mux)/
    /* verilator lint_off UNOPTFLAT */
    wire [N*WIDTH-1:0] repl;
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : gen_data_mux
            if (0 == i) begin : gen_init
                assign repl[0+:WIDTH] = {(WIDTH) {sel_i[i]}} & data_i[0+:WIDTH];
            end else begin : gen_others
                assign repl[i*WIDTH+:WIDTH] = repl[(i-1)*WIDTH+:WIDTH] | {(WIDTH) {sel_i[i]}} & data_i[i*WIDTH+:WIDTH];
            end
        end
    endgenerate
    /* verilator lint_on UNOPTFLAT */
    assign data_o = repl[(N-1)*WIDTH+:WIDTH];

endmodule

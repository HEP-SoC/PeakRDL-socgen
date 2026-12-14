module apb_interconnect #(
    parameter N_MST_PORTS = 3,
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32,
    parameter [N_MST_PORTS*2*ADDR_WIDTH-1:0] MEM_MAP = {32'h0000_0000, 32'h0000_1FFF, 32'h0000_2000, 32'h0000_3FFF, 32'h0000_4000, 32'h0000_9FFF},

    parameter PSTRB_WIDTH = (DATA_WIDTH - 1) / 8 + 1  // 4 bits for 32 data
) (
    // SLAVE PORT
    input  wire                   s_penable_i,
    input  wire                   s_pwrite_i,
    input  wire [ ADDR_WIDTH-1:0] s_paddr_i,
    input  wire                   s_psel_i,
    input  wire [ DATA_WIDTH-1:0] s_pwdata_i,
    input  wire [PSTRB_WIDTH-1:0] s_pstrb_i,
    output wire [ DATA_WIDTH-1:0] s_prdata_o,
    output wire                   s_pready_o,
    output wire                   s_pslverr_o,

    // MASTER PORTS
    output wire                              m_penable_o,
    output wire                              m_pwrite_o,
    output wire [            ADDR_WIDTH-1:0] m_paddr_o,
    output reg  [           N_MST_PORTS-1:0] m_psel_o,
    output wire [            DATA_WIDTH-1:0] m_pwdata_o,
    output wire [           PSTRB_WIDTH-1:0] m_pstrb_o,
    input  wire [DATA_WIDTH*N_MST_PORTS-1:0] m_prdata_i,
    input  wire [           N_MST_PORTS-1:0] m_pready_i,
    input  wire [           N_MST_PORTS-1:0] m_pslverr_i
);

    logic [N_MST_PORTS-1:0] psel;

    integer j;
    always_comb begin : match_address
        psel = {N_MST_PORTS{1'b0}};
        // generate the select signal based on the supplied address
        for (j = 0; j < N_MST_PORTS; j = j + 1) begin
            psel[j] = s_psel_i && (s_paddr_i >= MEM_MAP[(N_MST_PORTS*2-2*j)*ADDR_WIDTH-1-:ADDR_WIDTH] && s_paddr_i <= MEM_MAP[(N_MST_PORTS*2-1-2*j)*ADDR_WIDTH-1-:ADDR_WIDTH]);
        end
    end

    // Parametrizable N:1 mux
    mux_onehot #(
        .WIDTH(DATA_WIDTH),
        .N(N_MST_PORTS)
    ) mux_prdata (
        .data_i(m_prdata_i),
        .data_o(s_prdata_o),
        .sel_i (psel)
    );

    assign m_psel_o    = psel;
    assign s_pready_o  = |(m_pready_i & psel);
    assign s_pslverr_o = |(m_pslverr_i & psel);
    assign m_penable_o = s_penable_i;
    assign m_pwrite_o  = s_pwrite_i;
    assign m_paddr_o   = s_paddr_i;
    assign m_pwdata_o  = s_pwdata_i;
    assign m_pstrb_o   = s_pstrb_i;

endmodule

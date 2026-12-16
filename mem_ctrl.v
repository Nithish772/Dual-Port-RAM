
module mem_ctrl #(
    parameter MEM_DEPTH = 256,
    parameter MEM_WIDTH = 32
)(
    input clk,
    input rst,

    input i_wr_en,
    input [$clog2(MEM_DEPTH)-1:0] i_wr_addr,
    input [MEM_WIDTH-1:0] i_wr_data,

    input i_rd_en,
    input [$clog2(MEM_DEPTH)-1:0] i_rd_addr,
    output [MEM_WIDTH-1:0] o_rd_data
);

    ram_dp_generic #(
        .DataWidth(MEM_WIDTH),
        .DataDepth(MEM_DEPTH),
        .AddrWidth($clog2(MEM_DEPTH)),
        .MaskEnable(0),
        .InitCount(0)
    ) u_ram (
        .write_clk(clk),
        .write_en(i_wr_en & ~rst),
        .write_addr(i_wr_addr),
        .write_data(i_wr_data),
        .write_mask({MEM_WIDTH{1'b0}}),

        .read_clk(clk),
        .read_en(i_rd_en & ~rst),
        .read_addr(i_rd_addr),
        .read_data(o_rd_data)
    );

endmodule
